# Snowpoint's gym (map 629): an ice floor, entered from the door at (6,18), that the player slides over as v19's
# pbSlideOnIce does, until a wall, an event or the end of the ice stops them; Candice stands at (7,1) and four trainers
# on the ice. The routes plan the slides; this says the floor's rule until her badge fight (switch 160).
PokeAccess::Game.define("fireash_common") do
  mechanic(:state, 629) do
    auto
    arrival_hint :fac_ice_rule
    solved { $game_switches[160] }
  end
end
