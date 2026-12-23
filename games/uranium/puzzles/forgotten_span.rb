# The ice of the Forgotten Span: a tile breaks as it is stepped on (its self switches B, then A), and a step on a broken one
# drops the player to the room below. On map 245 that is the way into the cave. In two rooms of map 246 every tile has to be
# broken before the block of ice beside them gives way and opens the room below: variable 33 counts them, one tile of the
# large room twice, and the way back up mends them all. A third room has six rocks to smash over ice of the same kind, all in
# one walk: the last one drops an item by the way in, and the way back up from a fall mends ice and rocks and takes it away.
module PokeAccess
  # The ice as the player sees it, wherever it is.
  module UraniumIce
    NAMED = /\ACracked Ice\z/

    # Whether a tile of this map has been stepped on.
    def self.broken?(id)
      map = $game_map.map_id
      $game_self_switches[[map, id, "B"]] || $game_self_switches[[map, id, "A"]] ? true : false
    end

    # What a tile is called while its sheet shows it, whole or with a hole.
    def self.label(ev)
      return nil unless ev.character_name.to_s == "ice"
      broken?(ev.id) ? :ura_pp_ice_broken : :ura_pp_ice_name
    end
  end

  # One of the two rooms whose block gives way with every tile broken, and the walk that breaks them.
  class UraniumIceRoom
    COUNT = 33
    # How many straight stretches of the walk are said at once.
    LEGS = 3

    attr_reader :tiles

    # param tiles the ids of its tiles
    # param block the id of the block of ice
    # param opts :done, the switch of the open way below; :box, the part of the map it takes up; :up, the tile of the room
    #   below that leads back up, and :landing, the part of the map it leads to, where that is not the room yet; :doors,
    #   {tile => the plain floor to step on it from}; :twice, the tile that counts two
    def initialize(tiles, block, opts)
      @tiles = tiles
      @block = block
      @opts = opts
      @doors = opts[:doors]
      @near = PokeAccess::World::Mechanics.at(*opts[:box])
      @landing = opts[:landing] && PokeAccess::World::Mechanics.at(*opts[:landing])
    end

    def done?; $game_switches[@opts[:done]] ? true : false; end
    def near?; @near.call; end
    def open?; near? && !done?; end

    # Whether its rule is due: from the first time in the room this visit until the block gives way.
    def live?; PokeAccess::UraniumVisit.since([:ice, @block]) { near? } && !done?; end

    # Whether the player is on the ice.
    def on_ice?; places.key?([$game_player.x, $game_player.y]); end

    # The rule, left out with the assist once the walk is under way or spoilt, whose line it would bury.
    def rule; under_way? ? nil : :ura_pp_ice_room; end

    # What tells the assist to speak up: that the walk has just been spoilt. As it was until the tile stepped on is done
    # breaking, since that tile is read first and would cut the line.
    def spoilt
      return @spoilt if breaking?
      @spoilt = PokeAccess::Puzzles.assist? && open? && walk.nil? ? true : nil
    end

    # The next of the walk: the way on over the ice, how to get off it and on again, the block, or how to start over; from
    # outside the room, the way to it.
    def hint
      return outside unless near?
      ahead = walk
      return :ura_pp_ice_lost unless ahead
      at = here
      ahead.empty? ? [:ura_pp_ice_block, { :way => toward(at, block) }] : onward(at, ahead)
    end

    # The way to the block (target t) by the walk, as far as the ice is not left; to where it starts, from the plain floor,
    # and to the room from outside it. nil for any other target.
    def plan(t)
      return nil if done? || [t.x, t.y] != block
      return PokeAccess::Routes::Planner.plan(entrance[0], entrance[1], true) unless near?
      ahead = walk
      ahead ? along(ahead) : PokeAccess::Routes::Plan.new(:none)
    end

    # The tiles left in the order to step on them from where the player stands, the way found last while they keep to it;
    # nil when no order takes them all, or when the game's count was started over with tiles broken.
    def walk
      key = [$game_player.x, $game_player.y, count, PokeAccess::World::Events.gen]
      return @walk if @asked == key
      @asked = key
      left = {}
      places.each { |tile, id| left[tile] = true unless PokeAccess::UraniumIce.broken?(id) }
      at = here
      left.delete(at)
      @walk = count == counted ? kept(at, left) || order(at, left) : nil
    end

    private

    # Whether the assist's walk is under way over the ice, or spoilt there.
    def under_way?; PokeAccess::Puzzles.assist? && on_ice? && (broken.length > 1 || walk.nil?); end

    # The words for the next of the tiles ahead: the way on over the ice, or off it and onto it from the plain floor.
    def onward(at, ahead)
      return [:ura_pp_ice_next, { :way => legs(at, ahead) }] if at && way(at, ahead[0])
      step = @doors[ahead[0]]
      enter = PokeAccess::I18n.t(:ura_pp_ice_enter, :x => step[0], :y => step[1], :way => toward(step, ahead[0]))
      PokeAccess.sentences([at && off(at), enter])
    end

    def off(at); PokeAccess::I18n.t(:ura_pp_ice_off, :way => toward(at, @doors[at])); end

    # The route over the tiles ahead as far as the ice is not left, by the plain floor to the first where it is not at hand.
    def along(ahead)
      at = here
      route = PokeAccess::Pathfinder::Route.new
      unless ahead.empty? || (at && way(at, ahead[0]))
        at = @doors[ahead[0]]
        floor = PokeAccess::Routes::Planner.plan(at[0], at[1], true)
        return floor unless floor.kind == :walk
        route.concat(floor.route)
      end
      stretch(at, ahead).each { |dir| route.push(dir) }
      PokeAccess::Routes::Plan.new(:walk, route)
    end

    # The plain floor its first tile is stepped on from.
    def entrance; @doors[@doors.keys.min]; end

    # How to get to the room, from where a way up leads to or from below.
    def outside
      key, tile = @landing && @landing.call ? [:ura_pp_ice_ahead, entrance] : [:ura_pp_ice_back, @opts[:up]]
      [key, { :x => tile[0], :y => tile[1] }]
    end

    def block
      ev = $game_map.events[@block]
      ev && [ev.x, ev.y]
    end

    # Its tiles where the map has them: tile => id.
    def places
      ids = {}
      @tiles.each { |id| ev = $game_map.events[id]; ids[[ev.x, ev.y]] = id if ev }
      ids
    end

    # The tile of the ice the player is on, or nil.
    def here; on_ice? ? [$game_player.x, $game_player.y] : nil; end

    # Whether the tile the player is on has yet to finish breaking (its last self switch, A).
    def breaking?
      id = places[here]
      !id.nil? && !$game_self_switches[[$game_map.map_id, id, "A"]]
    end

    def broken; @tiles.select { |id| PokeAccess::UraniumIce.broken?(id) }; end
    def count; $game_variables[COUNT].to_i; end

    # What the game's count has to be for the tiles broken.
    def counted
      twice = @opts[:twice] && $game_self_switches[[$game_map.map_id, @opts[:twice], "A"]]
      broken.length + (twice ? 1 : 0)
    end

    # What is left of the walk found last when it is all there is to step on and goes on from tile at.
    def kept(at, left)
      return nil unless @walk && @walk.length >= left.length
      ahead = @walk[(@walk.length - left.length)..-1]
      return nil unless ahead.all? { |tile| left[tile] }
      return(at && way(at, block) ? ahead : nil) if ahead.empty?
      (at && way(at, ahead[0])) || ((at.nil? || @doors[at]) && @doors[ahead[0]]) ? ahead : nil
    end

    def order(at, left)
      return nil if left.empty?
      goals = {}
      PokeAccess::UraniumIceWalk.beside(*block).each { |tile| goals[tile] = true }
      PokeAccess::UraniumIceWalk.new(@doors, goals).order(at, left)
    end

    # The direction of a step from one tile to another, nil where they do not touch.
    def way(from, to)
      PokeAccess::DIR_DELTA.keys.find { |d| [from[0] + PokeAccess::DIR_DELTA[d][0], from[1] + PokeAccess::DIR_DELTA[d][1]] == to }
    end

    def toward(from, to); PokeAccess::Routes::Text.toward(way(from, to)); end

    # The steps from tile at over the tiles ahead, as directions, until the ice has to be left.
    def stretch(at, ahead)
      dirs = []
      ahead.each do |tile|
        dir = way(at, tile)
        break unless dir
        dirs.push(dir)
        at = tile
      end
      dirs
    end

    # The first straight stretches of the walk in words, "6 left, 2 up, 1 left".
    def legs(at, ahead)
      runs = []
      stretch(at, ahead).each do |dir|
        if runs[-1] && runs[-1][0] == dir
          runs[-1][1] += 1
        else
          break if runs.length == LEGS
          runs.push([dir, 1])
        end
      end
      runs.map { |dir, n| PokeAccess::Puzzles.offset_phrase(PokeAccess::DIR_DELTA[dir][0] * n, PokeAccess::DIR_DELTA[dir][1] * n) }.join(", ")
    end
  end

  # The room of the rocks: the walk that takes the player beside each one still whole and back to the plain floor.
  class UraniumIceRocks < UraniumIceRoom
    # param rocks the ids of its rocks, their self switch A on once smashed
    # param prize the id of the item the last one drops, its self switch B on once taken
    # param opts :box and :doors as UraniumIceRoom's
    def initialize(tiles, rocks, prize, opts)
      super(tiles, prize, opts)
      @rocks = rocks
    end

    def done?; $game_self_switches[[$game_map.map_id, @block, "B"]] ? true : false; end

    # The rule of the ice and, with the assist, what the rocks ask for.
    def rule
      return nil if under_way?
      goal = PokeAccess::Puzzles.assist? ? PokeAccess::I18n.t(:ura_pp_ice_rocks_goal) : nil
      PokeAccess.sentences([PokeAccess::I18n.t(:ura_pp_ice_rule), goal])
    end

    # The next of the walk: the rock at hand, the way to the next one or, with none left, off the ice to the item; or how
    # to start over. Nil from outside the room.
    def hint
      return nil unless near?
      ahead = walk
      return :ura_pp_ice_rocks_lost unless ahead
      at = here
      rock = at && whole.find { |tile| way(at, tile) }
      return [:ura_pp_ice_rock, { :side => PokeAccess::Routes::Text.side(way(at, rock)) }] if rock
      return onward(at, whole.empty? ? ahead : to_rock(ahead)) unless ahead.empty?
      PokeAccess.sentences([at && off(at), PokeAccess::I18n.t(:ura_pp_ice_rocks_prize, :x => block[0], :y => block[1])])
    end

    # The way to a rock (target t) by the walk, as far as the tile beside the one it comes to next, which any other has to
    # wait for; nil for what is no rock left.
    def plan(t)
      return nil if done? || !near? || !whole.include?([t.x, t.y])
      ahead = walk
      return PokeAccess::Routes::Plan.new(:none) unless ahead
      at = here
      ahead = at && whole.any? { |tile| way(at, tile) } ? [] : to_rock(ahead)
      made = along(ahead)
      last = ahead[-1] || at
      return made if made.kind != :walk || way(last, [t.x, t.y])
      PokeAccess::Routes::Plan.new(:assisted, made.route, gate(whole.find { |tile| way(last, tile) }))
    end

    # The tiles ahead, those of the walk found last while the player keeps to it; nil when none takes them beside every
    # rock left and back.
    def walk
      key = [$game_player.x, $game_player.y, PokeAccess::World::Events.gen, whole]
      return @walk if @asked == key
      @asked = key
      left = {}
      places.each { |tile, id| left[tile] = true unless PokeAccess::UraniumIce.broken?(id) }
      at = here
      left.delete(at)
      @walk = going_on(at, left) || PokeAccess::UraniumIceErrand.new(@doors).order(at, left, whole.map { |tile| beside(tile) })
      @from = at
      @walk
    end

    private

    # The rock on a tile as what stands in a route's way.
    def gate(tile)
      ev = @rocks.map { |id| $game_map.events[id] }.compact.find { |one| [one.x, one.y] == tile }
      { :kind => :field, :label => :loc_rock_smash, :move => :ROCKSMASH, :ev => ev, :x => tile[0], :y => tile[1] }
    end

    # The tiles of the rocks not smashed yet.
    def whole
      left = @rocks.reject { |id| $game_self_switches[[$game_map.map_id, id, "A"]] }
      left.map { |id| $game_map.events[id] }.compact.map { |ev| [ev.x, ev.y] }
    end

    def beside(tile); PokeAccess::UraniumIceWalk.beside(*tile); end

    # The tiles ahead up to the first beside a rock still whole.
    def to_rock(ahead)
      i = (0...ahead.length).find { |n| whole.any? { |tile| way(ahead[n], tile) } }
      ahead[0..i]
    end

    # What is left of the walk found last with the player on its next tile, or where they were, while it still serves.
    def going_on(at, left)
      return nil unless @walk
      ahead = !@walk.empty? && at == @walk[0] ? @walk[1..-1] : (at == @from ? @walk : nil)
      return nil unless ahead && ahead.all? { |tile| left[tile] }
      whole.all? { |tile| way(at || tile, tile) || ahead.any? { |one| way(one, tile) } } ? ahead : nil
    end
  end
