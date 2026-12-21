# Treader Gym (map 215): signs with a tile puzzle (pbTilePuzzle) close the way to Avery (event 1, badge switch 9), each
# gone once solved (its self switch A). Four open it: either of the two at the south (events 3 and 18), then the two
# at the east, 22,12 (event 8) and 22,8 (event 4), then either of the two side by side at the north, the left one a
# harder kind (event 9) than the right one (event 10).
module PokeAccess
  module ZOTreaderGym
    MAP = 215
    BADGE = 9
    SIGNS = [3, 4, 8, 9, 10, 18]

    # True once the sign event id is solved.
    def self.solved?(id)
      $game_self_switches[[MAP, id, "A"]] ? true : false
    end

    # True while the puzzle assist is on and Avery is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gym = PokeAccess::ZOTreaderGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::SIGNS, :zo_treader_sign, :when => lambda { |ev| !gym.solved?(ev.id) }
    phase lambda { gym.open? && !gym.solved?(3) && !gym.solved?(18) }, :quiet => true, :hint => :puzzle_right_way_hint,
          :hidden => right_way(3, 18)
    phase lambda { gym.open? && !gym.solved?(8) }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(8)
    phase lambda { gym.open? && !gym.solved?(4) }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(4)
    phase lambda { gym.open? && !gym.solved?(9) && !gym.solved?(10) }, :quiet => true, :hint => :zo_treader_hint_easy,
          :hidden => right_way(10)
    arrival_hint :zo_treader_rule
    solved { $game_switches[gym::BADGE] }
  end
end
