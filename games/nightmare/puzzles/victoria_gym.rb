# Victoria Town Gym (map 103): a lava hall of rock platforms drawn on the lava, crossed by 40 touch events with no
# graphic on the platforms' edges that hop the player 3 or 4 tiles over the gap to the next one. The gaps show, so the
# routes ride the hops for all. Four floor switches drawn on the map (events 10, 27, 29 and 33) take away a rock
# each (events 26, 12, 30 and 32, self switch A) by pbSetSelfSwitch. Each rock closes the way to the next switch, so
# they go in that order, and the last one the way to Octavius; his win is switch 11.
module PokeAccess
  module NightmareVictoria
    MAP = 103
    SWITCHES = [10, 27, 29, 33]
    ROCKS = [26, 12, 30, 32]
    # What to do next, by how many rocks are gone in their order.
    HINTS = [:nmr_pz_victoria_first_hint, :nmr_pz_victoria_second_hint, :nmr_pz_victoria_third_hint,
             :nmr_pz_victoria_fourth_hint, :nmr_pz_victoria_last_hint]

    # True once the rock is gone.
    def self.gone?(rock)
      $game_self_switches[[MAP, rock, "A"]] ? true : false
    end

    # The place in ROCKS of the first rock still standing, or their number with all gone.
    def self.next_rock
      ROCKS.index { |rock| !gone?(rock) } || ROCKS.length
    end
  end
end

PokeAccess::Game.define("nightmare") do
  victoria = PokeAccess::NightmareVictoria
  mechanic(:state, victoria::MAP) do
    auto
    name victoria::SWITCHES, :nmr_pz_victoria_switch
    obstacle({ :events => victoria::ROCKS }, :label => :nmr_pz_victoria_rock)
    count :nmr_pz_victoria_rocks, :selfs => [victoria::ROCKS, "A", victoria::MAP]
    arrival_hint :nmr_pz_victoria_rule
    victoria::HINTS.each_with_index do |hint, k|
      phase lambda { victoria.next_rock == k }, :quiet => true, :hint => hint
    end
    solved { $game_switches[11] }
  end
end
