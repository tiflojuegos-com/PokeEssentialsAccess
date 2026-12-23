# The mad bulls of Numancia (map 251): four Tauros to dodge until the clock runs out, each of which sends the player back to
# the start, at (7, 15), on touching them; every third time the king asks whether to go on. While switch 286 is on, two of
# them stand still and do nothing.
PokeAccess::Game.define("africanus") do
  bulls = [1, 3, 5, 6]
  charging = lambda { |ev| bulls.include?(ev.id) && PokeAccess::World::Mechanics.acts?(ev) }
  mechanic(:state, 251) do
    auto
    obstacle({ :events => charging }, :moving => true)
    sent_back :af_bulls_caught, :to => [7, 15], :events => bulls
  end
end
