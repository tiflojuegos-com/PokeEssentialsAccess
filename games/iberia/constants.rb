# Pokemon Iberia 2.10 constants: its key hints and the thresholds of its IV stars.
PokeAccess::Game.define("iberia") do
  # Key hints for the letters its Input reads (0133_PokemonControls, with FL's Set the Controls defaults in
  # 0134_Controles): Z, X and C for A, B and C; A, S and D for X, Y and Z. L and R are Page Up and Page Down.
  key_hints "Z" => :a, "X" => :b, "C" => :c, "A" => :x, "S" => :y, "D" => :z
end

# Its stats page (drawPageThree) draws the perfect star past 30, the high one past 20 and the low one past 5.
PokeAccess::IVStars.limits(30, 20, 5)
