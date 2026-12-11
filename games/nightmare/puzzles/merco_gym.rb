# Merco City Gym (map 42): 61 holes with no graphic ("Hole") between the start at 22,33 and Pluto (event 76 at 22,14);
# one stepped on throws the player back to 22,33. The floor is drawn in islands; between them lie black tiles drawn like
# the void outside, some safe and 34 of them holes, so nobody sees which is which. Without the assist the holes are
# unseen, plain ground to the routes as to a sighted player; with it the routes go round them. Pluto's win is switch 6.
module PokeAccess
  module NightmareMerco
    MAP = 42
    # The editor's name for the gym's holes.
    HOLE = /\AHole\z/

    # True for one of the gym's holes.
    def self.hole?(ev)
      ($game_map.map_id rescue 0) == MAP && ev.name.to_s =~ HOLE ? true : false
    end
  end
end

PokeAccess::Routes::Effects.touch_source do |ev|
  PokeAccess::NightmareMerco.hole?(ev) && !PokeAccess::Puzzles.assist? ? :unseen : nil
end

PokeAccess::Game.define("nightmare") do
  mechanic(:state, PokeAccess::NightmareMerco::MAP) do
    auto
    hide(PokeAccess::NightmareMerco::HOLE)
    sent_back :nmr_pz_merco_back, :to => [22, 33], :events => PokeAccess::NightmareMerco::HOLE
    arrival_hint :nmr_pz_merco_rule
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :nmr_pz_merco_hint
    solved { $game_switches[6] }
  end
end
