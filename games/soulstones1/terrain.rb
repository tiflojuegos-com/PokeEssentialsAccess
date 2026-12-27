# Soulstones' own terrain tags (0107_PBTerrain.rb): desert and beach sand said as sand, which no tag of the stock numbers
# says, and the encounters its PokemonEncounters rolls on desert, beach and snow tiles of the maps that have them.
module PokeAccess
  module Soulstones1Terrain
    # The tags with encounters of their own, by the constant both PBTerrain and EncounterTypes give them. Its icy caves'
    # tag is left out: it covers their whole floor, as in any other cave.
    WILD = [:Desert, :Beach, :Snow]
    SAND = [:Desert, :Beach]

    # The encounter type a step on a tag rolls, or nil for a tag with none of its own.
    def self.encounter_type(tag)
      name = WILD.find { |n| PBTerrain.const_get(n) == tag }
      name && EncounterTypes.const_get(name)
    end

    # Whether a step on a tag can start an encounter on the map the player is on.
    def self.wild?(tag)
      type = encounter_type(tag)
      type && $PokemonEncounters.hasEncounter?(type) ? true : false
    end

    # Whether a tag is sand.
    def self.sand?(tag)
      SAND.any? { |n| PBTerrain.const_get(n) == tag }
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  terrain = PokeAccess::World::Terrain
  terrain.wild_rule { |tag| PokeAccess::Soulstones1Terrain.wild?(tag) }
  terrain.label_rule { |x, y| PokeAccess::Soulstones1Terrain.sand?(terrain.number(x, y, true)) ? :surf_sand : nil }
end
