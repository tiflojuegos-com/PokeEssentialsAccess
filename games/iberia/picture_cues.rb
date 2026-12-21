# Iberia's pictures: the title's splash image, and the event pictures that paint text or show what no message beside
# them says. The intro's controls and warning (Map001) and the ending's credits (Map242) go by on timed waits, one after
# another with no key between, and a place's card comes as its map's name is said, so each is queued after what is
# being said. Pictures their message already tells (portraits, medals, the Academia's paintings, the museum's story, the
# gender and mode choices) and the cave's torchlight stay unsaid.
PokeAccess::Game.define("iberia") do
  picture_texts(
    "intro1" => "Pokémon Iberia by Eric Lostie. Pokémon Essentials: 2011-2014 Maruno, 2007-2010 Peter O. Based on work by Flameguru. Title Screen by Luka S.J."
  )
end

module PokeAccess
  module IberiaPictures
    # Pictures that paint text, transcribed (Iberia ships in Spanish only).
    PAINTED = {
      "helpbg" => "Controles: X: Interactuar, Menú. C: Interactuar, Correr. Z: Atrás. Alt: Acelerar el juego.",
      "aviso" => "AVISO: El humor de Pokemon Iberia puede herir sensibilidades.",
      "cred1" => "Val de la casa de XRZ. @movmariovalle. @AsierP16",
      "cred2" => "@_magan_. @Pokelegendario8",
      "cred3" => "Lurku (@soloks). Rockefowler (@spyr0w)",
      "cred4" => "Mr.Almagrís (grafista y dibujante). AlexR. Abistral",
      "cred5" => "Barociraptor (Pokédex Iberia). EricLostie",
      "cred6" => "¡Gracias por jugar! Las aventuras por Iberia continuarán.",
      "cred7" => "Fernández. @RaulGR11",
      "cred8" => "Kevin. Pepe Vega"
    }

    # Pictures with no text of their own, by the key of their description: a place's card on entering its map, the
    # professor's regional Pokemon, the starters, the forecast, the three masters of the Logia, the cathedral, the Ecce
    # Homo, Sofia's photo, and the first frame of Entei's and Kyogre's animations.
    DESCRIBED = {
      "iaeropuerto" => :ib_pic_airport, "ialhambra" => :ib_pic_alhambra, "ialtamira" => :ib_pic_altamira,
      "iamboto" => :ib_pic_amboto, "icabarceno" => :ib_pic_cabarceno, "icañon" => :ib_pic_canyon,
      "idoñana" => :ib_pic_donana, "ioceanografic" => :ib_pic_oceanografic, "ipalmeral" => :ib_pic_palmeral,
      "ipinares" => :ib_pic_pinares, "iribeira" => :ib_pic_ribeira, "isierra" => :ib_pic_sierra,
      "itabernas" => :ib_pic_tabernas, "prof2" => :ib_pic_prof2, "quisquite" => :ib_pic_quisquite,
      "polekin" => :ib_pic_polekin, "lugnis" => :ib_pic_lugnis, "tiempo" => :ib_pic_forecast,
      "logiopng1" => :ib_pic_mens, "logiopng3" => :ib_pic_anima, "logiopng2" => :ib_pic_corpore,
      "catedral" => :ib_pic_cathedral, "eccehomo" => :ib_pic_ecce_homo, "selfie" => :ib_pic_selfie,
      "e1" => :ib_pic_entei, "k1" => :ib_pic_kyogre
    }

    # A picture's line: its transcription or its description, nil for one left unsaid.
    def self.text_for(name)
      key = DESCRIBED[name]
      PAINTED[name] || (key ? PokeAccess::I18n.t(key) : nil)
    end

    # Queues a picture's line as it is shown.
    def self.on_picture(name)
      t = text_for(PokeAccess::Util.utf8(name.to_s))
      PokeAccess.speak(t, false) if t
    end
  end
end

PokeAccess::Game.define("iberia") do
  on_picture { |name, _args| PokeAccess::IberiaPictures.on_picture(name) }
end
