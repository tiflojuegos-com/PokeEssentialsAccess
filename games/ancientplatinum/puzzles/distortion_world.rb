# The Distortion World (maps 210 to 212), from Spear Pillar: platforms split by gaps, crossed by touch events with no
# graphic at their edges that make the player jump the gap they face, two to four tiles, and joined by teleport panels
# from map to map. The routes take each jump as the carry its page makes. The way on is panel 1 of map 210; on map 211,
# panel 3 at the far end of the platforms in the south, which lands in the north, then panel 2 at theirs; and Cyrus at the
# far end of map 212, where the fight with him and Giratina ends it (switch 167).
module PokeAccess
  module APDistortionWorld
    DONE = 167
    JUMPS = { 210 => [2], 211 => (5..23).to_a, 212 => (2..6).to_a }
    # Each map's panels that lead on, with the box of the part of the map each leads on from (nil for all the rest).
    WAY_ON = { 210 => [[nil, 1]], 211 => [[[0, 50, 17, 28], 3], [nil, 2]], 212 => [] }
  end
end

PokeAccess::Game.define("ancientplatinum") do
  dw = PokeAccess::APDistortionWorld
  dw::JUMPS.each do |map, jumps|
    mechanic(:state, map) do
      auto
      name jumps, :ap_dw_jump, :grouped => true
      dw::WAY_ON[map].each do |box, panel|
        part = box ? at(*box) : lambda { true }
        phase lambda { PokeAccess::Puzzles.assist? && part.call }, :quiet => true, :hint => :puzzle_right_way_hint,
              :hidden => right_way(panel)
      end
      phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :ap_dw_cyrus_hint if dw::WAY_ON[map].empty?
      arrival_hint :ap_dw_rule, :once => true
      solved(nil, :quiet => true) { $game_switches[dw::DONE] }
    end
  end
end
