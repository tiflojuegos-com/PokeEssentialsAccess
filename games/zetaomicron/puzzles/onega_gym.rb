# Onega Gym (map 106): floor pads (events 5 to 32, no graphic) carry the player to another spot of the gym. From the
# entrance the way to Gideon (event 1, badge switch 5) takes the pad of 8,16, then 12,15, 6,5 and 15,8, which lands
# beside him. ROOMS holds, for each room with a pad, a box and the pad that brings the player soonest toward him; boxes
# that overlap are tried in this order.
module PokeAccess
  module ZOOnegaGym
    MAP = 106
    BADGE = 5
    ROOMS = [[[7, 12, 16, 19], 13], [[7, 12, 13, 15], 8], [[6, 7, 3, 5], 6], [[13, 15, 6, 9], 5], [[4, 6, 6, 9], 28],
             [[7, 12, 6, 8], 26], [[4, 7, 12, 15], 11], [[5, 6, 16, 18], 20], [[13, 14, 16, 18], 17],
             [[12, 15, 12, 15], 24]]

    # A test true while the player stands in the box x0..x1 by y0..y1.
    def self.within(box)
      x0, x1, y0, y1 = box
      lambda do
        me = $game_player
        me.x >= x0 && me.x <= x1 && me.y >= y0 && me.y <= y1
      end
    end

    # True while the puzzle assist is on and Gideon is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gym = PokeAccess::ZOOnegaGym
  mechanic(:state, gym::MAP) do
    auto
    gym::ROOMS.each do |box, pad|
      room = gym.within(box)
      phase lambda { gym.open? && room.call }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(pad)
    end
    arrival_hint :zo_onega_rule
    solved { $game_switches[gym::BADGE] }
  end
end
