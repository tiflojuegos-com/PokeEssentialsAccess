# The ice floors out of Nivium's gym: Prosomnium Route (map 51), on the way to the temple; Route 8 (map 56), before the
# Glacio Cave; and three floors of the cave (maps 57, 58 and 119), on its side ways. The player slides on as v20's
# pbSlideOnIce does, until the next tile stops them or the floor is no longer ice, and the routes plan the slides; this
# says the floor's rule on the first arrival on each of these maps.
PokeAccess::Game.define("nightmare") do
  mechanic(:state, [51, 56, 57, 58, 119], :part => :ice) do
    auto
    arrival_hint :nmr_pz_ice_rule, :once => true
    active { false }
  end
end
