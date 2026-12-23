# Rocket Base of Dian (maps 513 to 516): three doors ask a number, 367, 1991 and 2845, each compared with a fixed value,
# so the core says it with the puzzle assist. Their panels (events 16 of map 513, 10 of map 514 and 5 of map 515) are
# drawn on the wall, the first two by the map's own tiles, and listed by name while they still ask. The note behind the
# poster of map 515 (event 8, its second page) paints one letter of each of its four lines in another colour, the clue to
# 2845: each is that far into its line, spaces left out. The line after it reads the note's lines and its coloured
# letters as they are painted, and with the assist the rule.
module PokeAccess
  module BdxDianBase
    # Each map's panel => [its event, the switch the right code turns on].
    PANELS = { 513 => [16, 271], 514 => [10, 270], 515 => [5, 266] }
  end
end

PokeAccess::Game.define("beyonddx") do
  PokeAccess::BdxDianBase::PANELS.each do |map, (panel, open)|
    mechanic(:state, map) do
      auto
      name panel, :bdx_code_panel, :when => lambda { |_ev| !$game_switches[open] }
      if map == 515
        on_reach 8, { :text => 1 }, :bdx_dian_poster_letters
        on_reach 8, { :text => 1 }, :bdx_dian_poster_code, :assist => true
      end
    end
  end
end
