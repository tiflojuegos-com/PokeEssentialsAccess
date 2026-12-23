# Counting Tropic Jungle's flowers (map 196) for the gardener of Greenpine's Pokemon Centre (map 199, event 11: self switch
# A with the errand taken, B once done). The map draws them as tiles, 14 red and 9 blue, some half under a tree; the
# gardener takes 21, whatever anyone counts.
PokeAccess::Game.define("solarlight") do
  red = [[66, 11], [55, 23], [71, 26], [28, 29], [76, 38], [11, 40], [58, 49], [15, 53], [43, 64], [23, 66], [11, 77], [34, 77],
         [61, 84], [36, 87]]
  blue = [[32, 25], [35, 35], [49, 45], [33, 50], [13, 60], [36, 65], [45, 71], [51, 85], [13, 86]]
  errand = lambda { |letter| $game_self_switches && $game_self_switches[[199, 11, letter]] ? true : false }
  counting = lambda { errand.call("A") && !errand.call("B") }
  mechanic(:state, 196) do
    [[red, :solar_flower_red], [blue, :solar_flower_blue]].each do |tiles, label|
      tiles.each { |xy| spot :at => xy, :label => label, :when => counting }
    end
    phase counting, :quiet => true, :hint => :solar_flowers_hint
    solved { errand.call("B") }
  end
  mechanic(:state, 199) do
    phase counting, :quiet => true, :hint => :solar_flowers_hint
    solved { errand.call("B") }
  end
end
