module PokeAccess
  module Puzzles
    # A room of boulders pushed a tile at a time, as it stands now: whether its goal or its way out can still be
    # reached, the push to make next and the pushes that would shut both. A profile declares one with what the room is
    # and puts the words; nothing here is said. Each state of the room is worked out once (BoulderSearch) and kept while
    # the player is on the map and nothing else on it moves.
    class Boulders
      # A push: the boulder's event and tile, the tile it is pushed from, the direction and how many that way in a row; and
      # of one that shuts the room (fatal, spoiling), whether that is proven or only as far as the search went.
      Push = Struct.new(:id, :at, :from, :dir, :n, :sure)
      # Where the room stands: :goal, :out, :lost or :unsure (BoulderSearch.judge), the next push toward it, nil with
      # none left to make, and the tile of an obstacle to break first, nil for none.
      Answer = Struct.new(:state, :push, :obstacle)

      # The tiles of the floor read in a frame while nothing asks for an answer now.
      SLICE = 16
      # Those a search looks at then, some nine milliseconds under Ruby 1.8.7.
      LOOKS = 1500

      # param opts :goal and :out the tiles to walk to, any of each, as [[x, y], ...]; :box the part of the map the room
      # takes, as [x0, x1, y0, y1] (all of it), and :entry the tile it is judged from with the player out of it; :starts
      # more tiles its floor is read from, where the player lands but does not walk; :rocks a lambda answering the ids
      # of its boulders (those the player can push); :shut a lambda answering more tiles the player keeps off, as [[x,
      # y], ...]; :lets a lambda answering the ids of events that take a boulder in though they are solid as things stand,
      # as a hole is while the player is beside it; :breaks true where the player breaks the obstacles a field move does,
      # which otherwise stay; :under, for a room whose goal is no tile to walk to, a lambda answering the tiles to leave
      # under a boulder each and the ids of the boulders that count, as [[[x, y], ...], [id, ...]], or nil; :way pushes
      # known to meet that goal from where the boulders start, as [[id, x, y, dir], ...], for a room that takes more tiles
      # than a search looks at
      def initialize(opts)
        @opts = opts
        [:tiles, :reset].each { |epoch| PokeAccess::World::Epoch.on(epoch) { forget } }
      end

      # Drops what is known of the room: another map, this one loaded afresh or its tiles changed.
      def forget
        @floor = @closed = @at = @state = @answer = nil
        @search = @goal = @out = @either = @goals = @judged = @ahead = nil
      end

      # True once the floor is read and the player is in the room, a slice more of it read each time it is not: what a
      # phase's test asks.
      def ready?; settle(false) ? true : false; end

      # Where the room stands, or nil with the player out of it; asked frame by frame, with now false, also nil until
      # its floor is read and while it is worked out, a slice more each time.
      def answer(now = true)
        return nil unless settle(now)
        @answer ||= asked(now) { stands }
      end

      # The pushes at hand that would leave neither the goal nor the way out in reach, the nearest first. Asked frame by
      # frame, with now false, nil until it has looked into all, some each time.
      def fatal(now = true)
        return nil unless settle(now)
        left, found = @ahead[@state] ||= [@search.pushes(*@now), []]
        asked(now) { look_into(left, found) } unless left.empty?
        return nil unless left.empty?
        found.map { |t, k, sure| push_of(t, k, 1, sure) }.sort_by { |push| [steps_to(push.from), push.id, push.dir] }
      end

      # The next push that takes a boulder to one of some ends, each [its tile, the tile the player walks to then or
      # nil, the tile no other may be on then or nil], with no other pushed or, unless alone, any other out of its way;
      # :there with none left to make, nil where none does.
      def toward(id, ends, alone = true)
        return nil unless settle && (i = @ids.index(id))
        next_push([:toward, i, ends, alone]) do
          tiles = ends.select { |spots| spots.compact.all? { |tile| @floor.at(*tile) } }
          tiles = tiles.map { |spots| spots.map { |tile| tile && @floor.at(*tile) } }
          BoulderSearch::Roll.new(@floor, @shut, @stuck, i, tiles, alone)
        end
      end

      # The next push that lets the player walk to a tile, as toward gives it.
      def opening(tile)
        settle ? next_push([:opening, tile]) { walk_to([tile]) } : nil
      end

      # The next push that leaves a tile clear to step onto or, across, to go over straight on, as toward gives it.
      def passing(tile, across)
        return nil unless settle && (t = @floor.at(*tile))
        next_push([:passing, tile, across]) { BoulderSearch::Clear.new(@floor, @shut, t, across) }
      end

      # The next push that leaves as many of some tiles as need under a boulder each, those of stay (ids) not moved, as
      # toward gives it.
      def covering(tiles, need, stay = [])
        settle ? next_push([:covering, tiles, need, stay]) { cover(tiles, need, stay) } : nil
      end

      # The pushes at hand after which as many of those tiles can no longer be left under a boulder each.
      def spoiling(tiles, need)
        return [] unless settle
        goal = @goals[[:covering, tiles, need, []]] ||= cover(tiles, need, [])
        told = @search.pushes(*@now).map { |push| [push, @search.spoilt(goal, @now[0], push, @now[2])] }
        told.select { |_push, how| how }.map { |(i, k, _from), how| push_of(@now[0][i], k, 1, how == :none) }
      end

      # The tiles the player would walk to from one, as {[x, y] => true}, with what stands on the tile left gone and
      # those of taken closed.
      def ground(from, left = nil, taken = [])
        return {} unless settle && (first = @floor.at(*from))
        shut = @shut.dup
        shut.delete(@floor.at(*left)) if left
        @now[0].each { |t| shut[t] = true }
        taken.each { |tile| (t = @floor.at(*tile)) && shut[t] = true }
        seen = { first => true }
        todo = [first]
        until todo.empty?
          t = todo.pop
          4.times do |k|
            to = @floor.steps[t * 4 + k]
            next if to.nil? || seen[to] || shut[to] || shut[@floor.hops[t * 4 + k]]
            seen[to] = true
            todo.push(to)
          end
        end
        seen.keys.inject({}) { |out, t| out.merge!(spot(t) => true) }
      end

      # True when some push asked for since this was last asked had no answer for lack of tiles to look at: its nil is then
      # no proof that there is none.
      def doubt?
        was = @doubt
        @doubt = false
        was ? true : false
      end

      private

      # The block's answer, worked out whole now or, once a frame, a slice more, nil until it is.
      def asked(now, &work)
        return work.call if now
        frame = PokeAccess::World::Epoch.frame
        return nil if @sliced == frame
        @sliced = frame
        @search.slice(LOOKS, &work)
      end

      # Moves the pushes left to look into, one after another, to those found to shut the room, each as [the boulder's tile,
      # way, whether it is proven].
      def look_into(left, found)
        until left.empty?
          i, k = left[0]
          told = @search.spoilt(@either, @now[0], left[0], @now[2])
          left.shift
          found.push([@now[0][i], k, told == :none]) if told
          @search.pause
        end
      end

      # Where the room stands, as an Answer.
      def stands
        name, way = @judged[@state] ||= @search.judge(@goal, @out, @either, *@now)
        if way.is_a?(Array)
          Answer.new(name, push_of(way[0], way[1], @search.run(@now[0], way, 0)), spot(@search.whole(*@now)[0]))
        else
          Answer.new(name, nil, way && spot(@search.barrier(name == :goal ? @goal : @out, *@now)))
        end
      end

      # Brings the room level with the map and the player; false with the player out of it or, unless now, its floor
      # half read.
      def settle(now = true)
        events = PokeAccess::World::Events
        events.sync
        at = [$game_map.map_id, events.gen, $game_player.x, $game_player.y, (@ids || []).map { |id| trying(id) }]
        return !@state.nil? if @at == at
        @state = @answer = nil
        from = within?(at[2], at[3]) ? at[2, 2] : @opts[:entry]
        rocks = from ? boulders : []
        return false unless rocks.empty? || floor?(rocks[0], from, now)
        rocks = rocks.select { |ev| @floor.at(ev.x, ev.y) }
        @ids = rocks.map { |ev| ev.id }
        tries = @ids.map { |id| trying(id) }
        @at = at[0, 4].push(tries)
        return false if rocks.empty?
        @now = [rocks.map { |ev| @floor.at(ev.x, ev.y) }, @floor.at(*from), 0]
        close(rocks)
        @now[2] = pressed(tries)
        @state = @search.key(@either, *@now)[0]
        true
      end

      # The way a boulder still tries to go, by its place in the floor's lists, its page having moved it against something by a
      # route that waits for the step (one not to be skipped): it takes it as soon as nothing is there. Nil for none.
      def trying(id)
        ev = $game_map.events[id]
        return nil unless PokeAccess.ivar(ev, :@move_route_forcing)
        route = PokeAccess.ivar(ev, :@move_route)
        step = route && !route.skippable && route.list[PokeAccess.ivar_i(ev, :@move_route_index)]
        step ? ways.index(step.code * 2) : nil
      end

      # Those ways as the search takes them, for the boulders another stands in front of.
      def pressed(tries)
        tries.each_with_index.inject(0) do |bits, (k, i)|
          k && @now[0].include?(@floor.rolls[@now[0][i] * 4 + k]) ? bits | @search.pressed(i, k) : bits
        end
      end

      # The boulders in the room's part of the map, as events.
      def boulders
        ids = @opts[:rocks] ? @opts[:rocks].call : PokeAccess::Routes::Effects.boulder_index.values.map { |b| b[0].id }
        ids.sort.map { |id| $game_map.events[id] }.compact.select { |ev| within?(ev.x, ev.y) }
      end

      def within?(x, y)
        box = @opts[:box]
        box.nil? || (x >= box[0] && x <= box[1] && y >= box[2] && y <= box[3])
      end

      # Reads the floor around a tile off the one read, all of it now or a slice; true once it is whole.
      def floor?(rock, from, now)
        unless @floor && @floor.at(*from)
          @floor = BoulderFloor.new(rock, [from] | (@opts[:starts] || []), @opts[:box])
          @closed = nil
        end
        @floor.read(now ? nil : SLICE)
      end

      # Takes the tiles the other events close, to the player (by a sprite, or a tile not walked on) and to a boulder,
      # those of the obstacles that break and the doors the room leads to; when they are others, all that was worked out
      # goes.
      def close(rocks)
        closed = closed_now(rocks.inject({}) { |ids, ev| ids.merge!(ev.id => true) }).push(under)
        return if closed == @closed
        @closed = closed
        @shut, @stuck, breaks, doors, (tiles, by) = closed
        @search = BoulderSearch.new(@floor, @shut, @stuck, breaks, doors)
        @goals = {}
        @judged = {}
        @ahead = {}
        @goal = tiles ? BoulderSearch::Cover.new(@floor, @shut, @stuck, tiles, tiles.length, [], by) : walk_to(@opts[:goal] || [])
        @out = walk_to(@opts[:out] || [])
        @either = tiles ? BoulderSearch::Either.new(@goal, @out) : walk_to(ends)
        way = (@opts[:way] || []).map { |id, x, y, d| [@ids.index(id), @floor.at(x, y), ways.index(d)] }
        @search.teach(@goal, @now[0], @now[2], way) unless way.empty? || way.flatten.include?(nil)
      end

      # The four directions, in the order of the floor's lists.
      def ways; BoulderFloor::DIRS.map { |dir| dir[2] }; end

      # What :under answers, the tiles by number and the boulders by their place in the list; nil for none.
      def under
        tiles, ids = @opts[:under] && @opts[:under].call
        tiles && [tiles.map { |tile| @floor.at(*tile) }, ids.map { |id| @ids.index(id) }.compact]
      end

      # Where the room leads, as tiles: its goal and its way out.
      def ends; (@opts[:goal] || []) | (@opts[:out] || []); end

      # What close takes, each as a hash by tile number.
      def closed_now(ids)
        shut = {}
        stuck = {}
        breaks = {}
        gates = @opts[:breaks] ? PokeAccess::Routes::Effects.gate_index : {}
        lets = @opts[:lets] ? @opts[:lets].call : []
        PokeAccess::World::Events.records.each do |r|
          next if r.through || ids[r.id] || lets.include?(r.id)
          r.tiles.each do |x, y|
            next unless (t = @floor.at(x, y))
            if gates[PokeAccess::Routes.pkey(x, y)]
              breaks[t] = 1 << breaks.length
            else
              stuck[t] = true
              shut[t] = true if !r.char.to_s.empty? || (r.tile.to_i > 0 && !($game_map.passable?(x, y, 0) rescue false))
            end
          end
        end
        (@opts[:shut] ? @opts[:shut].call : []).each { |x, y| (t = @floor.at(x, y)) && shut[t] = true }
        doors = {}
        leaving.each { |x, y| (ends.include?([x, y]) ? doors : shut)[@floor.at(x, y)] = true }
        [shut, stuck, breaks, doors]
      end

      # The tiles of the floor that send whoever steps on them elsewhere.
      def leaving
        index = PokeAccess::Routes::Effects.touch_index
        @floor.spots.select do |x, y|
          t = index[PokeAccess::Routes.pkey(x, y)]
          t && t[0] && t[1].values.any? { |e| e && [:exit, :warp].include?(e[0]) }
        end
      end

      def cover(tiles, need, stay)
        tiles = tiles.map { |tile| @floor.at(*tile) }.compact
        BoulderSearch::Cover.new(@floor, @shut, @stuck, tiles, need, stay.map { |id| @ids.index(id) })
      end

      def walk_to(tiles); BoulderSearch::Walk.new(tiles.map { |x, y| @floor.at(x, y) }.compact); end

      # The next push toward the goal kept under a key, the block making it the first time.
      def next_push(key)
        way = @search.plan(@goals[key] ||= yield, @now[0], @now[1], @now[2], BoulderSearch::LED, BoulderSearch::ALL)
        @doubt = true if way == :unsure
        return way == :there ? way : nil unless way.is_a?(Array)
        push_of(*way)
      end

      # A push in the map's own terms, from the boulder's tile and its way.
      def push_of(t, k, n, sure = nil)
        Push.new(@ids[@now[0].index(t)], spot(t), spot(@floor.behind[t * 4 + k]), BoulderFloor::DIRS[k][2], n, sure)
      end

      def spot(t); t && @floor.spots[t]; end

      # How far a tile is from the player, in a straight line of steps.
      def steps_to(tile)
        (tile[0] - $game_player.x).abs + (tile[1] - $game_player.y).abs
      end
    end
  end
end
