# Keishou's own terrain tag of wild encounters, the sand (:SandEncounter, 0116_TerrainTag.rb), said as sand but on the stone
# of Kiri Forest's graveyard, which wears it too.
module PokeAccess
  module KeishouSand
    TAG = 29
    GRAVEYARD = 183

    # Whether a tile is sand under the game's own tag.
    def self.at?(x, y)
      PokeAccess::World::Terrain.number(x, y, true) == TAG && $game_map.map_id != GRAVEYARD
    end
  end
end

PokeAccess::Game.define("keishou") do
  PokeAccess::World::Terrain.label_rule { |x, y| PokeAccess::KeishouSand.at?(x, y) ? :surf_sand : nil }
end
