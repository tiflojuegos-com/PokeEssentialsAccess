# Anil's event pictures that no message describes: the ending's credits, painted as text (maps 208 to 211), and the
# drawings of four scenes. The menus' and the character choice's are in event_menus.rb.
module PokeAccess
  module AnilPictures
    # Credits picture => its painted text, transcribed from the game's images (Anil ships in Spanish only).
    CREDITS = {
      "cred1" => "Música: Dan_trvlr, Cheskomusic, Asier Orozco",
      "cred2" => "Aportes gráficos: HellfireRaptor, Ezerart, Wingzart, Abelaredo, Aleh, Elena, Ebaru, Nolo, Eduar, " \
                 "DomyGames, Cattomori",
      "cred3" => "Scripts: Skyflyer, Alberto, Clara, Pira, Dpertierra, DanzanteSinMega",
      "cred4" => "Agradecimientos: HarveySpecter, Mosh, Izquierdinho, JorgeMar, Team Cháchara, antonio_rona88, " \
                 "xdiegoxv2",
      "cred5" => "Creado por EricLostie. En colaboración con Skyflyer y DPertierra",
      "cred6" => "¡Muchas gracias por jugar!",
      "cred7" => "El camino sigue y sigue",
      "pokemonz" => "Si te has quedado con ganas de más... Juega Pokémon Z"
    }
    # Scene picture => what it shows.
    SCENES = {
      "fantasmaTorre" => :anil_pic_ghost, "escena_cubone" => :anil_pic_marowak,
      "mewtwoIntro" => :anil_pic_experiment, "kantoFlashback" => :anil_pic_old_map
    }

    # Queues what a picture shows, as it comes up between two messages and two credits share the screen; a scene's only
    # while descriptions are said.
    def self.on_picture(name)
      text = CREDITS[name]
      text ||= PokeAccess::I18n.t(SCENES[name]) if SCENES[name] && PokeAccess::Verbosity.descriptions?
      PokeAccess.speak(text, false) if text
    end
  end
end

PokeAccess::Game.define("anil") do
  on_picture { |name, _args| PokeAccess::AnilPictures.on_picture(name) }
end
