# Pastoria's gym (map 600), the same events in Fire Ash and Platinum Dawn: water parts its platforms, and each beaten
# trainer beside it (events 3, 5, 10, 11 and 12) takes the player across when spoken to again, always nearer to the
# leader. The routes count on the ones already beaten; until then the assist alone says how to cross, as one of the
# gym's guides does. The leader's badge fight (switch 157) ends it.
PokeAccess::Game.define("fireash_common") do
  mechanic(:state, 600) do
    auto
    phase lambda { !$game_switches[157] }, :quiet => true, :hint => :fac_ferry_hint
    solved { $game_switches[157] }
  end
end
