# Victory Road (map 204): two boulders each open a pair of blocks once on their floor switch. Event 1 goes onto (39, 2),
# switch 69, which opens the blocks at (33, 13) and (33, 14); event 2, there only once switch 57 drops it from the floor
# above, goes onto (2, 17), switch 70, which opens those at (14, 3) and (14, 4). Each check (events 5 and 6) counts its
# boulder once. Switch 57 is the boulder of map 507 (event 1) pushed into the hole at (8, 12), a parallel check there
# (event 3); the way to it hops the ledges at (14, 12) and (15, 12). The pushes of each are worked out over the maps' own
# tiles: EAST for event 1, WEST for event 2 and HOLE for the one above. The dropped boulder lies where only the fall
# through that hole leads (WEST_ZONE, rows of tiles as [x0, x1, y]): elsewhere, the assist says to fall. Once the first
# is on its switch and the one above has not dropped, map 204 waits for it, and the assist says so.
module PokeAccess
  module BdxVictoryRoad
    MAP = 204
    ABOVE = 507
    DROPPED = 57
    EAST_DONE = 69
    WEST_DONE = 70
    EAST = [
      [1, 37, 9, 4], [1, 36, 9, 4], [1, 35, 9, 8], [1, 35, 8, 8], [1, 35, 7, 8], [1, 35, 6, 8], [1, 35, 5, 8],
      [1, 35, 4, 8], [1, 35, 3, 8], [1, 35, 2, 6], [1, 36, 2, 6], [1, 37, 2, 6], [1, 38, 2, 6]
    ]
    WEST = [
      [2, 17, 12, 4], [2, 16, 12, 4], [2, 15, 12, 4], [2, 14, 12, 4], [2, 13, 12, 4], [2, 12, 12, 4], [2, 11, 12, 4],
      [2, 10, 12, 4], [2, 9, 12, 4], [2, 8, 12, 2], [2, 8, 13, 2], [2, 8, 14, 2], [2, 8, 15, 2], [2, 8, 16, 2],
      [2, 8, 17, 4], [2, 7, 17, 4], [2, 6, 17, 4], [2, 5, 17, 4], [2, 4, 17, 4], [2, 3, 17, 4]
    ]
    WEST_ZONE = [[8, 20, 2], [15, 18, 3], [20, 20, 3], [15, 18, 4], [20, 20, 4], [17, 17, 5], [20, 20, 5], [15, 20, 6],
                 [23, 24, 6], [15, 23, 7], [16, 24, 8], [20, 20, 9], [20, 20, 10], [8, 10, 11], [14, 16, 11],
                 [20, 20, 11], [8, 20, 12], [8, 8, 13], [11, 12, 13], [15, 15, 13], [8, 8, 14], [15, 15, 14],
                 [8, 8, 15], [15, 15, 15], [8, 8, 16], [11, 12, 16], [15, 15, 16], [2, 15, 17]]
    HOLE_TILE = [8, 12]
    HOLE = [
      [1, 18, 12, 8], [1, 18, 11, 8], [1, 18, 10, 4], [1, 17, 10, 4], [1, 16, 10, 4], [1, 15, 10, 4], [1, 14, 10, 4],
      [1, 13, 10, 4], [1, 12, 10, 4], [1, 11, 10, 2], [1, 11, 11, 2], [1, 11, 12, 2], [1, 11, 13, 2], [1, 11, 14, 2],
      [1, 11, 15, 4], [1, 10, 15, 4], [1, 9, 15, 4], [1, 8, 15, 8], [1, 8, 14, 8], [1, 8, 13, 8]
    ]
    STATES = { EAST => PokeAccess::BdxPushPlan.states(EAST), WEST => PokeAccess::BdxPushPlan.states(WEST),
               HOLE => PokeAccess::BdxPushPlan.states(HOLE) }

    # True while the dropped boulder waits for its switch.
    def self.west_open?
      $game_switches[DROPPED] && !$game_switches[WEST_DONE]
    end

    # True while the player stands where the fall through the hole leads.
    def self.in_west?
      x = $game_player.x
      y = $game_player.y
      WEST_ZONE.any? { |x0, x1, row| row == y && x >= x0 && x <= x1 }
    end

    # The plan still to follow on map 204: the dropped boulder's from where it lies, else the first's; nil when there
    # is none to follow from here.
    def self.plan
      return WEST if west_open? && in_west?
      $game_switches[EAST_DONE] ? nil : EAST
    end

    # The plan of map 507 until its boulder drops.
    def self.above
      $game_switches[DROPPED] ? nil : HOLE
    end

    # The assist's hint where no plan is followed: the fall that leads to the dropped boulder while it waits, else the
    # boulder of the floor above while it has not dropped.
    def self.elsewhere
      return :bdx_road_fall if west_open?
      $game_switches[DROPPED] ? nil : :bdx_road_above
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  road = PokeAccess::BdxVictoryRoad
  pushes = PokeAccess::BdxPushPlan
  { road::MAP => lambda { road.plan }, road::ABOVE => lambda { road.above } }.each do |map, current|
    mechanic(:state, map) do
      auto
      if map == road::MAP
        [[[39, 2], road::EAST_DONE], [[2, 17], road::WEST_DONE]].each do |xy, done|
          spot :at => xy, :label => :bdx_floor_switch, :onto => true, :when => lambda { !$game_switches[done] }
        end
      end
      spot :at => lambda { (p = current.call) && pushes.spot(p, road::STATES[p]) },
           :label => lambda { (p = current.call) && pushes.spot_label(p, road::STATES[p]) }, :assist => true, :onto => true
      hint lambda { (p = current.call) && pushes.hint(p, road::STATES[p]) }
      phase lambda { PokeAccess::Puzzles.assist? && current.call.nil? && !road.elsewhere.nil? }, :quiet => true,
            :hint => lambda { road.elsewhere }
      if map == road::ABOVE
        spot(:at => road::HOLE_TILE, :label => :bdx_hole, :assist => true, :when => lambda { road.west_open? })
      end
      solved(nil, :quiet => true) { current.call.nil? && road.elsewhere.nil? }
    end
  end
end
