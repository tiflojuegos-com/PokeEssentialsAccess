# Catacumbas Occidentales (map 403): the inscription (event 2) writes one word in capitals, ETERNO, and brings Eternatus
# out (switch 676) while the party is six Unown spelling it in order (unown_check). The capitals are said after the
# inscription, which no voice tells apart; what to bring, with the assist.
PokeAccess::Game.define("pokemon_z") do
  mechanic(:state, 403) do
    on_reach 2, { :text => 0 }, :z_eterno_capitals
    active { PokeAccess::Puzzles.assist? && !$game_switches[676] }
    hint :z_eterno_hint
  end
end
