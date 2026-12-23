# Pokemon Z's battle box (208_Tipos Pokemon) draws the battler's types where a status condition would go, while it has none;
# a foe's are in the foes' own line (Battle.foe_info).
PokeAccess::Game.define("pokemon_z") do
  override("PokeAccess::Battle", :own_types) do |mod, _original, args|
    args[0].index.to_i.even? && args[0].status == 0 ? mod.types_phrase(args[0]) : []
  end
end
