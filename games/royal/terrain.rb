# Royal's beach sand (terrain tag ArenaPlaya, of Routes 7 and 8), which no stock tag tells: said as sand, and its steps
# start wild battles on the maps with sand encounters, as the game's encounter_possible_here? asks.
module PokeAccess
  module RoyalTerrain
    BEACH = 18

    # Whether a step on a tag can start a sand encounter on the map the player is on.
    def self.wild?(tag)
      tag == BEACH && $PokemonEncounters.has_arena_encounters? ? true : false
    end
  end
end

PokeAccess::Game.define("royal") do
  terrain = PokeAccess::World::Terrain
  terrain.wild_rule { |tag| PokeAccess::RoyalTerrain.wild?(tag) }
  terrain.label_rule { |x, y| terrain.number(x, y) == PokeAccess::RoyalTerrain::BEACH ? :surf_sand : nil }
end
