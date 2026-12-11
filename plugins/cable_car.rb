# Zaffre's RSE Cable Car Scene (CableCarScene), as Emerald, Nightmare, Rejuvenation and Sevii ship it: the ride up or down
# a mountain, pictures with no text, all of it run inside initialize(going_up, map_id, map_x, map_y, direction, weather)
# before the transfer. Said briefly, queued, as it starts.
PokeAccess::Hooks.before_hook("CableCarScene", :initialize, :optional => true) do |_scene, args|
  PokeAccess.speak(PokeAccess::I18n.t(args[0] ? :cablecar_up : :cablecar_down), false)
end
