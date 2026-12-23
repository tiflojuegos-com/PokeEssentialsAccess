# Tectonic's player passability reads the map's tiles, tileset and events, the bridge, surf and bike state, and three
# things an event can change: the Surfboard and the Climbing Gear in the bag and a carried dragon flame, which block
# water (playerCanSurf?). Those join the mode the answers are kept under, so an event's end keeps the rest. While the
# mod asks, playerCanSurf? answers without the message it shows a player who tries to surf with a flame
# (TectonicFieldMoves.surf?). Water it opens on foot is swum from the first step (Surfing.rb's onStepTakenFieldMovement).
PokeAccess::Game.define("tectonic") do
  PokeAccess::World::Probe.mode_reader do
    bag = $PokemonBag
    [(bag.pbHasItem?(:SURFBOARD) rescue false), (bag.pbHasItem?(:CLIMBINGGEAR) rescue false),
     (($PokemonGlobal.dragonFlamesCount.to_i > 0) rescue false)]
  end
  plain_passability
  PokeAccess::Routes::Moves.steps_surf!

  kernel("playerCanSurf?", :around) do |_args, nxt|
    if PokeAccess::World::Probe.quiet?
      PokeAccess::TectonicFieldMoves.surf?
    else
      nxt.call
    end
  end
end
