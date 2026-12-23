# Hero Legacy's editor names, German whatever language the game is played in, said by the locator as the game shows their
# events: its characters by their names (cast.rb), Pokemon sheets by their species, the spots that grow or hold an item
# by that item, the jobs that repeat across the towns and the things drawn on the maps by the mod's own words. Notes
# after a name ("Serena 2", "Roy nach Sieg") are dropped, and what names nobody leaves its event to its sheet.
module PokeAccess
  module HeroLegacyNaming
    # Notes after a name: a copy's number, or the scene its event is for.
    NOTE = /(?:\s*\d+|\s+(?:nach Sieg|Ende|Beginn|Süden|Backup|Rede Anfang|Kampf|Aniv|Gen|Essen|Quest|- Blau|vor \S+))\z/
    # Names with what they do or whose they are.
    FULL_NAMES = { "Flabebe-Frau Marie" => "Marie", "Kugelblitz-Karl" => "Karl", "Rätseltyp Johannes" => "Johannes" }
    # Editor notes that name nobody; the sheet's class, the speaker of its lines or a generic word serves better.
    FILLER = /\A(?:Typ|.+-Typ|Typ-Überprüfung|Labyrinth-Mann|.+-Freak|(?:Officer|Fahrraddieb|Vortrainer|Vortrainerin)\ \d.*|
                 Himmelstrainer(?:in)?|Nachtwächter|Doctor|Kimono|(?:Drachenp|P)rofi(?:\ M)?|Fossil-Ruinmaniac|Schwarzgurt|
                 Aromalady|Ass-Trainer|Anlger\ NPC|Kampfbeginn|Beeren(?:geschenk|schenker)|Ei\ (?:Ex|Im)port|
                 Hidden\ Power\ checker|EV-Resetter|Pflanztopf|Champkämpfe|Kämpfe\ vs\.\ Champs|Gegner|Motem|Avtem|
                 Fortschrittsanzeige|EV\ \d+|Gym\ sign|Nahrungsplatz\ .+|Zeitevent\ -\ .+|Steinbrocken|Coiffwaff\ .+|Item|
                 Käfertyp|Wuffels\ Formänderung|Update\ Erik\ .+)\z/x
    # German words for someone, said only where the game is played in German.
    GERMAN_ONLY = /\A(?:Tochter|Sohn|Frau(?: von \S+)?|Dame|Butler|Clown|Ninja|Mitarbeiterin(?: \d)?|Assistenz)\z/
    # The jobs that repeat across the game.
    ROLES = [[/\APostbotin\z/, :hl_post_clerk], [/\AArena-Typ\z/, :hl_gym_guide],
             [/\A(?:Nurse|Krankenschwester)\z/, :loc_healing_attendant], [/\AAttacken-Erinnerer\z/, :hl_move_reminder],
             [/Attacken-?[Ll]ehrer|\AAttacken-Profi\z/, :hl_move_tutor], [/\AHandwerker\z/, :hl_craftsman],
             [/\A(?:Mart|TM Verkauf|.*[Vv]erkäufer.*|.+[Mm]arkt|Apotheke)\z/, :loc_shopkeeper],
             [/\AEmpfangsdame\z/, :hl_receptionist], [/\AWache\z/, :hl_guard], [/\ABürgermeister\z/, :hl_mayor],
             [/\ATausch\b/, :hl_trader], [/\AName Rater\z/, :hl_name_rater], [/\ADay Care (?:Man|Lady)\z/, :hl_day_care],
             [/Präsident\z/, :hl_club_president], [/\ASchwimmer\z/, :hl_swimmer]]
    # The things drawn on the maps, by their sheets.
    SHEETS = [[/\AObject_Statue_Jeanot_Fire\z/, :hl_fire_statue], [/\AObject_Blood_Prints\z/, :hl_blood_prints],
              [/\AObject Lazer\d\z/, :hl_laser], [/\AObject_Spikes\z/, :hl_spikes], [/\AObject Ice rock\z/, :hl_ice_block],
              [/\AObject_Fire_Fireplace\z/, :hl_fireplace], [/\AObject cracks\z/, :hl_dig_spot],
              [/\Astatue_yveltalcocon\z/i, :hl_cocoon]]
    # The things a map's tiles draw, by the editor's name.
    THINGS = [[/\AVending machine\b/, :hl_vending], [/\AControls\z/, :hl_elevator_panel], [/ meteor\z/, :hl_meteorite],
              [/\AInschrift\b/, :hl_inscription]]
    # The doors of the maps, by the editor's name for those that lead nowhere: a note hangs on them, or they are shut.
    DOOR = /\A(?:Eigene |Arena |Schiebe)[Tt]ür\z/
    # The relics on the antiquarians' shelves, by the item each one is.
    RELICS = { "Alte Statue" => :RELICSTATUE, "Alte Vase" => :RELICVASE, "Alte Krone" => :RELICCROWN,
               "Alter Reif" => :RELICBAND }
    # The spots that give an item and give it again some days later: rocks, mushrooms, shells, sprouts.
    SPOT = /\A(?:Knolle|Glattbrocken|Granitstein|Eisbrocken|Leuchtmoos|Perle|Nassbrocken|(?:Mini|Duft|Riesen)pilz|
               (?:Elektro|Geister|Unlicht)juwel|Küstensalz|Küstenschale|Herzschuppe|Abyssplatte|Abysszahn)\z/x
    GIFT = /pb(?:ReceiveItem|ItemBall)\s*\(\s*:([A-Z0-9_]+)/
    ITEM_SHEET = /\AItem\d+\z/
    # A sheet with someone's name of their own: trainer_LEADER_Flavia, trainer_TRAINER_Barry.
    NAMED_SHEET = /\Atrainer_(?:TRAINER|LEADER|CHAMPION)_([A-Z][A-Za-z]*)/
    # The professors' sheets, and the first games' rival among them.
    PROFESSOR_SHEET = /\A(?:Professor (\S+)|(Blau))(?: - Gen1)?\z/
    # Sheets of people the editor does not name, whose file says how they are and not who.
    PERSON_SHEET = /\ANPC (?:Sitting|Surf) /
    # What the game's own sheets of townsfolk draw, by the word for it: "NPC " and these. One that leaves it in doubt is
    # not listed.
    LOOKS = {
      :loc_look_man => %w[06 13 16 17 18 19 22 27 35 36 42 44 46 48 50 53 54 55 59 62 65 66 68 69 70 71 80 82 96 100 111 122
                          123 125 128 129 130 131 134 142 145 147 160 170].push("Sitting 2", "Sitting 5"),
      :loc_look_woman => %w[03 10 25 28 33 51 52 63 73 75 78 86 91 92 93 94 95 97 99 101 103 109 115 116 117 132 133 135
                            154 162 164 169].push("Sitting 6", "Sitting 9"),
      :loc_look_old_man => %w[6 39 47 67 105 112], :loc_look_old_woman => ["40", "Sitting 4"],
      :loc_look_boy => %w[34 60 163].push("Sitting 10"), :loc_look_girl => %w[09 26 37 61 76 77 87 118 119 158 165],
      :loc_look_little_boy => %w[31 83 150], :loc_look_little_girl => %w[32 151],
      :loc_look_guard => %w[49 107 108 124], :loc_look_officer => %w[30 148], :loc_look_captain => %w[41],
      :loc_look_cook => %w[38], :loc_look_nurse => %w[45]
    }
    # Pokemon with a name of their own.
    PETS = %w[Koa]
    # Pokemon the editor names where their event draws nothing yet.
    UNSEEN = /\A(?:Kryppuk|Latias|Latios)\z/
    # Sheets of decoration with nothing to do.
    DECOR = /\A(?:elevatorwall|Healing balls \d)\z/
    CANDLE = "Object_Candle"
    # Actors left on a border of their maps for a scene to bring in, or for good, further than the screen shows from
    # anywhere the player gets to on foot or surfing, by map.
    PARKED = { 87 => [26], 108 => [97], 121 => [103], 124 => [44], 128 => [212], 134 => [22, 45], 137 => [77],
               144 => [73], 213 => [6, 9, 10, 11, 12, 14, 15, 17, 21, 25],
               300 => [16, 30, 31, 32], 306 => [92], 308 => [132], 316 => [25, 28], 373 => [5, 6],
               385 => [6], 472 => [40, 43, 44], 487 => [5] }
    COMMON_EVENT = 117

    # An editor name as said: a full name, less its notes, in the game's language; empty for one that names nobody.
    def self.own_name(name, ev = nil)
      n = PokeAccess::Util.utf8(name.to_s)
      return FULL_NAMES[n] if FULL_NAMES.key?(n)
      return PokeAccess::I18n.t(:hl_door) if n =~ DOOR
      return "" if n =~ FILLER || (n =~ GERMAN_ONLY && PokeAccess::GameLang.code != :de)
      return "" if n =~ UNSEEN && ev && ev.character_name.to_s.empty?
      bare = n.sub(NOTE, "")
      n = bare unless bare.empty? || n =~ /\AEV/
      cast = PokeAccess::HeroLegacyCast
      n =~ /\A[[:alpha:]]+\z/ || cast::NAMES.key?(n) ? cast.name(n) : n
    end

    # What the profile calls an event, or nil to leave it to the rest: a piece of a puzzle keeps the puzzle's, and core
    # says someone yet to be met.
    def self.name(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      raw = PokeAccess::Util.utf8(ev.name.to_s)
      return nil if PokeAccess::Locator.stranger?(ev, sheet)
      species(sheet, raw) || tree(ev, sheet) || thing(ev, sheet, raw) || role(raw) || character(ev, sheet)
    end

    # A Pokemon by the species its sheet shows, whatever the editor calls it, with its colours when they are a shiny
    # one's and its letter for an Unown; nil for one with a name of its own.
    def self.species(sheet, raw)
      return nil if PETS.include?(raw)
      name = PokeAccess::Locator.sprite_species(sheet =~ /\A(\d{3}) - / ? $1 : sheet)
      return nil if name.nil?
      return "#{name} #{(65 + $1.to_i).chr}" if sheet =~ /\A201_(\d+)\z/
      sheet =~ /\A\d{3}f?s(?:_|\z)/ ? "#{name}, #{PokeAccess::Party.shiny_word(nil)}" : name
    end

    # An apricorn tree by its fruit's colour, or bare once it is picked: a tree without fruit wears the black one's
    # sheet, told apart by a page that hands nothing over.
    def self.tree(ev, sheet)
      return nil unless sheet =~ /\Aapricorntree_([a-z]+)_/
      colour = $1
      list = PokeAccess.ivar(ev, :@list) || []
      return PokeAccess::I18n.t(:hl_apricorn_bare) if colour == "black" && list.none? { |c| c.code == COMMON_EVENT }
      PokeAccess::I18n.t(:hl_apricorn_tree, :name => PokeAccess::Data.item_name("#{colour.upcase}APRICORN".to_sym))
    end

    # A thing by its sheet or its editor name: a statue by whom it shows, a glitter, a spot by its item, a relic.
    def self.thing(ev, sheet, raw)
      hit = SHEETS.find { |re, _k| sheet =~ re } || THINGS.find { |re, _k| raw =~ re }
      return PokeAccess::I18n.t(hit[1]) if hit
      return PokeAccess::Data.item_name(:TOWNMAP) if raw =~ /\ATown Map (?:left|right)\z/
      return PokeAccess::Data.item_name(RELICS[raw]) if RELICS.key?(raw)
      return statue($1) if sheet =~ /\Astatue_(.+)\z/i
      return glitter(ev) if sheet == "Object_Sparkle"
      return PokeAccess::I18n.t(:loc_object) if sheet =~ ITEM_SHEET && !gives?(ev)
      raw =~ SPOT ? spot(ev) : nil
    end

    # A statue by the Pokemon it shows, the champions' by the trainer with a Pikachu on it.
    def self.statue(who)
      return PokeAccess::I18n.t(:hl_statue_champ, :name => PokeAccess::Data.species_name(:PIKACHU)) if who == "Champs"
      name = PokeAccess::Data.species_name(who.upcase.delete("-").to_sym)
      name ? PokeAccess::I18n.t(:hl_statue, :name => name) : nil
    end

    # A glitter on the ground, with the Pokemon whose presence it is where it left one behind.
    def self.glitter(ev)
      loc = PokeAccess::Locator
      name = loc.script_call_find(ev) { |s| loc.wild_call_species(s) }
      name ? PokeAccess::I18n.t(:hl_glitter_of, :name => name) : PokeAccess::I18n.t(:hl_glitter)
    end

    # A spot by the item any of its pages gives, where the player has items named and it may be told (Locator.item_told?);
    # else as an object.
    def self.spot(ev)
      loc = PokeAccess::Locator
      return PokeAccess::I18n.t(:loc_object) unless PokeAccess::Config.name_items && loc.item_told?(ev)
      item = loc.script_call_find(ev) { |s| s =~ GIFT ? PokeAccess::Data.item_name($1.to_sym) : nil }
      item ? PokeAccess::I18n.t(:loc_object_named, :name => item) : nil
    end

    # Whether any page of an event hands an item over.
    def self.gives?(ev)
      PokeAccess::Locator.script_call_find(ev) { |s| s =~ GIFT } ? true : false
    end

    # A job the editor writes, in the mod's words.
    def self.role(raw)
      hit = ROLES.find { |re, _k| raw =~ re }
      hit ? PokeAccess::I18n.t(hit[1]) : nil
    end

    # Someone whose sheet carries their name, beaten or not where the editor calls them a trainer; nil for anyone else.
    def self.character(ev, sheet)
      return PokeAccess::HeroLegacyCast.name($1 || $2) if sheet =~ PROFESSOR_SHEET
      return PokeAccess::Locator.declared_words(sheet) || PokeAccess::I18n.t(:loc_person) if sheet =~ PERSON_SHEET
      return nil unless sheet =~ NAMED_SHEET
      name = PokeAccess::HeroLegacyCast.name($1)
      PokeAccess::Locator.trainer_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) : name
    end

    # Whether an event is a thing though its sheet does not look like one: an item's ball or spot, a tree, a statue.
    def self.object?(ev)
      return true if PokeAccess::Util.utf8(ev.name.to_s) =~ SPOT
      ev.character_name.to_s =~ /\A(?:Item\d+|apricorntree_|statue_|elevatorwall|e4wall)/i ? true : false
    end

    # Whether an event is an actor of PARKED still on its border.
    def self.parked?(ev)
      ids = PARKED[$game_map.map_id]
      return false unless ids && ids.include?(ev.id)
      ev.y == 0 || ev.x == 0 || ev.x == $game_map.width - 1
    end

    # Decoration with nothing to do: an elevator's walls, the balls of the healing machine, the candles, which only light
    # themselves.
    def self.decor?(ev)
      return !PokeAccess::Locator.has_commands?(ev) || ev.trigger.to_i > 2 if ev.character_name.to_s == CANDLE
      ev.character_name.to_s =~ DECOR && !PokeAccess::Locator.has_commands?(ev) ? true : false
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  trainer_names(/\A(?:Double trainer [FM]|Trainer Maler)\z/)
  PokeAccess::HeroLegacyNaming::LOOKS.each { |word, sheets| sheets.each { |n| sheet_names("NPC #{n}" => word) } }
  event_name { |ev| PokeAccess::HeroLegacyNaming.name(ev) }
  event_category(:objects) { |ev| PokeAccess::HeroLegacyNaming.object?(ev) }
  event_hidden { |ev| PokeAccess::HeroLegacyNaming.decor?(ev) || PokeAccess::HeroLegacyNaming.parked?(ev) }
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::HeroLegacyNaming.own_name(original.call, args[0])
  end
end
