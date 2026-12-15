# The Old Chateau (map 123), north of Eterna Forest: Cheryl is taken on arrival, and the way out of the forest (switch 121)
# opens only after her fight. Var 101 counts the two trainers of the north rooms beaten (Bill and Barbara, through doors 3
# and 4), in their dialogue; at 2, stepping on the middle of the inner room's north row (18,26, event 15) brings Cheryl
# down in front of it to fight, and the tiles either side of the one below it (events 13 and 14) carry the player onto
# it. Until then that tile and the two beside it push the player back with a line of the game's own, and the front
# door stays locked until Gardenia's badge, saying so itself.
module PokeAccess
  module APOldChateau
    MAP = 123
    BEATEN = 101
    ALL = 2
    DONE = 121
    CHERYL = [18, 26]

    # The trainers beaten.
    def self.beaten
      $game_variables[BEATEN].to_i
    end

    # True while Cheryl waits to be fought.
    def self.cheryl?
      beaten >= ALL && !$game_switches[DONE]
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  chateau = PokeAccess::APOldChateau
  mechanic(:state, chateau::MAP) do
    auto
    count :ap_trainers_beaten, :var => chateau::BEATEN, :of => chateau::ALL, :assist => true
    spot :at => chateau::CHERYL, :label => :ap_chateau_spot, :onto => true, :assist => true,
         :when => lambda { chateau.cheryl? }
    phase lambda { PokeAccess::Puzzles.assist? && chateau.beaten < chateau::ALL }, :quiet => true,
          :hint => :ap_chateau_hint_trainers
    phase lambda { PokeAccess::Puzzles.assist? && chateau.cheryl? }, :quiet => true, :hint => :ap_chateau_hint_cheryl
    solved { $game_switches[chateau::DONE] }
  end
end
