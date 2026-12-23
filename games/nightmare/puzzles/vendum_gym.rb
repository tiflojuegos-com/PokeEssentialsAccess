# Vendum Town Gym (map 40): two rooms of poison terminals with no graphic. Each terminal asks whether to add its poison
# to the mix (switches 71 to 73 in the first room, 75 to 77 in the second), the fourth of each room is off, and the
# monitor (event 16, then 22) checks the mix: orange and pink open the door at 14,23 (switch 74), maroon and gold the one
# at 48,7 (switch 78); a wrong mix is emptied, the one way to take a poison back out. The terminals say their colour, as
# the tanks show it.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, 40) do
    auto
    name 14, :nmr_pz_vendum_purple
    name 18, :nmr_pz_vendum_orange
    name 19, :nmr_pz_vendum_pink
    name 24, :nmr_pz_vendum_teal
    name 25, :nmr_pz_vendum_maroon
    name 26, :nmr_pz_vendum_gold
    name [13, 23], :nmr_pz_vendum_terminal
    name [16, 22], :nmr_pz_vendum_monitor
    right_choice 14, :avoids => { :switch => 71 }
    right_choice 18, :takes => { :switch => 72 }
    right_choice 19, :takes => { :switch => 73 }
    right_choice 24, :avoids => { :switch => 75 }
    right_choice 25, :takes => { :switch => 76 }
    right_choice 26, :takes => { :switch => 77 }
    spoilt = lambda { $game_switches[$game_switches[74] ? 75 : 71] && !$game_switches[78] }
    phase spoilt, :quiet => true, :hint => :nmr_pz_vendum_spoilt_hint
    phase lambda { !$game_switches[74] }, :quiet => true, :hint => :nmr_pz_vendum_first_hint
    phase lambda { !$game_switches[78] }, :quiet => true, :hint => :nmr_pz_vendum_second_hint
    solved(nil, :quiet => true) { $game_switches[78] }
  end
end
