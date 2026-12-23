# Goldenrod Gym (map 524): three counting rounds. Pressing a "count" tile switches on 405, 406 or 407, which draws the
# Pokemon as events named pk1 or pk2; the round's automatic page jumps one of them and switches it off again, so they stay
# on screen for that one jump and are never listed. A wrong answer only starts a battle and the gate opens either way; the
# numeric answers are fixed in the pages, so the core says them with the assist. Switches 402 to 404 are the gates open,
# the last of which ends the counting.
PokeAccess::Game.define("infinitefusion") do
  passed = lambda { $game_switches[404] }

  mechanic(:state, 524) do
    auto
    arrival_hint :if_jo_whitney_rule
    hint :if_jo_whitney_hint
    solved(nil, :quiet => true, &passed)
    active { !passed.call }
  end
end
