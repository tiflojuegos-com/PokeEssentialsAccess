# The sleeping girl's mission: Dream Route 13 (maps 111, 207, 208, 209 and 213) counts three points, one per path, in
# switches 248 (east, map 208 event 6), 249 (north, map 209 event 11) and 250 (west, map 111 event 7); Abyssal Venesi
# (map 71, abyssal_venesi.rb) sends the player back to its start from a wrong path. The game shows none of it, so it is the
# assist's; with the three, variable 30 at 11, the way east of the crossroads (map 213, event 3) leads on, and past it the
# variable goes on from 12.
PokeAccess::Game.define("uranium") do
  mechanic(:state, [111, 207, 208, 209, 213], :part => :trackers) do
    auto
    count :ura_po_dream_trackers, :switches => [248, 249, 250], :of => 3, :assist => true
    hint lambda { [248, 249, 250].all? { |id| $game_switches[id] } ? :ura_po_dream_hint_east : :ura_po_dream_hint }
    solved(nil, :quiet => true) { $game_switches[139] || $game_variables[30].to_i >= 12 }
  end

  mechanic(:state, 111, :part => :west_tracker) do
    auto
    spot :event => 7, :label => :ura_po_dream_tracker, :assist => true, :when => lambda { !$game_switches[250] }
  end

  mechanic(:state, 209, :part => :north_tracker) do
    auto
    spot :event => 11, :label => :ura_po_dream_tracker, :assist => true, :when => lambda { !$game_switches[249] }
  end

  mechanic(:state, 208, :part => :east_tracker) do
    auto
    spot :event => 6, :label => :ura_po_dream_tracker, :assist => true, :when => lambda { !$game_switches[248] }
  end
end
