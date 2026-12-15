# Ancient Platinum's ground. Its player passability is v21.1's (Game_Map#playerPassable?): the map's tiles, tileset and
# events, the bridge and the surf and bike state. Its HM Catalogue's Rock Climb (pbRockClimb, on the action button
# facing the RockClimb terrain tag, 19) carries the player through the rock in a straight line up or down, landing on the
# first tile past it; sideways, one tile onto it and then a diagonal at a time (pbRockClimbRight and Left).
module PokeAccess
  module APRockClimb
    # The diagonal steps a climb to the right takes at most before it leaves the player where they stand.
    RIGHT_CAP = 10

    # True on climbable rock.
    def self.rock?(x, y)
      PokeAccess::World::Terrain.flag?(x, y, :rock_climb)
    end

    # Where a climb begun from (x, y) facing d sets the player down, as [x, y], or nil: no rock in front, a climb to the
    # left with no diagonal (the game hangs), or a landing the player cannot walk out of. A run ends at the map's edge,
    # where no tile is rock.
    def self.landing(x, y, d)
      dd = PokeAccess::DIR_DELTA[d]
      cx = x + dd[0]
      cy = y + dd[1]
      return nil unless rock?(cx, cy)
      return sideways(cx, cy, dd[0], d == 6 ? RIGHT_CAP : nil) unless dd[0] == 0
      while rock?(cx, cy + dd[1])
        cy += dd[1]
      end
      PokeAccess::World::Probe.landing(cx, cy + dd[1])
    end

    # The sideways climb from the first rock (cx, cy) toward dx, as the game moves it: each step tries the upper diagonal
    # first, then the lower; a step whose next one on the same diagonal is not rock goes on to it and lands. With no
    # diagonal at all the climb to the right stays on the rock, the one to the left never ends; past cap steps the
    # climb stops where it stands.
    def self.sideways(cx, cy, dx, cap)
      steps = 0
      loop do
        dy = [-1, 1].find { |v| rock?(cx + dx, cy + v) }
        return (cap ? PokeAccess::World::Probe.landing(cx, cy) : nil) if dy.nil?
        cx += dx
        cy += dy
        return PokeAccess::World::Probe.landing(cx + dx, cy + dy) unless rock?(cx + dx, cy + dy)
        steps += 1
        return PokeAccess::World::Probe.landing(cx, cy) if cap && steps >= cap
      end
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  plain_passability

  assisted_step(:front_flags => [:rock_climb]) do |x, y, dir, lvl|
    l = PokeAccess::APRockClimb.landing(x, y, dir[2])
    next nil if l.nil?
    PokeAccess::Routes::Moves::Step.new(l[0], l[1], lvl, 1, { :kind => :field, :label => :loc_rock_climb, :move => :ROCKCLIMB,
                                                             :x => x + dir[0], :y => y + dir[1] })
  end
  camera_tile(:flags => [:rock_climb]) { |_x, _y| PokeAccess::I18n.t(:loc_rock_climb) }
end
