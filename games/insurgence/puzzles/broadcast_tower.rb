# Broadcast Tower, mission 6 (maps 662, entered from map 201, and 663, its other time): the Tesseract spot (event 25, 61,79)
# joins both, and a Manaphy statue (event 26, at 50,65) that Heart Swap trades places with stands across a ledge in 662.
# The weak rock of 663 (event 12, at 25,59), reached there by a climb, clears for good the hole at 24,61 of 662 (switch
# 567). Crossing from 663 to 662 leaves the statue in 662 where it stood in 663, so there it is first brought within reach
# of the south of 662; from its side the water and the hole lead to Latios (event 6, at 32,17), who ends the mission and
# takes the player away.
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  pushed = lambda { $game_switches[567] }
  near = [52, 69]
  far = [52, 74]
  mechanic(:state, [662, 663]) do
    auto
    name 25, lambda { |_ev| PokeAccess::Puzzles.assist? ? :ins_o2_tess_spot_go : :ins_u1_tesseract_spot }
    name 26, lambda { |_ev| PokeAccess::Puzzles.assist? ? :ins_manaphy_statue_hint : nil }
    name 12, :ins_o2_bt_rock, :when => lambda { |_ev| $game_map.map_id == 663 && !pushed.call }
    past = lambda { $game_map.map_id == 663 }
    spot steps.swap_spot(26, [[50, 65], near]) { past.call && pushed.call }
    spot steps.swap_spot(26, [near, far]) { !past.call && pushed.call }
    phase lambda { past.call && !pushed.call }, :hint => :ins_o2_bt_past
    phase lambda { past.call && steps.tile(26) == near }, :hint => :ins_o2_bt_back
    phase past, :hint => lambda { steps.swap_line(26, [[50, 65], near], :ins_o2_bt_again, :ins_o2_bt_back) }
    phase lambda { pushed.call && steps.tile(26) == near },
          :hint => lambda { steps.swap_line(26, [near, far], :ins_o2_bt_again) }
    phase lambda { pushed.call && steps.tile(26) == far }, :hint => :ins_o2_bt_latios
    phase lambda { true }, :hint => :ins_o2_bt_present
  end
end
