# Canalave Gym (map 248): seven rooms drawn on one map and joined by seventeen doors, most of them in pairs that land on
# each other. From the entrance the way to Byron (event 27, named Maylene in the editor; his badge switch 9) takes door 3
# to the great hall, 7 or 8 to the gallery, 15 to the east hall and 16 to his room. Door 2 leads to a dead end and back,
# the south room loops to the hall and the gallery, and door 11 in Byron's room leads back to the entrance. ROOMS holds
# each room's boxes and the doors that lead on from it.
module PokeAccess
  module APCanalaveGym
    MAP = 248
    BADGE = 9
    BACK_TO_START = 11
    ROOMS = [[[[2, 21, 33, 36], [2, 14, 37, 54]], [3]], [[[2, 5, 14, 24]], [4]], [[[7, 56, 14, 24]], [7, 8]],
             [[[23, 49, 33, 36]], [15]], [[[15, 48, 44, 54]], [13]], [[[63, 95, 28, 48]], [16]]]

    # A test true while the player stands in one of boxes.
    def self.within(boxes)
      lambda do
        me = $game_player
        boxes.any? { |x0, x1, y0, y1| me.x >= x0 && me.x <= x1 && me.y >= y0 && me.y <= y1 }
      end
    end

    # True while the puzzle assist is on and Byron is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  gym = PokeAccess::APCanalaveGym
  mechanic(:state, gym::MAP) do
    auto
    gym::ROOMS.each do |boxes, doors|
      room = gym.within(boxes)
      phase lambda { gym.open? && room.call }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(*doors)
    end
    sent_back :loc_teleport_back, :events => gym::BACK_TO_START
    arrival_hint :ap_canalave_rule
    solved { $game_switches[gym::BADGE] }
  end
end