end

PokeAccess::Game.define("uranium") do
  ice = PokeAccess::UraniumIce
  words = { true => :ura_pp_ice_is_broken, false => :ura_pp_ice_is_whole }

  mechanic(:state, 245) do
    auto
    name ice::NAMED, lambda { |ev| ice.label(ev) }, :when => false
    arrival_hint lambda { ($game_variables[131] || 0).to_i >= 12 ? :ura_pp_ice_rule : nil }, :once => true
  end

  mechanic(:state, 246) do
    auto
    name ice::NAMED, lambda { |ev| ice.label(ev) }, :when => false
    hide ice::NAMED, :when => lambda { |ev| ice.broken?(ev.id) }
    sent_back :ura_pp_ice_fell, :to => [17, 17, 65, 67], :events => ice::NAMED
    sent_back :ura_pp_ice_fell, :to => [34, 34, 34, 36], :events => ice::NAMED
    sent_back :ura_pp_ice_fell, :to => [15, 15, 4, 6], :maps => 245
  end

  small = PokeAccess::UraniumIceRoom.new((193..203).to_a, 184,
                                         :done => 287, :box => [68, 71, 6, 14], :up => [34, 41],
                                         :doors => { [69, 10] => [69, 11], [70, 10] => [70, 11] })
  floor = { [53, 38] => [53, 39] }
  (32..38).each { |y| floor[[52, y]] = [51, y] }
  large = PokeAccess::UraniumIceRoom.new([(9..16).to_a, (18..26).to_a, 28, 29, (36..67).to_a, 77, 78, 79].flatten, 68,
                                         :done => 145, :box => [45, 60, 28, 40], :up => [13, 66],
                                         :landing => [36, 44, 29, 36], :twice => 54, :doors => floor)
  [[:small, small], [:large, large]].each do |name, room|
    mechanic(:grid, 246, :part => :"ice_#{name}") do
      auto
      active { room.open? }
      tiles(room.tiles, :label => :ura_pp_ice_name, :count => :ura_pp_ice_count, :words => words) { |ev| ice.broken?(ev.id) }
      solved(nil, :quiet => true) { room.done? }
    end

    mechanic(:state, 246, :part => :"walk_#{name}") do
      auto
      phase lambda { room.live? }, :title => lambda { room.rule }, :entry_title => true, :hint => lambda { room.hint },
                                   :again => lambda { room.spoilt }
      solved(nil, :quiet => true) { room.done? }
      way { |t, _onto| room.plan(t) }
    end
  end

  mechanic(:state, 246, :part => :below) do
    auto
    name [68, 184], :ura_n_ice
    phase lambda { [small, large].any? { |room| room.done? && room.near? && room.on_ice? } }, :quiet => true,
          :hint => :ura_pp_ice_below
  end

  rocks = PokeAccess::UraniumIceRocks.new([89, (91..148).to_a].flatten, (83..88).to_a, 150, :box => [45, 57, 4, 16],
                                          :doors => { [50, 14] => [50, 15], [51, 14] => [51, 15], [52, 14] => [52, 15] })
  mechanic(:grid, 246, :part => :ice_rocks) do
    auto
    active { rocks.open? }
    tiles(rocks.tiles, :label => :ura_pp_ice_name, :words => words) { |ev| ice.broken?(ev.id) }
    solved(nil, :quiet => true) { rocks.done? }
  end

  mechanic(:state, 246, :part => :rocks) do
    auto
    count :ura_pp_ice_rocks, :selfs => [83..88, "A"], :reset => false
    phase lambda { rocks.live? }, :title => lambda { rocks.rule }, :entry_title => true, :hint => lambda { rocks.hint },
                                  :again => lambda { rocks.spoilt }
    solved(nil, :quiet => true) { rocks.done? }
    way { |t, _onto| rocks.plan(t) }
  end
end
