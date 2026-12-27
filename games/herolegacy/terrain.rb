# Hero Legacy's own terrain tags (0113_TerrainTag.rb), each with wild Pokemon of its own, named as its encounter list
# names them (Encounter List UI): its Desert tag draws the tufts of grass on the sand.
module PokeAccess
  module HeroLegacyTerrain
    # Tag number => the label of what it draws.
    NAMES = { 17 => :hl_surf_grass_blades, 18 => :hl_surf_scrub, 19 => :surf_seaweed, 20 => :surf_shallows,
              21 => :hl_surf_flower_field, 22 => :surf_water_grass }
  end
end

PokeAccess::Game.define("herolegacy") do
  terrain = PokeAccess::World::Terrain
  terrain.label_rule { |x, y| PokeAccess::HeroLegacyTerrain::NAMES[terrain.number(x, y, true)] }
end
