# The Pokemon Mansion on Route 212 (map 157): a door of six tiles (events 1 to 6, at 48 to 50 by 12 and 13) shuts the
# way to Saturn (event 21) until var 105 reaches 3, one for each grunt beaten in the three rooms to the north, in
# their dialogue. Beating Saturn sets switch 135, which sends away the grunts blocking Route 212.
module PokeAccess
  module APMansion
    MAP = 157
    DOOR = 1..6
    BEATEN = 105
    ALL = 3
    DONE = 135

    # The grunts beaten.
    def self.beaten
      $game_variables[BEATEN].to_i
    end

    # True while the door stands shut.
    def self.shut?
      beaten < ALL
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  mansion = PokeAccess::APMansion
  mechanic(:state, mansion::MAP) do
    auto
    name mansion::DOOR, lambda { |_ev| mansion.shut? ? :ap_closed_door : nil }, :grouped => true,
         :when => lambda { |_ev| mansion.shut? }
    count :ap_mansion_grunts, :var => mansion::BEATEN, :of => mansion::ALL, :assist => true
    phase lambda { PokeAccess::Puzzles.assist? && mansion.shut? }, :quiet => true, :hint => :ap_mansion_hint
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[mansion::DONE] }, :quiet => true,
          :hint => :ap_mansion_saturn_hint
    solved { $game_switches[mansion::DONE] }
  end
end
