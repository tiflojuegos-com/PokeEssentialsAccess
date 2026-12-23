# The language list of Lin's Language Option, whose command window the generic reader says: the title it paints over it.
PokeAccess::Game.define("royal_common") do
  before("LanguageOption_Scene", :update, :optional => true) { |scene, _a| PokeAccess::ScreenTitle.say(scene, "title") }
end
