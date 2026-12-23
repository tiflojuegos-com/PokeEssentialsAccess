# Perfection Base. Map 641: nine boulders that are pushed by walking against them, and nine floor switches in four
# colours that a parallel event reads each frame: the number of events standing on a colour's switches, whatever they
# are (a boulder, the Manaphy statue moved there with Heart Swap), plus the player when standing on the last switch of
# the colour's list, turns switches 551 to 554 on, which removes that colour's pillars. Red asks for two of its three,
# green one, yellow three and blue two (the signs say so). The way in is blue, red, yellow and green: the statue (event
# 2, at 23,11) stands on the red switch at 35,18 so that one of the two boulders below can go up for yellow, whose own
# two are not enough, and at the end on the green one, past the yellow pillars. Leaving the floor puts everything back.
# Map 642: the panel (event 1) of the rotation circuit whose win calls Mewtwo.
module PokeAccess
  # The next thing to do on the first floor of the Perfection Base from where its boulders and the statue stand.
  module InsurgenceBase
    STATUE = 2
    # The tiles of each colour, in the game's order.
    BLUE = [[36, 50], [34, 51]]
    RED = [[35, 23], [35, 18], [42, 23]]
    YELLOW = [[31, 6], [32, 14], [42, 11]]
    GREEN = [[45, 13]]
    # The pillars of the colours the statue may hold open, by the colour's tiles, and how many of those it needs.
    PILLARS = { RED => [[[38, 21], [38, 20]], 2], GREEN => [[[49, 12], [49, 11]], 1] }
    YELLOW_PILLARS = [[45, 10], [45, 11]]
    # Where the statue stands on arriving, in a room of its own.
    PEDESTAL = [23, 11]
    # The tile before the way out.
    DOOR = [16, 42]
    # The rooms where the red and the yellow tiles lie and the one between the yellow and the green pillars, as
    # [x0, x1, y0, y1].
    MIDDLE = [34, 45, 22, 38]
    UPPER = [28, 44, 5, 19]
    BETWEEN = [45, 48, 9, 13]
    # How far Heart Swap looks for the statue, across and down.
    SWAP = 7
    # The boulders that can go anywhere: the other two only shut a nook.
    PUSHED = [1, 3, 17, 18, 19, 20, 27]
    # What the search takes of the floor for each colour, where the player comes into it from the rest.
    PARTS = { :blue => { :box => [27, 48, 46, 55], :entry => [28, 48] },
              :red => { :box => [34, 50, 22, 45], :entry => [39, 38] },
              :yellow => { :box => [28, 48, 5, 29], :entry => [38, 22] },
              :upper => { :box => [28, 44, 5, 20], :entry => [38, 20] },
              :floor => { :starts => [PEDESTAL] } }

    @rooms = PARTS.inject({}) do |out, (name, part)|
      out.merge!(name => PokeAccess::Puzzles::Boulders.new(part.dup.merge!(:rocks => lambda { PUSHED })))
    end

    def self.on?(switch); $game_switches[switch] ? true : false; end

    def self.statue
      ev = $game_map.events[STATUE]
      ev ? [ev.x, ev.y] : PEDESTAL
    end

    # Reads the rooms' floors some tiles a frame (Boulders#ready?), for the next step to be told without a wait: true once
    # each that has a boulder is read.
    def self.ready?
      at = boulders
      @rooms.all? { |name, room| (PARTS[name][:box] && !reaches?(at, PARTS[name][:box])) || room.ready? }
    end

    # Where the boulders to push stand.
    def self.boulders; PUSHED.map { |id| (ev = $game_map.events[id]) && [ev.x, ev.y] }.compact; end

    # The next step: a push (Puzzles::Boulders::Push), [:swap, tile to use Heart Swap from], or :done with the green
    # pillars open; nil with no way on. A boulder on its way up to the upper room bars the corridor to it.
    def self.step
      return swap_to(GREEN) if on?(553) && !on?(552)
      ground = @rooms[:floor].ground([$game_player.x, $game_player.y], statue).keys
      return :done if on?(553) && reaches?(ground, BETWEEN)
      return swap_to(GREEN) if reaches?(ground, BETWEEN) && !reaches?(ground, UPPER)
      return nil unless yellow_left?
      return upper_step if reaches?(ground, UPPER)
      red = @rooms[:red].covering(RED.values_at(0, 2), RED.include?(statue) ? 1 : 2)
      return made(red) || (red && upper_step) if reaches?(ground, MIDDLE)
      red && made(@rooms[:blue].covering(BLUE, 2))
    end

    # True while the boulders of the upper room can still take their yellow tiles: all but one, which comes from the
    # middle room while it holds one more than the red tiles need.
    def self.yellow_left?
      middle = boulders.select { |tile| reaches?([tile], [34, 50, 20, 38]) }
      !@rooms[:upper].covering(YELLOW, middle.length > 1 ? 2 : 3).nil?
    end

    def self.reaches?(ground, box)
      ground.any? { |x, y| x >= box[0] && x <= box[1] && y >= box[2] && y <= box[3] }
    end

    def self.made(push); push == :there ? nil : push; end

    # With the upper room in reach: the statue onto a red tile, then a boulder on each yellow one, the red ones it takes
    # to keep that colour on left alone.
    def self.upper_step
      act = RED.include?(statue) ? nil : swap_to(free(RED))
      return act if act
      red = on_red
      spare = red.length + (RED.include?(statue) ? 1 : 0) > 2
      (spare ? red.map { |id| red.reject { |other| other == id } } : [red]).each do |stay|
        push = made(@rooms[:yellow].covering(YELLOW, 3, stay))
        return push if push
      end
      nil
    end

    # The boulders on a red tile.
    def self.on_red
      PUSHED.select { |id| (ev = $game_map.events[id]) && RED.include?([ev.x, ev.y]) }
    end

    # The tiles of some nothing stands on.
    def self.free(tiles)
      tiles.reject { |tile| $game_map.events.values.any? { |ev| [ev.x, ev.y] == tile } }
    end

    # With no way on, the next step toward the way out: :there with it open, a push or a swap; nil for none.
    def self.way_out; @rooms[:floor].opening(DOOR) || swap_out; end

    # The swap that opens the red pillars again, or that trades places with a statue on the side of the way out; nil for
    # none, the tiles of shut closed as well.
    def self.swap_out(shut = [])
      act = on_red.empty? || RED.include?(statue) ? nil : swap_to(free(RED), shut)
      return act if act
      floor = @rooms[:floor]
      from = statue
      closed = shut_without_statue | shut
      steps = floor.ground([$game_player.x, $game_player.y], nil, shut).keys.select { |tile| near?(tile, from) }
      tile = steps.sort.find { |at| floor.ground(from, from, [at] | closed)[DOOR] }
      tile && [:swap, tile]
    end

    # The pillars that close as the statue leaves its tile: those of a colour with no more under something than it
    # needs.
    def self.shut_without_statue
      tiles, (pillars, need) = PILLARS.find { |list, _held| list.include?(statue) }
      tiles && tiles.length - free(tiles).length <= need ? pillars : []
    end

    # Where to use Heart Swap next to bring the statue to one of some tiles, as [:swap, tile], in three swaps at most;
    # nil for no way, the tiles of shut closed as well. Each trades the player's place for the statue's.
    def self.swap_to(goals, shut = [])
      floor = @rooms[:floor]
      from = statue
      mine = floor.ground([$game_player.x, $game_player.y], nil, shut)
      goal = goals.find { |tile| mine[tile] && near?(tile, from) }
      return [:swap, goal] if goal
      steps = mine.keys.select { |tile| near?(tile, from) }.sort
      closed = shut_without_statue | shut
      theirs = floor.ground(from, from, closed)
      last = steps.find do |tile|
        ends = goals.select { |end_at| near?(tile, end_at) && theirs[end_at] }
        ends.any? { |end_at| floor.ground(from, from, [tile] | closed)[end_at] }
      end
      last ||= steps.find do |tile|
        goals.any? { |end_at| mine[end_at] && theirs.keys.any? { |mid| near?(tile, mid) && near?(mid, end_at) } }
      end
      last && [:swap, last]
    end

    # What the hint says now: the next step, and what would shut the player in; or that they are.
    def self.line
      return "" if @rooms[:floor].ground([$game_player.x, $game_player.y]).empty?
      @rooms.each_value { |room| room.doubt? }
      act = step
      out = act ? nil : way_out
      return nothing_left unless act || out
      warned = if !cornered? then []
               elsif on?(553) then [PokeAccess::I18n.t(:ins_o1_pb_keep)]
               else PokeAccess::RockRoom.warnings(risks)
               end
      PokeAccess.sentences([act ? step_words(act) : out_words(out)].concat(warned))
    end

    # With neither a step nor a way out: that the boulders shut both, or that it could not be told.
    def self.nothing_left
      told = @rooms.values.none? { |room| room.doubt? }
      told ? PokeAccess::RockRoom.shut : PokeAccess::I18n.t(:ins_rocks_unsure)
    end

    # True in the upper room with the red pillars shut and the statue too far to open them once the yellow ones are:
    # nothing but those leads out.
    def self.cornered?
      !on?(551) && reaches?([[$game_player.x, $game_player.y]], UPPER) && swap_out(YELLOW_PILLARS).nil?
    end

    # The pushes at hand, cornered, after which the yellow pillars cannot open any more.
    def self.risks; @rooms[:upper].spoiling(YELLOW, 3); end

    # What there is to tell besides the next step, worked out only as a boulder or the statue moves: those pushes, or that
    # nothing leads out; nil for neither.
    def self.news
      at = boulders.push(statue)
      return @news if @news_at == at
      @news_at = at
      return @news = :shut unless step || way_out
      found = cornered? ? risks.map { |push| [push.id, push.dir] } : []
      @news = found.empty? ? nil : found
    end

    def self.step_words(act)
      return PokeAccess::I18n.t(:ins_o1_pb_done) if act == :done
      return PokeAccess::RockRoom.push_words(act) unless act.is_a?(Array)
      round = statue == PEDESTAL ? PokeAccess::I18n.t(:ins_o1_pb_round) : nil
      PokeAccess.sentences([swap_words(act, :ins_swap_next), round])
    end

    def self.out_words(act)
      words = PokeAccess::RockRoom
      return words.away(nil, swap_words(act, :ins_swap_out)) if act.is_a?(Array)
      words.away(act == :there ? nil : act, :ins_o1_pb_again)
    end

    def self.swap_words(act, key); PokeAccess::I18n.t(key, :x => act[1][0], :y => act[1][1]); end

    # Where to stand for the next step, and its label: [tile, label], or nil with none.
    def self.stand
      act = step || way_out
      return [act.from, :ins_push_spot] if act.is_a?(PokeAccess::Puzzles::Boulders::Push)
      act.is_a?(Array) ? [act[1], :ins_swap_spot] : nil
    end

    def self.near?(a, b); (a[0] - b[0]).abs <= SWAP && (a[1] - b[1]).abs <= SWAP; end
  end
