# Seafoam Islands (maps 725 to 729): Strength boulders to drop through holes, each watched by a parallel event that
# waits for it on one tile and then turns on its switch (FALLS); a boulder that falls shows up on the floor below. The
# two on the west side of map 728 calm the current that keeps the player from Articuno on map 729 (var 191 at 2). The
# other six only calm the one of map 728 (var 190), which bars nothing: its east side is crossed by surfing from (33,17)
# and its west one is reached by the stairs alone. The assist leads there from wherever the player stands, by the first
# of the EXITS within reach, best first; leaving a floor puts back every boulder that has not fallen. Checked by
# following it over the maps from each stair, and after pushes off the plan, up to Articuno.
module PokeAccess
  module EmSeafoam
    FALLS = { 725 => [650, 652], 726 => [651, 653], 727 => [655, 654], 728 => [648, 649] }
    ROCKS_MAP = 728
    LAST = 729
    ARTICUNO = 10
    JOBS = [[2, [11, 21], 649], [5, [14, 21], 648]]
    EXITS = {
      725 => [[15, 9], [26, 11], [36, 7], [35, 11], [33, 22], [37, 25], [11, 25]],
      726 => [[22, 14], [30, 24], [15, 11], [12, 8], [28, 13], [36, 9], [33, 13], [37, 19], [33, 24]],
      727 => [[12, 20], [37, 7], [12, 7], [22, 12], [30, 22], [36, 20], [29, 11], [32, 11], [37, 17]],
      :ledge => [[34, 8], [36, 7]], :again => [[13, 17], [17, 12], [14, 21], [11, 21]],
      :down => [[17, 12], [14, 21], [11, 21], [13, 17]], LAST => [[20, 14], [37, 10]]
    }
    CROSS = [33, 17]
    WEST_SHORE = [25, 13]
    CALM = [18, 17]
    NEST_SHORE = [15, 9]
    LINES = { :way => :em_seafoam_way, :reset => :em_seafoam_reset, :cross => :em_seafoam_cross,
              :land => :em_seafoam_land, :calm => :em_seafoam_calm }
    ROOM = PokeAccess::Puzzles::Boulders.new({})

    # Whether Articuno has been battled.
    def self.over?
      %w(A B).any? { |s| $game_self_switches[[LAST, ARTICUNO, s]] }
    end

    # Whether both boulders that calm Articuno's current have fallen.
    def self.calm?
      JOBS.all? { |_id, _hole, sw| $game_switches[sw] }
    end

    # What to do next, as [kind, tile] or [:push, Boulders::Push]; nil beside Articuno. Kept while no event changes nor
    # the player goes to another side of the floor or afloat, all that bears on it.
    def self.step
      events = PokeAccess::World::Events
      events.sync
      key = [$game_map.map_id, events.gen, side, calm?]
      @step = [key, found(key[2])] unless @step && @step[0] == key
      @step[1]
    end

    # The part of the floor the player is on, or :afloat.
    def self.side
      return :afloat if ($PokemonGlobal.surfing rescue false)
      x = $game_player.x
      case $game_map.map_id
      when ROCKS_MAP then x < 30 ? :west : ($game_player.y > 10 ? :east : :ledge)
      when LAST then x < 16 ? :nest : :shore
      end
    end

    def self.found(side)
      map = $game_map.map_id
      case side
      when :afloat then [:land, map == LAST ? NEST_SHORE : WEST_SHORE]
      when :nest then nil
      when :east then [:cross, CROSS]
      when :ledge then [:way, exit_of(:ledge)]
      when :west then calm? ? [:way, exit_of(:down)] : push
      else map == LAST && calm? ? [:calm, CALM] : [:way, exit_of(map)]
      end
    end

    # The next push toward a hole, or the way out that puts the boulders back where none is found.
    def self.push
      JOBS.each do |id, hole, sw|
        act = $game_switches[sw] ? nil : ROOM.toward(id, [[hole, nil]], false)
        return [:push, act] if act && act != :there
      end
      [:reset, exit_of(:again)]
    end

    # The first exit of a list the player can walk to as the boulders stand. Walked here, step by step: the planner's
    # routes read the map's puzzles, this one too.
    def self.exit_of(list)
      open = walked
      EXITS[list].find { |tile| open[tile] } || EXITS[list][0]
    end

    # The tiles the player can walk to, as {[x, y] => true}, a hole or stairs the end of the walk.
    def self.walked
      ends = PokeAccess::Routes::Effects.touch_index
      seen = { [$game_player.x, $game_player.y] => true }
      todo = seen.keys
      until todo.empty?
        x, y = todo.pop
        PokeAccess::DIR_DELTA.each do |d, (dx, dy)|
          to = [x + dx, y + dy]
          next if seen[to] || !$game_map.valid?(to[0], to[1]) || !PokeAccess::World::Probe.step?(x, y, d)
          seen[to] = true
          todo.push(to) unless ends[PokeAccess::Routes.pkey(to[0], to[1])]
        end
      end
      seen
    end

    # The tile the next step is made from, or nil.
    def self.stand
      kind, at = step
      kind == :push ? at.from : at
    end

    # What tells one step from the next, for the hint to be said again; the last one while the player moves.
    def self.news
      return @news if ($game_player.moving? rescue false)
      kind, at = step
      @news = kind && [kind, kind == :push ? [at.id, at.dir] : at]
    end

    # The assist's line for the next step, or to step off the exit it leads by and on again where the player already
    # stands on it, and on the floors above why their boulders can wait.
    def self.hint
      kind, at = step
      return nil unless kind
      return push_line(at) if kind == :push
      stood = [:way, :reset].include?(kind) && at == [$game_player.x, $game_player.y]
      return PokeAccess::I18n.t(:puzzle_right_way_again) if stood
      line = PokeAccess::I18n.t(LINES[kind], :place => PokeAccess::EmPuzzles.place(at[0], at[1]))
      return line if calm? || $game_map.map_id >= ROCKS_MAP
      PokeAccess.sentences([line, PokeAccess::I18n.t(:em_seafoam_spare)])
    end

    def self.push_line(push)
      dx, dy = PokeAccess::DIR_DELTA[push.dir]
      line = PokeAccess::I18n.t(:em_seafoam_push, :place => PokeAccess::EmPuzzles.place(push.at[0], push.at[1]),
                                                  :way => PokeAccess::Puzzles.offset_phrase(dx * push.n, dy * push.n))
      PokeAccess.sentences([PokeAccess::RockRoom.strength(push.at), line])
    end
  end
end

PokeAccess::Game.define("emerald") do
  foam = PokeAccess::EmSeafoam
  (725..729).each do |map|
    mechanic(:state, map) do
      auto
      (foam::FALLS[map] || []).each { |sw| watch :switch => sw, :say => :em_seafoam_fell }
      spot :at => lambda { foam.stand }, :label => :em_seafoam_spot, :onto => true, :assist => true,
           :when => lambda { foam.side != :nest && !foam.over? }
      phase lambda { PokeAccess::Puzzles.assist? && foam.side != :nest }, :quiet => true,
            :hint => lambda { foam.hint }, :again => lambda { foam.news }
      solved(nil, :quiet => true) { foam.over? }
    end
  end
end
