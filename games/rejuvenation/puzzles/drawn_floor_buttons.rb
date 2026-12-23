# Buttons, plates and things to pick up the game draws with a tile and leaves with no name: Saki's mannequin room (map 144,
# event 40), the pins of the Three Trials (397, event 35, which sets them up again), Reldin Island's gate (579, event 71),
# the Xenpurgis' ledges (667), the library's nine books (418) and the 3rd Layer's three cylinders (395).
PokeAccess::Game.define("rejuvenation") do
  mechanic(:state, 144, :part => :mannequin) { auto; name 40, :rjv_plate_teal }
  mechanic(:state, 397, :part => :pins) { auto; name 35, :rj_trials_plate_yellow }
  mechanic(:state, 579, :part => :gate) { auto; name 71, :rjv_button_red, :when => lambda { |_ev| !$game_switches[1923] } }
  mechanic(:state, 667, :part => :buttons) do
    auto
    [[31, 19], [44, 22], [52, 23], [68, 27]].each do |id, story|
      name id, :rjv_button_red, :when => lambda { |_ev| $game_variables[911].to_i < story }
    end
  end
  mechanic(:state, 418, :part => :books) do
    auto
    name(/\A[1-9]\z/, :rem_o_book, :when => lambda { |ev| !$game_self_switches[[418, ev.id, "A"]] })
    count :rjv_books, :value => lambda { $game_variables[419].to_i }, :of => 9, :hide_zero => true
    solved { $game_variables[420].to_i >= 9 }
  end
  mechanic(:state, 395, :part => :cylinders) do
    auto
    name [27, 28, 29], :rjv_cylinder, :when => lambda { |ev| !$game_self_switches[[395, ev.id, "B"]] }
  end
end
