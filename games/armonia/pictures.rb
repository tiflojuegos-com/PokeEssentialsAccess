# Armonía's pictures: the words the credits, the logo and the pyramids' engravings are drawn with, and a line for what
# the photos, the museum's fan art and the story's pictures show, said as each comes up, or is faded in, while descriptions are said. The
# album says its photos by the same lines.
module PokeAccess
  module ArmoniaPictures
    # The words a picture paints, whatever the verbosity.
    WORDS = {
      "creditos1" => "Pokémon Armonía, Beta 3. STAFF: @PkScept, desarrollador principal. @Syapeu_Eji, guionista. @Dreowings, " \
                     "diseño de personajes y tiles. @Nolo33LP, sprites. @EzerArt_, sprites. @Sir_Bohemian, interfaces y tiles. " \
                     "@Miguel_Horo, sprites.",
      "creditos2" => "Pokémon Armonía, Beta 3. Agradecimientos: Bezier, Pablus, Adra, Bernardo, Davenn, Layko, Exio, Javigarni, " \
                     "Lekoveros, Aris, Nicamb, Kyu, Nacho, Wings, Jlauz, Alfpixel, Elena, Alberto, Floppa, Tethu17 y muchos " \
                     "más... (Leer con detalle en el documento de créditos.)",
      "creditos3" => "Pokémon Armonía. ¡Gracias por jugar!",
      "pokelogo" => "Pokémon Armonía"
    }
    # The engravings of map 34 in Unown letters, many of them worn away, and the words whole.
    ENGRAVINGS = {
      "maobra2" => ["La r_za h__ana l_ v_nera_a a c__bio d_ su p__er.", "La raza humana le veneraba a cambio de su poder."],
      "maobra3" => ["Las ali_n__s p___aron ___tra __ Custodio. _a co__cia s_ ap___ro d_ nosotros.",
                    "Las alianzas pelearon contra el Custodio. La codicia se apoderó de nosotros."],
      "maobra4" => ["_l C__t_dio re__bio a_uda d_ l__ _ua_ro b__tias y ju_t_s _ell_ron _ M__b__.",
                    "El Custodio recibió ayuda de las cuatro bestias y juntos sellaron a Maobra."]
    }
    # The photos by the file each event shows, as their number in the album.
    PHOTOS = {
      "foto_1" => 1, "foto_1chico" => 1, "foto_2" => 2, "foto_3" => 3, "foto_4" => 4, "foto_5" => 5, "foto_6" => 6,
      "fotopadwig" => 7, "fooayana" => 8, "foto_9" => 9, "foto_10b" => 10, "foto_10g" => 10, "foto_11b" => 11,
      "foto_11g" => 11, "foto_12" => 12
    }
    # The story's pictures.
    SCENES = { "fotothiago" => :arm_pic_thiago, "scannytia2" => :arm_pic_camp, "monolito" => :arm_pic_monolith,
               "flashback" => :arm_pic_flashback, "flashback2" => :arm_pic_flashback2, "llamada_ayana" => :arm_pic_call,
               "llamada_ayana_f" => :arm_pic_call, "spiritomb" => :arm_pic_spiritomb, "scepculo" => :arm_pic_muscles }
    # The museum's fan art, by number; the first two files bear a capital and the first no number.
    ART = /\Afanart(\d*)\z/

    # What a picture says as it comes up, or nil.
    def self.line(name)
      n = PokeAccess::Util.utf8(name.to_s).downcase
      return WORDS[n] if WORDS[n]
      return engraving(n) if ENGRAVINGS[n]
      return nil unless PokeAccess::Verbosity.descriptions?
      return photo(PHOTOS[n]) if PHOTOS[n]
      key = scene_key(n)
      key ? PokeAccess::I18n.t(key) : nil
    end

    # What an album photo shows, with the player by their name.
    def self.photo(number)
      PokeAccess::I18n.t("arm_photo_#{number}".to_sym, :player => ($Trainer.name rescue nil).to_s)
    end

    # The i18n key of the line of a story picture or a work of the museum, or nil.
    def self.scene_key(n)
      return SCENES[n] if SCENES[n]
      n =~ ART ? "arm_art_#{$1.empty? ? 1 : $1}".to_sym : nil
    end

    # An engraving's letters as they are left, a gap for each one lost; with the puzzle assist, the words whole.
    def self.engraving(n)
      worn, whole = ENGRAVINGS[n]
      key = PokeAccess::Puzzles.assist? ? :arm_engraving_whole : :arm_engraving
      PokeAccess::I18n.t(key, :text => PokeAccess::Puzzles.assist? ? whole : worn.tr("_", "-"))
    end

    # Whether a picture's show or move command leaves it to be seen: its opacity, the seventh of both.
    def self.seen?(args); args[6].to_i > 0; end

    # Says a picture as it comes up, once while its frames repeat it.
    def self.shown(name)
      return if name == @last
      @last = name
      t = line(name)
      PokeAccess.speak(t, false) if t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A picture taken down, or left on another map, is said again the next time.
    def self.forget; @last = nil; end
  end
end

PokeAccess::Caches.register(:armonia_pictures) { PokeAccess::ArmoniaPictures.forget }
PokeAccess::PictureCues.register do |name, args|
  PokeAccess::ArmoniaPictures.shown(name) if PokeAccess::ArmoniaPictures.seen?(args)
end
PokeAccess::Game.define("armonia") do
  after("Game_Picture", :move) do |picture, _result, args|
    faded_in = picture.opacity.to_i == 0 && PokeAccess::ArmoniaPictures.seen?(args)
    PokeAccess::ArmoniaPictures.shown(picture.name) if faded_in
  end
  after("Game_Picture", :erase) { |_picture, _result, _args| PokeAccess::ArmoniaPictures.forget }
end
