# Mkubwa Mountain (map 265): of its boulders, only event 10 counts: once on the floor switch at (43, 26) a parallel
# check (event 12) turns on switch 97, which opens the blocks at (20, 23) and (20, 24) on the way to Regigigas. The core's
# push search runs out of states here, so PLAN holds the pushes worked out over the map's own tiles, events 8 and 9 moved
# aside first.
module PokeAccess
  module BdxMkubwaMountain
    MAP = 265
    GOAL = [43, 26]
    OPEN = 97
    PLAN = [
      [8, 34, 10, 8], [9, 35, 10, 6], [10, 35, 9, 8], [10, 35, 8, 8], [10, 35, 7, 8], [10, 35, 6, 8], [10, 35, 5, 8],
      [10, 35, 4, 8], [10, 35, 3, 6], [10, 36, 3, 6], [10, 37, 3, 6], [10, 38, 3, 6], [10, 39, 3, 6], [10, 40, 3, 6],
      [10, 41, 3, 6], [10, 42, 3, 6], [10, 43, 3, 2], [10, 43, 4, 2], [10, 43, 5, 2], [10, 43, 6, 2], [10, 43, 7, 2],
      [10, 43, 8, 2], [10, 43, 9, 2], [10, 43, 10, 2], [10, 43, 11, 2], [10, 43, 12, 2], [10, 43, 13, 2],
      [10, 43, 14, 2], [10, 43, 15, 2], [10, 43, 16, 2], [10, 43, 17, 2], [10, 43, 18, 2], [10, 43, 19, 2],
      [10, 43, 20, 2], [10, 43, 21, 2], [10, 43, 22, 2], [10, 43, 23, 2], [10, 43, 24, 2], [10, 43, 25, 2]
    ]
    STATES = PokeAccess::BdxPushPlan.states(PLAN)
  end
end

PokeAccess::Game.define("beyonddx") do
  cave = PokeAccess::BdxMkubwaMountain
  pushes = PokeAccess::BdxPushPlan
  mechanic(:state, cave::MAP) do
    auto
    spot :at => cave::GOAL, :label => :bdx_floor_switch, :onto => true, :when => lambda { !$game_switches[cave::OPEN] }
    spot :at => lambda { pushes.spot(cave::PLAN, cave::STATES) },
         :label => lambda { pushes.spot_label(cave::PLAN, cave::STATES) }, :assist => true, :onto => true
    hint lambda { pushes.hint(cave::PLAN, cave::STATES) }
    solved(nil, :quiet => true) { $game_switches[cave::OPEN] }
  end
end
