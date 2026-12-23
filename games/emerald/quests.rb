# Emerald's quest journal paints every quest it lists in the same blue, which tells none from another: it goes unsaid.
PokeAccess::Game.define("emerald") do
  override("PokeAccess::QuestUI", :color_mark) { |_mod, _original, _args| nil }
end
