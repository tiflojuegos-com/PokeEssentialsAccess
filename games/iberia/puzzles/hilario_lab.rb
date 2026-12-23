# Hilario's lab, four basements (maps 144 to 147) of rooms joined by stairs: two consoles of the second (map 145) put
# out its own lasers (switch 213, events 12 to 14), the way down, and those of the first (switch 212, map 144, events 17
# to 20), before Hilario's office; the console of these is got to from the third. The keypad of the fourth (map 147,
# event 14) asks for a password and opens the doors before Hilario (events 8 to 13, switch 214) once the name in the
# papers of his office (map 144, event 21) is noted down with a Yes (switch 215). With the puzzle assist the right Yes
# is said, and what is missing with the way to it from each room.
module PokeAccess
  module IberiaHilarioLab
    # The switches in the order the lab asks for them.
    STEPS = [213, 212, 215, 214]
    # Map => its rooms (IberiaRooms.declare): the way to the second basement's lasers' console, to the first's, to the papers
    # and to the keypad.
    ROOMS = { 144 => [[[2, 19, 6, 16], [2], [2], [2], [2]], [[31, 39, 43, 49], [8], [8], [8], [8]],
                      [[10, 19, 47, 57], nil, nil, [21], [9, 10]], [nil, [5], [4], [6, 7], [4]]],
              145 => [[[35, 44, 5, 27], [15], [3], [3], [3]], [[33, 47, 32, 39], nil, [11], [4], [4]],
                      [nil, [1], [5, 16], [1], [5, 16]]],
              146 => [[[17, 31, 3, 11], nil, [2], [2], [2]], [nil, nil, [4], [1], [3]]],
              147 => [[nil, nil, [1], [1], [14]]] }
    HINTS = [:ib_hilario_hint_lower, :ib_hilario_hint_upper, :ib_hilario_hint_papers, :ib_hilario_hint_keypad]

    # What the lab asks for now, as its place in STEPS, or nil once its doors are open.
    def self.goal
      STEPS.index { |sw| !$game_switches[sw] }
    end
  end
end

PokeAccess::Game.define("iberia") do
  lab = PokeAccess::IberiaHilarioLab
  lab::ROOMS.each do |map, rooms|
    mechanic(:state, map) do
      auto
      if map == 144
        name [17, 18, 19, 20], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[212] }
        name 21, :ib_hilario_papers
        right_choice 21, :takes => { :switch => 215, :to => true }
      elsif map == 145
        name [12, 13, 14], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[213] }
        name [11, 15], :ib_hilario_console
        right_choice 11, :takes => { :switch => 212, :to => true }
        right_choice 15, :takes => { :switch => 213, :to => true }
      elsif map == 147
        name 14, :ib_hilario_keypad
      end
      PokeAccess::IberiaRooms.declare(self, rooms, lab::HINTS, lambda { lab.goal })
      solved { lab.goal.nil? }
    end
  end
end
