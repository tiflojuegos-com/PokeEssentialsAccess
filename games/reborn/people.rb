# Who Reborn's character sheets show. The editor names most of its cast by an initial, a scene note or nothing ("Sa",
# "Cain5-", "EV018"), while each sheet belongs to one character, a trainer class or a kind of townsperson: the name comes
# from the sheet drawn, and stays unsaid while the character's own line hides it ("???: ...").
module PokeAccess
  module RebornPeople
    # The character each sheet draws, by its number and, where a letter changes who it is, by both, as the game writes
    # the name in their lines.
    CHARACTERS = {
      "15" => "Julia", "17" => "Ame", "18" => "Victoria", "23" => "Cain", "29" => "Fern", "52" => "Florinia",
      "65" => "Aster", "66" => "Eclipse", "67" => "Sirius", "68" => "Shelly", "69" => "Amaria", "70" => "ZEL",
      "70b" => "Zero", "70c" => "Zero", "71" => "Taka", "72" => "Heather", "73" => "Corey", "74" => "Borealis",
      "76" => "Saphira", "77" => "Shade", "78" => "Shade", "79" => "Shade", "80" => "Solaris", "81" => "Anna",
      "82" => "Noel", "83" => "Sigmund", "84" => "Laura", "85" => "Charlotte", "87" => "Kiki", "88" => "Titania",
      "89" => "Lin", "90" => "Cal", "91" => "Kiki", "92" => "Aya", "93" => "Hardy", "94" => "Lana", "95" => "Bennett",
      "96" => "Serra", "97" => "El", "97c" => "Elias", "97d" => "Elias", "97f" => "Elias", "98" => "Saphira",
      "99" => "Laura", "102" => "Elizabeth", "103" => "Elena", "105" => "Radomus", "106" => "Luna", "106c" => "Lukah",
      "107" => "Adrienn", "108" => "Arclight", "109" => "Simon", "111" => "Archer", "112" => "Maxwell",
      "115" => "Terra", "116" => "Samson", "117" => "Ringmaster", "118" => "Ciel", "132" => "Blake", "135" => "Aster",
      "136" => "Eclipse", "146" => "Randall", "147" => "Marcello", "149" => "Eve", "150" => "Lumi", "151" => "Euphie",
      "157" => "Zina", "158" => "Sandy", "159" => "Lottie", "163" => "Azer", "164" => "Lin", "165" => "Cass",
      "168" => "Seacrest", "169" => "Danielle", "170" => "Nyu", "171" => "Craudburry", "172" => "Indra",
      "173" => "McKrezzy", "174" => "Chief", "175" => "Kanaya", "176" => "Murmina", "177" => "Bee",
      "178" => "Europa", "179" => "Bouffalant Bill", "180" => "Mael", "183" => "Flora", "184" => "Sigmund", "187" => "Breslin",
      "188" => "Shannon", "189" => "Taube", "190" => "Shelly", "191" => "Ace", "192" => "Tesla", "193" => "Amber",
      "194" => "Jan", "195" => "Shiv", "205" => "Ikaru", "206" => "Crim", "207" => "Autumn", "208" => "Vulpes",
      "209" => "Perry", "210" => "Azzie"
    }
    # The other names a sheet's wearer goes by, by its number, said on the pages whose own first line gives them.
    ALIASES = { "24" => %w[Simon], "97" => %w[Elias], "103" => %w[Heather] }
    # The editor names that say what one of the cast does, told after who they are.
    ROLES = ["move tutor"]
    # The characters the asylum's two sheets draw, by sheet, facing and pattern.
    ASYLUM = {
      ["asylum4", 2, 0] => "Arclight", ["asylum4", 2, 1] => "Aya", ["asylum4", 2, 2] => "Amaria",
      ["asylum4", 2, 3] => "Rini", ["asylum4", 4, 0] => "Luna", ["asylum4", 4, 1] => "Eve", ["asylum4", 4, 2] => "Blake",
      ["asylum4", 4, 3] => "Taka", ["asylum4", 6, 0] => "Titania", ["asylum4", 6, 1] => "Charlotte",
      ["asylum4", 6, 2] => "Serra", ["asylum4", 6, 3] => "Lin", ["asylum4", 8, 0] => "Saphira",
      ["asylum4", 8, 1] => "Ciel", ["asylum4", 8, 2] => "Shelly", ["asylum5", 2, 0] => "Victoria",
      ["asylum5", 2, 1] => "Ame", ["asylum5", 2, 2] => "Terra", ["asylum5", 2, 3] => "Ace", ["asylum5", 4, 0] => "Cain"
    }
    # The trainer class the wearers of a numbered sheet fight as: the sheets' numbers are not the classes' own.
    CLASSES = {
      2 => "BATTLEGIRL", 4 => "HIKER", 6 => "FISHERMAN", 7 => "LADY", 8 => "TechNerd", 9 => "PoliceOfficer",
      14 => "Casanova", 16 => "BLACKBELT", 19 => "YOUNGSTER", 21 => "LADY", 24 => "MeteorGrunt",
      25 => "MeteorGrunt_090", 28 => "GENTLEMAN", 32 => "StreetRat", 34 => "NatureGirl", 35 => "StreetRat",
      39 => "StreetRat", 44 => "COOLTRAINER_Female", 48 => "PSYCHIC_Male", 50 => "RANGERF", 54 => "HIKER",
      60 => "RANGERF", 61 => "PSYCHIC_Male", 62 => "BATTLEGIRL", 86 => "Orderly", 100 => "MeteorGrunt",
      101 => "MeteorGrunt", 104 => "PoliceOfficer", 110 => "Cultist", 113 => "MeteorKnight",
      114 => "MeteorDame", 119 => "Clown", 120 => "COOLTRAINER_Male", 121 => "Doxy",
      122 => "Punk", 123 => "AQUA1", 124 => "MAGMA1", 125 => "MAGMA2", 126 => "AQUA2", 127 => "Casanova",
      129 => "MeteorDame", 130 => "AceTrainerM", 131 => "AceTrainerF", 133 => "MeteorAceF", 134 => "MeteorAceM",
      137 => "NWCultist", 138 => "NWOrderly", 139 => "NWOrderlyF", 140 => "OrderlyF", 141 => "CultistF",
      142 => "NWCultistF", 143 => "CUEBALL", 144 => "HARDHAT", 148 => "KNIGHT", 161 => "SPIRITM", 162 => "SPIRITF",
      166 => "SWIMMERBOI", 167 => "SWIMMERGRIL", 181 => "PSYCHIC_Female", 185 => "POACHERM", 186 => "POACHERF",
      203 => "PkMnRANGER_Male", 204 => "GUITARIST"
    }
    # What a sheet shows of its wearer besides who they are, by number and letter: lying down, frozen or turned to stone.
    STATES = {
      :rbn_on_ground => %w[23b 69c 70c 71b 71d 76b 80c 81b 82b 92b 98 99 100 101 101b 129b 137b 164b],
      :rbn_frozen => %w[133b], :rbn_stone => %w[29c]
    }
    # The sheet of the checkpoint's sleeping guards, which facing down draws a stack of papers instead.
    PAPERS = "trchar104"
    # The sheets of townspeople who fight no one, by who they draw.
    TOWNSPEOPLE = {
      :rbn_man => ["trchar003", "trchar012", "trchar027", "trchar030", "trchar041", "trchar042", "trchar049",
                   "trchar055", "trchar058", "trchar059", "trchar064", "trchar153", "NPC 05", "NPC 07", "NPC 13",
                   "NPC 17", "NPC 20", "NPC 24", "NPC 25"],
      :rbn_woman => ["trchar005", "trchar011", "trchar031", "trchar033", "trchar036", "trchar040", "trchar051",
                     "trchar053", "trchar055_2", "trchar056", "trchar063", "trchar154", "NPC 04", "NPC 08", "NPC 19",
                     "NPC 22", "NPC 23", "NPC 28"],
      :rbn_boy => ["trchar010", "trchar013"],
      :rbn_girl => ["trchar020", "trchar026", "NPC 26"],
      :rbn_child => ["trchar043"],
      :rbn_old_man => ["trchar037", "NPC 10", "NPC 18"],
      :rbn_old_woman => ["trchar038", "NPC 11", "NPC 14"],
      :rbn_scientist => ["trchar045", "trchar047", "trchar057", "NPC 15"],
      :rbn_sailor => ["trchar046"],
      :rbn_chef => ["NPC 09"],
      :rbn_nurse => ["trchar022"]
    }
    # The editor names that say who someone is on a sheet others wear too, downcased and without their copy number: said
    # as they stand (nil) or by the name their lines give them.
    NAMED = {
      "move tutor" => nil, "day care man" => nil, "move deleter" => nil, "hidden power checker" => nil, "bouncer" => nil,
      "guard" => nil, "officer" => nil, "doctor" => nil, "waitress" => nil, "street rat" => nil, "thug" => nil,
      "clerk" => nil, "conductor" => nil, "fossil reviver" => nil, "berry vendor" => nil, "alduous" => nil,
      "endalduous" => "Alduous", "allyssa" => nil, "angela" => nil, "bishop" => nil, "callie" => nil,
      "christina" => nil, "danielle" => nil, "david" => nil, "demian" => nil, "john" => nil, "roth" => nil,
      "ramsey" => nil, "eustace" => nil, "felicia" => nil, "ichorus" => nil, "lady mirra" => nil, "margo" => nil,
      "willow" => nil, "nihil" => nil, "break" => nil, "raquel" => nil, "jackie" => nil, "grey" => nil, "tara" => nil,
      "tez" => nil, "santiago" => nil, "looker" => nil, "corin" => "Corin-Rouge",
      "corin!" => "Corin-Rouge", "corinsdd" => "Corin-Rouge", "su" => "Suzy", "suzyend" => "Suzy",
      "percy" => "Miss Percy", "ms percy" => "Miss Percy", "endpercy" => "Miss Percy"
    }
    # A character sheet's file name: its number and the letter of a variant.
    SHEET = /\Atrchar0*(\d+)([a-z]?)(?:_\d+)?\z/
    # The player's own sheets, worn by the body left behind while someone else is played.
    PLAYER_SHEET = /\A(?:boy|girl|nb)2?_(?:walk|run)\z/
    # A line's speaker, past its text codes: "???" while they have not said their name.
    LINE_SPEAKER = /\A(?:\\[A-Za-z]+(?:\[[^\]]*\])?)*\s*(\?\?+|[^:]{1,30}?) ?:/

    # What the locator calls someone drawn on a character's sheet; nil for another sheet, a trainer named for their sight
    # and the attendant who heals, named by the core.
    def self.event_name(ev)
      sheet = ev.character_name.to_s
      return nil unless person_sheet?(sheet)
      loc = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev) || loc.trainer_named?(loc.own_name(ev)) ||
                    loc.healing_attendant?(ev) || loc.item_ball?(ev)
      person(ev, sheet)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether a sheet draws people: the trainers', the townspeople's, the player's or the asylum's cast.
    def self.person_sheet?(sheet)
      sheet =~ SHEET || sheet =~ /\ANPC \d+\z/ || sheet =~ PLAYER_SHEET || sheet =~ /\Aasylum[45]\z/ ? true : false
    end

    # Who stands there: the player's own body, the sheet's character, or someone of a sheet many wear.
    def self.person(ev, sheet)
      return player_name if sheet =~ PLAYER_SHEET
      return PokeAccess::I18n.t(:rbn_papers) if sheet == PAPERS && ev.direction == 2
      return ASYLUM[[sheet, ev.direction, ev.pattern]] || PokeAccess::I18n.t(:rbn_silhouette) if sheet =~ /\Aasylum/
      who = character(sheet)
      with_state(who && !unnamed?(ev) ? cast(ev, sheet, who) : anyone(ev, sheet), sheet)
    end

    # One of the cast by name, or by the other name their line gives them (ALIASES), with the role the editor names them
    # by (ROLES).
    def self.cast(ev, sheet, who)
      loc = PokeAccess::Locator
      said = opened(loc.text_speaker(ev))
      name = aliased?(sheet, said) ? said : who
      role = loc.own_name(ev)
      ROLES.include?(role.downcase) ? "#{name}, #{role}" : name
    end

    # Whether a name is another one the wearer of a sheet goes by.
    def self.aliased?(sheet, name)
      m = SHEET.match(sheet)
      m && (ALIASES[m[1]] || []).include?(name) ? true : false
    end

    # A name with what the sheet shows of its wearer (STATES), or alone.
    def self.with_state(name, sheet)
      m = SHEET.match(sheet)
      state = m && STATES.find { |_key, sheets| sheets.include?("#{m[1]}#{m[2]}") }
      state ? PokeAccess::I18n.t(state[0], :name => name) : name
    end

    # The player's own name, which the trainer card keeps aside while someone else is played, or a person's word before it
    # is chosen.
    def self.player_name
      card = $Trainer
      kept = character(($game_player.character_name rescue nil).to_s) ? (card.tempname rescue nil) : nil
      name = (kept || (card.name rescue nil)).to_s
      name.empty? ? PokeAccess::I18n.t(:loc_person) : name
    end

    # Runs the game's change of who is played and says who it is now, when it is another character: the quests with two
    # characters swap them on a key, and only the sheet shows it.
    def self.played_change
      before = character($game_player.character_name.to_s)
      result = yield
      now = character($game_player.character_name.to_s)
      PokeAccess.speak(PokeAccess::I18n.t(:rbn_played, :name => now || player_name), false) if now != before
      result
    end

    # The character a sheet draws, or nil.
    def self.character(sheet)
      m = SHEET.match(sheet)
      m && (CHARACTERS["#{m[1]}#{m[2]}"] || CHARACTERS[m[1]])
    end

    # Someone who has not said their name, or on a sheet many wear: the editor's name when it says who they are (NAMED),
    # the speaker of their first line unless it is one of the cast talking to them, the shopkeeper, else who the sheet
    # draws.
    def self.anyone(ev, sheet)
      loc = PokeAccess::Locator
      return loc.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : stranger(sheet) if unnamed?(ev)
      own = loc.own_name(ev).sub(/\d+\z/, "")
      key = own.downcase
      return NAMED[key] || opened(loc.said_name(own)) if NAMED.key?(key)
      speaker = opened(loc.text_speaker(ev))
      return speaker unless speaker.empty? || (CHARACTERS.value?(speaker) && !aliased?(sheet, speaker))
      loc.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : stranger(sheet)
    end

    # A name with each word opening in a capital, words all in capitals brought down ("KID", "OLD MAN", "david").
    def self.opened(name)
      name.to_s.split(" ").map { |w| w =~ /[a-z]/ ? w.sub(/\A[a-z]/) { |c| c.upcase } : PokeAccess::Util.capitalized(w) }.join(" ")
    end

    # Who a sheet draws to someone who does not know them: its class, the kind of townsperson, else a person.
    def self.stranger(sheet)
      m = SHEET.match(sheet)
      klass = m && class_title(m[1].to_i)
      return klass if klass
      kind = TOWNSPEOPLE.find { |_key, sheets| sheets.include?(sheet) }
      PokeAccess::I18n.t(kind ? kind[0] : :loc_person)
    end

    # The title of the class a numbered sheet's wearers fight as, or nil.
    def self.class_title(number)
      type = CLASSES[number]
      type && PokeAccess::Locator.trainer_class_name(type)
    end

    # True while the live page hides its speaker's name: its first line does, or for one of the cast, a line before any
    # under their own name.
    def self.unnamed?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      who = character(ev.character_name.to_s)
      speakers(list).each do |name|
        return true if name =~ /\A\?/
        return false if who.nil? || names?(name, who)
      end
      false
    end

    # Whether a line's speaker is one of the cast, by their name, a title before it ("DR. SIGMUND") or its start ("ARC").
    def self.names?(said, who)
      said = said.to_s.downcase
      !said.empty? && (who.downcase.index(said) == 0 || said.split(" ").include?(who.downcase))
    end

    # Who speaks each message of a page that opens with a name, in order; its first message counts even with none ("").
    def self.speakers(list)
      out = []
      list.each do |c|
        next unless (c.code rescue 0) == 101
        name = PokeAccess::Util.utf8(c.parameters[0].to_s)[LINE_SPEAKER, 1]
        out << name.to_s if name || out.empty?
      end
      out
    end
  end
end

PokeAccess::Game.define("reborn") do
  event_name { |ev| PokeAccess::RebornPeople.event_name(ev) }
  kernel("pbChangePlayer", :around) { |_args, nxt| PokeAccess::RebornPeople.played_change { nxt.call } }
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    m = PokeAccess::RebornPeople::SHEET.match(args[0].to_s)
    (m && PokeAccess::RebornPeople.class_title(m[1].to_i)) || original.call
  end
end
