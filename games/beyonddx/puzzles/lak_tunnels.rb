# Lak Tunnels (map 15): a secret switch with no graphic at (28, 21) (event 3) asks before it is pressed and turns on
# switch 298, which opens the stairs to Kur on map 13. Named "HiddenItem" but no item, it stays out of the lists
# without the puzzle assist and is named a secret switch with it. Between maps 9 and 15 lie five rooms, each drawn at
# random among maps 16 to 18, and variable 81 is the place in them: north leads one on, south one back. The wall that
# opens in the right room of map 17 becomes a door the exits list. Of the two side caves of map 18 (events 3 and 4) one
# goes further in, to Terrakion (map 19) or an item, the left in an even place and the right in an odd one, and the other
# comes out at map 15: the assist tells which until Terrakion is caught.
module PokeAccess
  module BdxLakTunnels
    ROOM = 18
    PLACE = 81
    CAVES = { 3 => [11, 8], 4 => [21, 8] }
    CAUGHT = [19, 1, "B"]

    # The side cave that goes further in, as an event id.
    def self.cave; $game_variables[PLACE].to_i % 2 == 0 ? 3 : 4; end

    # The assist's hint: where that cave is.
    def self.hint
      x, y = CAVES[cave]
      [:bdx_lak_cave, { :x => x, :y => y }]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  tunnels = PokeAccess::BdxLakTunnels
  mechanic(:state, 15, :part => :secret_switch) do
    auto
    hide 3, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
    name 3, :bdx_secret_switch, :assist => true, :when => lambda { |_ev| !$game_switches[298] }
  end
  mechanic(:state, tunnels::ROOM, :part => :side_caves) do
    auto
    hint lambda { tunnels.hint }
    solved(nil, :quiet => true) { $game_self_switches[tunnels::CAUGHT] }
  end
end
