# Fire Ash and Platinum Dawn let nobody surf: no water's terrain tag is surfable, so core, whose notice of the water ahead
# is Surf's, says none. Here it is said where the rods' own check lets a line be cast, on this map: water one can fish in,
# the player's tile open toward it.
PokeAccess::Game.define("fireash_common") do
  override("PokeAccess::Surfaces", :water_ahead_kind) do |_mod, original, args|
    x, y = args
    player = $game_player
    original.call || (PokeAccess::World::Terrain.flag?(x, y, :can_fish) &&
                      PokeAccess::World::Probe.open?(player.x, player.y, player.direction) ? :water : nil)
  end
end
