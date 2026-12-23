# The two credit pictures Revival fades in before its title, said from their transcription.
PokeAccess::Game.define("revival") do
  picture_texts("splash1" => "Pokémon Revival. Creado por Rors. LA BASE DE SKY. Creada por Skyflyer y DPertierra",
                "splash2" => "Pokémon Essentials. 2011-2023 Maruno. 2007-2010 Peter O. Based on work by Flameguru. " \
                             "mkxp-z. Roza. Based on mkxp by Ancurio et al.")
  poll_each_frame { PokeAccess::TitleScreen.intro_splash($scene) }
end
