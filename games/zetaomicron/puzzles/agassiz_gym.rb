# Agassiz Gym (map 169): stones (events 6 and 8 to 14, a tile each) close the way to Jonathan (event 1, badge switch
# 6). Each has a rock beside it (events 5 and 15 to 21) whose page, used, turns on the stone's self switch A and its
# own, and both go. Five stones stand on the way: 9,15, 15,20, 21,20, 12,6 and 11,6.
module PokeAccess
  module ZOAgassizGym
    MAP = 169
    BADGE = 6
    STONES = [6, 8, 9, 10, 11, 12, 13, 14]
    ROCKS = [5, 15, 16, 17, 18, 19, 20, 21]

    # True while a rock has not been used.
    def self.standing?(ev)
      !$game_self_switches[[MAP, ev.id, "A"]]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gym = PokeAccess::ZOAgassizGym
  mechanic(:state, gym::MAP) do
    auto
    gym::STONES.each { |id| watch :self => [id, "A"], :quiet => true }
    controls
    name gym::ROCKS, :zo_agassiz_rock, :when => lambda { |ev| gym.standing?(ev) }
    obstacle({ :events => gym::STONES }, :label => :zo_agassiz_stone)
    arrival_hint :zo_agassiz_rule
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
