# Victory Road, the ice floor (map 266): holes drawn in the ice (events 3 to 6 and 8 to 26) drop the player to the floor
# below (map 267), onto 29,26 or 21,21, whose ladders lead back up to 24,47 by the entrance or to 24,24. The way on to
# the Magnet floor (25,9) crosses the ice and keeps off them.
module PokeAccess
  module ZOVictoryRoad
    ICE = 266
    BELOW = 267
    HOLES = [3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26]
    LANDINGS = [[29, 26], [21, 21]]
  end
end

PokeAccess::Game.define("zetaomicron") do
  vr = PokeAccess::ZOVictoryRoad
  mechanic(:state, vr::ICE) do
    auto
    name vr::HOLES, :zo_ice_hole
  end
  mechanic(:state, vr::BELOW) do
    auto
    vr::LANDINGS.each { |at| sent_back :zo_ice_fell, :maps => [vr::ICE], :to => at }
  end
end
