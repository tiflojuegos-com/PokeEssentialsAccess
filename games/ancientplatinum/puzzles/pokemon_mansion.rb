# The Pokemon Mansion on Route 212 (map 157): a door of six tiles (events 1 to 6, at 48 to 50 by 12 and 13) shuts the
# way to Saturn (event 21) until var 105 reaches 3, one for each grunt beaten in the three rooms to the north, in
# their dialogue; then stepping into its middle tile (event 6) carries the player in to him. Beating Saturn sets switch
# 135, which sends away the grunts blocking Route 212.
module PokeAccess
  module APMansion
    MAP = 157
    DOOR = 1..6
    WAY_IN = 6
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

    # What a tile of the door is called: shut, or open where it is walked through; nil for the rest of an open one.
    def self.door_name(ev)
      return :ap_closed_door if shut?
      ev.id == WAY_IN ? :ap_open_door : nil
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  mansion = PokeAccess::APMansion
  mechanic(:state, mansion::MAP) do
    auto
    name mansion::DOOR, lambda { |ev| mansion.door_name(ev) }, :grouped => true,
         :when => lambda { |ev| !mansion.door_name(ev).nil? }
    count :ap_mansion_grunts, :var => mansion::BEATEN, :of => mansion::ALL, :assist => true
    phase lambda { PokeAccess::Puzzles.assist? && mansion.shut? }, :quiet => true, :hint => :ap_mansion_hint
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[mansion::DONE] }, :quiet => true,
          :hint => :ap_mansion_saturn_hint, :hidden => right_way(mansion::WAY_IN)
    solved { $game_switches[mansion::DONE] }
  end
end
