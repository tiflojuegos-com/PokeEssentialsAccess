# Faro Abandonado (map 400): the metal trapdoor of the cellar (event 15) gives way under a first Pokemon of 200 kilos or
# more (switch 674) and drops the player into the Catacumbas Occidentales; the note upstairs warns of it. With the assist,
# what to bring.
PokeAccess::Game.define("pokemon_z") do
  mechanic(:state, 400) do
    auto
    name 15, lambda { |_ev| $game_switches[674] ? nil : :z_trapdoor }, :when => lambda { |_ev| !$game_switches[674] }
    active { PokeAccess::Puzzles.assist? && !$game_switches[674] }
    hint :z_trapdoor_hint
  end
end
