# Polaris Gym, the ice floor (map 689): holes drawn in the ice (events 3 to 16, on the hole tile of Victory Road's ice)
# drop the player to the trainers' hall below (map 690), onto 19,24, 20,22, 19,18, 20,14 or 19,8, whose only way out
# (20,30) leads back to 20,62 by the entrance. The way to Miranda crosses the ice and keeps off them.
module PokeAccess
  module ZOPolarisGym
    ICE = 689
    BELOW = 690
    HOLES = [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
    LANDINGS = [[19, 24], [20, 22], [19, 18], [20, 14], [19, 8]]
  end
end

PokeAccess::Game.define("zetaomicron") do
  pg = PokeAccess::ZOPolarisGym
  mechanic(:state, pg::ICE) do
    auto
    name pg::HOLES, :zo_ice_hole
    avoid pg::HOLES
  end
  mechanic(:state, pg::BELOW) do
    auto
    pg::LANDINGS.each { |at| sent_back :zo_ice_fell, :maps => [pg::ICE], :to => at }
  end
end
