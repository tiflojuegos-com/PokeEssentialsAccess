# Naban Gym (map 105): Kamila's flowers (events 6 to 19 and 32 to 35, no graphic over the flowers the tiles draw) each
# add one to variable 27 as they are stepped on; at three a parallel process (event 23) buzzes and sends the player back
# to (7, 14), the count back at 0. Kamila (7, 4) waits in a walled room whose ways in are the flowers at (5, 5) and
# (9, 5), reached from the middle through those at (5, 8) and (9, 8): two flowers is the least the way to her takes.
# GATES holds those four; her badge is switch 4, which also ends the flowers.
module PokeAccess
  module BdxNabanGym
    MAP = 105
    STEPPED = 27
    BADGE = 4
    BACK = [7, 14]
    FLOWERS = (6..19).to_a + (32..35).to_a
    GATES = [9, 11, 16, 17]
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxNabanGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::FLOWERS, :bdx_flower
    avoid gym::FLOWERS.reject { |id| gym::GATES.include?(id) }, :assist => true
    count :bdx_naban_flowers, :var => gym::STEPPED, :of => 3, :assist => true, :reset => false
    sent_back :bdx_naban_back, :to => gym::BACK
    hint :bdx_naban_hint
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
