# Type Icons in Battle: each battler's databox draws its types beside it (PokemonDataBox#draw_type_icons). The player's are
# said with the box's marks; a foe's are in the foes' own line (Battle.foe_info).
PokeAccess::Hooks.override(PokeAccess::Battle, :own_types, :tag => "battle_type_icons") do |mod, _original, args|
  args[0].index.to_i.even? ? mod.types_phrase(args[0]) : []
end
