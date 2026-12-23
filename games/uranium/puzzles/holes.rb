# Boulders to drop into holes in the floor (Victory Road, the Dream Mountain), asked as a room of boulders is
# (Puzzles::Boulders), for RockRoom to put in words: the way on is a push that takes one to a hole it falls into, whichever
# is left, and with none the room's own way out. A hole keeps the player off until it is filled, its self switch A on.
module PokeAccess
  class UraniumHoles
    ANSWER = PokeAccess::Puzzles::Boulders::Answer

    # param map the map's id, as the holes and the boulders have their self switches in it
    # param room the :box, :entry and :out of Puzzles::Boulders
    # param holes {hole => [its tile, the ways a boulder is pushed into it]}, each hole by its event
    # param takes [[boulder, [the holes it falls into]], ...], those to try first before
    # param pits the holes that take a boulder for nothing, as {hole => its tile}
    def initialize(map, room, holes, takes, pits = {})
      @map = map
      @holes = holes
      @takes = takes
      @pits = pits
      @room = PokeAccess::Puzzles::Boulders.new(room.dup.merge!(:shut => lambda { open_tiles },
                                                                :lets => lambda { @holes.keys.concat(@pits.keys) }))
    end

    # As Boulders#ready?, but false too where the player stands on ground of the box that the boulders are not on.
    def ready?; @room.ready? && here?; end

    # As Boulders#answer: :goal while some boulder can be taken to a hole still open. Nil too where it is not ready.
    def answer(now = true)
      a = @room.answer(now)
      return a if a.nil?
      @answer, @at = (here? ? to_hole || a : nil), spot unless @at == spot
      @answer
    end

    # As Boulders#fatal, but for a push that fills a hole.
    def fatal(now = true)
      pushes = @room.fatal(now)
      pushes && pushes.reject { |push| drops?(push) }
    end

    # Whether some of its holes are still open.
    def left?; !open.empty?; end

    private

    def open; @holes.keys.reject { |id| on?(id) }; end

    def at?(id, tile)
      ev = $game_map.events[id]
      !on?(id) && ev && ev.x == tile[0] && ev.y == tile[1]
    end

    def on?(id); $game_self_switches[[@map, id, "A"]] ? true : false; end

    def open_tiles
      open.map { |id| @holes[id][0] }.concat(@pits.keys.reject { |id| on?(id) }.map { |id| @pits[id] })
    end

    def drops?(push)
      dx, dy = PokeAccess::DIR_DELTA[push.dir]
      ((@takes.assoc(push.id) || [])[1] || []).any? { |id| !on?(id) && @holes[id][0] == [push.at[0] + dx, push.at[1] + dy] }
    end

    # What both here? and the answer hang on.
    def spot; [PokeAccess::World::Events.gen, $game_player.x, $game_player.y, open]; end

    # Whether some boulder is on the player's floor.
    def here?
      return @here if @here_at == spot
      @here_at = spot
      @here = @takes.any? { |id, _holes| !on?(id) && (ev = $game_map.events[id]) && !@room.ground([ev.x, ev.y]).empty? }
    end

    # The answer with the next push of the first boulder that one takes to an open hole, by itself or else with others
    # pushed out of its way; nil with none.
    def to_hole
      drops = []
      @takes.each { |id, holes| holes.each { |hole| drops.push([id, hole]) unless on?(id) || on?(hole) } }
      push = nil
      [true, false].any? { |alone| drops.any? { |id, hole| push = push_in(id, @holes[hole], alone) } }
      push && ANSWER.new(:goal, push, nil)
    end

    # The next push of a boulder toward a hole's tile, from the tile before it on straight in, one that does not fall into it
    # taken off the tile first; nil with none.
    def push_in(id, hole, alone)
      tile, ways = hole
      return nil if alone && @takes.any? { |other, _holes| at?(other, tile) }
      ends = ways.map { |way| before(tile, way).push(tile) }
      push = @room.toward(id, ends, alone)
      return last_push(id, ends, ways) if push == :there
      i = push && push.id == id ? ways.index(push.dir) : nil
      return push unless i
      dx, dy = PokeAccess::DIR_DELTA[push.dir]
      push.n += 1 if ends[i][0] == [push.at[0] + dx * push.n, push.at[1] + dy * push.n]
      push
    end

    # The push into the hole of a boulder already before it.
    def last_push(id, ends, ways)
      ev = $game_map.events[id]
      i = ends.index { |near, _far| near == [ev.x, ev.y] }
      PokeAccess::Puzzles::Boulders::Push.new(id, ends[i][0], ends[i][1], ways[i], 1)
    end

    # The tile a boulder is pushed into another from along a way, and the one the player pushes it from.
    def before(tile, way)
      dx, dy = PokeAccess::DIR_DELTA[way]
      [1, 2].map { |n| [tile[0] - dx * n, tile[1] - dy * n] }
    end
  end
end
