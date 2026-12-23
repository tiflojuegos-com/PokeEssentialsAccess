# Keishou's own terrain tag of wild encounters: the sand (:SandEncounter, 0116_TerrainTag.rb), which rolls them like grass on
# the maps that have sand encounters, so a route that avoids grass avoids it too.
module PokeAccess
  module KeishouSand
    TAG = 29

    # Whether a step on a tag can start an encounter of the sand's on the map the player is on.
    def self.wild?(tag)
      tag == TAG && $PokemonEncounters.has_sand_encounters? ? true : false
    end
  end
end

PokeAccess::Game.define("keishou") do
  PokeAccess::World::Terrain.wild_rule { |tag| PokeAccess::KeishouSand.wild?(tag) }
end
