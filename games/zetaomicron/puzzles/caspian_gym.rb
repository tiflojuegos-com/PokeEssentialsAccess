# Caspian Gym: the same hall on four maps, one per lava level. A switch drawn on the floor, stepped on, drains the lava a
# step and moves the player onto the next map on the same tile: map 287 (full) by event 9, 286 by event 6 and 288 by
# event 5, into 285, drained, where Miranda waits.
PokeAccess::Game.define("zetaomicron") do
  [[287, 9], [286, 6], [288, 5]].each do |map, switch|
    mechanic(:state, map) do
      auto
      name switch, :zo_caspian_switch
    end
  end
end
