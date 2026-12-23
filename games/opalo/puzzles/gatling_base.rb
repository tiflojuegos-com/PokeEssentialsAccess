# Opalo's Gatling base (maps 157 and 162 to 164). Rubble closes three spots, each blown up at its detonator with one dynamite:
# two on map 157 (switches 331 and 332), with more dynamite behind them, and one on map 162 (333), whose way leads to the
# lever (event 40, switch 334) that opens the door of the cave, map 163, at (52..54, 8..9). The first dynamite lies in the
# artificer's room of map 157. With the assist, the info key tells the next step until the lever is pulled; the cave's line
# serves whichever way it was entered (from map 162, or from map 157 at (53, 5), past the door).
PokeAccess::Game.define("opalo") do
  told = lambda { PokeAccess::Puzzles.assist? && !$game_switches[334] }

  mechanic(:state, 157) do
    auto
    obstacle({ :events => (51..66).to_a.concat((78..83).to_a) }, :label => :op_rubble)
    name 67..68, :op_detonator
    name 69..71, :op_dynamite
    active { told.call }
    hint lambda { $game_switches[333] ? :op_gatling_hint_lever : :op_gatling_hint_dynamite }
  end

  mechanic(:state, 162) do
    auto
    obstacle({ :events => 31..38 }, :label => :op_rubble)
    name 41, :op_detonator
    active { told.call }
    hint lambda { $game_switches[333] ? :op_gatling_hint_lever : :op_gatling_hint_rubble }
  end

  mechanic(:state, 163) do
    auto
    obstacle({ :events => 24..29 }, :label => :loc_sign_locked)
    active { told.call }
    hint :op_gatling_hint_floor
  end

  mechanic(:state, 164) do
    auto
    obstacle({ :events => 43..48 }, :label => :op_rubble)
  end
end
