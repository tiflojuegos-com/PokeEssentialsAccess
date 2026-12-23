# Metis Labs: the four levers of the first floor (map 18), told apart by their colour (levers.rb), which must be pulled in
# order and are checked at the fourth (variable 115 counts them); the papers with A, B and C on floors 1, 2 and 3 (maps 18,
# 133 and 56); and the door of the ground floor (map 62), which asks for A+BxC. The levers' door open ends the first floor's
# rule and its count on the info key. On the second floor (map 133) each floor button opens the doors of its colour and
# shuts those of the other; the third floor's spinning tiles are named and kept off.
module PokeAccess
  module RealideaMetis
    LEVER_DOOR = [18, 12]
    KEYPAD_MAP = 62
    KEYPAD = 1
    KEYPAD_AT = [9, 28]
    # How far from the door the info key still speaks of it.
    NEAR = 12
    CLUES = [8, 9, 10]
    # The second floor's switch: on, the orange doors are open and the purple ones shut; off, the other way round.
    DOORS = 318
    # Each colour's doors, three events across of which the first draws it, and its buttons, which set the switch through
    # another event.
    ORANGE_DOORS = [2, 5, 8, 11, 14]
    PURPLE_DOORS = [17, 20, 23, 26]
    ORANGE_WALL = 2..16
    PURPLE_WALL = 17..28
    JAMBS = (2..28).reject { |id| ORANGE_DOORS.include?(id) || PURPLE_DOORS.include?(id) }
    ORANGE_BUTTONS = [30, 34, 35, 40]
    PURPLE_BUTTONS = [33, 37, 38, 39]
    SET_BY = {}
    ORANGE_BUTTONS.each { |id| SET_BY[id] = true }
    PURPLE_BUTTONS.each { |id| SET_BY[id] = false }
    # The third floor (map 56): corner tiles that leave the player spinning until a grunt pulls them out.
    SPIN_TRAPS = [4, 5, 6, 8]

    # True once the levers' door of the first floor is open.
    def self.door_open?
      $game_self_switches[[LEVER_DOOR[0], LEVER_DOOR[1], "A"]] ? true : false
    end

    # What the lever count falling to none says: that the door opened, or that the order was wrong.
    def self.levers_reset
      door_open? ? :rea_metis_opened : :rea_metis_wrong
    end

    # The name of a door of the second floor that stands open while the switch reads as on says.
    def self.door(on, open_key, shut_key)
      lambda { |_ev| ($game_switches[DOORS] ? true : false) == on ? open_key : shut_key }
    end

    # True while the player is near the door of the ground floor and it has not opened.
    def self.near_keypad?
      return false if $game_self_switches[[KEYPAD_MAP, KEYPAD, "A"]]
      ($game_player.x - KEYPAD_AT[0]).abs + ($game_player.y - KEYPAD_AT[1]).abs <= NEAR
    end
  end
end

PokeAccess::Game.define("realidea") do
  metis = PokeAccess::RealideaMetis
  mechanic(:state, 18) do
    auto
    count :rea_levers_pulled, :var => 115, :of => 4, :reset => lambda { metis.levers_reset }
    name metis::CLUES, :rea_metis_clue
    name 6, :rea_metis_paper
    arrival_hint :rea_metis_rule
    solved { metis.door_open? }
    hint :rea_metis_hint
  end
  mechanic(:state, 133) do
    auto
    name 32, :rea_metis_paper
    watch :switch => metis::DOORS, :label => :rea_metis_doors, :on => :rea_metis_doors_orange, :off => :rea_metis_doors_purple
    hint :rea_metis_doors_hint
  end
  mechanic(:state, 133, :part => :doors) do
    auto
    watch :switch => metis::DOORS, :quiet => true, :set_by => metis::SET_BY
    controls
    obstacle({ :events => metis::ORANGE_WALL }, :label => :rea_metis_orange_shut)
    obstacle({ :events => metis::PURPLE_WALL }, :label => :rea_metis_purple_shut)
    hide metis::JAMBS
    name metis::ORANGE_DOORS, metis.door(true, :rea_metis_orange_open, :rea_metis_orange_shut)
    name metis::PURPLE_DOORS, metis.door(false, :rea_metis_purple_open, :rea_metis_purple_shut)
    name metis::ORANGE_BUTTONS, :rea_metis_button_orange
    name metis::PURPLE_BUTTONS, :rea_metis_button_purple
  end
  mechanic(:state, 56) do
    auto
    name 7, :rea_metis_paper
    name metis::SPIN_TRAPS, :rea_metis_spin_trap
    avoid metis::SPIN_TRAPS
  end
  mechanic(:state, metis::KEYPAD_MAP) do
    auto
    name metis::KEYPAD, :rea_metis_keypad
    info { :rea_metis_door_rule }
    active { metis.near_keypad? }
    hint :rea_metis_door_hint
  end
end
