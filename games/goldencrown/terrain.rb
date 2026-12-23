# The ground Golden Crown's own terrain tags draw (DarkGrass Encounters' script): dark grass, flowers of seven colours,
# desert sand, pools and bogs, each with wild Pokemon of its own on the maps that have them. Its Caves tag is left out: it
# covers whole floors, as in any other cave.
module PokeAccess
  module GoldenCrownTerrain
    # Tag number => [its encounter kind, the label of what it draws]; the snow is said by core.
    TAGS = { 17 => [:DarkGrass, :gcr_dark_grass], 18 => [:Desert, :surf_sand], 19 => [:Pool, :surf_puddle],
             20 => [:RedFlower, :gcr_red_flowers], 21 => [:YellowFlower, :gcr_yellow_flowers],
             22 => [:OrangeFlower, :gcr_orange_flowers], 23 => [:BlueFlower, :gcr_blue_flowers],
             24 => [:WhiteFlower, :gcr_white_flowers], 25 => [:PinkFlower, :gcr_pink_flowers],
             26 => [:PurpleFlower, :gcr_purple_flowers], 28 => [:Snow, nil], 29 => [:Bog, :gcr_bog] }
    # The red flowers' tag, which some bridges of maps with no such flowers wear too.
    RED = 20
    # The hours an encounter kind may be split by.
    HOURS = ["", "Morning", "Day", "Afternoon", "Evening", "Night"]

    # Whether a step on a tag can start an encounter on the map the player is on, at some hour.
    def self.wild?(tag)
      kind = TAGS.key?(tag) ? TAGS[tag][0] : nil
      return false unless kind
      HOURS.any? { |hour| $PokemonEncounters.has_encounter_type?("#{kind}#{hour}".to_sym) }
    end

    # The label of what a tag draws, or nil for one core names.
    def self.label(tag)
      return nil if tag == RED && !wild?(tag)
      TAGS.key?(tag) ? TAGS[tag][1] : nil
    end
  end
end

PokeAccess::Game.define("goldencrown") do
  terrain = PokeAccess::World::Terrain
  terrain.wild_rule { |tag| PokeAccess::GoldenCrownTerrain.wild?(tag) }
  terrain.label_rule { |x, y| PokeAccess::GoldenCrownTerrain.label(terrain.number(x, y)) }
end
