# Eternal Tombs (map 207): two rocks with a switch under them (events 24 and 25, left and right) each toggle a switch,
# 71 and 72, after a yes-or-no question; with both on, the pad at (52, 10) (event 23) leads into the tombs (map 214),
# past a tree to cut. The two rocks, the only ones of their tile, are drawn by the map: without the puzzle assist they
# are named as rocks, not as the editor names them, "Switch".
module PokeAccess
  module BdxEternalTombs
    MAP = 207
    ROCKS = { 24 => 71, 25 => 72 }
    PLACES = { 24 => [49, 9], 25 => [55, 9] }

    # What the right answer to a rock's question does: turn its switch on, or nothing once it is on.
    def self.takes(rock)
      s = ROCKS[rock]
      $game_switches[s] ? nil : { :switch => s, :to => true }
    end

    # The assist's hint: the rocks whose switch is still off.
    def self.hint
      left = ROCKS.keys.sort.reject { |rock| $game_switches[ROCKS[rock]] }
      [:bdx_tombs_hint, { :list => left.map { |rock| PLACES[rock].join(", ") }.join("; ") }]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  tombs = PokeAccess::BdxEternalTombs
  name_event(:bdx_rock, :map => tombs::MAP, :event => tombs::ROCKS.keys, :editor => "Switch",
                        :when => lambda { !PokeAccess::Puzzles.assist? })
  mechanic(:state, tombs::MAP) do
    auto
    name tombs::ROCKS.keys, :bdx_rock_switch, :assist => true
    tombs::ROCKS.each_key do |rock|
      right_choice rock, :takes => lambda { tombs.takes(rock) }
    end
    hint lambda { tombs.hint }
    solved(nil, :quiet => true) { tombs::ROCKS.values.all? { |s| $game_switches[s] } }
  end
end
