# Yama Passage (map 113): the boulder (event 1, on (2, 29)) has to rest on (16, 32); a sensor reads it and opens three tiles
# at (9..11, 28), the way north from the lower valley. The core says what opens once the push has done it. Four rocks shut
# the way in, and the boulder goes back to its tile when the game drops the map, 15 tiles into the next one (map 112).
module PokeAccess
  KEISHOU_YAMA = KeishouPushPlan.new(
    :ks_o_yama_hint, [[1, 2, 29]],
    [[:break, 9, 1, 31], [:break, 6, 12, 36], [:break, 7, 16, 29], [:break, 8, 20, 35], [:push, 3, 29, 4, 1], [:push, 1, 28, 2, 4],
     [:push, 0, 33, 6, 12], [:push, 13, 32, 2, 3], [:push, 12, 36, 6, 5], [:push, 18, 35, 2, 1], [:push, 17, 37, 6, 2],
     [:push, 20, 38, 8, 3], [:push, 21, 34, 4, 1], [:push, 19, 35, 8, 2], [:push, 20, 32, 4, 3]],
    :ks_o_yama_off
  )
end

PokeAccess::Game.define("keishou") do
  mechanic(:state, 113) do
    auto
    spot :at => [16, 32], :label => :ks_o_boulder_goal, :onto => true, :when => lambda { !$game_self_switches[[113, 2, "A"]] }
    phase lambda { PokeAccess::Puzzles.assist? && !$game_self_switches[[113, 2, "A"]] }, :quiet => true,
          :hint => lambda { PokeAccess::KEISHOU_YAMA.hint }
  end
end
