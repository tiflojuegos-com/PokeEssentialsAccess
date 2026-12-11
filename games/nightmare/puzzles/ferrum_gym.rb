# Ferrum City Gym (map 108): two halls of three doors at y = 53, with no graphic and no sign of where they lead. In the
# first, the right door (event 3) leads to the second hall and the other two to a trainer and back; in the second, the
# middle door (event 5) leads to Marcus (event 72, his win on switch 10) and the other two to a trainer and back. The
# doors go by one name, since the core names a passage by where it leads, and the events of the other rooms stay out of
# the lists, since a route to them would walk through the right doors: both with the assist alone.
module PokeAccess
  module NightmareFerrum
    MAP = 108
    DOORS = 1..6
    RIGHT = [3, 5]
    EVENTS = [1..21, 61, 72]
    # The gym's rooms as boxes of tiles [x0, x1, y0, y1]: the two halls, the four trainers' rooms and Marcus's.
    ROOMS = [[9, 21, 53, 75], [43, 55, 53, 75], [7, 11, 20, 27], [29, 33, 20, 27], [99, 103, 20, 27], [121, 125, 20, 27],
             [61, 67, 12, 28]]

    # The room holding a tile, by its place in ROOMS, or nil.
    def self.room_of(x, y)
      ROOMS.index { |x0, x1, y0, y1| x >= x0 && x <= x1 && y >= y0 && y <= y1 }
    end

    # True for an event out of the player's room, which the screen does not show.
    def self.elsewhere?(ev)
      room_of(ev.x, ev.y) != room_of($game_player.x, $game_player.y)
    end

    # A door's name: with the assist, the one that leads on says so.
    def self.door_label(ev)
      PokeAccess::Puzzles.assist? && RIGHT.include?(ev.id) ? :nmr_pz_ferrum_door_on : :nmr_pz_ferrum_door
    end
  end
end

PokeAccess::Game.define("nightmare") do
  ferrum = PokeAccess::NightmareFerrum
  mechanic(:state, ferrum::MAP) do
    auto
    name ferrum::DOORS, lambda { |ev| ferrum.door_label(ev) }, :when => false
    hide ferrum::EVENTS, :when => lambda { |ev| !PokeAccess::Puzzles.assist? && ferrum.elsewhere?(ev) }
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :nmr_pz_ferrum_hint
    solved { $game_switches[10] }
  end
end
