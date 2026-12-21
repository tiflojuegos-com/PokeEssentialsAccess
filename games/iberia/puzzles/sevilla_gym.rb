# Seville Gym (map 75): nine rooms drawn on one map, three by three, joined by touch tiles in their corners that send
# the player to a corner of another room. From the entrance room the shortest way to Becquer (event 9, in the middle
# room; badge switch 78) takes tile 30, then 34, 40 and 48; the rooms off that way list the tiles that lead back onto
# it. ROOMS holds each room's box and the tiles that lead on from it.
module PokeAccess
  module IberiaSevillaGym
    MAP = 75
    BADGE = 78
    ROOMS = [[[14, 21, 26, 31], [30]], [[27, 33, 26, 31], [34]], [[27, 33, 4, 9], [40]], [[2, 8, 4, 9], [48]],
             [[14, 21, 4, 9], [46]], [[2, 8, 15, 20], [52]], [[27, 33, 15, 20], [35, 36, 38]],
             [[2, 8, 26, 31], [55, 56, 57]]]

    # True while the puzzle assist is on and Becquer is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaSevillaGym
  mechanic(:state, gym::MAP) do
    auto
    gym::ROOMS.each do |box, tiles|
      room = at(*box)
      phase lambda { gym.open? && room.call }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(*tiles)
    end
    arrival_hint :ib_sevilla_rule
    solved { $game_switches[gym::BADGE] }
  end
end
