# The Balearic Cave (maps 90 to 92): every use of one of its four rocks adds 1 to var 35, smashed or not, and at 4 the
# six tiles closing the way to Suicune (map 90, events 13 to 18) go. With the puzzle assist the uses are counted.
module PokeAccess
  module IberiaBalearCave
    ROCKS = 35
    SEALED = (13..18).to_a

    # True while the way to Suicune stays closed.
    def self.sealed?
      $game_variables[ROCKS] < 4
    end
  end
end

PokeAccess::Game.define("iberia") do
  cave = PokeAccess::IberiaBalearCave
  mechanic(:state, 90) do
    auto
    name cave::SEALED, :ib_balear_sealed, :grouped => true, :when => lambda { |_ev| cave.sealed? }
    count :ib_balear_rocks, :var => cave::ROCKS, :of => 4, :assist => true
    hint :ib_balear_hint
    solved { !cave.sealed? }
  end

  mechanic(:state, [91, 92]) do
    auto
    count :ib_balear_rocks, :var => cave::ROCKS, :of => 4, :assist => true
    hint :ib_balear_hint
    solved { !cave.sealed? }
  end
end
