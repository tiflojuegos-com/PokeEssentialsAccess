# The language icon over the load screen's Continue (MultiSaves.rb), which up reaches from it and only its colour shows:
# said as it is chosen, and the row again as down goes back to it, since the list's cursor never moved.
module PokeAccess
  module IFLoadLanguage
    def self.chosen
      PokeAccess.speak(PokeAccess::I18n.t(:if_load_language), true)
    end

    # Has the list say its row again once the icon is left for it.
    def self.left(scene)
      return if PokeAccess.ivar(scene, :@language_option_selected)
      win = PokeAccess.sprite(scene, "cmdwindow")
      PokeAccess::Cursor.reset(win, :cmd_focus) if win
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  after("PokemonLoad_Scene", :pbEnterLanguageOption, :optional => true) { |_s, _r, _a| PokeAccess::IFLoadLanguage.chosen }
  after("PokemonLoad_Scene", :pbUpdateLanguageOption, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::IFLoadLanguage.left(scene)
  end
end
