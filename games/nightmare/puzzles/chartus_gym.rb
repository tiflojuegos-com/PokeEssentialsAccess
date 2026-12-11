# Chartus Town Gym (map 39): nine gentlemen alike (events 5 to 13) turn round when asked whether they are Justus. The one
# at 17,9 (event 13) is, and turns switch 87 on, which brings Justus to his platform (event 14). The editor names that
# one Justus and the rest FakeTrainer, so all go by one name, and he is told apart with the assist alone.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, 39) do
    auto
    name 5..12, :nmr_pz_chartus_gentleman, :when => false
    justus = lambda { |_ev| PokeAccess::Puzzles.assist? ? :nmr_pz_chartus_justus : :nmr_pz_chartus_gentleman }
    name 13, justus, :when => false
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :nmr_pz_chartus_hint
    solved(nil, :quiet => true) { $game_switches[87] }
  end
end
