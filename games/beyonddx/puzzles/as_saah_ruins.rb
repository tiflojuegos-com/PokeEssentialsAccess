# As-Sa'ah Ruins (map 149): two panels (events 3 and 4) open the stock tile puzzle of Mew (mode 7, a press turns a
# square and its neighbours); solving it turns on switch 68, which opens the walls and the way out. The minigame's own
# reader gives its next move with the puzzle assist.
PokeAccess::Game.define("beyonddx") do
  mechanic(:state, 149) do
    auto
    name [3, 4], :bdx_puzzle_panel, :when => lambda { |_ev| !$game_switches[68] }
  end
end
