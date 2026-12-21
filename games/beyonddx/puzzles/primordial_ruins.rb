# Primordial Ruins (map 337): a hidden mechanism with no graphic at (9, 7) (event 7) turns on switch 108 when pressed by
# day and 109 by night (switch 15); with both the door to the inner chamber opens (event 1). Named "HiddenItem" but no
# item, it stays out of the lists without the puzzle assist and is named a hidden mechanism with it.
module PokeAccess
  module BdxPrimordialRuins
    MAP = 337
    DAY = 108
    NIGHT = 109
    MECHANISM = 7

    # The hint for what is still to press: both times, the night or the day.
    def self.hint
      return :bdx_primordial_night if $game_switches[DAY]
      $game_switches[NIGHT] ? :bdx_primordial_day : :bdx_primordial_both
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  ruins = PokeAccess::BdxPrimordialRuins
  mechanic(:state, ruins::MAP) do
    auto
    hide ruins::MECHANISM, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
    name ruins::MECHANISM, :bdx_hidden_mechanism, :assist => true,
         :when => lambda { |_ev| !($game_switches[ruins::DAY] && $game_switches[ruins::NIGHT]) }
    phase lambda { PokeAccess::Puzzles.assist? && !($game_switches[ruins::DAY] && $game_switches[ruins::NIGHT]) },
          :quiet => true, :hint => lambda { ruins.hint }
    solved(nil, :quiet => true) { $game_switches[ruins::DAY] && $game_switches[ruins::NIGHT] }
  end
end
