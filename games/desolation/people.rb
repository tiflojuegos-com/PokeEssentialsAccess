# Who Desolation's character sheets show. The editor names most of its people by a scene note or nothing ("Conbnnnnnie",
# "4 F", "EV018"), while each sheet belongs to one character, a trainer class or a kind of townsperson: the name comes from
# the sheet drawn, and stays unsaid while the character's own line hides it ("???: ...").
module PokeAccess
  module DesolationPeople
    # The character each sheet draws, by its file name less its copy mark, as the game writes the name in their lines.
    CHARACTERS = {
      "CustomAva" => "Ava", "CustomConnor" => "Connor", "CustomEmily" => "Emily", "CustomGardeMaid" => "Mana",
      "CustomGarret" => "Garret", "CustomHardy" => "Hardy", "CustomHardy(m2)" => "Hardy", "CustomHardyFox" => "Hardy",
      "CustomJarrod" => "Jarred", "CustomLilith" => "Lilith", "CustomLilith2" => "Lilith",
      "CustomScarlett" => "Scarlett", "CustomScarlettCres" => "Scarlett", "586-wt - Copy" => "Serenity",
      "quackington" => "Quackington", "trchar002 (2)" => "Nova", "trchar002 (3)" => "Nova", "trchar004" => "Shiv",
      "trchar065 (2)" => "Jinks", "trchar075c" => "Serenity", "trchar084" => "Aderyn", "trchar095" => "Tristan",
      "trchar106m" => "Anna", "trchar107" => "Sena", "trchar108" => "Baron", "trchar120" => "Kuiki",
      "trchar121(b)" => "Amelia", "trchar121(c)" => "Amelia", "trchar121(m)" => "Amelia", "trchar125" => "Rogue",
      "trchar152" => "Elliot", "trchar153" => "Lucas", "trchar214" => "Kuiki", "trchar215" => "Shiv",
      "trchar221" => "Aurora", "trchar222" => "Rosetta", "trchar223" => "Alistair", "trchar224" => "Aaron",
      "trchar225" => "Cedric", "trchar225(2)" => "Cedric", "trchar226" => "Ryder", "trchar226 (1)" => "Ryder",
      "trchar233" => "Heston", "trchar234" => "Reeve", "trchar235" => "Waldenhall", "trchar236" => "Baron",
      "trchar238" => "Dan", "trchar239" => "Myrtle", "trchar241" => "Priz", "trchar246" => "Seyo",
      "trchar248" => "Artem", "trchar249" => "Eden"
    }
    # The characters a stranger would call a woman or a girl; the rest are men and boys.
    WOMEN = %w[Ava Emily Mana Lilith Scarlett Serenity Nova Aderyn Anna Sena Amelia Aurora Rosetta Myrtle Eden]
    # What a character is called in the scenes where the game hides who they are, by the speaker of their first line.
    ALIASES = { "Jarred" => "old man", "Sena" => "girl", "Lucas" => "boy" }
    # The speakers that say no more than the sheet does ("MAN: ...").
    ANYONE = %w[man woman boy girl lady guy fox grunt sailor scientist villager].push("old man")
    # The trainer class the wearers of a sheet fight as: the sheets' numbers are not the classes' own. Only the sheets
    # a sighted player tells by their uniform; the ones townspeople wear too are in KINDS.
    CLASSES = {
      "trchar006 (2)" => "FISHERMAN", "trchar016 (2)" => "BLACKBELT", "trchar019 (3)" => "FIGHTER",
      "trchar026" => "HIKER", "trchar026 (2)" => "HIKER", "trchar031" => "BLACKBELT", "trchar031 (2)" => "BLACKBELT",
      "trchar034" => "BLACKFOXF", "trchar034 (3)" => "BLACKFOXF", "trchar034 (m)" => "BLACKFOXF",
      "trchar039 (2)" => "POKEMONRANGER_M", "trchar040 (2)" => "POKEMONRANGER_F", "trchar043" => "SWIMMER_M",
      "trchar043 (2)" => "SWIMMER_M", "trchar044" => "SWIMMER_F", "trchar044 (2)" => "SWIMMER_F",
      "trchar105" => "TEAMCRESCENT_M", "trchar105a" => "TEAMCRESCENT_M", "trchar105ac" => "TEAMCRESCENT_M",
      "trchar105b" => "TEAMCRESCENT_M", "trchar105c" => "TEAMCRESCENT_M", "trchar106" => "TEAMCRESCENT_F",
      "trchar106a" => "TEAMCRESCENT_F", "trchar119" => "VILLAGER_M", "trchar119a" => "VILLAGER_M",
      "trchar119ag" => "VILLAGER_F", "trchar119g" => "VILLAGER_F", "trchar123" => "BLACKFOXM",
      "trchar123(m)" => "BLACKFOXM", "trchar123_1" => "BLACKFOXM", "trchar123_2" => "BLACKFOXM",
      "trchar237" => "EXPLORER", "trchar240" => "INMATE", "trchar242" => "INMATE", "trchar243" => "INMATE",
      "trchar244" => "INMATE", "trchar245" => "INMATE", "trchar250" => "SWIMMER_M", "trchar251" => "SWIMMER_F"
    }
    # The sheets of townspeople, by who they draw.
    KINDS = {
      :deso_man => ["NPC 07 (2)", "NPC 13", "NPC 13 (2)", "NPC 15", "NPC 15 (2)", "NPC 19", "NPC 19 (2)", "NPC 25 (2)",
                    "CustomBoy1", "trchar008", "trchar009", "trchar009 (2)", "trchar009 (3)", "trchar010",
                    "trchar010 (2)", "trchar013 (2)", "trchar013 (3)", "trchar014", "trchar014 (2)", "trchar015",
                    "trchar015 (2)", "trchar017", "trchar017 (2)", "trchar018", "trchar018 (2)", "trchar019",
                    "trchar019 (2)", "trchar022", "trchar022 (2)", "trchar025", "trchar025 (2)", "trchar028 (2)",
                    "trchar030", "trchar030 (2)", "trchar033 (2)", "trchar035", "trchar035 (2)", "trchar041",
                    "trchar041 (2)", "trchar042 (2)", "trchar048 (2)", "trchar055 (2)", "trchar064 (2)",
                    "trchar072 (2)", "trchar072Dark", "trchar073 (2)", "trchar076 (2)", "trchar109", "trchar111",
                    "trchar112", "trchar122", "trchar124", "trchar126", "trchar127", "trchar135", "trchar154",
                    "trchar156", "trchar157", "trchar212", "trchar213", "trchar220", "trchar227", "trchar228",
                    "trchar229", "trchar232", "trchar250b"],
      :deso_woman => ["NPC 08", "NPC 14", "trchar005 (2)", "trchar006", "trchar006 (3)", "trchar007", "trchar007 (2)",
                      "trchar012", "trchar020", "trchar020 (2)", "trchar020 (3)", "trchar021", "trchar021 (2)",
                      "trchar021 (3)", "trchar021 (4)", "trchar023", "trchar023 (2)", "trchar032", "trchar032 (2)",
                      "trchar032b", "trchar033", "trchar034 (2)", "trchar036", "trchar036 (2)", "trchar036 (3)",
                      "trchar038", "trchar038 (2)", "trchar040", "trchar042", "trchar042 (3)", "trchar051",
                      "trchar053", "trchar055_2", "trchar056 (2)", "trchar060 (2)", "trchar062 (2)", "trchar063 (2)",
                      "trchar074 (2)", "trchar088 (2)", "trchar089", "trchar089 (2)", "trchar112 (2)", "trchar121",
                      "trchar155", "trchar251b", "trcharDark023"],
      :deso_boy => ["trchar037", "trchar037 (3)", "trchar047", "trchar047 (2)", "trchar075 (2)"],
      :deso_girl => ["NPC 26", "trchar033 (3)", "trchar033 (oof)", "trchar048", "trchar048 (3)", "trchar054 (2)",
                     "trchar075b"],
      :deso_old_man => ["NPC 18", "trchar016", "trchar016 (3)", "trchar037 (2)"],
      :deso_old_woman => ["NPC 11", "NPC 11 Dark", "trchar247"],
      :deso_scientist => ["trchar011", "trchar011 (2)", "trchar028", "trchar029", "trchar029 (2)", "trchar029(2)"],
      :deso_sailor => ["NPC 12", "trchar027", "trchar027 (2)", "trchar027(1)"],
      :deso_nurse => ["NPC 16", "NPC 16 (2)"],
      :deso_guard => ["NPC 32"],
      :deso_police => ["NPC 01", "NPC 01 (2)"],
      :deso_worker => ["trchar144"],
      :deso_waitress => ["trchar231"],
      :deso_dj => ["trchar230", "trchar230Quack"],
      :deso_ghost => ["trchar235_ghost"]
    }
    # The editor names that say who someone is on a sheet others wear too, downcased and without their copy number: said
    # as they stand (nil) or by the words the game gives them.
    NAMED = {
      "angela" => nil, "arthur" => nil, "barte" => "Bartender", "booker" => nil, "brandon" => nil, "brutus" => nil,
      "daisy" => nil, "eliza" => nil, "finn" => nil, "jason" => nil, "larry" => nil, "leah" => nil, "mira" => nil,
      "richie" => nil, "sarine" => nil, "serene" => nil, "tim" => nil, "udo" => nil, "rufus" => nil, "dufus" => nil,
      "tony" => nil, "alby" => nil, "richard" => nil, "adrien" => nil, "joey" => nil, "managerevie" => "Evie",
      "builderbob" => "Bob", "clarke" => nil, "agent" => nil, "bouncer" => nil, "bouncer l" => "Bouncer",
      "bouncer r" => "Bouncer", "captain" => nil, "cashier" => nil, "chief" => nil, "commander" => nil,
      "day care man" => nil, "jinx scientist" => nil, "jinx apprentice" => nil, "jinx scientist matt" => "Matt",
      "damaged jinx scientist" => "Jinx Scientist", "damaged grid scientist" => "Jinx Scientist", "judge" => nil,
      "librarian" => nil, "warden" => nil, "skipper" => nil, "professor" => nil, "poacher" => nil,
      "gemologist (fq)" => "Gemologist", "hidden power checker" => nil, "exp trainer" => nil, "exptrainer" => "EXP Trainer",
      "credit shop" => nil, "lottery" => "Lottery Corner", "tm shop owner" => nil, "delicacies vendor" => nil, "wing vendor" => nil,
      "nectar vendor" => nil, "revive vendor" => nil, "galarica vendor" => nil, "ev item vendor" => nil,
      "market dealer" => nil, "yampheal move tutor" => "Move Tutor", "head archie" => "Archie", "head archie2" => "Archie"
    }
    # The sheets that draw their wearer stretched out on the floor.
    LYING = ["trchar004 - Copy (2)", "trchar033 (oof)", "trchar034 (3)", "trchar105a", "trchar105b", "trchar121(c)",
             "trchar123_1", "trchar123_2", "trchar226 (1)"]
    # The player's own sheets, worn by the body left behind and by passers-by.
    PLAYER_SHEET = /\A(boy|girl|nb)[12]?_(?:walk|run)\z/
    PLAYER_KINDS = { "boy" => :deso_boy, "girl" => :deso_girl, "nb" => :loc_person }
    # A mark Windows leaves on a copied sheet.
    COPY = /(?:\s*-\s*Copy)+(?:\s*\(\d+\))?\z/

    @kinds = nil

    # What the locator calls someone drawn on a person's sheet; nil for another sheet, a trainer the core names by their
    # battle and anyone it names by what they do (the PC, the nurse).
    def self.event_name(ev)
      sheet = plain(ev.character_name.to_s)
      return nil unless person_sheet?(sheet)
      loc = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev) || loc.pc_event?(ev) || loc.healing_attendant?(ev) ||
                    loc.item_ball?(ev) || (loc.battle_class(ev) && loc.trainer_named?(loc.own_name(ev)))
      name = person(ev, sheet)
      LYING.include?(ev.character_name.to_s) ? PokeAccess::I18n.t(:deso_lying, :name => name) : name
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A sheet's file name less its copy mark, but for the one whose copy draws someone else (CHARACTERS).
    def self.plain(sheet)
      CHARACTERS.key?(sheet) ? sheet : sheet.sub(COPY, "")
    end

    # Whether a sheet draws someone these tables know.
    def self.person_sheet?(sheet)
      CHARACTERS.key?(sheet) || CLASSES.key?(sheet) || !kind(sheet).nil?
    end

    # Who stands there: the sheet's character, unless their line hides them, or someone of a sheet many wear.
    def self.person(ev, sheet)
      who = CHARACTERS[sheet]
      return anyone(ev, sheet) unless who
      hidden = PokeAccess::Locator.hidden_speaker?(ev) || (ALIASES.key?(who) && PokeAccess::Locator.text_speaker(ev).to_s.downcase == ALIASES[who])
      hidden ? PokeAccess::I18n.t(WOMEN.include?(who) ? :deso_woman : :deso_man) : who
    end

    # Someone on a sheet many wear: a ghost where the map draws them see-through, the editor's name when it says who
    # they are (NAMED), the speaker of their first line unless it is one of the cast talking to them or a word that
    # names no one (ANYONE), the shopkeeper, else who the sheet draws.
    def self.anyone(ev, sheet)
      loc = PokeAccess::Locator
      own = loc.own_name(ev).sub(/[\s\d]+\z/, "")
      return PokeAccess::I18n.t(:deso_ghost) if own == "Ghost"
      return stranger(sheet) if loc.hidden_speaker?(ev)
      key = own.downcase
      return NAMED[key] || loc.said_name(own) if NAMED.key?(key)
      speaker = loc.text_speaker(ev)
      return PokeAccess::Util.capitalized(speaker) if speaker && speaker =~ /\A[A-Z]+\z/ && names?(speaker)
      return speaker if speaker && names?(speaker)
      loc.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : stranger(sheet)
    end

    # Whether a speaker names the one on a sheet many wear.
    def self.names?(speaker)
      !ANYONE.include?(speaker.downcase) && !CHARACTERS.values.any? { |who| who.downcase == speaker.downcase }
    end

    # Who a sheet draws to someone who does not know them: its class or the kind of townsperson.
    def self.stranger(sheet)
      class_title(sheet) || PokeAccess::I18n.t(kind(sheet) || :loc_person)
    end

    # The title of the class a sheet's wearers fight as, or nil.
    def self.class_title(sheet)
      type = CLASSES[sheet]
      type && PokeAccess::Locator.trainer_class_name(type)
    end

    # The kind of townsperson a sheet draws, as a text key, or nil.
    def self.kind(sheet)
      unless @kinds
        @kinds = {}
        KINDS.each { |key, sheets| sheets.each { |s| @kinds[s] = key } }
      end
      @kinds[sheet] || (sheet =~ PLAYER_SHEET ? PLAYER_KINDS[$1] : nil)
    end
  end
end

PokeAccess::Game.define("desolation") do
  event_name { |ev| PokeAccess::DesolationPeople.event_name(ev) }
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    PokeAccess::DesolationPeople.class_title(PokeAccess::DesolationPeople.plain(args[0].to_s)) || original.call
  end
end
