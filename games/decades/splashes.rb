# The two credit pictures Decades fades in before its title, said from their transcription.
PokeAccess::Game.define("decades") do
  picture_texts("splash1" => "Pokémon Essentials. 2011-2023 Maruno. 2007-2010 Peter O. Based on work by Flameguru",
                "splash2" => "Pokémon Decades. A non-profit fan game by Hazy Crazy. Pokémon belongs to Nintendo, Game " \
                             "Freak, Creatures Inc, and The Pokemon Company. Please support the official games. mkxp-z. " \
                             "Roza. Based on mkxp by Ancurio et al.")
  poll_each_frame { PokeAccess::TitleScreen.intro_splash($scene) }
end
