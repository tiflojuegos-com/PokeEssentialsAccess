# The Distortion World (maps 210 to 212), from Spear Pillar: platforms split by gaps, crossed by touch events with no
# graphic at their edges that make the player jump the gap they face, two to four tiles, and joined by teleport panels
# from map to map. The routes take each jump as the carry its page makes. The way on is panel 1 of map 210, panel 2 of
# map 211, and Cyrus at the far end of map 212, where the fight with him and Giratina ends it (switch 167).
module PokeAccess
  module APDistortionWorld
    DONE = 167
    JUMPS = { 210 => [2], 211 => (5..23).to_a, 212 => (2..6).to_a }
    WAY_ON = { 210 => [1], 211 => [2], 212 => [] }
  end
end

PokeAccess::Game.define("ancientplatinum") do
  dw = PokeAccess::APDistortionWorld
  dw::JUMPS.each do |map, jumps|
    mechanic(:state, map) do
      auto
      name jumps, :ap_dw_jump, :grouped => true
      way_on = dw::WAY_ON[map]
      opts = { :quiet => true, :hint => way_on.empty? ? :ap_dw_cyrus_hint : :puzzle_right_way_hint }
      opts[:hidden] = right_way(*way_on) unless way_on.empty?
      phase lambda { PokeAccess::Puzzles.assist? }, opts
      arrival_hint :ap_dw_rule, :once => true
      solved(nil, :quiet => true) { $game_switches[dw::DONE] }
    end
  end
end
