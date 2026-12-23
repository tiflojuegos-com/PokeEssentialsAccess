# The Alhambra's fountains: four dry spouts, one in the gardens (map 41), one in each half of the Alcoba (map 54), which
# do not meet, and one in the north garden (map 55), the way from one half to the other. Stepping on one makes it flow,
# turns its switch on and adds 1 to var 106; each fills one row of the Patio de los Leones' channels (map 42), and at 4
# a way down appears there (event 19), the one way to Cresselia's chamber (map 56, switch 59 once in it). A dry spout is
# drawn in the tilemap (tile 501, used nowhere else on these maps), so it is named without the assist; with it, the
# fountains are counted and the way to the next one is listed.
module PokeAccess
  module IberiaAlhambra
    COUNT = 106
    PATIO = 42
    WAY_DOWN = 19
    BELOW = 59
    # Map => [the fountain's event, the switch it turns on].
    FOUNTAINS = { 41 => [[16, 55]], 54 => [[4, 57], [5, 56]], 55 => [[5, 58]] }
    # The fountains' switches in the order they are sought, the way down after them.
    ORDER = [57, 58, 56, 55]
    # Map => its rooms (IberiaRooms.declare): the way to each fountain of ORDER, then to the way down.
    ROOMS = { 41 => [[nil, [1, 2], [7], [7], [16], [5, 6]]],
              54 => [[[3, 10, 3, 9], [4], [1], [1], [1], [1]], [nil, [2, 3], [2, 3], [5], [2, 3], [2, 3]]],
              55 => [[nil, [1, 2], [5], [3], [1, 2], [1, 2]]],
              PATIO => [[nil, [1], [1], [1], [1], [WAY_DOWN]]] }
    HINTS = [:ib_alhambra_hint, :ib_alhambra_hint, :ib_alhambra_hint, :ib_alhambra_hint, :ib_alhambra_hint_down]

    # The fountains flowing, as var 106 counts them.
    def self.flowing
      $game_variables[COUNT].to_i
    end

    # What is sought now: the first dry fountain's place in ORDER, 4 for the way down, nil once below.
    def self.goal
      return nil if $game_switches[BELOW]
      ORDER.index { |sw| !$game_switches[sw] } || ORDER.length
    end
  end
end

PokeAccess::Game.define("iberia") do
  al = PokeAccess::IberiaAlhambra
  al::ROOMS.each do |map, rooms|
    mechanic(:state, map) do
      auto
      (al::FOUNTAINS[map] || []).each do |id, sw|
        name id, :ib_alhambra_fountain, :when => lambda { |_ev| !$game_switches[sw] }
      end
      name al::WAY_DOWN, :ib_alhambra_way_down if map == al::PATIO
      count :ib_alhambra_fountains, :value => lambda { al.flowing }, :of => 4, :assist => true
      PokeAccess::IberiaRooms.declare(self, rooms, al::HINTS, lambda { al.goal })
      solved { $game_switches[al::BELOW] }
    end
  end
end
