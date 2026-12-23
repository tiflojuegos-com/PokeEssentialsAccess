# Keishou's pause menu draws no state icon in its party panel; an empty HP bar is all it shows of a fainted member.
PokeAccess::Game.define("keishou") do
  override("PokeAccess::Party", :menu_state) { |_mod, original, args| args[0].hp.to_i > 0 ? nil : original.call }
end
