# Sealed Chamber (map 147): four corner tiles with no graphic, (17, 3), (17, 21), (3, 21) and (3, 3) (events 36 to 39),
# count only stepped on in that order, turning on switches 134 to 137; one out of order turns all four off. The fourth
# turns on switch 133, which opens the wall to the north (events 31 to 35). With the puzzle assist the routes keep off
# the corners but the next.
module PokeAccess
  module BdxSealedChamber
    MAP = 147
    OPEN = 133
    CORNERS = [[36, 134], [37, 135], [38, 136], [39, 137]]

    # The corner to step on next, as an event id, or nil once the wall is open.
    def self.next_corner
      return nil if $game_switches[OPEN]
      corner = CORNERS.find { |_ev, s| !$game_switches[s] }
      corner && corner[0]
    end

    # The assist's hint: the order and the next corner, or on that very tile, wiped by stepping on it, how it counts again.
    def self.hint
      ev = $game_map.events[next_corner]
      ev && ev.x == $game_player.x && ev.y == $game_player.y ? :bdx_corners_again : :bdx_corners_hint
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  room = PokeAccess::BdxSealedChamber
  mechanic(:state, room::MAP) do
    auto
    corners = room::CORNERS.map { |ev, _s| ev }
    avoid lambda { |ev| corners.include?(ev.id) && ev.id != room.next_corner }, :assist => true
    count :bdx_corners, :switches => room::CORNERS.map { |_ev, s| s }, :assist => true, :reset => :bdx_corners_reset
    room::CORNERS.each do |corner, _s|
      phase lambda { PokeAccess::Puzzles.assist? && room.next_corner == corner }, :quiet => true,
            :hint => lambda { room.hint }, :hidden => right_way(corner)
    end
    solved(nil, :quiet => true) { $game_switches[room::OPEN] }
  end
end
