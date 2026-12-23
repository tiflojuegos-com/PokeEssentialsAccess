# Lelio's question in Pisae (map 91, event 38): the number of the camp that gives no sign of life, typed in four
# figures. A citizen of Tarento (map 168) speaks of the camp CV, and 105 is the answer; variable 34 is Pisae's story and
# variable 44 the camp's own steps.
PokeAccess::Game.define("africanus") do
  mechanic(:state, 91) do
    auto
    active { $game_variables[34].to_i >= 3 && $game_variables[44].to_i < 1 }
    hint :af_camp_hint
  end
end
