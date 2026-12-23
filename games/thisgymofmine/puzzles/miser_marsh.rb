# Miser Marsh (map 88): a man stands silent before a big tree (event 23). From switch 112 someone to the northwest (event
# 24) asks, when talked to, to check on him and turns on switch 147; the silent one is then a Zoroark, and beating it turns
# on switch 146, which takes away him and the tree (events 7 to 22) and opens a touch door into the Hidden Cave (event 8),
# the way to the Hidden Hideaway. With the assist, who to talk to next.
PokeAccess::Game.define("thisgymofmine") do
  mechanic(:state, 88) do
    auto
    name 23, :tgom_marsh_man, :when => lambda { |_ev| $game_switches[147] && !$game_switches[146] }
    open = lambda { PokeAccess::Puzzles.assist? && $game_switches[112] && !$game_switches[146] }
    phase lambda { open.call && !$game_switches[147] }, :quiet => true, :hint => :tgom_marsh_ask, :hidden => right_way(24)
    phase lambda { open.call }, :quiet => true, :hint => :tgom_marsh_hint, :hidden => right_way(23)
    solved(:tgom_marsh_open) { $game_switches[146] }
  end
end
