# The Atom Ball that blinks in the corner as the game saves by itself (AutosaveIndicator, the Autosave option): said
# queued, as it comes with the name of the place just entered.
PokeAccess::Game.define("uranium") do
  after("AutosaveIndicator", :initialize) do |_i, _r, _a|
    PokeAccess.speak(PokeAccess::I18n.t(:ura_autosave), false)
  end
end
