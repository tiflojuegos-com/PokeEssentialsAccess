# Soulstones 2's beach and desert tags (its TerrainTag.rb), named where a step on them can start a wild battle, by what the
# map's tileset draws there: tufts of grass on the volcano's beaches, sand on the others and in the desert. Elsewhere (the
# ashen badlands, the docks of Libram, the Corona bazaar) they lie on other ground, which core says has wild Pokemon.
module PokeAccess
  module Soulstones2Terrain
    # Tag number => { the tileset it draws the ground of => its label }.
    NAMES = { 17 => { "Time Wardens - Beach and Volcano" => :surf_beach_grass, "Time Wardens - Base Outside" => :surf_sand },
              18 => { "Time Wardens - Desert" => :surf_sand } }
    # The bazaar, whose stalls and paving wear the desert's tag.
    BAZAAR = 37

    # The label of a tile, or nil.
    def self.label(x, y)
      terrain = PokeAccess::World::Terrain
      return nil if !terrain.rolls?(x, y) || $game_map.map_id == BAZAAR
      (NAMES[terrain.number(x, y, true)] || {})[$game_map.tileset_name.to_s]
    end
  end
end

PokeAccess::Game.define("soulstones2") do
  PokeAccess::World::Terrain.label_rule { |x, y| PokeAccess::Soulstones2Terrain.label(x, y) }
end
