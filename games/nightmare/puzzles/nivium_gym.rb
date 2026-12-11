# Nivium Town Gym (map 63): two ice floors, the lower one entered from 5,23 and the upper one from 18,13, with Nix at
# 10,4 and her badge on switch 7. The player slides on as v20's pbSlideOnIce does, until the next tile stops them or the
# floor is no longer ice; the routes plan the slides.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, 63) do
    auto
    arrival_hint :nmr_pz_ice_rule
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :nmr_pz_nivium_hint
    solved { $game_switches[7] }
  end
end
