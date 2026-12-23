# Perseida's Pokedex entry (pbChangeToDexEntry, 0141_PScreen_Pokedex) draws a species' types once it is seen, caught or not.
PokeAccess::Game.define("perseida") do
  override("PokeAccess::DexEntry", :gen6_types) do |_mod, original, args|
    args[2] = true
    original.call
  end
end
