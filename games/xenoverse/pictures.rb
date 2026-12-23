# What Xenoverse writes only in its pictures (Graphics/Pictures), as each is written, whatever language the game is in: the
# cards that open each part of the tale told as a song (maps 661 to 677), the wanted posters of the Purgatory (map 193, the
# last of them by the game's language), the game's logo (maps 36 and 399) and the name of the ninja's island, drawn once in
# each language (map 564). And the picture an item is shown off with until a key is pressed (show_MLG_Item, 0199_MLG_Items),
# with no word unless it is given the item's name for a message.
module PokeAccess
  module XenoversePictures
    # What the pictures of items show, by file.
    ITEMS = { "wes" => :xenoverse_pic_wes }

    # Says what an item's picture shows, while descriptions are said, and the key it waits for.
    # param name the item's name, which the game says in a message of its own, or nil
    def self.item(file, name)
      return if name
      PokeAccess.speak(PokeAccess::I18n.t(ITEMS[file]), false) if ITEMS[file] && PokeAccess::Verbosity.descriptions?
      PokeAccess.speak(PokeAccess::TitleScreen.hint, false) if PokeAccess::Verbosity.hints?
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  picture_texts(
    "introduzione" => "Introduzione", "Strofa" => "Strofa", "Ritornello" => "Ritornello", "Ponte" => "Ponte",
    "Interludio" => "Interludio", "Special" => "Special", "Finale" => "Finale",
    "Isabellepos" => "WANTED. Dead or alive. Isabelle Nostenfer. 60.000$",
    "Rospos" => "WANTED. Dead or alive. Rod Aruka. 50.000$",
    "charlespos" => "WANTED. Dead or alive. Charles Fire. 80.000$",
    "negargpos" => "WANTED. Dead or alive. Negarg Moor. 100.000$",
    "gunthermoos" => "WANTED. Dead or alive. Gunther Moor. 100.000$",
    "intro1" => "Xenoverse. Per Aspera Ad Astra", "fine" => "Xenoverse. Per Aspera Ad Astra",
    "furiagreninja" => "Isola Shinobi", "furiagreninjaeng" => "Shinobi Island"
  )
  kernel("show_MLG_Item", :before) { |args, _r| PokeAccess::XenoversePictures.item(args[0], args[1]) }
end
