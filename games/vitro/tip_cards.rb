# Vitro's copy of the Tip Cards addon (0277_Tip Cards - Settings) keeps its cards and their groups in TipModule.
PokeAccess::Game.define("vitro") do
  override("PokeAccess::TipCards", :table) { |_mod, _original, args| PokeAccess.const_at("TipModule::#{args[0]}") || {} }
end
