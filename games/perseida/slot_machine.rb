# Perseida's slot machine lays the "Casino HGSS" sheet over the stock reels: each symbol, and the prize table made of them,
# is said as that sheet draws it.
PokeAccess::Game.define("perseida") do
  override("PokeAccess::Minigames", :slot_symbol) do |mod, original, args|
    mod.slot_symbol_hgss(args[0]) || original.call
  end
end
