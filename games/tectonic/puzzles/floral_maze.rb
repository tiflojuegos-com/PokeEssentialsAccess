# Floral Maze (map 333), Amber Hills (430) and the Ship Graveyard (431): an ancient grass hole (Object_AncientGrassHole)
# closes the way on until the Flora Scepter fills it (its self switch A); the hedges are walked round by the routes.
PokeAccess::Game.define("tectonic") do
  { 333 => 3, 430 => 4, 431 => 1 }.each do |map, hole|
    filled = lambda { $game_self_switches[[map, hole, "A"]] ? true : false }
    mechanic(:state, map) do
      auto
      name hole, :tec_grass_hole, :when => lambda { |_ev| !filled.call }
      phase lambda { PokeAccess::Puzzles.assist? && !filled.call }, :quiet => true, :hint => :tec_grass_hole_hint,
            :hidden => right_way(hole)
      solved { filled.call }
    end
  end
end
