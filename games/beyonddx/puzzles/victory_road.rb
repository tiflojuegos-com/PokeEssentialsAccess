# Victory Road (map 204): two boulders each open a pair of blocks once on their floor switch. Event 1 goes onto (39, 2),
# switch 69, which opens the blocks at (33, 13) and (33, 14); event 2, there only once switch 57 drops it from the floor
# above, goes onto (2, 17), switch 70, which opens those at (14, 3) and (14, 4). Each check (events 5 and 6) counts its
# boulder once. Switch 57 is the boulder of map 507 (event 1) pushed into the hole at (8, 12), a parallel check there
# (event 3). The dropped boulder lies where the fall through that hole leads, west of the way down at HALL; from the
# ladder's side the assist says to fall. Once the first is on its switch and the one above has not dropped, map 204 waits
# for it, and the assist says so. Seven more boulders of map 204 (events 11 to 17) part the west from the ladder up.
# Leaving a map puts its boulders back.
module PokeAccess
  module BdxVictoryRoad
    MAP = 204
    ABOVE = 507
    DROPPED = 57
    EAST = [[39, 2], 69]
    WEST = [[2, 17], 70]
    HALL = [20, 10]
    # The hole of map 507, the way up to that map and the ways out of both.
    HOLE = [8, 12]
    UP = [31, 2]
    OUT = { MAP => [[38, 14], [5, 6]], ABOVE => [[20, 2], HOLE] }

    # True while the dropped boulder waits for its switch.
    def self.west_open?
      $game_switches[DROPPED] && !$game_switches[WEST[1]]
    end

    # The switch of map 204 to put a boulder on and that boulder, as Boulders takes them: the first's, then the dropped
    # one's; nil when there is none.
    def self.left
      return [[EAST[0]], [1]] unless $game_switches[EAST[1]]
      west_open? ? [[WEST[0]], [2]] : nil
    end

    # True while that boulder is to be pushed from where the player stands: the dropped one, on the side the fall leads to
    # or with the way up shut.
    def self.pushing?(room)
      return !left.nil? unless $game_switches[EAST[1]] && west_open?
      at = [PokeAccess::World::Events.gen, $game_player.x, $game_player.y]
      return @pushing if @at == at
      @at = at
      ground = room.ground(at[1, 2])
      @pushing = ground[HALL] || !ground[UP] ? true : false
    end

    # True while the boulder of the floor above has not dropped or waits for its switch.
    def self.waiting?
      west_open? || !$game_switches[DROPPED]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  road = PokeAccess::BdxVictoryRoad
  onto = PokeAccess::BdxRocks.new({ :under => lambda { road.left }, :out => [road::UP] | road::OUT[road::MAP] }) do
    road.pushing?(onto.room)
  end
  up = PokeAccess::BdxRocks.new({ :goal => [road::UP], :out => road::OUT[road::MAP] }, nil,
                                lambda { road.west_open? ? :bdx_road_fall : :bdx_road_above }) do
    road.waiting? && !road.pushing?(up.room)
  end
  drop = PokeAccess::BdxRocks.new({ :under => lambda { [[road::HOLE], [1]] }, :out => road::OUT[road::ABOVE] }) do
    !$game_switches[road::DROPPED]
  end
  mechanic(:state, road::MAP) do
    auto
    [road::EAST, road::WEST].each do |xy, done|
      spot :at => xy, :label => :bdx_floor_switch, :onto => true, :when => lambda { !$game_switches[done] }
    end
    [onto, up].each do |rocks|
      spot rocks.spot
      phase(*rocks.phase)
    end
    hint lambda { PokeAccess.sentences([onto, up].map { |rocks| rocks.hint.call }) }
    solved(nil, :quiet => true) { road.left.nil? && !road.waiting? }
  end
  mechanic(:state, road::ABOVE) do
    auto
    spot drop.spot
    spot(:at => road::HOLE, :label => :bdx_hole, :assist => true, :when => lambda { road.west_open? })
    phase(*drop.phase)
    phase lambda { PokeAccess::Puzzles.assist? && road.west_open? }, :quiet => true, :hint => :bdx_road_hole
    hint drop.hint
    solved(nil, :quiet => true) { !road.waiting? }
  end
end
