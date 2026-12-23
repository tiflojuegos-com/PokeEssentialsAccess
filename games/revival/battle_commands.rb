# Revival's battle commands, buttons cut from one picture per language (UI/Battle/cursor_command, _en) with words of its
# own: the bag's is «BOLSA». Each is said by the word its row of the picture paints.
module PokeAccess
  module RevivalCommands
    # The words of the picture's rows, by the game's language; rows 5 to 8, the Safari Zone's, have none finished.
    WORDS = { :es => { 0 => "Luchar", 1 => "Pokémon", 2 => "Bolsa", 3 => "Huir", 4 => "Llamar", 9 => "Cancelar",
                       10 => "Animar", 11 => "Lanzar" },
              :en => { 0 => "Fight", 1 => "Pokémon", 2 => "Bag", 3 => "Run", 4 => "Call", 9 => "Cancel",
                       10 => "Animar", 11 => "Lanzar" } }

    # The word on a command menu's lit button (MODES holds each mode's rows), or nil for a row with none.
    def self.word(menu)
      row = (menu.class::MODES[menu.mode] || [])[menu.index]
      WORDS[PokeAccess::RevivalLang.english? ? :en : :es][row]
    end
  end
end

PokeAccess::Game.define("revival") do
  override("PokeAccess::BattleScene", :command_label) do |_scene, original, args|
    PokeAccess::RevivalCommands.word(args[0]) || original.call
  end
end
