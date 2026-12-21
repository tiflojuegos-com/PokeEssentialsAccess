# Starburg Gym (map 104): nine rooms of 9 by 6 tiles, Eve (event 35) in the middle one, joined by 31 teleport pads
# (events 2 to 32) that each send the player to a pad of another room and back. ROOMS holds each other room's box and
# the pad that leads on toward Eve in the fewest jumps, worked out from every tile over the map's own transfers. Her
# badge is switch 5.
module PokeAccess
  module BdxStarburgGym
    MAP = 104
    BADGE = 5
    PADS = (2..32).to_a
    ROOMS = [[[0, 8, 2, 7], 25], [[0, 8, 10, 15], 28], [[0, 8, 18, 23], 24], [[10, 18, 2, 7], 21],
             [[10, 18, 18, 23], 2], [[20, 28, 2, 7], 17], [[20, 28, 10, 15], 13], [[20, 28, 18, 23], 5]]
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxStarburgGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::PADS, :bdx_warp_pad
    gym::ROOMS.each do |box, pad|
      room = at(*box)
      phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && room.call }, :quiet => true,
            :hint => :puzzle_right_way_hint, :hidden => right_way(pad)
    end
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
