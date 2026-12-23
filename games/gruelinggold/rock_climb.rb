# Grueling Gold's Rock Climb (pbRockClimb in its HM Catalogue, on the action button facing the RockClimb terrain tag,
# 19): up or down it carries the player through the rock in a straight line to the first tile past it; sideways the game
# asks and then does nothing.
module PokeAccess
  module GgRockClimb
    # True on climbable rock.
    def self.rock?(x, y)
      PokeAccess::World::Terrain.flag?(x, y, :rock_climb)
    end

    # Where a climb begun from (x, y) facing d sets the player down, as [x, y], or nil: not facing rock up or down, or a
    # landing the player cannot go on from, on foot or by water.
    def self.landing(x, y, d)
      return nil unless d == 8 || d == 2
      step = d == 8 ? -1 : 1
      cy = y + step
      return nil unless rock?(x, cy)
      cy += step while rock?(x, cy + step)
      PokeAccess::World::Probe.landing(x, cy + step) || shore(x, cy + step)
    end

    # The tile (x, y) if the player on it may push off onto the water, as at the foot of the Dragon's Den's cliffs, else
    # nil.
    def self.shore(x, y)
      return nil unless ($game_map.valid?(x, y) rescue false)
      level = PokeAccess::Pathfinder.bridge_level
      open = PokeAccess::Routes::DIRS.any? { |dir| PokeAccess::Routes::Moves.water_step(x, y, dir, level, false) }
      open ? [x, y] : nil
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  assisted_step(:front_flags => [:rock_climb]) do |x, y, dir, lvl|
    l = PokeAccess::GgRockClimb.landing(x, y, dir[2])
    next nil if l.nil?
    PokeAccess::Routes::Moves::Step.new(l[0], l[1], lvl, 1, { :kind => :field, :label => :loc_rock_climb, :move => :ROCKCLIMB,
                                                             :x => x + dir[0], :y => y + dir[1] })
  end
  camera_tile(:flags => [:rock_climb]) { |_x, _y| PokeAccess::I18n.t(:loc_rock_climb) }
end
