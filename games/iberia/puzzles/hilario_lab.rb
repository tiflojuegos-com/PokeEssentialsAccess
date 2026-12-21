# Hilario's lab: two consoles of the second basement (map 145) put out the lasers of the first (switch 212, map 144,
# events 17 to 20) and of the second (switch 213, map 145, events 12 to 14) with a Yes. The keypad of map 147 (event 14)
# asks for a password and opens the doors before Hilario (events 8 to 13, switch 214) once the name in the papers of
# his office (map 144, event 21) is noted down with a Yes (switch 215). With the puzzle assist the right Yes is said and
# the keypad's hint tells whether the name is still to be noted.
module PokeAccess
  module IberiaHilarioLab
    NOTED = 215
    OPEN = 214

    # The keypad map's hint as things stand.
    def self.keypad_hint
      $game_switches[NOTED] ? :ib_hilario_hint_keypad : :ib_hilario_hint_papers
    end
  end
end

PokeAccess::Game.define("iberia") do
  lab = PokeAccess::IberiaHilarioLab
  mechanic(:state, 144) do
    auto
    name [17, 18, 19, 20], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[212] }
    name 21, :ib_hilario_papers
    right_choice 21, :takes => { :switch => lab::NOTED, :to => true }
    solved { $game_switches[212] && $game_switches[lab::NOTED] }
  end

  mechanic(:state, 145) do
    auto
    name [12, 13, 14], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[213] }
    name [11, 15], :ib_hilario_console
    right_choice 11, :takes => { :switch => 212, :to => true }
    right_choice 15, :takes => { :switch => 213, :to => true }
    solved { $game_switches[212] && $game_switches[213] }
  end

  mechanic(:state, 147) do
    auto
    name 14, :ib_hilario_keypad
    hint lambda { lab.keypad_hint }
    active { PokeAccess::Puzzles.assist? && !$game_switches[lab::OPEN] }
    solved { $game_switches[lab::OPEN] }
  end
end
