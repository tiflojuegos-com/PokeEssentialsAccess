# Revival's text cards, event pictures whose text nothing else says: the chapter cards (CAPITULO*, one picture per
# language), the title drop's credit and logo, the wanted posters, the card of each new region the camera flies over,
# a line two characters answer at once, the sealed report's stamp and prices, the unstoppable Pokemon's defeat banner
# (its two halves shown together, said as the second comes up), each said from its transcription as it shows; the maps
# of the cutscenes, whose heading is said once while a hand blinks on them; the two trainers the end of the first
# chapter has the player choose from; the pictures an event holds until the action key, each with that key; and the
# banner a character joins the party or takes control with, said with the card of that character's name shown under it.
module PokeAccess
  module RevivalCards
    # What each banner paints, by picture.
    BANNERS = { "Seunealgrupo" => "Se une al grupo", "Seunealgrupo_en" => "Joins the party",
                "Tomaelcontrol" => "Toma el control", "Tomaelcontrol_en" => "Takes control" }

    # What each name card the events show paints, by picture.
    NAMES = { "NombreCira" => "Cira", "NombreGalg" => "Galg Kir", "NombreGawain" => "Gawain",
              "NombreMilenka" => "Milenka", "NombreNullin" => "Nullin", "NombrePikachu" => "Pikachu",
              "NombrePorygon" => "Porygon", "NombrePupitar" => "Pupitar", "NombreRufio" => "Rufio",
              "NombreSamurott" => "Samurott", "NombreSirfetchd" => "Sirfetch'd", "NombreTunia" => "Tunia",
              "NombreVezo" => "Vezo" }

    # The banner on screen with a name card, which the events show first on a slot of its own; nil when none is.
    def self.banner
      pics = ($game_screen.pictures rescue nil)
      return nil unless pics
      (1..50).each do |i|
        t = BANNERS[(pics[i].name rescue nil).to_s]
        return t if t
      end
      nil
    end

    # The heading each cutscene map paints, by the start of its pictures' names.
    MAPS = [[/\Amapacinematicagalar/, "Galran Sur"], [/\Amapacinematicahispera/, "Reino de Híspera - Provincia de Paldea"],
            [/\Amapacinematica/, "Imperio de Kurev - Provincia de Teselia"]]

    # The pictures an event holds up until the action key.
    HELD = %w[wantedofi wantedofix1 wantedrufio dialogodualciratunia1 dialogodualciratunia1en consejotensei escenafincap1]
    # The choice of trainer, lit in one picture each: left the girl, right the boy.
    CHOICE = { "introSelec0" => :rv_choice_open, "introSelec1" => :ap_girl, "introSelec2" => :ap_boy }

    # Says what a picture's own text (picture_texts) leaves out: a name card after the banner over it, at once; the key
    # a held picture waits for, queued; and a map's heading, queued, as the first of its pictures shows on this map.
    def self.shown(picture)
      who = NAMES[picture.to_s]
      return PokeAccess.speak(PokeAccess.sentences([banner, who]), true) if who
      return choice(picture.to_s) if CHOICE[picture.to_s]
      if HELD.include?(picture.to_s)
        PokeAccess.speak(PokeAccess::TitleScreen.hint, false) if PokeAccess::Verbosity.hints?
        return
      end
      heading = (MAPS.find { |re, _t| picture.to_s =~ re } || [])[1]
      return if heading.nil? || @heading == [heading, $game_map.map_id]
      @heading = [heading, $game_map.map_id]
      PokeAccess.speak(heading, false)
    end

    # Says the choice of trainer as it opens, queued, and the one lit each time it changes: the event shows its picture
    # again on every frame its key is held.
    def self.choice(picture)
      return if @choice == [picture, $game_map.map_id]
      @choice = [picture, $game_map.map_id]
      PokeAccess.speak(PokeAccess::I18n.t(CHOICE[picture]), picture != "introSelec0")
    end
  end
end

PokeAccess::Game.define("revival") do
  picture_texts("CAPITULO01" => "Capítulo 1. DEJA VU", "CAPITULO01fin" => "Capítulo 1. DEJA VU",
                "CAPITULO01en" => "Chapter 1. DEJA VU", "CAPITULO01finen" => "Chapter 1. DEJA VU",
                "CAPITULO02" => "Capítulo 2. ENCRUCIJADA", "CAPITULO02fin" => "Capítulo 2. ENCRUCIJADA",
                "CAPITULO02en" => "Chapter 2. CROSSROADS", "CAPITULO02finen" => "Chapter 2. CROSSROADS",
                "CAPITULO03" => "Capítulo 3. EL MISERABLE", "CAPITULO03fin" => "Capítulo 3. EL MISERABLE",
                "CAPITULO03en" => "Chapter 3. THE MISERABLE", "CAPITULO03finen" => "Chapter 3. THE MISERABLE",
                "tituloreinicioa" => "Basado en los juegos de The Pokémon Company. SQUARE ENIX",
                "titulo reinicio" => "Pokémon Revival",
                "nuevazona2" => "Llanuras Teseladas", "nuevazona22" => "Unovan Prairies",
                "nuevazona3" => "Llano Ámbar", "nuevazona32" => "Amber Plains",
                "nuevazona4" => "Nocheterna Híspera", "nuevazona42" => "Hisperan Evernight",
                "nuevazona5" => "Trigal Paldeano", "nuevazona52" => "Paldean Wheat Fields",
                "nuevazona6" => "Área Zero", "nuevazona62" => "Area Zero",
                "nuevazona7" => "Costas de la Corona", "nuevazona72" => "Crown Shore",
                "nuevazona8" => "Prado Artúrico", "nuevazona82" => "Arthuric Plains",
                "misiontexto000" => "Misión principal. POKÉMON REINICIO",
                "dialogodualciratunia1" => "Tunia: Sí. Cira: No.", "dialogodualciratunia1en" => "Tunia: Yes. Cira: No.",
                "consejotensei" => :rv_pic_council, "escenafincap1" => :rv_pic_farewell,
                "tutorialnectar1" => "TOP SECRET", "tutorialnectar2" => "WANTED. 2.000.000₽",
                "tutorialnectar3" => "WANTED. 1.000.000₽", "tutorialnectar5" => "WANTED. 150.000₽",
                "victoriapokemon2" => "POKÉMON IMPARABLE. ¡DERROTADO!",
                "wantedofix1" => "WANTED. Kurev Ranger Dppt.",
                "wantedofi" => "WANTED. Kurev Ranger Dppt. Documento reservado para agentes de Kurev y la Guardia " \
                               "real. Cira Stratford (19), mercenaria, hurto. Petunia Tyson (26), alta traición y " \
                               "hurto de Pokémon. Los sujetos deben ser capturados cuanto antes e indemnes para ser " \
                               "entregados al cuerpo de Pokémon Ranger en Kurev. Campeón de Kurev. Galg Kir",
                "wantedrufio" => "WANTED. 1.000.000₽. Renault Thatch a.k.a. Rufio. DEAD OR ALIVE. Líder del Equipo " \
                                 "Sigma. Hurto de Pokémon, vandalismo, rebelión, pillaje, agresión y evasión fiscal.")
  on_picture { |picture, _args| PokeAccess::RevivalCards.shown(picture) }
end
