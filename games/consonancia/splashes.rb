# Consonancia's title: Cinematic OP's Scene_Intro#main, loaded over Luka's animated title's, fades in two credit
# pictures, splash1 and splash2 (IntroEventScene::SPLASH_IMAGES), plays the intro video and then builds the animated
# title, whose prompt plugins/modular_title.rb says. The pictures' text is said from transcriptions, queued, once per
# Scene_Intro while its title is not built: the toolkit loads on the first frame of those pictures, so no hook on them
# would run then. The video (Graphics.play_movie, Cinematic OP's one call) is announced as it starts. The new game's
# intro opens on a picture of the controls, said from its transcription when shown.
module PokeAccess
  module ConsonanciaSplashes
    # Says the credit pictures' text once for a Scene_Intro whose title screen is not up yet.
    def self.intro(scene)
      return unless defined?(::Scene_Intro) && scene.is_a?(::Scene_Intro)
      return if PokeAccess.ivar(scene, :@access_cons_splash) || PokeAccess.ivar(scene, :@screen)
      scene.instance_variable_set(:@access_cons_splash, true)
      PokeAccess::TitleScreen.splash(PokeAccess.const_at("IntroEventScene::SPLASH_IMAGES"))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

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
  poll_each_frame { PokeAccess::ConsonanciaSplashes.intro($scene) }
end

PokeAccess::Hooks.wrap_singleton("Graphics", :play_movie, "game_consonancia_video", :before) do |args, _r|
  PokeAccess::ConsonanciaSplashes.video(args)
end
