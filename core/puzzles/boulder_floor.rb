module PokeAccess
  module Puzzles
    # The floor of a room of boulders, read from the game once with every event out of the way. Its tiles are numbered,
    # and the four lists hold, at tile * 4 + way (Routes::DIRS in order), the tile a step ends on, the ledge it hops
    # over, the tile a push leaves a boulder on and the one the player pushes it from; nil for none.
    class BoulderFloor
      DIRS = PokeAccess::Routes::DIRS
      # The tiles past which a floor is no room and is left half read.
      CAP = 4000

      attr_reader :spots, :steps, :hops, :rolls, :behind

      # The floor of the current map around the tiles the player may start from, still to be read (read).
      # param rock a boulder of the room: they are taken to move all alike
      # param box the part of the map the room takes, as [x0, x1, y0, y1], or nil for all of it
      def initialize(rock, starts, box = nil)
        index = PokeAccess::Routes::Effects.boulder_index[PokeAccess::Routes.pkey(rock.x, rock.y)]
        @info = index && index[0].equal?(rock) ? index : [rock, nil, :walk, false]
        @box = box
        @spots = []
        @index = {}
        @steps = []
        @hops = []
        @rolls = []
        @read = 0
        @starts = starts.map { |x, y| number(x, y) }.compact
      end

      # Reads on, some tiles more or, with none given, all that are left (CAP); true once the floor is whole.
      def read(tiles = nil)
        return true if @behind
        stop = tiles ? @read + tiles : nil
        PokeAccess::World::Probe.lend_through($game_map.events.values) do
          while @read < @spots.length && @spots.length <= CAP && (stop.nil? || @read < stop)
            leave(*@spots[@read])
            @read += 1
          end
        end
        return false if @read < @spots.length
        foot = walked
        @behind = (0...size * 4).map do |i|
          from = at(@spots[i / 4][0] - DIRS[i % 4][0], @spots[i / 4][1] - DIRS[i % 4][1])
          from && foot[from] ? from : nil
        end
        true
      end

      # The number of tile (x,y), or nil off the floor.
      def at(x, y); @index[PokeAccess::Routes.pkey(x, y)]; end

      def size; @spots.length; end

      private

      # The tiles the player gets to, as {number => true}: some only take a boulder.
      def walked
        foot = {}
        @starts.each { |t| foot[t] = true }
        todo = @starts.dup
        until todo.empty?
          t = todo.pop
          4.times do |k|
            to = @steps[t * 4 + k]
            next if to.nil? || foot[to]
            foot[to] = true
            todo.push(to)
          end
        end
        foot
      end

      # The steps and the pushes from a tile.
      def leave(x, y)
        DIRS.each do |dir|
          to, over = step(x, y, dir)
          @steps.push(to)
          @hops.push(over)
          @rolls.push(PokeAccess::Routes::Pushes.rolls?(@info, x, y, dir) ? number(x + dir[0], y + dir[1]) : nil)
        end
      end

      # The number of tile (x,y), given now if it has none; nil out of the room.
      def number(x, y)
        return nil if @box && !(x >= @box[0] && x <= @box[1] && y >= @box[2] && y <= @box[3])
        key = PokeAccess::Routes.pkey(x, y)
        @index[key] ||= begin
          @spots.push([x, y])
          @spots.length - 1
        end
      end

      # Where a step from (x,y) along dir ends and the ledge it hops over, as tiles.
      def step(x, y, dir)
        nx = x + dir[0]
        ny = y + dir[1]
        return nil if PokeAccess::World::Terrain.outside?(nx, ny)
        unless PokeAccess::World::Terrain.ledge?(nx, ny)
          return PokeAccess::World::Probe.step?(x, y, dir[2]) ? [number(nx, ny), nil] : nil
        end
        return nil unless PokeAccess::Routes::Moves.ledge_jump(x, y, dir[0], dir[1], dir[2])
        to = number(nx + dir[0], ny + dir[1])
        to && [to, number(nx, ny)]
      end
    end
  end
end
