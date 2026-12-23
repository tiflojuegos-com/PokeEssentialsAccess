# The rides Royal's action pages give on one map, which the core leaves alone because the page also sets the switches
# that keep the following Pokemon aside: the lift of Ciudad Pistón (map 92), taken by any assisted route, and the carts
# of the Chromatic Mine (map 104), whose way through is that place's puzzle, with the puzzle assist alone.
module PokeAccess
  module RoyalRides
    LIFT_MAP = 92

    # What facing (x,y) toward dir and answering yes does, as an assisted step onto where the ride leaves the player;
    # nil without a ride there.
    def self.step(x, y, dir, lvl)
      ev = ride_at(x + dir[0], y + dir[1])
      o = ev && PokeAccess::EventPages.outcome(ev, dir[2], [x, y], true)
      return nil unless o && o.move && o.through && !o.transfer && !o.unknown && !o.battle
      l = PokeAccess::World::Probe.landing(x + o.move[0], y + o.move[1])
      return nil if l.nil?
      PokeAccess::Routes::Moves::Step.new(l[0], l[1], lvl, 1, { :kind => :act, :face => dir[2], :x => x, :y => y })
    end

    # The unseen action event at (x,y) that moves the player, or nil.
    def self.ride_at(x, y)
      ($game_map.events rescue {}).values.find do |ev|
        ev.x == x && ev.y == y && ev.character_name.to_s.empty? && rides?(PokeAccess.ivar(ev, :@list))
      end
    end

    # True for a command list that sends the player along a route of its own.
    def self.rides?(list)
      list.is_a?(Array) && list.any? { |c| c.code == PokeAccess::EventPages::MOVE_ROUTE && c.parameters[0] == -1 }
    end
  end
end

PokeAccess::Game.define("royal") do
  rides = PokeAccess::RoyalRides
  at = lambda { |x, y| !rides.ride_at(x, y).nil? }
  assisted_step(:maps => rides::LIFT_MAP, :front_tiles => at) { |x, y, dir, lvl| rides.step(x, y, dir, lvl) }
  assisted_step(:maps => PokeAccess::RoyalMine::MAP, :assist => true, :front_tiles => at) do |x, y, dir, lvl|
    rides.step(x, y, dir, lvl)
  end
end
