# Floral Maze (map 333), Amber Hills (430) and the Ship Graveyard (431): ancient grass holes (Object_AncientGrassHole)
# close a path until the Flora Scepter fills them (their self switch A); the hedges are walked round by the routes.
PokeAccess::Game.define("tectonic") do
  mechanic(:state, [333, 430, 431]) do
    auto
    name(/AncientGrassHole/, :tec_grass_hole,
         :when => lambda { |ev| !$game_self_switches[[$game_map.map_id, ev.id, "A"]] })
    hint :tec_grass_hole_hint
    active { PokeAccess::Puzzles.assist? }
  end
end
