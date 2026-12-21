# Team Talante's base: four laser tiles (map 72, events 8 to 11) close the way on to its last room until switch 82. It
# is set by the door panel of map 69 (event 2), which only says it is locked with a password until Pedro Sanchez, freed
# from his cell in map 70 (switch 80), remembers it there. With the puzzle assist the hint tells which of the two is
# missing.
module PokeAccess
  module IberiaTalante
    FREED = 80
    OPEN = 82

    # The assist's hint as things stand.
    def self.hint
      $game_switches[FREED] ? :ib_talante_hint_panel : :ib_talante_hint_cell
    end
  end
end

PokeAccess::Game.define("iberia") do
  tb = PokeAccess::IberiaTalante
  mechanic(:state, 69) do
    auto
    name 2, :ib_talante_panel
    hint lambda { tb.hint }
    active { PokeAccess::Puzzles.assist? && !$game_switches[tb::OPEN] }
    solved { $game_switches[tb::OPEN] }
  end

  mechanic(:state, 72) do
    auto
    name [8, 9, 10, 11], :ib_laser, :grouped => true, :when => lambda { |_ev| !$game_switches[tb::OPEN] }
    hint lambda { tb.hint }
    active { PokeAccess::Puzzles.assist? && !$game_switches[tb::OPEN] }
    solved { $game_switches[tb::OPEN] }
  end
end
