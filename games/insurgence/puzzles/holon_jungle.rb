# Holon Jungle (map 454): either of the two boulders (events 65 and 67), pushed onto the tile at 39,31, turns switch 529 on
# and draws the door of the north wall (39 to 41, 22 to 24). The hint takes the one near the Settlement Alfa entrance;
# leaving the jungle and coming back puts them where they start.
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  open_door = lambda { $game_switches[529] }
  plan = [[65, 20, 16, "10d 15r 5d 4r"]]
  mechanic(:state, 454) do
    auto
    spot :at => [39, 31], :label => :ins_u2_jungle_plate, :assist => true, :when => lambda { !open_door.call }
    spot steps.push_spot { open_door.call ? [] : plan }
    active { !open_door.call }
    solved(nil, :quiet => true) { open_door.call }
    hint lambda { steps.push_line(plan, :ins_push_reload, :ins_u2_jungle_hint) }
  end
end
