# Al-'Aqrab Gym (map 330): three boulders (events 5, 2 and 4, each followed by a parallel check, 15, 14 and 13) go onto
# three floor switches, (5, 2), (17, 2) and (0, 14), switches 149, 148 and 147; each boulder counts once, on whichever it
# lands, and with all three down the walls before Aaliyah (events 16 to 18) open. A fourth boulder (event 3) stands in
# the way in. Leaving before her badge (switch 9) turns the three off and puts the boulders back. The core's push search
# runs out of states here, so PLAN holds the pushes worked out over the map's own tiles: event 5 onto (5, 2), 2 onto
# (17, 2) and 4 onto (0, 14), none passing over another switch.
module PokeAccess
  module BdxAlAqrabGym
    MAP = 330
    BADGE = 9
    SWITCHES = [[[5, 2], 149], [[17, 2], 148], [[0, 14], 147]]
    WALL = 16
    PLAN = [
      [3, 10, 8, 6], [5, 9, 7, 4], [5, 8, 7, 4], [5, 7, 7, 4], [5, 6, 7, 4], [5, 5, 7, 8], [5, 5, 6, 8], [5, 5, 5, 8],
      [5, 5, 4, 8], [5, 5, 3, 8], [2, 10, 6, 8], [2, 10, 5, 8], [2, 10, 4, 8], [2, 10, 3, 6], [2, 11, 3, 6],
      [2, 12, 3, 2], [4, 11, 7, 4], [4, 10, 7, 4], [2, 12, 4, 6], [2, 13, 4, 6], [2, 14, 4, 6], [2, 15, 4, 6],
      [2, 16, 4, 6], [2, 17, 4, 8], [2, 17, 3, 8], [3, 11, 8, 2], [4, 9, 7, 6], [4, 10, 7, 8], [4, 10, 6, 8],
      [4, 10, 5, 8], [4, 10, 4, 8], [4, 10, 3, 2], [4, 10, 4, 2], [4, 10, 5, 2], [4, 10, 6, 2], [4, 10, 7, 2],
      [4, 10, 8, 4], [4, 9, 8, 2], [4, 9, 9, 2], [4, 9, 10, 2], [4, 9, 11, 2], [4, 9, 12, 2], [4, 9, 13, 2],
      [4, 9, 14, 4], [4, 8, 14, 4], [4, 7, 14, 4], [4, 6, 14, 4], [4, 5, 14, 4], [4, 4, 14, 4], [4, 3, 14, 4],
      [4, 2, 14, 4], [4, 1, 14, 4]
    ]
    STATES = PokeAccess::BdxPushPlan.states(PLAN)
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxAlAqrabGym
  pushes = PokeAccess::BdxPushPlan
  mechanic(:state, gym::MAP) do
    auto
    gym::SWITCHES.each do |xy, s|
      spot :at => xy, :label => :bdx_floor_switch, :onto => true, :when => lambda { !$game_switches[s] }
    end
    count :bdx_switches_down, :switches => gym::SWITCHES.map { |_xy, s| s }, :reset => false
    spot :at => lambda { pushes.spot(gym::PLAN, gym::STATES) },
         :label => lambda { pushes.spot_label(gym::PLAN, gym::STATES) }, :assist => true, :onto => true
    hint lambda { pushes.hint(gym::PLAN, gym::STATES) }
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] || $game_self_switches[[gym::MAP, gym::WALL, "A"]] }
  end
end
