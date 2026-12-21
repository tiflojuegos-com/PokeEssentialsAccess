# Blackfist Gym (map 289): four barriers three tiles tall stand on the way to Demetri (event 34, named miranda in the
# editor; badge switch 10), whose name the fourth question asks for. The middle row of each asks a question (events 2,
# 4 and 5; 14 to 16; 25 to 27; 19 and 20): a right answer adds one to variable 37 and the barrier goes at its count, a
# wrong one sets it back to 0 and moves the player to 19,18, by the entrance. The top and bottom rows (TRIM) are
# drawing alone.
module PokeAccess
  module ZOBlackfistGym
    MAP = 289
    BADGE = 10
    QUESTIONS = [2, 4, 5, 14, 15, 16, 25, 26, 27, 19, 20]
    TRIM = [1, 3, 6, 7, 8, 9, 10, 11, 12, 13, 17, 18, 21, 22, 23, 24, 28, 29, 30, 31, 32, 33]
    RIGHT = 37
  end
end

PokeAccess::Game.define("zetaomicron") do
  gym = PokeAccess::ZOBlackfistGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::QUESTIONS, :zo_blackfist_barrier, :grouped => true
    hide gym::TRIM
    right_choice gym::QUESTIONS, :takes => { :var => gym::RIGHT }, :avoids => :transfer
    sent_back :loc_teleport_back, :events => gym::QUESTIONS
    arrival_hint :zo_blackfist_rule
    solved(nil, :quiet => true) { $game_switches[gym::BADGE] }
  end
end
