# What Vitro writes only in its pictures (Graphics/Pictures), as each is written: the team, the tool behind the game and its
# logo, which the opening shows (common event 5, map 1), each Kimono Girl's name as she takes the stage of the Dance Theatre
# (map 145) and the closing card (map 150). They are said queued, since the warning before the opening and the theatre's lines
# go on by themselves; none is in picture_texts, as most slide or fade away unerased and would hold the locator.
module PokeAccess
  module VitroPictures
    # Each picture's words, by the game's language where it draws another for one (pbResolveBitmap, 0215_Idioma Selector).
    CARDS = {
      "intro1" => "Team Beyond. ClaraDragon, Horo, Kid, Angeleiro, Gio, StevenMix",
      "intrologo" => { :es => "Creado en: Essentials BES", :fr => "Crée sous : Essentials BES" },
      "title" => "Pokémon GS Vitro",
      "Kimono1" => "Tamao", "Kimono2" => "Sakura", "Kimono3" => "Satsuki", "Kimono4" => "Komomo", "Kimono5" => "Umeko",
      "theend" => { :es => "The End", :fr => "Fin" }
    }

    # Says the words of a picture an event shows.
    def self.shown(name)
      card = CARDS[name.to_s]
      PokeAccess.speak(PokeAccess::GameLang.pick(card, :es), false) if card
    end
  end
end

PokeAccess::Game.define("vitro") do
  on_picture { |name, _args| PokeAccess::VitroPictures.shown(name) }
end
