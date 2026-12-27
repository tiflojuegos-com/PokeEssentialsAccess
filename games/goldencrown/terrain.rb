# The ground Golden Crown's own terrain tags draw (DarkGrass Encounters' script): dark grass, flowers of seven colours,
# desert sand, pools and bogs, each with wild Pokemon of its own on the maps that have them. Its Caves tag has no name: it
# covers whole floors, as in any other cave.
module PokeAccess
  module GoldenCrownTerrain
    # Tag number => the label of what it draws; the snow is said by core.
    NAMES = { 17 => :gcr_dark_grass, 18 => :surf_sand, 19 => :surf_puddle, 20 => :surf_red_flowers,
              21 => :surf_yellow_flowers, 22 => :surf_orange_flowers, 23 => :surf_blue_flowers,
              24 => :surf_white_flowers, 25 => :surf_pink_flowers, 26 => :surf_purple_flowers, 29 => :gcr_bog }
    # The red flowers' tag, which some bridges of maps with no such flowers wear too.
    RED = 20

    # The label of a tile, or nil for one core names.
    def self.label(x, y)
      terrain = PokeAccess::World::Terrain
      tag = terrain.number(x, y, true)
      tag == RED && !terrain.wild?(x, y) ? nil : NAMES[tag]
    end
  end
end

PokeAccess::Game.define("goldencrown") do
  PokeAccess::World::Terrain.label_rule { |x, y| PokeAccess::GoldenCrownTerrain.label(x, y) }
end
