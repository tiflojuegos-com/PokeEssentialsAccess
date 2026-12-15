# Snowpoint Gym (map 249): an ice floor from the door to Candice (event 2, her badge switch 10), six trainers on it who
# see one tile. The player slides on as v21's pbSlideOnIce does, until the next tile stops them; the routes plan the
# slides.
PokeAccess::Game.define("ancientplatinum") do
  mechanic(:state, 249) do
    auto
    arrival_hint :ap_ice_rule
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :ap_snowpoint_hint
    solved { $game_switches[10] }
  end
end
