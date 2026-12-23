# The Elite Battle System's scene as its copies paint it alike (Uranium, Sevii, Beyond DX, Xenoverse): the ability strip
# (showAbilityMessage).
PokeAccess::Hooks.after_hook("PokeBattle_Scene", :showAbilityMessage, :optional => true,
                             :hook_container => true) do |_s, _r, args|
  PokeAccess::BattleScene.hold_strip(args[0])
end
