# Slither Forest (map 765, reached by flight at 27,62): the Manaphy statue (event 37, at 26,47) stands in a pocket (y 38
# to 49) south of the boulder field. Heart Swap within seven tiles trades places with it and lands in the pocket, whose
# way north to Delta Deino (event 2, at 30,20) is pushing boulders and whose way south is the ledge at 25 to 27,50, one
# way only. The forest puts its boulders and the statue back as the player comes in by air. In the pocket the hint gives
# the next push from where the boulders stand; it stops once Deino has been met (its self switch A).
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  deino_met = lambda { $game_self_switches[[765, 2, "A"]] }
  field = { :box => [19, 38, 17, 51], :goal => [[30, 21], [29, 20], [31, 20], [30, 19]],
            :out => [[26, 51], [25, 51], [27, 51]] }
  south = lambda { $game_player.y >= 50 }
  rocks = PokeAccess::RockRoom.new(field, :ins_u2_slither_open, :ins_u2_slither_again) { !south.call }
  mechanic(:state, 765) do
    auto
    spot rocks.spot
    active { !deino_met.call }
    solved(nil, :quiet => true) { deino_met.call }
    phase(*rocks.phase)
    hint rocks.hint
    phase lambda { south.call && steps.tile(37) == [26, 47] }, :quiet => true, :hint => :ins_u2_slither_hint
    phase south, :quiet => true, :hint => :ins_u2_slither_again
  end
end
