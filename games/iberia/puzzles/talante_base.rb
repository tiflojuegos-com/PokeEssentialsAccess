# Team Talante's base (maps 68 to 73): a grunt lets the player in once beaten (map 68, event 2, switch 79), and four
# laser tiles (map 72, events 8 to 11) close the way on to its last room (map 73, switch 83 once in it) until switch 82.
# It is set by the door panel of map 69 (event 2), which only says it is locked with a password until Pedro Sanchez,
# freed as the player comes up to his cell in map 70 (event 9, switch 80), remembers it there. With the puzzle assist,
# what is missing is said, and the way to it from each room is listed.
module PokeAccess
  module IberiaTalante
    OPEN = 82
    # The switches in the order the base asks for them.
    STEPS = [79, 80, OPEN, 83]
    # Map => its rooms (IberiaRooms.declare): the way past the grunt, to the cell, to the panel and to the last room.
    ROOMS = { 68 => [[nil, [2], [9], [9], [9]]],
              69 => [[nil, nil, [3], [2], [3]]],
              70 => [[[2, 8, 4, 13], nil, [9], [7], [7]], [[9, 31, 12, 15], nil, [6], [4], [4]], [nil, nil, [3], [2], [3]]],
              71 => [[[4, 9, 4, 9], nil, [5], [3], [5]], [[4, 10, 15, 17], nil, [4], [7], [7]], [nil, nil, [2], [1], [2]]],
              72 => [[[2, 6, 4, 7], nil, [3], [3], [3]], [[25, 32, 3, 17], nil, [6], [6], [12, 13]],
                     [nil, nil, [2], [1], [5]]] }
    HINTS = [:ib_talante_hint_guard, :ib_talante_hint_cell, :ib_talante_hint_panel, :ib_talante_hint_open]

    # What the base asks for now, as its place in STEPS, or nil once in its last room.
    def self.goal
      STEPS.index { |sw| !$game_switches[sw] }
    end
  end
end

PokeAccess::Game.define("iberia") do
  tb = PokeAccess::IberiaTalante
  tb::ROOMS.each do |map, rooms|
    mechanic(:state, map) do
      auto
      right_choice 2, :takes => { :switch => 79, :to => true } if map == 68
      name 2, :ib_talante_panel if map == 69
      if map == 72
        name [8, 9, 10, 11], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[tb::OPEN] }
      end
      PokeAccess::IberiaRooms.declare(self, rooms, tb::HINTS, lambda { tb.goal })
      solved { tb.goal.nil? }
    end
  end
end
