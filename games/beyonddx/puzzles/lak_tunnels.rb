# Lak Tunnels (map 15): a secret switch with no graphic at (28, 21) (event 3) asks before it is pressed and turns on
# switch 298, which opens the stairs to Kur on map 13. Named "HiddenItem" but no item, it stays out of the lists
# without the puzzle assist and is named a secret switch with it. The tunnels' rooms
# drawn at random need nothing: the wall that opens in the right one becomes a door the exits list.
PokeAccess::Game.define("beyonddx") do
  mechanic(:state, 15, :part => :secret_switch) do
    auto
    hide 3, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
    name 3, :bdx_secret_switch, :assist => true, :when => lambda { |_ev| !$game_switches[298] }
  end
end
