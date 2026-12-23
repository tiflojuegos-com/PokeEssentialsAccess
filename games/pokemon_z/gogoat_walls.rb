# The rock walls the Montura Gogoat scales: events with no sheet whose page offers the mount and takes the player across.
# With the mount in the bag core takes that page as an action press; without it the press does nothing, and the assisted
# route takes the wall as a gate that asks for the mount. Known by the script that mounts, the same in the three builds.
module PokeAccess
  module ZGogoatWalls
    MOUNT = :BICYCLE
    MOUNT_RE = /\bpbMountBike\b/
    WALLS = PokeAccess::Routes::ClimbWalls.new(:lo_climb_wall, MOUNT) { |ev| wall?(ev) }

    # Whether an event is a wall: no sheet, and a live page that mounts.
    def self.wall?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless ev.character_name.to_s.empty? && list.is_a?(Array)
      list.any? { |c| (c.code == 355 || c.code == 655) && c.parameters[0].to_s =~ MOUNT_RE }
    end

    # Where a wall's page takes a player facing a way, as [dx, dy]: every step it gives them but those of a branch that
    # asks for another facing.
    def self.shift(list, facing)
      skipped = nil
      taken = {}
      run = list.select do |c|
        skipped = nil if skipped && c.indent <= skipped
        next false if skipped
        if c.code == 111
          other = c.parameters[0] == 6 && c.parameters[1] == -1 && c.parameters[2] != facing
          other ? skipped = c.indent : taken[c.indent] = true
        elsif c.code == 411
          skipped = c.indent if taken.delete(c.indent)
        end
        true
      end
      PokeAccess::Routes::ClimbWalls.shift(run)
    end

    # The assisted step over the wall in front of (x,y) facing dir ([dx, dy, d]), as a gate on the mount; nil with the
    # mount in the bag (core's action press), or off a wall.
    def self.step(x, y, dir, lvl)
      return nil if PokeAccess::FieldMoves.bag_has?(MOUNT)
      WALLS.step(x, y, dir, lvl) { |ev, _climb| shift(PokeAccess.ivar(ev, :@list), dir[2]) }
    end
  end
end

PokeAccess::Game.define("pokemon_z") do
  walls = PokeAccess::ZGogoatWalls
  event_name { |ev| walls.wall?(ev) ? PokeAccess::I18n.t(:lo_climb_wall) : nil }
  assisted_step(:front_tiles => lambda { |x, y| walls::WALLS.at?(x, y) }) { |x, y, dir, lvl| walls.step(x, y, dir, lvl) }
end
