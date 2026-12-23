# Mkubwa Mountain (map 265): of its boulders, only event 10 counts: once on the floor switch at (43, 26) a parallel
# check (event 12) turns on switch 97, which opens the blocks at (20, 23) and (20, 24) on the way to Regigigas. Leaving by
# the ladder at (21, 7) puts the boulders back.
PokeAccess::Game.define("beyonddx") do
  goal = [43, 26]
  open = lambda { $game_switches[97] }
  rocks = PokeAccess::BdxRocks.new({ :under => lambda { [[goal], [10]] }, :out => [[21, 7]] }) { !open.call }
  mechanic(:state, 265) do
    auto
    spot :at => goal, :label => :bdx_floor_switch, :onto => true, :when => lambda { !open.call }
    spot rocks.spot
    phase(*rocks.phase)
    hint rocks.hint
    solved(nil, :quiet => true) { open.call }
  end
end
