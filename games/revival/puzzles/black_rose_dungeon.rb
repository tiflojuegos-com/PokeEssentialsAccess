# Mazmorras Ala Este (map 242), in the Black Rose Tower: a poster on the wall of a cell (events 17 to 22, the last two
# drawn as the bricks under it) lifts with the action key, switch 295, over the hole it hides, and drops back the same
# way. The core says what opens; this names both.
PokeAccess::Game.define("revival") do
  mechanic(:state, 242) do
    auto
    name 17..20, :rv_dungeon_poster, :grouped => true, :when => lambda { |_ev| !$game_switches[295] }
    name [21, 22], :rv_dungeon_hole, :grouped => true, :when => lambda { |_ev| $game_switches[295] }
    hide [21, 22], :when => lambda { |_ev| !$game_switches[295] }
  end
end
