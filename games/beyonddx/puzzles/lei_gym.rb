# Lei Gym (map 270): a pool of lanes parted by ropes. Twice the way splits in three lanes, and the wrong two end in
# loops with no graphic (events 11, 16 to 25, and 26 to 30, named "Exit"): those of the first three (row 48) put the
# surfer a tile back in the same lane, those of the second (row 28) in the lane of the first three below. The lane that
# goes on is the right one of the first three and the left one of the second. The hint covers each three from where they
# are entered to where they are left (FIRST and SECOND); Kailani's badge is switch 8, which also ends the loops.
module PokeAccess
  module BdxLeiGym
    MAP = 270
    BADGE = 8
    ENDLESS = [11] + (16..22).to_a
    DROPS = (23..30).to_a
    FIRST = [1, 15, 41, 60]
    SECOND = [1, 15, 22, 40]

    # What a lane of the first three says as its loop ev puts the surfer back in it, once in a row for each lane.
    def self.endless(ev)
      line = PokeAccess::I18n.t(:bdx_lei_endless)
      left = ev.x < 6
      again = PokeAccess.last_spoken == line && @left == left
      @left = left
      again ? nil : line
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxLeiGym
  mechanic(:state, gym::MAP) do
    auto
    hide [gym::ENDLESS, gym::DROPS]
    on_use gym::ENDLESS, lambda { |ev| gym.endless(ev) }
    sent_back :bdx_lei_back, :events => gym::DROPS
    first = at(*gym::FIRST)
    second = at(*gym::SECOND)
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && first.call }, :quiet => true,
          :hint => :bdx_lei_right
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] && second.call }, :quiet => true,
          :hint => :bdx_lei_left
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
