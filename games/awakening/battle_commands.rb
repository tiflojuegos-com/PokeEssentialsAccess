# Awakening's battle commands: buttons cut from one of two pictures, by switch 302 (CommandMenuButtons, 0098
# PokeBattle_Scene), whose words are not all the menu's: "Inventario" is painted as "Objetos", or as "Bolsa" on the
# second, and the "Llamar" of every trainer battle as "Huir".
module PokeAccess
  module AwakeningCommands
    ALTERED = 302

    # The key of the word painted for a command's text, or nil where the button says that text.
    def self.key_for(text)
      return :bt_cmd_run if text == "Llamar"
      return nil unless text == "Inventario"
      $game_switches[ALTERED] ? :rem_menu_bag : :rel_radial_bag
    end
  end
end

PokeAccess::Game.define("awakening") do
  override("PokeAccess::Battle", :painted_command) do |_mod, original, args|
    key = PokeAccess::AwakeningCommands.key_for(args[0])
    key ? PokeAccess::I18n.t(key) : original.call
  end
end
