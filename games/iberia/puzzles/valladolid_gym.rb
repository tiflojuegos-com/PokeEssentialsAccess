# Valladolid Gym (maps 122 and 123, the Catholic Monarchs in map 124 with badge switch 177): rooms joined by doors, every
# one leading a row closer to them, so no door is wrong, but six drop the player onto a hidden Pokemon, whose touch
# event the game runs as they land (Game_Event#check_event_trigger_auto) and which then goes: Magnemite paralyses the
# party's first Pokemon, Drowzee puts it to sleep and Slugma or Litwick burn it. With the puzzle assist those doors are
# told apart, and the doors that lead to the Monarchs past none of them are the right way.
module PokeAccess
  module IberiaValladolidGym
    BADGE = 177
    # Map => the doors that land on a hidden Pokemon.
    TRAPPED = { 122 => [4, 10], 123 => [13, 14, 16, 17] }
    # Map => its rooms, each a box in map tiles with the doors that go on past no hidden Pokemon (none in the one whose two doors
    # both have one).
    ROOMS = { 122 => [[[5, 14, 16, 27], [5]], [[4, 15, 2, 10], [9]], [[22, 33, 2, 10], [12]]],
              123 => [[[2, 13, 29, 37], [12]], [[19, 30, 29, 37], [15]], [[36, 47, 29, 37], []],
                      [[2, 13, 15, 23], [18, 19]], [[19, 30, 15, 23], [20, 21]], [[36, 47, 15, 23], [22, 23]],
                      [[2, 13, 2, 10], [24, 25]], [[19, 30, 2, 10], [26, 27]], [[36, 47, 2, 10], [28, 29]]] }

    # True while the puzzle assist is on and the Monarchs are not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaValladolidGym
  gym::ROOMS.each do |map, rooms|
    mechanic(:state, map) do
      auto
      name gym::TRAPPED[map], :ib_valladolid_trap_door, :assist => true
      rooms.each do |box, doors|
        room = at(*box)
        phase lambda { gym.open? && room.call }, :quiet => true, :hidden => right_way(*doors),
              :hint => doors.empty? ? :ib_valladolid_hint_both : :ib_valladolid_hint
      end
      arrival_hint :ib_valladolid_rule
      solved { $game_switches[gym::BADGE] }
    end
  end
end
