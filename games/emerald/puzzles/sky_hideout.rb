# Team Sky's hideout (map 551): twenty-four machines that look alike, one of which, at (27,9), worked from below, holds
# the Sky Pillar key (switch 331); any other starts a battle each time it is tried. The mapper's names told them apart,
# so all are said the same, and the assist alone points to the one with the key.
module PokeAccess
  module EmSkyHideout
    MAP = 551
    KEY = 28
    MACHINES = (5..27).to_a
    FOUND = 331

    # What the machine with the key is called: the right way with the assist while it holds it, else one more.
    def self.key_name
      PokeAccess::Puzzles.assist? && !$game_switches[FOUND] ? :puzzle_right_way : :em_machine
    end

    # The assist's line: where the machine with the key is.
    def self.hint
      [:em_machine_hint, { :place => PokeAccess::EmPuzzles.place(27, 9) }]
    end
  end
end

PokeAccess::Game.define("emerald") do
  hideout = PokeAccess::EmSkyHideout
  mechanic(:state, hideout::MAP) do
    auto
    name hideout::KEY, lambda { |_ev| hideout.key_name }
    name hideout::MACHINES, :em_machine
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[hideout::FOUND] }, :quiet => true,
          :hint => lambda { hideout.hint }
    solved(nil, :quiet => true) { $game_switches[hideout::FOUND] }
  end
end
