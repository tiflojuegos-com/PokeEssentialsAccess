# Battle Monument (map 357): one bush (event 6) hides a switch that opens a ladder down to the monument's secret
# (event 5, drawn once variable 42 reaches 1). The bush looks like the others: its name is the answer.
PokeAccess::Game.define("tectonic") do
  mechanic(:state, 357) do
    auto
    name 6, :tec_monument_switch, :assist => true, :when => lambda { |_ev| $game_variables[42].to_i < 1 }
    name 5, :tec_monument_ladder
  end
end
