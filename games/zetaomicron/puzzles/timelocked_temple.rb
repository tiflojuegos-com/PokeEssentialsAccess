# Timelocked Temple (maps 462 to 466): each floor stands in two times, and its statue, once touched, moves the player to
# the same spot of the other one (switch 172, then the map's parallel event). The HM Tesseract (event 7 of map 462,
# switch 196) lies past four of those moves: the stairs at 24,23 of map 462 up to 463, the statue of 463 into the past
# (466), the stairs at 12,13 of 466 down to 464, its exits at the bottom back to the top right of 463, and the stairs at
# 24,7 of 463 down beside the item. From the past of the first floor (465) its statue leads there at once, and the small
# room of 463 up the stairs of 464 only has those stairs. WAY holds, per map, the box of a part (nil for the rest) and the
# event that leads on from it.
module PokeAccess
  module ZOTimelocked
    HM = 196
    STATUES = [[462, 6], [463, 5], [465, 4], [466, 5]]
    WAY = [[462, [23, 31, 5, 8], 7], [462, nil, 3], [463, [22, 31, 5, 10], 3], [463, [5, 12, 12, 14], 1],
           [463, nil, 5], [466, nil, 1], [464, nil, 5], [465, nil, 4]]

    # A test true while the HM is not taken, the puzzle assist is on and the player stands in box (anywhere for nil).
    def self.leg(box)
      lambda do
        next false if $game_switches[HM] || !PokeAccess::Puzzles.assist?
        next true unless box
        me = $game_player
        me.x >= box[0] && me.x <= box[1] && me.y >= box[2] && me.y <= box[3]
      end
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  tt = PokeAccess::ZOTimelocked
  [462, 463, 464, 465, 466].each do |map|
    statue = tt::STATUES.find { |m, _ev| m == map }
    legs = tt::WAY.select { |m, _box, _ev| m == map }
    mechanic(:state, map) do
      auto
      name statue[1], :zo_time_statue if statue
      legs.each do |_m, box, ev|
        phase tt.leg(box), :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(ev)
      end
      solved(nil, :quiet => true) { $game_switches[tt::HM] }
    end
  end
end
