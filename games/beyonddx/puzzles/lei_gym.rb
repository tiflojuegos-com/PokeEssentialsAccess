# Lei Gym (map 270): a pool of lanes parted by ropes. Twice the way splits in three lanes, and the wrong two end in
# loops with no graphic (events 11, 16 to 25, and 26 to 30, named "Exit") that send the surfer back to the start of the
# three; the right lane is the right one of the first three and the left one of the second, worked out over the ropes
# and the loops' own transfers. Kailani's badge is switch 8, which also ends the loops.
module PokeAccess
  module BdxLeiGym
    MAP = 270
    BADGE = 8
    LOOPS = [11] + (16..30).to_a
    FIRST = [1, 15, 38, 57]
    SECOND = [1, 15, 21, 37]
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxLeiGym
  mechanic(:state, gym::MAP) do
    auto
    hide gym::LOOPS
    sent_back :bdx_lei_back, :events => gym::LOOPS
    first = at(*gym::FIRST)
    second = at(*gym::SECOND)
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && first.call }, :quiet => true,
          :hint => :bdx_lei_right
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && second.call }, :quiet => true,
          :hint => :bdx_lei_left
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
