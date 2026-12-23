# Royal's scene pictures, by what they show: the messages over them speak of something else. The Krabby painting has a
# message that describes it, and the medal case and the fireworks only follow what was just said.
module PokeAccess
  module RoyalPictures
    # Picture => its words or its key; the three drawings of the Galar legend come up at once, told with the first.
    SCENES = {
      "InicioVideo" => :royal_pic_stream, "Titulo" => "Pokémon Royal", "Leyenda Galar 1" => :royal_pic_legend,
      "Buscanodos" => :royal_pic_finder, "CamaraHeptagonal" => :royal_pic_chamber, "Wailordgible" => :royal_pic_blimp
    }

    # Queues what a picture shows as it comes up: its painted words, or its description while descriptions are said.
    def self.on_picture(name)
      words = SCENES[name]
      words = PokeAccess::Verbosity.descriptions? ? PokeAccess::I18n.t(words) : nil if words.is_a?(Symbol)
      PokeAccess.speak(words, false) if words
    end
  end
end

PokeAccess::Game.define("royal") do
  on_picture { |name, _args| PokeAccess::RoyalPictures.on_picture(name) }
end
