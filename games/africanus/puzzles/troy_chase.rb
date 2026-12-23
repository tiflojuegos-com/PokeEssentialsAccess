# The flight from Troy (map 13): while variable 76 is 10 six Greeks run after the player and, on touching them, put everyone
# back where the chase began, at (32, 70), with nothing said. Before and after it they stand still and do nothing.
PokeAccess::Game.define("africanus") do
  greeks = [34, 35, 36, 37, 52, 53]
  chasing = lambda { |ev| greeks.include?(ev.id) && PokeAccess::World::Mechanics.acts?(ev) }
  mechanic(:state, 13) do
    auto
    obstacle({ :events => chasing }, :moving => true)
    sent_back :af_troy_caught, :to => [32, 70], :events => greeks
  end
end
