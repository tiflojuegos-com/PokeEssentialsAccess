# Team Epialtes's base under Ferrum's department store (maps 132, 133 and 135): on each floor a row of lasers shuts the
# way until its console, faced from below, reads the floor's key card, an item ball out in the open. The console turns
# the switch on that takes the lasers away.
PokeAccess::Game.define("nightmare") do
  { 132 => [[3..7, 17, 21], 138], 133 => [[4..6, 14, 15], 140], 135 => [2..6, 146] }.each do |map, (lasers, off)|
    mechanic(:state, map) do
      auto
      obstacle({ :events => lasers }, :label => :nmr_pz_laser)
      solved(nil, :quiet => true) { $game_switches[off] }
    end
  end
end
