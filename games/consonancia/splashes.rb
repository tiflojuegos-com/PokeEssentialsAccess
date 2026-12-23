# Consonancia's title: Cinematic OP's Scene_Intro#main, loaded over Luka's animated title's, fades in two credit
# pictures, said from their transcription, plays the intro video and then builds the animated title, whose prompt
# plugins/modular_title.rb says. The video (Graphics.play_movie, Cinematic OP's one call) is announced as it starts. The
# pictures events put up with an empty message over them, the new game's controls first, are said from their transcription.
module PokeAccess
  module ConsonanciaSplashes
    # Queues, as the intro video starts, that one plays and, when it can be skipped, the keys that skip it (mkxp-z
    # takes the confirm and cancel buttons) while hints are said.
    def self.video(args)
      line = PokeAccess::I18n.t(:cons_intro_video)
      if args[2]
        keys = PokeAccess::I18n.t(:cons_intro_video_skip, :ok => PokeAccess::KeyHints.key(:c, "C"),
                                  :back => PokeAccess::KeyHints.key(:b, "X"))
        line = PokeAccess::Verbosity.with_hint(line, keys)
      end
      PokeAccess.speak(line, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("consonancia") do
  picture_texts("splash1" => "Pokémon Essentials. 2011-2023 Maruno. 2007-2010 Peter O. Based on work by Flameguru",
                "splash2" => "LA BASE DE SKY. Creada por Skyflyer y DPertierra. mkxp-z. Roza. " \
                             "Based on mkxp by Ancurio et al.")
  # The controls picture the new game's intro (map 74) shows first, over an empty message: each key and what it does.
  picture_texts("Controles" => "↑ ↓ ← →: Usadas para mover al personaje por la pantalla. También usadas para el " \
                               "desplazamiento entre menús del juego. Z: Permite correr al jugador. También usada para " \
                               "reorganizar los objetos de mochila. X: Sirve para abrir y cerrar el menú, cancelar una " \
                               "selección y omitir textos en cámara rápida. C: Usado para confirmar una selección, " \
                               "activar o hablar con personajes. D: Permite usar uno o varios objetos claves que hayan " \
                               "sido asignados previamente. Alt: Habilita el turbo a x2, pulsarlo otra vez lo habilita " \
                               "a x3. Volverlo a pulsar lo desactiva.")
  # The National Pokedex's diploma (map 80) and the researcher's notes on the Unown (map 386).
  picture_texts("Diploma" => "Este documento certifica que has completado con éxito tu Pokédex Nacional. MARGARITA",
                "Alfabeto Unown" => :cons_unown_notes)
  poll_each_frame { PokeAccess::TitleScreen.intro_splash($scene) }
end

PokeAccess::Hooks.wrap_singleton("Graphics", :play_movie, "game_consonancia_video", :before) do |args, _r|
  PokeAccess::ConsonanciaSplashes.video(args)
end
