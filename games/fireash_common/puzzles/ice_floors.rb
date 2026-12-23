# The ice floors of the maps both games share, which the player slides over as v19's pbSlideOnIce does, until a wall, an
# event or the end of the ice stops them: the gyms of Mahogany (map 339), Snowpoint (629), Icirrus (729) and Snowbelle (866),
# each until its leader's badge fight, and the ice caves, told once. The routes plan the slides; this says the floor's rule.
PokeAccess::Game.define("fireash_common") do
  { 339 => 89, 629 => 160, 729 => 206, 866 => 256 }.each do |map, badge|
    mechanic(:state, map) do
      auto
      arrival_hint :fac_ice_rule
      solved { $game_switches[badge] }
    end
  end

  [341, 453, 846, 847, 848, 939].each do |map|
    mechanic(:state, map) do
      auto
      arrival_hint :fac_ice_rule, :once => true
    end
  end
end
