# The Galician Cave (map 186): a tile with no graphic at (26, 5), used, asks for the Pokemon that carries the
# lighthouse's light, and with Ampharos first in the party opens the way to Raikou (switch 249), a hole in the floor far
# from it (events 2 to 5) that only a tremor tells of. With the puzzle assist the tile is named, the Pokemon it wants is
# said after the riddle, and then the hole is the right way until Raikou is come upon (switch 248).
module PokeAccess
  module IberiaGallegaCave
    SPOT = 8
    OPEN = 249
    HOLE = [2, 3, 4, 5]
    FOUND = 248

    # The assist's line: Ampharos first, by the game's name for it.
    def self.hint
      PokeAccess::I18n.t(:ib_gallega_hint, :pokemon => PokeAccess::Data.species_name(:AMPHAROS))
    end
  end
end

PokeAccess::Game.define("iberia") do
  cave = PokeAccess::IberiaGallegaCave
  mechanic(:state, 186) do
    auto
    name cave::SPOT, :ib_gallega_spot, :assist => true
    on_reach cave::SPOT, { :text => 0 }, lambda { cave.hint }, :assist => true
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[cave::OPEN] }, :quiet => true, :hint => lambda { cave.hint }
    phase lambda { PokeAccess::Puzzles.assist? && $game_switches[cave::OPEN] }, :hint => :ib_gallega_hint_hole,
          :hidden => right_way(*cave::HOLE)
    solved { $game_switches[cave::FOUND] }
  end
end
