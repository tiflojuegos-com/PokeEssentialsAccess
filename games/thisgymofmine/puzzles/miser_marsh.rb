# Miser Marsh (map 88): a man stands silent before a big tree (event 23). From switch 112 the man to the northwest (event
# 24) asks to check on him and turns on switch 147; the silent one is then a Zoroark, and beating it turns on switch 146,
# which takes away him and the tree (events 7 to 22) and opens a touch door into the Hidden Cave (event 8), the way to
# the Hidden Hideaway.
PokeAccess::Game.define("thisgymofmine") do
  mechanic(:state, 88) do
    auto
    name 23, :tgom_marsh_man, :when => lambda { |_ev| $game_switches[147] && !$game_switches[146] }
    active { $game_switches[112] && !$game_switches[146] }
    solved(:tgom_marsh_open) { $game_switches[146] }
    hint :tgom_marsh_hint
  end
end
