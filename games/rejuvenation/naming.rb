module PokeAccess
  # Rejuvenation's events said as the game shows them. Most carry an editor's name: whose turn it is on a stage ("Ven
  # Passed Out", "Melia Dupe"), a joke, or two people parted by a slash. Someone wearing a character's own sheet is
  # said by that character (CAST, LOOKS), and a Pokemon by the species drawn, or by the name it goes by (PETS); any
  # other editor name is said less its notes (clean). Whoever the game itself still calls "???" is a person.
  module RejuvNaming
    # Whose sheet a family is, a family being the file name less what follows an underscore ("Venam_4").
    CAST = { "aelita" => "Aelita", "alice" => "Alice", "allen" => "Allen", "cera" => "Cera", "crescent" => "Crescent",
             "keta" => "Keta", "maman" => "Maman", "nim" => "Nim", "npc 21" => "Neved", "npc 30" => "Melia",
             "nurse particia" => "Particia", "patty" => "Patty", "prof jenner" => "Jenner", "spacea" => "Spacea",
             "telsa" => "Tesla", "tiempa" => "Tiempa", "venam" => "Venam", "venam's dad" => "Matthew",
             "venam's mom" => "Chasity", "vmeliablue" => "Melia", "vmeliared" => "Melia", "zeta" => "Zetta",
             "zumi" => "Zumi", "bgirlwalkb" => "Ana", "drjenkel" => "Dr. Jenkel",
             "npc_erinchild" => "Erin", "npc_erinalt" => "Erin", "storm9_nym" => "Storm-Nym", "trchar002" => "Ren", "trchar024" => "Isha",
             "trchar062" => "Narcissa", "trchar063" => "Karrina", "trchar063 (2)" => "Karrina",
             "trchar079" => "Madelis", "trchar080" => "Geara", "trchar083" => "Amanda", "trchar084" => "Valarie",
             "trchar084(2)" => "Valarie", "trchar086" => "Adam", "trchar087" => "Saki", "trchar090" => "Rorim",
             "trchar092" => "Mosely", "trchar095" => "Madame X", "trchar095c" => "Madame X", "trchar096" => "Crawli",
             "trchar099" => "Amber", "trchar100" => "Reina", "trchar101" => "Angie", "trchar104" => "Texen",
             "trchar105" => "Anathea", "trchar106" => "Kanon", "trchar107" => "Volta", "trchar108" => "Erick",
             "trchar112" => "Beth", "trchar114" => "Shayda", "trchar115" => "Flora", "trchar116" => "Florin",
             "trchar117" => "Erin", "trchar119" => "Eli", "trchar123" => "Ayuda", "trchar124" => "Clear",
             "trchar125" => "Kieran", "trchar126" => "Nymiera", "trchar131" => "Ryland", "trchar133" => "Novae",
             "trchar140" => "Goomelda", "trchar141" => "Goomink", "trchar142" => "Celine", "trchar145" => "Jolene",
             "trchar149" => "Deagan", "trchar155" => "Cairo", "trchar157" => "Talon", "trchar162" => "Odessa",
             "trchar163" => "Sienna", "trchar166" => "Cyrela", "trchar170" => "Cloe", "trchar179" => "Clear",
             "trchar180" => "Kieran", "trchar183" => "Horace", "trchar200" => "Sharon", "trchar201" => "Cassandra",
             "trchar201b" => "Cassandra", "trchar204" => "Hazuki", "trchar205" => "Anju", "trchar209" => "Lavender",
             "trchar214" => "Kreiss", "trchar217" => "Henrietta", "trchar219" => "Karen", "trchar220" => "Jan",
             "trchar226" => "Irvin", "trchar233" => "Vitus", "trchar234" => "Katsu", "trchar240" => "Spector",
             "trchar250" => "Huey", "trchar251" => "Rhodea", "trchar252" => "Risa", "trchar253" => "Rune",
             "trchar258" => "Thomas", "trchar260" => "Souta", "trchar262" => "Dylan", "trchar263" => "Anabel",
             "trchar264" => "Looker", "trchar265" => "Damien", "trchar268" => "Vivian", "trchar269" => "Cella",
             "trchar272" => "Melanie", "trchar274" => "Adrienn", "trchar275" => "Aya", "trchar278" => "Kelvin" }
    # The sheets of a family that show someone else, by file name; nil where the sheet tells nobody in particular.
    LOOKS = { "alice_8" => nil, "allen_9" => nil, "allen_11" => nil, "keta_2" => "Kenneth", "nim_15_2" => nil,
              "nim_16" => nil, "telsa_7_1" => nil, "npc_eizen" => "Eizen", "drjenkel_mrhynde" => "Mr. Hynde",
              "trchar00001" => "Maria",
              "trchar00001_1" => "Marianette", "trchar00001_4" => "Marianette", "trchar00001_5" => "Marianette",
              "trchar00001_8" => "Marianette", "trchar00001_9" => "Maria", "trchar00001_10" => "Maria",
              "trchar0001_1" => "Vitus", "trchar0001_4" => "Vitus", "trchar0001_6" => "Vitus",
              "trchar0001_7" => "Vitus", "trchar002_4" => nil, "trchar002_12" => nil, "trchar002_run" => nil,
              "trchar039_2" => "Sam", "trchar040_2" => "Holly", "trchar040_4" => "Alex", "trchar069" => "Eldest",
              "trchar079_9" => nil, "trchar080_6" => nil, "trchar081" => "Nastasia", "trchar081_1" => "Nastasia",
              "trchar081_2" => "Nastasia", "trchar091_2" => "Emma", "trchar099_4" => nil, "trchar100_1" => nil,
              "trchar105_8" => "Maria", "trchar108_4" => nil, "trchar109_5" => "Alexandra",
              "trchar109_7" => "Alexandra", "trchar109_10" => "Alexandra", "trchar112_1" => "Ben",
              "trchar113" => "Cosmia", "trchar113_1" => "Comet", "trchar117_4" => nil, "trchar124_3" => nil,
              "trchar125_4" => "Jean", "trchar125_7" => nil, "trchar126_2" => nil, "trchar126_4" => nil,
              "trchar151_2" => "Regina", "trchar169_1" => "Hazel", "trchar170_1" => "Vera", "trchar205_1" => nil,
              "trchar205_4" => nil, "trchar208" => "Anastasia", "trchar214_2" => nil, "trchar217_2" => nil,
              "trchar233_1" => nil, "trchar233_2" => nil, "trchar251_3" => nil, "trchar251_4" => nil,
              "trchar268_6" => "Taelia", "@lice" => "Alice", "@lice_1" => "Allen", "@lice_2" => "Alice",
              "@lice_3" => "Guard", "@lice_4" => "Allen", "@lice_5" => "Angelica", "@lice_5_1" => "Angelica" }
    # The names Pokemon answer to in their own lines, said before their species.
    PETS = %w[Aurora Azery Dartreaux Delpha Doxie Doxine Fierzzue Foehn Gloria Goblin Goodami Goodomi Goomina Goomsy
              Goomu Gregus Hapi Helix Hershey Humility Ikenty Kairi Kawopudunga Lele Maggy Margo Marley Marlow Marnie
              Marshie Marvin Meech Meepa Meowsa Mercedes Mimey Mistral Nyasu Pribi Roxas Sadie Sakisteel Salem
              Serotonin Sliggogo Sliggyli Sloogini Sloogor Waichu Wiggy Wimporium]
    # The species of the sheets whose file name misspells or decorates it, by the name after "pkmn_".
    SPECIES = { "carvanah" => "CARVANHA", "charmandar" => "CHARMANDER", "chien-pao" => "CHIENPAO",
                "deoxys(2)" => "DEOXYS", "deoxysclone" => "DEOXYS", "garbodorshiny" => "GARBODOR",
                "latiasb" => "LATIAS", "latiosb" => "LATIOS", "lilliganth" => "LILLIGANT",
                "lycanrocday" => "LYCANROC", "lycanrocdusk" => "LYCANROC", "lycanrocnight" => "LYCANROC",
                "nidoran" => "NIDORANfE", "nidoranm" => "NIDORANmA", "pikpek" => "PIKIPEK", "shroomisha" => "SHROOMISH",
                "tailow" => "TAILLOW", "togekissb" => "TOGEKISS", "togekissc" => "TOGEKISS", "unowna" => "UNOWN",
                "unowne" => "UNOWN", "unowngroup" => "UNOWN", "unownx" => "UNOWN", "veluzaa" => "VELUZA",
                "wailword" => "WAILORD", "wochien" => "WOCHIEN", "zygardecore" => "ZYGARDE" }
    # Short forms of a character's name.
    SHORT = { "ael" => "Aelita", "aelite" => "Aelita", "alexand" => "Alexandra", "alexandral" => "Alexandra",
              "alexn" => "Alexandra", "anast" => "Anastasia", "aug" => "Augustus", "cass" => "Cassandra", "cres" => "Crescent",
              "erv" => "Irvin", "grunty" => "Grunt", "haz" => "Hazuki", "jenk" => "Jenkel", "jenkel" => "Jenkel",
              "kier" => "Kieran", "lav" => "Lavender", "mel" => "Melia", "mose" => "Mosely", "moselt" => "Mosely",
              "mosey" => "Mosely", "narc" => "Narcissa", "narcy" => "Narcissa", "nast" => "Nastasia",
              "nym" => "Storm-Nym", "storm" => "Storm-Nym", "tes" => "Tesla", "tal" => "Talon", "tex" => "Texen", "val" => "Valarie",
              "ven" => "Venam", "vena" => "Venam", "venu" => "Venam", "viv" => "Vivian" }
    # The sheets above whose own name has a "_", which in the rest starts the number of a pose.
    LONG_SHEET = /\A(?:npc_erin(?:child|alt)|storm9_nym)/
    # Characters with no sheet of their own among those above, or whose editor name is the way they are told.
    OTHERS = %w[Aevia Aevis Alexandra April Ariana Augustus Axel Ayuna Beatrice Damien Effi Efi Enya Farha Geara Ikenty
                Indriad Jessibelle Kaina Kayla Kenneth Kim Lana Laurel Lorna Lucile Maggy Marissa Marianette Matthew
                Melly Midori Mitsudo Nastasia Percival Percy Ruka Sariah Sesilia Sierra Taelia Variya Wynn Xara]
    # A role someone is called by, before the notes that tell one from another ("Grunt L1", "Woman top left").
    ROLES = /\A(arch\s?servant|xen\sgrunt|xen\smage|bladestar\sgrunt|cool\sguy|old\s(?:lady|man|woman)|hula\sgirl|
              help\sdesk|grunt|guard|officer|nurse|scientist|servant|maid|mage|worker|woman|man|girl|boy|lady|thug|
              clerk|waitress|waiter|ranger|student|passenger|geisha|guest|warden|witch|robot|clone|tentacle|orb|trainer|
              driver|fan|analyst|bartender|move\stutor|day\scare\s(?:man|lady)|child|breeder|caretaker|crowd|audience|
              camera\s?man|troupe|vendor|police|beauty|painter|hooligan|egg)\b.*\z/ix
    # What a scene's staging adds after a name.
    NOTES = /\s+(?:\(.*\)|-\s.*|v?\d[\d.]*|[lrfmsbntd]\d*|dupe|dep|dup|ai\d?|final|finale|end|ending|last|left|leftr|right|top|
              bottom|front|back|up|down|downstairs\.?|upstairs\.?|middle|npc|event|battle|fight|idle|room|run|walk|cut|
              cutscene|outside|before|after|post|post-quest|ev|lose|win|arrested|frozen|follow|fishing|plane|duel.*|
              banquet|chair|no\sdance|knocked\sout|passed\sout|dead)\z/ix
    # Editor names that name nobody: codes, notes to oneself and jokes.
    JUNK = /\A(?:[a-z@]{1,2}\d?|[a-z]\d{2}|\W*\d+\W*|anim\b.*|arc\b.*|protag\b.*|player\b.*|p\s?dupe.*|.*\bdupe\d*|dead\snpc|
             onlook|pmcutscene|vfinal|runner|masc.*|papa\b.*|maf\b.*|gr\d|me|int|prob|dude.*|bg.*|bot.*|blocker|cut.*|story|event|
             command\sevent|attack|off|omens|delete\sthis|im\sjust\sremoving.*|he's\sthe\sgiant.*|bridge\sis.*|fake\sout|
             talking\sto.*|walk\sahead|daddy.*|eat\sthe\schild|stuff|movin\son\sdown|easy\shms|(?:hope|despair)\sfriends.*|
             line|elev|team|battle|final|upper|middle|down|tile|trade|post|piano|hair.*|bout|quest\b.*|starting|member.*|
             (?:male\s|ghost\s)?[gt]r|purp|overlay.*|(?:top|bottom|mside|column)\b.*|interceptor.*|.*\barmor\b.*|
             (?:red|blue|green|orange|purple|yellow)\schair.*|couch|bookcase|told.*|regular\sgf.*|goth\sgf|uwu\smaid|
             old\sfart|idiot\sgrunt|freakin\smove|secret\sscene|sus\b.*|poke|pople|fullivs|blade|gruntilda|superboss|
             dark|ghost)\z/ix
    # Names kept in capitals.
    INITIALS = %w[SEC UMU EON TIM]
    # The player's own sheets, on the double that stands in for them in a scene, those of the armoured figure and those
    # on a motorbike.
    DOUBLES = [[/\A(?:trchar00[0-4](?:_|\z)|playerarc|nb_|boy_|girl_|bgirl)/, :rjn_player_double],
               [/\Aarc_player_(?:maskless|eon)/, :rjn_player_double], [/\Aarc_motor/, :rjn_motorbike],
               [/\Aarc_/, :rjn_armoured]]
    # The sheets that draw the armoured figure and nobody's face, whoever the editor puts in it.
    ARMOUR_SHEET = /\Aarc_player_full(?!_(?:2|4|19)\z)/i
    # The sheets whose file name says nothing of who they show.
    MUTE_SHEET = /\A(?:despairfriends|hopefriends|hurt|xgene|anim_|energy|hit|npc_(?!past_)|storm9)/
    # The sheets Melia and her counterparts from other worlds share, and those only the one the game calls M2 wears.
    MELIA_SHEET = /\A(?:vmeliared|npc_final_m2|npc_m2funday)/
    M2_SHEET = /\Avmeliared_(?:10_\d+|13|16(?:_1)?|17_4)\z/
    # The label the game gives one of them, the number of a counterpart's own sheet, and the ones the game says of those.
    COUNTERPART_LABEL = /\A(MELIA|M\d+(?:-\d+)?)\s*:/
    COUNTERPART_SHEET = /\Anpc_m(\d+)(?:_\d+)?\z/
    COUNTERPARTS = [5, 6, 7, 8, 9, 11, 13, 14, 31, 80]
    # The developers' own map, where a short form is somebody's whole name ("Cass", "Nym").
    DEVELOPERS_MAP = 264
    # The opening of a message, or the editor name, of someone the game does not name yet.
    HIDDEN_RE = /\A\?{2,}/
    # Who is a stranger on a map that calls them "???" throughout, though the editor names them.
    STRANGERS = { 2 => ["Crawli"], 8 => ["Karen"], 98 => ["Flora"], 136 => %w[Anathea Cyrela], 139 => ["Kieran"],
                  184 => ["Nim"], 191 => ["Dr. Jenkel"], 207 => ["Dr. Jenkel"], 218 => ["Kelvin"],
                  257 => %w[Saki Talon], 291 => ["Zumi"], 301 => ["Rune"], 332 => ["Rune"], 384 => ["Ryland"],
                  428 => %w[Alice Allen], 494 => ["Looker"], 520 => ["Kieran"], 531 => ["Kieran"], 585 => ["Kieran"] }

    # The character whose sheet the event wears, or nil.
    def self.cast_name(sheet)
      s = sheet.to_s.downcase
      LOOKS.key?(s) ? LOOKS[s] : CAST[s[LONG_SHEET] || s.sub(/_.*\z/, "")]
    end

    # Whether the game does not name the event yet: the editor or its live page's opening calls it "???", or it is a
    # stranger on this map under the name who, which its own opening does not say.
    def self.unknown?(ev, who = nil)
      return true if ev.name.to_s =~ HIDDEN_RE
      head = opening(ev)
      return true if head =~ HIDDEN_RE
      stranger = who && (STRANGERS[($game_map.map_id rescue nil)] || []).include?(who)
      stranger && head !~ /\A#{Regexp.escape(who)}\s*:/i ? true : false
    end

    # The start of the first message of an event's live page, or "".
    def self.opening(ev)
      list = PokeAccess.ivar(ev, :@list)
      first = list.is_a?(Array) ? list.find { |c| (c.code rescue 0) == 101 } : nil
      first ? PokeAccess::Locator.sign_head((first.parameters[0] rescue "")) : ""
    end

    # The label each message of an event's live page gives to one of Melia and her counterparts, nil for any other.
    def self.counterpart_labels(ev)
      list = PokeAccess.ivar(ev, :@list)
      return [] unless list.is_a?(Array)
      texts = list.select { |c| (c.code rescue 0) == 101 }
      texts.map { |c| PokeAccess::Locator.sign_head((c.parameters[0] rescue ""))[COUNTERPART_LABEL, 1] }
    end

    # Which of Melia and her counterparts, whom the game labels by a number ("M2:", "M3-2:"), an event in a sheet of
    # theirs is: by the number of a sheet of its own, else by who opens its page, by the number the editor gives it, by
    # the first of them its page has speak or by the clothes only M2 wears; nil for anyone else.
    def self.counterpart(ev)
      sheet = ev.character_name.to_s.downcase
      return COUNTERPARTS.include?($1.to_i) ? "M#{$1}" : nil if sheet =~ COUNTERPART_SHEET
      return nil unless sheet =~ MELIA_SHEET
      said = counterpart_labels(ev)
      number = ev.name.to_s[/(?:\A|[^a-z])(m\d+)/i, 1]
      who = said[0] || (number ? number.upcase : said.compact[0]) || (sheet =~ M2_SHEET ? "M2" : nil)
      who == "MELIA" ? "Melia" : who
    end

    # An editor name less its notes and with the words typed under caps lock mended ("gUY"); empty when it names nobody.
    def self.clean(name)
      n = name.to_s.gsub(PokeAccess::Locator::CAPS_LOCK_RE) { |w| PokeAccess::Util.capitalized(w) }
      n = n.gsub(/([a-z])([A-Z])/, '\1 \2').sub(/\A(?:\[[^\]]*\]|\W)+(?=\w)/, "").sub(/\.\z/, "").strip
      who = people_word(n)
      return who if who
      return "" if n =~ JUNK
      n = n =~ ROLES ? $1 : n
      n = n.sub(NOTES, "") while n =~ NOTES
      n =~ JUNK ? "" : tidy(n.sub(/\APast\s/i, ""))
    end

    # A name with its capitals in place: "GUY" and "guy" said "Guy", initials as they are.
    def self.tidy(n)
      return n if n.empty? || INITIALS.include?(n[/\A\w+/])
      n = PokeAccess::Util.capitalized(n) if n !~ /[a-z]/ && n =~ /\A[A-Z]{3,}\z/
      n[0, 1].upcase + n[1..-1].to_s
    end

    # Every character's name by its first word in lower case, short forms included.
    def self.people
      return @people if @people
      @people = SHORT.dup
      [CAST.values, LOOKS.values.compact, OTHERS].each { |l| l.each { |n| @people[n.downcase] = n unless n =~ /\s/ } }
      @people
    end

    # The name the editor leaves on a map taken out of the story, which some doors still lead to.
    REMOVED_MAP = /\Aremoved\z/i

    # A Pokemon on its own sheet, or a machine in the shape of one: the name it goes by, else its species; nil for another
    # sheet or a species unknown.
    def self.pokemon_name(ev)
      sheet = ev.character_name.to_s
      return nil unless sheet =~ /\A(?:pkmn|mchn)_(.+)\z/i
      own = SPECIES[$1.downcase] || SPECIES[$1.downcase.sub(/_\d+\z/, "")]
      loc = PokeAccess::Locator
      pet = [loc.own_name(ev), loc.text_speaker(ev)].compact.find { |n| PETS.include?(n) }
      return pet if pet
      return nil unless (PokeAccess::Config.name_species rescue true)
      key = own ? loc.species_key(own) : nil
      key ? PokeAccess::Data.species_name(key).to_s : loc.sprite_species_named(sheet)
    end

    # A chest, whose editor name or gift would tell what is inside.
    CHEST_SHEET = /\Aobject_chest/i

    # A chest, closed or open where it is one that opens.
    def self.chest(ev)
      word = PokeAccess::I18n.t(:loc_chest)
      PokeAccess::Locator.container?(ev) ? PokeAccess::Locator.container_name(ev, word) : word
    end

    # The name of someone the game shows, or nil to leave it to the core: a map's own piece, a battler named for its
    # sight and an exit keep theirs.
    def self.shown_name(ev)
      loc = PokeAccess::Locator
      return chest(ev) if ev.character_name.to_s =~ CHEST_SHEET && !PokeAccess::Puzzles.piece_name(ev)
      return nil if PokeAccess::RejuvObjects.thing?(ev) || PokeAccess::Puzzles.piece_name(ev)
      return nil if loc.trainer_named?(loc.own_name(ev)) || loc.transfer_event?(ev)
      pk = pokemon_name(ev)
      return pk if pk
      return armoured(ev) if ev.character_name.to_s =~ ARMOUR_SHEET
      who = counterpart(ev) || cast_name(ev.character_name)
      own = loc.own_name(ev)
      known = who || people_word(own)
      return PokeAccess::I18n.t(:msg_speaker_unknown) if known && unknown?(ev, known)
      return who if who
      said = known ? someone_else(ev, known) : nil
      return said if said
      return loc.sheet_name(ev, ev.character_name.to_s) if named_as_pokemon?(ev, own)
      own.empty? || loc.placeholder_name?(own) ? nameless(ev) : nil
    end

    # Who the armoured figure is: the name it speaks under to the player who talks to it, else the figure drawn; a page
    # that starts by itself opens with anyone's line.
    def self.armoured(ev)
      said = PokeAccess.ivar(ev, :@trigger).to_i == 0 ? PokeAccess::Locator.text_speaker(ev) : nil
      said || PokeAccess::I18n.t(:rjn_armoured)
    end

    # The name someone talked to speaks under, where the editor left on it the name of a character with sheets of their
    # own and it wears none of them: a copy of their event, or somebody in disguise. Nil when they agree or it says none.
    # param who the character the editor names
    def self.someone_else(ev, who)
      return nil unless PokeAccess.ivar(ev, :@trigger).to_i == 0 && ev.character_name.to_s =~ /\A(?:trchar|npc )/i
      return nil unless CAST.values.include?(who)
      label = opening(ev)[/\A([^:]+):/, 1]
      said = label ? PokeAccess::Locator.text_speaker(ev) : nil
      said && people_word(said) != who ? tidy(said) : nil
    end

    # Whether the editor calls someone on a person's sheet by a Pokemon alone: the one they talk about, or the one that
    # passes for them.
    def self.named_as_pokemon?(ev, own)
      return false unless own =~ /\A[a-z]+\z/i && ev.character_name.to_s =~ /\Atrchar/i
      PokeAccess::Locator.species_key(own.upcase) ? true : false
    end

    # What someone the editor named with a note alone is: the double of the player and the like (DOUBLES), the role an
    # old-style sheet tells ("NPC_Past_Beauty"), or a person where the sheet tells nothing; nil to leave it to the core,
    # as with one who speaks under a name.
    def self.nameless(ev)
      sheet = ev.character_name.to_s
      speaker = PokeAccess::Locator.text_speaker(ev)
      return speaker =~ /\A[A-Z]{3}\z/ ? tidy(speaker) : nil if speaker
      row = DOUBLES.find { |re, _k| sheet.downcase =~ re }
      return PokeAccess::I18n.t(row[1]) if row
      return PokeAccess::Locator.said_name($1.gsub(/_\d+\z/, "")) if sheet =~ /\Anpc_past_(.+)\z/i
      sheet.downcase =~ MUTE_SHEET ? PokeAccess::I18n.t(:loc_person) : nil
    end

    # The character an editor name means by its first word, or nil; a short form means nobody else on the developers' map.
    def self.people_word(name)
      word = name.to_s.downcase[/\A[a-z']+/].to_s
      return nil if SHORT.key?(word) && ($game_map.map_id rescue nil) == DEVELOPERS_MAP
      people[word] || people[word.sub(/(?:dupe|dep)\z/, "")]
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  event_name { |ev| PokeAccess::RejuvNaming.shown_name(ev) }
  override("PokeAccess::Locator", :transfer_dest_name) do |_mod, original, _args|
    name = original.call
    name =~ PokeAccess::RejuvNaming::REMOVED_MAP ? nil : name
  end
  # The way back from the Edge of My World, to the last Pokemon Centre.
  transfer_script(/player_new_map_id\s*=\s*\$PokemonGlobal\.pokecenterMapId\b/) { |_m| $PokemonGlobal.pokecenterMapId }
  sheet_names("trcharDark" => :loc_person, "trchar072Dark" => :loc_person, "NPC 11 Dark" => :loc_person,
              "NPC 02Dark" => :loc_person, "DarkNPC_" => :loc_person)
  [46, 90].each { |id| name_event("Saber", :map => 444, :event => id) }
  name_event("Hooded Girl", :map => 671, :event => 100)
  # Strangers whose editor name only tells the clothes they are drawn in.
  [["Grunt", 201, 85], ["Beauty", 303, 44], ["Rocker", 303, 45]].each do |clothes, map, id|
    name_event(clothes, :map => map, :event => id)
  end
  name_event("Grunt", :map => 626, :event => 80, :sprite => "trchar057_5")
  name_event(:loc_person, :map => 658, :event => 23)
  [7, 26, 27, 28, 29].each do |id|
    name_event(:loc_exit, :map => 611, :event => id, :when => lambda { |ev| PokeAccess::Locator.transfers?(ev) })
  end
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::RejuvObjects.thing?(args[0]) ? PokeAccess::RejuvObjects.clean(original.call) : PokeAccess::RejuvNaming.clean(original.call)
  end
end
