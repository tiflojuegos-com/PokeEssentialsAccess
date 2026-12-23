# The power plant on Route 22 (map 283), dark until Kalm is beaten (switch 147): six levers (events 2 to 7) that ask
# before they are pulled, each taking a group of six blocks off the way (events 8 to 43, six to a group, in the levers'
# order) by the self switch of each. The groups stand between the entrance and the scene of event 70, at (25, 15), before
# Kalm; with the assist it is the right way, and the route to it takes the levers in turn.
PokeAccess::Game.define("consonancia") do
  mechanic(:state, 283) do
    auto
    (8..43).each { |id| watch :self => [id, "A"], :quiet => true }
    controls
    obstacle({ :events => (8..43).to_a }, :label => :cons_barrier)
    count :cons_plant_levers, :selfs => [(2..7).to_a, "A"], :of => 6, :assist => true
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[147] }, :quiet => true, :hint => :cons_plant_hint,
                                                                          :hidden => right_way(70)
    solved(nil, :quiet => true) { $game_switches[147] }
  end
end
