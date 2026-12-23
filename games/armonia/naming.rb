# Armonía's events by what a sighted player sees. Its maps' editor names are often a copied event's, a joke or a note
# ("Mart", "pepe", "evento", "Home door"), its cast stands on sheets of their own, and the things its sheets draw come
# without a name: the cast is said by the name the game gives them, Nytia's staff by their class, a Pokémon by its
# species, a thing by what it is, and what the map's tiles draw by what its text says. A bin, a vase or a bare spot that
# holds an item says which one with the puzzle assist alone.
module PokeAccess
  module ArmoniaNaming
    # The cast by sheet, less its number and case (sheet_key), or by the whole sheet.
    CAST = {
      "aaburkea" => "Burkea", "heimow" => "Heim", "hegel" => "Hegel", "leila ow" => "Leila", "ow_ayana" => "Ayana",
      "aahermana" => "April", "lideragua" => "Anne", "aaliderfueguito" => "Kenia", "aaliderhielito" => "Daren",
      "atwee" => "Twee", "aeen" => "Een", "ow_drei" => "Drei", "past_elon" => "Elus", "elus" => "Elus",
      "lolihada" => "Fae", "ow_prenaita" => "Minerva", "ow_floren" => "Florent", "owfloren" => "Florent",
      "ow_morgan" => "Morgan", "ow_thorn" => "Thorn", "ow_eneti" => "Eneti", "ow_aris" => "Aris",
      "ow_constella" => "Constella", "prisa" => "Prisa", "thiago" => "Thiago", "lluna" => "Lluna",
      "pingopiramide" => "Jedmed", "bw (47_1)" => "Charles", "maryheim" => "Burkea, Heim"
    }
    # Those of the cast who stand on the map before the game says who they are, by map and event.
    UNMET = { 13 => [24], 18 => [44], 66 => [47], 84 => [20], 95 => [2],
              101 => [71], 104 => [14], 125 => [33, 34], 154 => [12], 173 => [14], 189 => [2, 4], 208 => [4, 10] }
    # The scenes that name a map's strangers, by map: the event and the self switch each one leaves on as it ends, or the
    # game switch it turns on. The save keeps them, so whom the player has met is known after a load.
    NAMED_BY = { 13 => [23, "A"], 18 => [43, "A"], 60 => [10, "A"], 66 => [52, "A"], 84 => [21, "A"], 94 => [28, "A"], 95 => 62,
                 100 => [7, "A"], 101 => [70, "A"], 104 => [15, "A"], 125 => [35, "A"], 128 => [5, "B"], 154 => [15, "A"],
                 173 => [14, "A"], 189 => [9, "B"], 208 => [4, "A"] }
    # Pokémon drawn on a sheet that bears no species number.
    SPECIES = { "aaowmandi" => :MANDIBUZZ, "animacionpigargo" => :BRAVIARY, "aaflarejero" => :FLAREJERO,
                "aafeestorm" => :FEESTORM, "cocodrilon2" => :CROCOUFLAGE, "143_blanco" => :KIWONO, "143_rosa" => :KIWONO }
    # Things by the sheet that draws them.
    THINGS = {
      "aacocheburkea" => :arm_n_jeep, "caravanaprofe" => :arm_n_caravan, "antorcha" => :arm_n_torch,
      "antorchaelus" => :arm_n_violet_torch, "velitas" => :arm_n_candles, "bw157" => :arm_n_web, "bw165" => :arm_n_branches,
      "bw156" => :arm_n_rock, "piedras" => :arm_n_rock, "bw166" => :loc_sign_tv, "ow_jefesentao" => :arm_n_boss_chair,
      "ow_jefesilla" => :arm_n_empty_chair, "puertaelus" => :arm_n_planks, "ventilador" => :arm_n_fan, "aaagua" => :arm_n_water,
      "aafuente" => :arm_n_fountain, "fuente" => :arm_n_fountain, "aacocodrilos" => :arm_n_water_arc,
      "aamultitud" => :arm_n_crowd, "aanubes" => :arm_n_cloud, "aasombra" => :arm_n_shadow, "sombraoverworlds" => :arm_n_shadow,
      "aatronco" => :arm_n_trunk, "aelefanton" => :arm_n_mound, "aelefantonagua" => :arm_n_islet, "animacionfuego" => :arm_n_fire,
      "ballnytia" => :arm_n_sphere, "carteles" => :arm_n_advert, "cartelespokecenter" => :arm_n_advert,
      "centroneon" => :arm_n_neon, "neones" => :arm_n_neon, "cocodrilon" => :arm_n_bump, "cofre" => :loc_chest,
      "electricidadnytia" => :arm_n_sparks, "escalerasabajo" => :arm_n_escalator_down, "escalerasarriba" => :arm_n_escalator_up,
      "fotos" => :arm_n_photo_spot, "gota" => :arm_n_drop, "graciamegded" => :arm_origen_statue, "natutotem" => :arm_n_totem,
      "nieveestatua" => :arm_n_snow_statue, "pantalla_nytia" => :arm_n_screen, "pilar desierto" => :arm_n_pillar,
      "pingateletrum" => :arm_n_cracked_rock, "protasdurmiendo" => :arm_n_bed, "puertaascensoranim" => :arm_n_lift,
      "puertateleferico" => :arm_n_cable_car_door, "sarcofago" => :arm_n_sarcophagus, "termitero" => :arm_n_termite_mound,
      "trampolin" => :arm_racine_trampoline, "puertascripta" => :arm_ordelen_door, "aacortina" => :arm_ferese_curtain
    }
    # The rows of a sheet that draw another thing than the rest of it, by the sheet and the direction that shows them.
    ROWS = { ["velitas", 8] => :arm_n_rock }
    # A door's sheet, on the page that holds it open.
    DOOR_SHEET = /\A(?:doors?(?:_center)?|puerta(?:ciudadcp|campeona|oculta|nytia))\z/
    # People whose sheet shows what they are where their editor name does not.
    PEOPLE = { "overgranjero" => :arm_n_farmer, "aatiotumbado" => :arm_n_lying_man, "actor" => :arm_n_costumed_actor,
               "bw (138)" => :arm_n_actor, "bw065" => :arm_n_police, "poliambulancia" => :arm_n_stretcher }
    # The sheets of Nytia's staff, whatever the editor calls each one, and the class the game fights them as.
    STAFF_SHEET = /\Aaaempresari/
    STAFF_CLASS = :TEAMROCKETMNEGRO
    # The item balls' sheets.
    BALL_SHEETS = %w[bw153 bw164 ow_master]
    # Feestorm asleep (map 88) lies over many tiles, each with an event of this sheet, which draws nothing, besides the
    # one that shows it.
    BODY_SHEET = "pokemon 09"

    # Editor names that name nobody: copied events, jokes, abbreviations and notes.
    LABELS = Regexp.new('\A(?:event\w*|mart|cashier\sbottom|pepe|pepita|mercadona|hjk|xavala|coolr|minita|combate|tobogan|' \
                        'hijavueltas|mujerribombee|transporte|hombre\s?bloqueo|persona|ball|home\sdoor|puerta|adan|ev|[aeijo]+|' \
                        'anne|morgan|pingo,?|poli(?:malos)?|florencio|malo|boss|npc|pape)\d*\z', Regexp::IGNORECASE)
    # Editor names for the word they mean, with its accents and its ñ, and for the player's sister, whom her lines name.
    SPELLING = { "hermana" => "April", "cientifico" => "Científico", "montanero" => "Montañero", "ninio" => "Niño", "publico" => "Público",
                 "senora" => "Señora", "senorita" => "Señorita", "señorit" => "Señorita",
                 "minerolarvi" => "Minero", "niñosalta" => "Niño", "señor yakucha" => "Señor" }
    # Names the game gives a Pokémon of its own, kept over its species.
    PET_NAMES = %w[EBE]

    # Tiles that draw something the player reads or takes from, by what the event's text says.
    TEXTS = [[/\A\W*Artista\b/, :arm_n_painting], [/expendedora/, :loc_sign_vending], [/dispensador\s+de\s+agua/, :arm_n_water_cooler],
             [/apariencia\s+un\s+tanto\s+peculiar/, :loc_shakable_tree], [/\b[Cc]amas?\b/, :arm_n_bed],
             [/\A\W*Sección:/, :loc_sign_shelf], [/cabeza\s+de\s+Bastiodon/, :arm_n_bastiodon], [/ningún\s+Yakucha/, :arm_n_burrow]]
    # The training machines of the shopping centre, whose question names the stat each one trains.
    TRAINING = /entrenamiento\s+de\s+([^?]+)\?/
    # The rest of what the tiles draw, by map and event.
    PLACES = {
      15 => { 1 => :arm_n_lab_table },
      22 => { 7 => :arm_n_plush, 12 => :arm_n_wardrobe, 17 => :arm_n_console, 25 => :arm_n_certificate, 26 => :arm_n_perch },
      23 => { 21 => :loc_person }, 31 => { 16 => :arm_n_vase },
      34 => { 1 => :arm_n_engraving, 2 => :arm_n_engraving, 3 => :arm_n_engraving, 4 => :arm_n_engraving },
      38 => { 28 => :arm_n_drawing }, 45 => { 8 => :arm_n_plain_mound }, 59 => { 6 => :loc_sign_shelf, 9 => :loc_sign_shelf },
      66 => { 40 => :arm_n_berry_stand }, 71 => { 18 => :arm_n_well }, 75 => { 22 => :arm_n_statue }, 99 => { 66 => :arm_n_monolith },
      101 => { 104 => :loc_person, 133 => :arm_n_dumpster }, 102 => { 17 => :arm_n_statue }, 111 => { 15 => :arm_n_list },
      127 => { 24 => :arm_n_boards }, 154 => { 21 => :arm_n_monolith, 22 => :arm_n_monolith, 23 => :arm_n_monolith },
      155 => { 24 => :loc_person }, 160 => { 11 => :loc_shopkeeper, 12 => :loc_shopkeeper, 13 => :loc_shopkeeper, 14 => :loc_shopkeeper },
      185 => { 1 => :arm_n_sleeping_bag }, 188 => { 1 => :arm_n_calendar, 2 => :arm_n_photo_frame, 7 => :arm_n_letter },
      190 => { 8 => :arm_n_slab }, 191 => { 7 => :loc_sign_computer, 9 => :arm_n_counter }, 192 => { 18 => :loc_sign_computer },
      197 => { 23 => :loc_sign_shelf, 26 => :arm_n_prototype }
    }
    # The treasure rooms of Pirámides Origen, where every unseen item is in one of the vases the tiles draw, and the bin
    # of Ruta 2 whose event never says it is one.
    VASE_MAPS = [31, 144, 216]
    BINS = { 10 => 25 }

    # A sheet's name in lower case, less a copy's number ("AABurkea3_1", "Leila OW4").
    def self.sheet_key(sheet)
      PokeAccess::Util.utf8(sheet).downcase.sub(/[\d_ ]+\z/, "")
    end

    # What a table says of a sheet, by its whole name or by its key.
    def self.by_sheet(table, sheet)
      table[PokeAccess::Util.utf8(sheet).downcase] || table[sheet_key(sheet)]
    end

    # The event's name before core's, or nil: none for one that takes the player elsewhere, that a puzzle names, that is
    # named for its sight or whose text says it is a shut door. A sheet whose frame draws nothing, as many of the item
    # spots' does, is no sheet.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if locator.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev) || shut_door?(ev)
      own = locator.own_name(ev)
      sheet = ev.character_name.to_s
      return idle_staff(ev, sheet) if locator.trainer_named?(own)
      return spot_name(ev) || place_name(ev) if sheet.empty? || !locator.visible?(ev)
      unmet?(ev) ? locator.stranger_name(sheet) : sheet_name(ev, sheet, own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether an event is one of the doors' sheets on a page whose text says it is shut.
    def self.shut_door?(ev)
      sheet_key(ev.character_name.to_s) =~ DOOR_SHEET && PokeAccess::Locator.locked_door?(ev) ? true : false
    end

    # Whether an event is someone of UNMET whose scene, the one of NAMED_BY, has not been seen.
    def self.unmet?(ev)
      map = ($game_map.map_id rescue nil)
      (UNMET[map] || []).include?(ev.id) && !named_on?(map)
    end

    # Whether the scene of NAMED_BY on a map has been seen.
    def self.named_on?(map)
      scene = NAMED_BY[map]
      return false unless scene
      (scene.is_a?(Array) ? $game_self_switches[[map, scene[0], scene[1]]] : $game_switches[scene]) ? true : false
    end

    # The class of a member of Nytia's staff named for their sight whose page fights no battle, which core would name by
    # their sheet's file or by the class of another page's battle; nil for any other, one already beaten included.
    def self.idle_staff(ev, sheet)
      locator = PokeAccess::Locator
      return nil unless sheet_key(sheet) =~ STAFF_SHEET
      locator.fights?(PokeAccess.ivar(ev, :@list)) || locator.trainer_beaten?(ev) ? nil : staff_class
    end

    # The class Nytia's staff fight as, as the game names it, while trainers' classes are said; else nil.
    def self.staff_class
      PokeAccess::Config.name_trainers ? PokeAccess::Locator.trainer_class_name(STAFF_CLASS) : nil
    end

    # An event drawn on a sheet: its species, someone of the cast, a thing, someone told by what they wear, an item ball
    # or its editor name as the word is written; nil leaves it to core.
    def self.sheet_name(ev, sheet, own)
      pokemon = PokeAccess::Locator.sprite_species(sheet) || species_name(by_sheet(SPECIES, sheet))
      return PET_NAMES.include?(own) ? nil : pokemon if pokemon
      actor = by_sheet(CAST, sheet)
      return actor if actor
      key = thing_key(ev) || by_sheet(PEOPLE, sheet)
      return PokeAccess::I18n.t(key) if key
      return staff_class if sheet_key(sheet) =~ STAFF_SHEET
      return ball_name(ev) if BALL_SHEETS.include?(sheet.downcase)
      spelled(ev)
    end

    # The event's editor name as SPELLING writes it, or nil.
    def self.spelled(ev)
      SPELLING[PokeAccess::Util.utf8(PokeAccess::Locator.own_name(ev)).downcase.sub(/\d+\z/, "")]
    end

    # The i18n key of the thing an event is drawn as, or nil for someone.
    def self.thing_key(ev)
      sheet = ev.character_name.to_s
      ROWS[[sheet_key(sheet), ev.direction]] || by_sheet(THINGS, sheet) || (sheet_key(sheet) =~ DOOR_SHEET ? :arm_n_door : nil)
    end

    # Whether an event is drawn as a thing: one of THINGS, a door or an item ball.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      !sheet.empty? && (thing_key(ev) || BALL_SHEETS.include?(sheet.downcase)) ? true : false
    end

    # A species by its symbol, as the game names it, or nil.
    def self.species_name(sym)
      name = sym ? PokeAccess::Data.species_name(sym).to_s : ""
      name.empty? ? nil : name
    end

    # An item ball by the item its page hands over (gift_line), else an object; one that hands over nothing is the Poké
    # Ball it draws.
    def self.ball_name(ev)
      return PokeAccess::Data.item_name(:POKEBALL).to_s unless PokeAccess::Locator.has_commands?(ev)
      PokeAccess::Locator.gift_line(ev) || PokeAccess::I18n.t(:loc_object)
    end

    # An unseen event that hands over an item: the bin or the vase the tiles draw there, else an object; nil with the
    # assist, for core to say the item.
    def self.spot_name(ev)
      return nil if PokeAccess::Puzzles.assist? || !holds_item?(ev)
      PokeAccess::I18n.t(spot_key(ev))
    end

    # Whether an unseen event's live page hands over an item with no word before it, or out of a bin its text tells.
    def self.holds_item?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless PokeAccess.ivar(ev, :@trigger) == 0 && list.is_a?(Array)
      return false unless PokeAccess::Locator.script_calls(list).any? { |s| s =~ PokeAccess::Locator::ITEM_GIFT_ID_RE }
      text = PokeAccess::Locator.live_text(ev)
      text.empty? || bin_text?(text)
    end

    # What the tiles draw under an unseen item: a bin where any page's text says so or the map shows one, a vase, else
    # the plain word for an object.
    def self.spot_key(ev)
      map = ($game_map.map_id rescue nil)
      return :arm_n_vase if VASE_MAPS.include?(map)
      return :loc_sign_bin if BINS[map] == ev.id || page_texts(ev).any? { |t| bin_text?(t) }
      :loc_object
    end

    # Whether a text says it is about a bin.
    def self.bin_text?(text)
      PokeAccess::Locator.sign_kind_of(text) == :loc_sign_bin
    end

    # The text of each of an event's pages.
    def self.page_texts(ev)
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      return [] unless pages.is_a?(Array)
      codes = PokeAccess::Locator::MESSAGE_CODES
      pages.map { |pg| (pg.list || []).select { |c| codes.include?(c.code) }.map { |c| PokeAccess::Util.utf8(c.parameters[0].to_s) }.join(" ") }
    end

    # What the tiles draw at an unseen event with text, by its place or by its words, while signs are told apart.
    def self.place_name(ev)
      return nil unless PokeAccess::Config.name_signs && PokeAccess.ivar(ev, :@trigger) == 0
      key = (PLACES[($game_map.map_id rescue nil)] || {})[ev.id]
      return PokeAccess::I18n.t(key) if key
      text = PokeAccess::Locator.live_text(ev)
      return nil if text.empty?
      named = spelled(ev)
      return named if named
      return PokeAccess::I18n.t(:arm_n_training, :stat => PokeAccess.clean($1).strip) if text =~ TRAINING
      hit = TEXTS.find { |re, _key| text =~ re }
      hit ? PokeAccess::I18n.t(hit[1]) : nil
    end
  end
end

PokeAccess::Game.define("armonia") do
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    PokeAccess::Util.utf8(args[0].to_s).strip =~ PokeAccess::ArmoniaNaming::LABELS ? true : original.call
  end
  event_name { |ev| PokeAccess::ArmoniaNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::ArmoniaNaming.thing?(ev) }
  event_hidden { |ev| ev.character_name.to_s.downcase == PokeAccess::ArmoniaNaming::BODY_SHEET }
end
