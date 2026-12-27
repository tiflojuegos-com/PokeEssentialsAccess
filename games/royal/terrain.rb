# Royal's beach sand (terrain tag ArenaPlaya, of Routes 7 and 8), which no stock tag tells: said as sand.
PokeAccess::Game.define("royal") do
  terrain = PokeAccess::World::Terrain
  terrain.label_rule { |x, y| terrain.number(x, y, true) == 18 ? :surf_sand : nil }
end
