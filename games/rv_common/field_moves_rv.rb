# The engine's field moves refuse while the story forbids them: Reborn's and Rejuvenation's HiddenMoves.rb check the
# NotPlayerCharacter switch first (the player plays someone else), and the three games' Surf the Cant_Surf one.
# Desolation has no NotPlayerCharacter, which its Game_Switches reads as off.
PokeAccess::Hooks.override("PokeAccess::FieldMoves", :can?, :tag => "rv_common") do |_mod, original, args|
  away = ($game_switches[:NotPlayerCharacter] rescue false)
  dry = args[0] == :SURF && ($game_switches[:Cant_Surf] rescue false)
  away || dry ? false : original.call
end

# Reborn's and Rejuvenation's Surf asks the surfer's whole step (pbIsFacingTileSurfPassable); Desolation's asks the shore
# for nobody in particular, as core has it.
PokeAccess::Hooks.override("PokeAccess::World::Probe", :surfs_from?, :tag => "rv_common") do |mod, original, args|
  Object.private_method_defined?(:pbIsFacingTileSurfPassable) ? mod.surfs_across?(*args) : original.call
end
