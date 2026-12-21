module PokeAccess
  # Beyond DX's ghost battles (0188_LavenderGhostBattle.rb): on the maps of GHOSTMAPS (334, the Far Future) every foe
  # is drawn as the same ghost with its level painted "???" (NextGenDataBox#refresh), and a wild one is named "Ghost"
  # with no sex. The foe is said by that name with its level unknown and without the types that would tell its
  # species; the shiny mark stays, as the box still paints a shiny's name in gold.
  module BeyondGhostBattle
    # True for a foe while the game's ghost encounters are on.
    def self.hidden?(b)
      return false unless (b.index.odd? rescue false)
      Object.private_method_defined?(:isGhostEncountersActive?) && isGhostEncountersActive? ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  override("PokeAccess::Battle", :shown_level) do |_mod, original, args|
    PokeAccess::BeyondGhostBattle.hidden?(args[0]) ? PokeAccess::I18n.t(:bt_level_unknown) : original.call
  end
  override("PokeAccess::Battle", :shown_types) do |_mod, original, args|
    PokeAccess::BeyondGhostBattle.hidden?(args[0]) ? [] : original.call
  end
end
