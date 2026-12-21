# Eternal Tombs (map 207): two rocks with a switch under them (events 24 and 25, left and right) each toggle a switch,
# 71 and 72, after a yes-or-no question; with both on, the pad at (52, 10) (event 23) leads into the tombs (map 214).
module PokeAccess
  module BdxEternalTombs
    MAP = 207
    ROCKS = { 24 => 71, 25 => 72 }

    # What the right answer to a rock's question does: turn its switch on, or nothing once it is on.
    def self.takes(rock)
      s = ROCKS[rock]
      $game_switches[s] ? nil : { :switch => s, :to => true }
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  tombs = PokeAccess::BdxEternalTombs
  mechanic(:state, tombs::MAP) do
    auto
    name tombs::ROCKS.keys, :bdx_rock_switch, :assist => true
    tombs::ROCKS.each_key do |rock|
      right_choice rock, :takes => lambda { tombs.takes(rock) }
    end
    hint :bdx_tombs_hint
    solved(nil, :quiet => true) { tombs::ROCKS.values.all? { |s| $game_switches[s] } }
  end
end
