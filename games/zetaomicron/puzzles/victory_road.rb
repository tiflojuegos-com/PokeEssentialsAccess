# Victory Road, the ice floor (map 266): holes drawn in the ice (events 3 to 6 and 8 to 26) drop the player to the floor
# below (map 267), onto 29,26 or 21,21, whose ladders lead back up to 24,47 by the entrance or to 24,24. The way on to
# the Magnet floor (25,9) crosses the ice and keeps off them; from the stops of DEAD_ENDS every slide ends up in a hole,
# and the arrow each holds is the first of the shortest fall.
module PokeAccess
  module ZOVictoryRoad
    ICE = 266
    BELOW = 267
    HOLES = [3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26]
    LANDINGS = [[29, 26], [21, 21]]
    DEAD_ENDS = { [12, 47] => :dir_up, [14, 47] => :dir_left, [14, 32] => :dir_left, [29, 12] => :dir_down,
                  [29, 13] => :dir_down, [47, 12] => :dir_left, [47, 13] => :dir_left, [47, 15] => :dir_left,
                  [47, 30] => :dir_left, [47, 32] => :dir_left, [47, 33] => :dir_left }

    # The arrow that falls soonest from where the player stands, nil where there is a way on over the ice.
    def self.fall; DEAD_ENDS[[$game_player.x, $game_player.y]]; end
  end
end

PokeAccess::Game.define("zetaomicron") do
  vr = PokeAccess::ZOVictoryRoad
  mechanic(:state, vr::ICE) do
    auto
    name vr::HOLES, :zo_ice_hole
    phase lambda { PokeAccess::Puzzles.assist? && vr.fall }, :quiet => true,
          :hint => lambda { [:zo_ice_dead_end, { :dir => PokeAccess::I18n.t(vr.fall) }] }
  end
  mechanic(:state, vr::BELOW) do
    auto
    vr::LANDINGS.each { |at| sent_back :zo_ice_fell, :maps => [vr::ICE], :to => at }
  end
end
