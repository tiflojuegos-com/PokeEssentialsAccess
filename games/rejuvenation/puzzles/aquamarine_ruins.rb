# Aquamarine Ruins (map 598): five orange floor plates, each pressed once (self switch A); with the five down (variable
# 616) the gate at (76,29) to (78,29) opens.
PokeAccess::Game.define("rejuvenation") do
  plates = [1, 4, 5, 7, 8]
  mechanic(:state, 598) do
    auto
    name plates, :rjv_plate_orange, :when => lambda { |ev| !$game_self_switches[[598, ev.id, "A"]] }
    name [12, 13, 14], :rjv_gate, :when => lambda { |_ev| $game_variables[616].to_i < 5 }
    count :rjv_plates_pressed, :value => lambda { [$game_variables[616].to_i, 5].min }, :of => plates.length
    solved { $game_variables[616].to_i >= 5 }
  end
end
