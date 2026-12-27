# Tectonic's own grounds (Chasm Game Data's TerrainTag.rb), named as its DexNav groups the wild Pokemon of a map
# (getNameForEncounterType). Its tinted grass is named only on a map with Pokemon in it: in the Tempest Realm, with none, it
# is the whole floor. The dark clouds are a tag the game leaves out of a tile's terrain (ignore_passability), read off the
# layers of the maps drawn with their tileset.
module PokeAccess
  module TecTerrain
    TINTED = 23
    CLOUDS = 34
    SKY = "Outside_cloud"
    # Tag number => the label of what it draws.
    NAMES = { 19 => :tec_surf_sparse_grass, 20 => :tec_surf_dark_ground, 21 => :surf_yellow_flowers,
              22 => :surf_blue_flowers, 24 => :tec_surf_dirty_floor, 25 => :tec_surf_sewer_water,
              33 => :surf_deepwater, 44 => :surf_water_grass }

    # The label of a tile: the dark clouds over open air or tinted grass, else its tag's; nil for one core names, false for
    # tinted grass with no Pokemon.
    def self.label(x, y)
      tag = PokeAccess::World::Terrain.number(x, y, true).to_i
      return :tec_surf_dark_clouds if (tag == 0 || tag == TINTED) && clouds?(x, y)
      return NAMES[tag] unless tag == TINTED
      $PokemonEncounters.has_encounter_type?(:LandTinted) ? :tec_surf_secret_grass : false
    end

    # Whether a layer of the map's draws dark clouds on a tile.
    def self.clouds?(x, y)
      map = $game_map
      map.tileset_name == SKY && [2, 1, 0].any? { |z| map.terrain_tags[map.data[x, y, z]] == CLOUDS }
    end
  end
end

PokeAccess::Game.define("tectonic") do
  PokeAccess::World::Terrain.label_rule { |x, y| PokeAccess::TecTerrain.label(x, y) }
end
