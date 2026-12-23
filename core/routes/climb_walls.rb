module PokeAccess
  module Routes
    # The walls a game scales by an event of its own that takes the player across, for the assisted routes, which take one as
    # a gate on what it asks for. A profile makes a set with the text key and the item of its gate and a block that answers
    # an event's climb, whatever it works the landing out from, or nil for no wall.
    class ClimbWalls
      # The shift of a move route's step commands; a jump (14) carries its own.
      STEPS = { 1 => [0, 1], 2 => [-1, 0], 3 => [1, 0], 4 => [0, -1], 5 => [-1, 1], 6 => [1, 1], 7 => [-1, -1], 8 => [1, -1] }
      JUMP = 14
      MOVE_ROUTE = 209

      # Where a list's move routes on the player (-1) take them, as [dx, dy].
      def self.shift(list)
        out = [0, 0]
        list.each do |c|
          next unless c.code == MOVE_ROUTE && c.parameters[0] == -1
          c.parameters[1].list.each do |m|
            step = m.code == JUMP ? m.parameters : STEPS[m.code]
            out = [out[0] + step[0], out[1] + step[1]] if step
          end
        end
        out
      end

      # True when a shift goes the way dir ([dx, dy, d]) faces.
      def self.along?(shift, dir); [shift[0] <=> 0, shift[1] <=> 0] == [dir[0], dir[1]]; end

      def initialize(label, item, &climb)
        @label = label
        @item = item
        @climb = climb
      end

      # The map's walls by the key of each tile they cover, each [event, its climb]; kept until the events change.
      def all
        key = [($game_map.map_id rescue 0), (PokeAccess::World::Events.gen rescue 0)]
        return @all if @key == key
        @key = key
        @all = {}
        ($game_map.events rescue {}).each_value do |ev|
          climb = @climb.call(ev)
          next unless climb
          PokeAccess::World::Events.tiles_of(ev).each { |x, y| @all[Routes.pkey(x, y)] = [ev, climb] }
        end
        @all
      end

      # True if (x,y) holds a wall.
      def at?(x, y); all.key?(Routes.pkey(x, y)); end

      # The assisted step over the wall in front of (x,y) facing dir, as a gate on its item, by the shift the block answers
      # given its event and climb; nil off a wall, for no shift and where the player cannot stand past it.
      def step(x, y, dir, lvl)
        wx = x + dir[0]
        wy = y + dir[1]
        ev, climb = all[Routes.pkey(wx, wy)]
        shift = ev && yield(ev, climb)
        land = shift && shift != [0, 0] ? PokeAccess::World::Probe.landing(x + shift[0], y + shift[1]) : nil
        return nil if land.nil?
        gate = { :kind => :field, :label => @label, :item => @item, :ev => ev, :x => wx, :y => wy }
        Moves::Step.new(land[0], land[1], lvl, 1, gate)
      end
    end
  end
end
