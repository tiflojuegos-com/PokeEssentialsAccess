# Biblioteca Yantra (map 410): three spirits say who lies and the wall behind them (event 8) asks which of them tells the
# truth. Any answer opens the way and saves, but a wrong one takes all the money: with the assist, the right one is said
# as the wall is asked, in the build's words.
PokeAccess::Game.define("pokemon_z") do
  mechanic(:state, 410) do
    on_use 8, lambda { [:puzzle_answer, { :a => PokeAccess::ZNaming.painted_line("Naranja dice la verdad") }] },
           :assist => true
  end
end
