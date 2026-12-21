# The Galician Cave (map 186): a tile with no graphic at (26, 5), used, asks for the Pokemon that carries the
# lighthouse's light, and with Ampharos first in the party opens the way to Raikou (switch 249). With the puzzle assist
# the tile is named and, after the riddle, the Pokemon it wants is said.
module PokeAccess
  module IberiaGallegaCave
    SPOT = 8
    OPEN = 249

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
    hint lambda { cave.hint }
    active { PokeAccess::Puzzles.assist? && !$game_switches[cave::OPEN] }
    solved { $game_switches[cave::OPEN] }
  end
end
