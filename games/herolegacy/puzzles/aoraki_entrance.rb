# Mt. Aoraki from Paiata (map 358): the only way on from the entrance (8, 61) is a corridor shut by two rows of ice
# blocks. The boulder of (10, 54) on (12, 54) turns switch 147 on and breaks the first row; the one of (7, 49) on
# (5, 49) turns switch 148 on and breaks the second. A broken block stays broken, whatever the boulder does next. The
# rest of the mountain on the Paiata side, its three chambers and Kyurem's cave, lies behind them. The boulders and
# their tiles are given with the assist alone (HeroLegacyBoulders).
PokeAccess::Game.define("herolegacy") do
  boulders = PokeAccess::HeroLegacyBoulders
  steps = [[30, [12, 54], 147, [[[10, 54], "R2"]]], [33, [5, 49], 148, [[[7, 49], "L2"]]]]
  broken = lambda { |id| $game_self_switches[[358, id, "A"]] }
  mechanic(:state, 358) do
    auto
    name(/\AEisblock/, :hl_ice_block)
    { steps[0] => 1, steps[1] => 32 }.sort_by { |_step, block| block }.each do |step, block|
      phase lambda { PokeAccess::Puzzles.assist? && !broken.call(block) },
            boulders.phase(steps, step, :hl_boulder_to, :hl_switch_tile)
    end
    solved { broken.call(1) && broken.call(32) }
  end
end
