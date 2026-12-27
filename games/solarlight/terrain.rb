# Solar Light's own grounds with wild Pokemon (0106_PBTerrain.rb): the desert's deep sand, a tag that draws the shallows in
# the Goopool Swamp, and the tufts of grass on Victory Isle's beach (OtherGrass).
module PokeAccess
  module SolarTerrain
    DEEP_SAND = 17
    OTHER_GRASS = 22
    SWAMP = 133

    # The label of a tag on the map the player is on, or nil for one core names.
    def self.label(tag)
      return :surf_beach_grass if tag == OTHER_GRASS
      return nil unless tag == DEEP_SAND
      $game_map.map_id == SWAMP ? :surf_shallows : :solar_surf_deep_sand
    end
  end
end

PokeAccess::Game.define("solarlight") do
  terrain = PokeAccess::World::Terrain
  terrain.label_rule { |x, y| PokeAccess::SolarTerrain.label(terrain.number(x, y, true)) }
end