end

PokeAccess::Game.define("insurgence") do
  base = PokeAccess::InsurgenceBase
  colours = [
    { :name => :red, :switch => 551, :need => 2, :pillars => [4, 5],
      :tiles => base::RED },
    { :name => :green, :switch => 552, :need => 1, :pillars => [6, 7], :tiles => base::GREEN },
    { :name => :yellow, :switch => 553, :need => 3, :pillars => [9, 10],
      :tiles => base::YELLOW },
    { :name => :blue, :switch => 554, :need => 2, :pillars => [21, 22, 23, 24], :tiles => base::BLUE }
  ]
  covered = lambda do |tiles|
    on_events = tiles.select { |t| $game_map.events.values.any? { |e| e && e.x == t[0] && e.y == t[1] } }.length
    last = tiles.last
    on_events + ($game_player.x == last[0] && $game_player.y == last[1] ? 1 : 0)
  end
  player_tile = lambda do |tile|
    PokeAccess::Puzzles.assist? ? [:ins_o1_pb_tile_player, { :tile => PokeAccess::I18n.t(tile) }] : tile
  end
  reached = {}
  [:map, :reset].each { |epoch| PokeAccess::World::Epoch.on(epoch) { reached.clear } }
  reading = lambda do |c|
    value = [covered.call(c[:tiles]), c[:need]].min
    reached[c[:name]] = true if value >= c[:need]
    value
  end
  closing = lambda do |c|
    was_open = reached[c[:name]]
    reached[c[:name]] = false
    was_open ? :ins_o1_pb_closed : ""
  end
  open_count = lambda { colours.select { |c| $game_switches[c[:switch]] }.length }
  circuit = lambda do |_ev|
    PokeAccess::Puzzles.assist? ? :ins_o1_circuit_reward : :ins_o1_circuit
  end
  mechanic(:state, 641, :part => :blocks) do
    auto
    colours.each do |c|
      name c[:pillars], "ins_o1_pb_pillar_#{c[:name]}".to_sym
      tile = "ins_o1_pb_tile_#{c[:name]}".to_sym
      c[:tiles][0...-1].each { |t| spot :at => t, :label => tile, :onto => true }
      spot :at => c[:tiles].last, :label => lambda { player_tile.call(tile) }, :onto => true
      count "ins_o1_pb_count_#{c[:name]}".to_sym, :of => c[:need],
            :reset => lambda { closing.call(c) },
            :value => lambda { reading.call(c) }
    end
    count :ins_o1_pb_open, :of => colours.length, :reset => false, :value => open_count, :assist => true
    arrival_hint :ins_o1_pb_rule, :once => true
    spot :at => lambda { (at = base.stand) && at[0] }, :label => lambda { (at = base.stand) && at[1] },
         :assist => true, :onto => true
    line = lambda { base.line }
    hint line
    phase lambda { PokeAccess::Puzzles.assist? && !base.ready? }, :quiet => true
    phase lambda { base.on?(553) && base.on?(552) }, :hint => line
    phase lambda { base.on?(553) }, :hint => line
    phase lambda { base.on?(552) }, :hint => line, :again => lambda { PokeAccess::Puzzles.assist? ? base.news : nil }
    phase lambda { base.on?(551) }, :hint => line
    phase lambda { base.on?(554) }, :hint => line
    phase lambda { true }, :hint => line
  end
  mechanic(:state, 642, :part => :circuit) do
    auto
    name 1, circuit
  end
end
