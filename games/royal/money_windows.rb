# Royal's farm upgrades (005_Base_PC y mejoras: one window for each upgrade the menu opens) and its Rotomi, which sells
# the gacha's tickets (openGacha): each builds and repaints a money window of its own, watched while it runs.
PokeAccess::Game.define("royal") do
  %w[menu_mejoras_granja_casa menu_mejoras_granja_exterior openGacha].each do |fn|
    kernel(fn, :around) { |_args, nxt| PokeAccess::MoneyWindow.watch { nxt.call } }
  end
end
