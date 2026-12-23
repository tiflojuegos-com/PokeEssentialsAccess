# The Leonese Castle (map 211): two stone panels (events 8 and 9, no graphic) open the Tile Puzzle of Kabuto (switch 282)
# and of Omanyte (283), and solving both opens the sealed door (event 16) to the Unown (switch 284). The two panels and
# the door each stand behind an entrance of their own from the route (map 200), with no way between them inside. The core
# reads the puzzle itself; the panels are named and, with the puzzle assist, counted, with the entrance to go in by.
module PokeAccess
  module IberiaLeonesCastle
    MAP = 211
    PANELS = [8, 9]
    SOLVED = [282, 283]
    UNOWN = 284

    # The assist's hint: the panels while one is left, then the door.
    def self.hint
      SOLVED.all? { |sw| $game_switches[sw] } ? :ib_leones_hint_door : :ib_leones_hint
    end
  end
end

PokeAccess::Game.define("iberia") do
  castle = PokeAccess::IberiaLeonesCastle
  mechanic(:state, castle::MAP) do
    auto
    name castle::PANELS, :ib_leones_puzzle
    count :ib_leones_solved, :switches => castle::SOLVED, :assist => true
    hint lambda { castle.hint }
    solved { $game_switches[castle::UNOWN] }
  end
end
