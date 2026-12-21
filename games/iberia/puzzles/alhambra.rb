# The Alhambra's fountains: four dry spouts, one in the gardens (map 41), two in the Alcoba (map 54) and one in the
# north garden (map 55). Stepping on one makes it flow, turns its switch on and adds 1 to var 106; each fills one row of
# the Patio de los Leones' channels (map 42), and at 4 a way down appears there (event 19), the one way to Cresselia's
# chamber (map 56). A dry spout is drawn in the tilemap (tile 501, used nowhere else on these maps), so it is named
# without the assist; with it, the fountains are counted.
module PokeAccess
  module IberiaAlhambra
    COUNT = 106
    PATIO = 42
    WAY_DOWN = 19
    # Map => [the fountain's event, the switch it turns on].
    FOUNTAINS = { 41 => [[16, 55]], 54 => [[4, 57], [5, 56]], 55 => [[5, 58]] }

    # The fountains flowing, as var 106 counts them.
    def self.flowing
      $game_variables[COUNT].to_i
    end
  end
end

PokeAccess::Game.define("iberia") do
  al = PokeAccess::IberiaAlhambra
  al::FOUNTAINS.each do |map, fountains|
    mechanic(:state, map) do
      auto
      fountains.each do |id, sw|
        name id, :ib_alhambra_fountain, :when => lambda { |_ev| !$game_switches[sw] }
      end
      count :ib_alhambra_fountains, :value => lambda { al.flowing }, :of => 4, :assist => true
      hint :ib_alhambra_hint
      solved { al.flowing >= 4 }
    end
  end

  mechanic(:state, al::PATIO) do
    auto
    name al::WAY_DOWN, :ib_alhambra_way_down
    count :ib_alhambra_fountains, :value => lambda { al.flowing }, :of => 4, :assist => true
    hint :ib_alhambra_hint
    solved { al.flowing >= 4 }
  end
end
