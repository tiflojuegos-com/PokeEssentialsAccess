# Veilstone Gym (map 245): six rooms drawn on one map and joined by stairs. From the entrance the way to Maylene (event
# 14, her badge switch 8) climbs event 2 to the bottom left room, 3 to the bottom right, 4 to the top left, 11 to the top
# right and 5 to her room; each room has a way back. A statue (event 19, two tiles tall) stands before stair 8, beside the
# entrance, which climbs straight to her room; switch 92 takes it away, set by the way down from her room (event 13) and
# by stair 6, and core's own watch on the stair used says the way opening. ROOMS holds each room's box and the stair that
# leads on from it. The stairs up leave switch 91 on, and the next stairs down the player steps on only turn it off: that
# first step carries nobody.
module PokeAccess
  module APVeilstoneGym
    MAP = 245
    BADGE = 8
    STATUE = 19
    STATUE_GONE = 92
    CLIMBED = 91
    DOWN = 11
    ENTRANCE = [14, 36, 17, 26]
    ROOMS = [[[2, 11, 17, 26], 3], [[39, 48, 17, 26], 4], [[2, 11, 3, 12], 11], [[39, 48, 3, 12], 5]]

    # True while the puzzle assist is on and Maylene is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  gym = PokeAccess::APVeilstoneGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::STATUE, :ap_veilstone_statue
    entrance = at(*gym::ENTRANCE)
    phase lambda { gym.open? && entrance.call && !$game_switches[gym::STATUE_GONE] }, :quiet => true,
          :hint => :puzzle_right_way_hint, :hidden => right_way(2)
    phase lambda { gym.open? && entrance.call }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(8)
    gym::ROOMS.each do |box, stair|
      room = at(*box)
      phase lambda { gym.open? && room.call && $game_switches[gym::CLIMBED] }, :quiet => true,
            :hint => :ap_veilstone_twice_hint, :hidden => right_way(stair) if stair == gym::DOWN
      phase lambda { gym.open? && room.call }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(stair)
    end
    arrival_hint :ap_veilstone_rule
    solved { $game_switches[gym::BADGE] }
  end
end
