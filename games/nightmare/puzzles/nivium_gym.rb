# Nivium Town Gym (map 63): two ice floors, the lower one entered from 5,23 and the upper one from 18,13, with Nix at
# 10,4 and her badge on switch 7. The player slides on as v20's pbSlideOnIce does, until the next tile stops them or the
# floor is no longer ice; the routes plan the slides. The hint tells the floor still ahead: the lower one from the
# entrance to its end at 10,19, then the upper one.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, 63) do
    auto
    arrival_hint :nmr_pz_ice_rule
    before = [at(0, 21, 23, 37), at(0, 9, 17, 22)]
    phase lambda { PokeAccess::Puzzles.assist? && before.any? { |room| room.call } }, :quiet => true,
          :hint => :nmr_pz_nivium_low_hint
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :nmr_pz_nivium_high_hint
    solved { $game_switches[7] }
  end
end
