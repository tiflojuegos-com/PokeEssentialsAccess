# Who and what Ashen Frost's events are. The game names nearly everyone in the name box of their own messages, by the name
# or the word the player knows them by at that point ("???", "Lab Manager", later "Allan"), while the editor's names tell who
# someone will turn out to be, call the cast by pet names ("Twociano") or say what an event is for ("Block", "Item Giver"). An
# event is said by its box; without one, by who its sheet draws; and a Pokemon by its species or by the name the game gives it.
module PokeAccess
  module AshenNaming
    # A message's name box, its name in $1, "\xn[Name]" or "\xn[Name,colour,...]", and in $2 the "b" of a man's line ("\b")
    # or the "r" of a woman's ("\r").
    BOX = /\\xn\[\s*([^\],]*)[^\]]*\]?\s*(?:\\([br]))?/i
    # The box of the player's own line.
    PLAYER = /\\PN/i
    # The name the game hides.
    HIDDEN = /\A\?+\z/

    # A character's sheet, the word after its family in $1: "Character_Luciano_Young", "Serenity_Radon", "Kiddo_Alice".
    CAST_SHEET = /\A(?:Character|Serenity)_(?!Casino)([A-Za-z.]+(?:\s[A-Z][a-z]+)?)|\AKiddo_(Alice|Ano|Henry|Ivan|Julio|Kalvin)/
    # Sheets of someone in the dark, or who does not give their name.
    SHROUDED = /\A(?:Character_.*Silhouette|Silhouette_|Character_(?:Nova\z|Ghostlady))/
    # The cast's other sheets, by how their names start.
    WALKERS = [[/\ASyl_/, "Sylvester"], [/\ACai_/, "Mordecai"], [/\ALucile_/, "Lucile"], [/\AGangster_5\z/, "Lue"]]
    # The word of a sheet => the name the game's boxes give who it draws, where the two differ.
    CALLED = {
      "Luenerino" => "Rosewell", "Louis" => "Rosewell", "Lucy" => "Lucile", "Bodyguard" => "The Python", "Boss" => "Leo",
      "Chief" => "Leo", "Bird Lady" => "Mrs. Scottsborough", "Daycare" => "Mr. Palermo", "Richler" => "Mlle. Richler",
      "Duchampe" => "Mlle. Duchampe", "Granddaughter" => "Violet", "Dem" => "DemICE", "Ekat" => "Josie",
      "Delibirdman" => "Ninja Master", "Criminal" => "Mordecai", "Serenity" => "Lab Manager"
    }
    # What else the boxes call one of the cast: a word of theirs, or the whole box where its words are not theirs alone.
    ALIASES = {
      "Luciano" => %w[lucy alley], "Leo" => %w[leonardo chief], "Arturo" => %w[sullivan], "Lucile" => %w[lonardo],
      "The Python" => %w[pascal bodyguard], "Rosewell" => %w[roswell], "Lab Manager" => ["allan", "strange smell"],
      "Mrs. Scottsborough" => %w[scottsborough], "Montague" => %w[dad], "Marcellus" => %w[dad], "Valentina" => %w[val],
      "Lue" => %w[criminal], "Cathy" => %w[waitress], "Waitress" => %w[cathy], "Violet" => %w[girl], "Francis" => ["caterer", "sweat man", "fan"],
      "Cordelia" => %w[employee], "Judge" => %w[speaker], "Juno" => ["brutus and bruno's sister"], "Patterson" => %w[gentleman],
      "Sylvester" => ["trainer smell", "sad smell"], "Eloise" => ["cousin smell"]
    }
    # The words the boxes call someone by while they pass for another, by the sheet they do it in.
    DISGUISES = { "Character_Hawkestone_Fake" => %w[luciano] }
    # The words of the cast's names: a box with one of them on someone else's page is not that event's own.
    CAST_WORDS = %w[sylvester mordecai arturo sullivan scottsborough lucile lonardo luciano lucy pascal python cordelia eloise
                    juno ramira sammy angeline priya jade rosewell leo leonardo adamant lustrous dominic raphael lue hart
                    philippe richler duchampe violet spurl sylvane sean sawyer maisy natalie montague marcellus madesto maya
                    henry alice ano ivan julio kalvin radon cobalt zirconium palladium rubidium iodine bruce charley francis
                    fraser cathy hawkestone patterson palermo artanis felicia truffles fearow silva monty allan
                    argon krypton xenon neon helium gallium eclipse scythe moredcai mordeai mordeca]
    # The extras' sheets that draw a woman or a girl; every other of theirs draws a man or a boy.
    WOMEN = /\ANPC_(?:[3-689]|1[0145-9]|2[0234]|3[137]|4[459]|5[4578]|6[12357]|7[0-49]|8[01347]|91|99|10[0789]|11[2356]|
                      12[239]|13[0356]|14[345]|15[0-3])(?:_|\z)|\ANPC\s22\z|\AKiddo_F_|\ACostume_Bee|
             \ADisguise_(?:Buizel|Mincino|Skitty)|\ACharacter_Casino_F/x
    # The boxes of the cast that are a word and not a name.
    CAST_TITLES = %w[Judge]
    # Boxes that are no event's own on some maps, by their name: whom the player controls for a scene there, and the officer
    # whose fight Carmen takes over.
    NO_EVENT = { "Carmen" => [739, 740, 741], "Marco" => [617], "Franky" => [44], "Graham" => [66, 68, 69, 71, 72],
                 "Severn" => [469, 470, 471, 477, 677, 678], "Manager" => [82], "Plllfffbt" => [549, 586], "Useless" => [741] }
    # The words of the boxes that say someone sells.
    SELLER = /vendor|shopkeep|cashier|clerk|sales|seller|attendant/i
    # Whoever someone is told by in a box: "Cordelia's".
    OWNER = /\S+'s\b/
    # The sheets of someone asleep or passed out.
    ASLEEP = /_Sleeping/
    # The part of a sheet's name that tells who it draws, less their pose: "NPC_10" of "NPC_10_Book".
    WEARER = /\A[^_]+(?:_[^_]+)?/
    # Words of a name that tell no one apart.
    LOOSE_WORDS = %w[the of a mr mrs mlle]

    # What an extra is by their sheet, for one who says nothing: a word of lang/, or a string where the game's boxes have a
    # word of its own for them.
    EXTRAS = [
      [/\ANPC_(?:1|2|111)\z/, :ashen_who_youngster], [/\ANPC_(?:3|4|112|113)\z/, :ashen_who_lass],
      [/\ANPC_(?:5|6|33|37|109|115)\z/, :if_ka_woman], [/\ANPC_(?:7|117|118|119|134)\z/, :if_man],
      [/\ANPC_(?:8|9)\z/, :ashen_who_psychic], [/\ANPC_1[01](?:_|\z)/, :ashen_who_beauty],
      [/\ANPC_(?:12|13|31)(?:_|\z)/, "\"Cool\" Trainer"], [/\ANPC_(?:14|15|23|24|133)\z/, :if_ka_waitress],
      [/\ANPC_1[67]\z/, :if_receptionist], [/\ANPC_(?:18|19|143)\z|\ANPC 22\z/, :zlair_ev_nurse],
      [/\ANPC_(?:20|49)\z/, :ashen_who_biologist], [/\ANPC_2[12]\z/, :ashen_who_barista], [/\ANPC_25\z/, :arm_n_police],
      [/\ANPC_26\z/, :ashen_who_artist], [/\ANPC_28\z/, :if_ka_cook], [/\ANPC_(?:29|30|48|131)(?:_|\z)/, :ashen_who_ninja],
      [/\ANPC_(?:32|121|122|123)(?:_|\z)/, "Kiddo"], [/\ANPC_3[45](?:_|\z)/, :zlair_ev_blackbelt],
      [/\ANPC_3[89]\z/, :ashen_who_guide], [/\ANPC_4[0-3]\z/, :bdx_saturni_gentleman],
      [/\ANPC_(?:44|45|108|116)\z/, :ashen_who_lady], [/\ANPC_4[67](?:_|\z)/, :ashen_who_bouncer],
      [/\ANPC_51\z/, :ashen_who_mime], [/\ANPC_5[2-8](?:_|\z)/, "Denial Denizen"], [/\ANPC_6[01]\z/, :ashen_who_tourist],
      [/\ANPC_6[23]\z/, :ashen_who_rich_girl], [/\ANPC_6[4-79]\z/, :zlair_ev_scientist], [/\ANPC_68\z/, :ashen_who_enforcer],
      [/\ANPC_(?:7[0-8]|95|12[4-7])(?:_|\z)/, "Lafayette"], [/\ANPC_(?:79|80)\z/, :ashen_who_model],
      [/\ANPC_8[12]\z/, :ashen_who_usher], [/\ANPC_8[3-6]\z/, :arm_n_actor], [/\ANPC_(?:87|140)\z/, :ashen_who_reporter],
      [/\ANPC_(?:88|89|139)\z/, :ashen_who_cameraman], [/\ANPC_90\z/, :loc_shopkeeper], [/\ANPC_91\z/, :ashen_who_cashier],
      [/\ANPC_92\z/, "Number Man"], [/\ANPC_9[78]\z|\ANPC 29\z/, :rea_ev_old_man], [/\ANPC_(?:99|100)\z/, :rea_ev_old_woman],
      [/\ANPC_10[12]\z/, :ashen_who_hipster], [/\ANPC_10[34]\z/, :ashen_who_rich_boy], [/\ANPC_10[56]\z/, :ap_ev_worker],
      [/\ANPC_107\z/, :ap_girl], [/\ANPC_110\z/, :ap_boy], [/\ANPC_128\z/, :ashen_who_punk], [/\ANPC_129\z/, :ashen_who_punk],
      [/\ANPC_130\z/, "Serenity Trainer"], [/\ANPC_132\z/, :rea_ev_hiker], [/\ANPC_13[56]\z/, :if_businesswoman],
      [/\ANPC_13[78]\z/, :if_businessman], [/\ANPC_14[4-7]\z/, :rea_ev_student], [/\ANPC_14[89]\z/, :ashen_who_sailor],
      [/\ANPC_15[01]\z/, :ashen_who_weather], [/\ANPC_15[2-5]\z/, "Shiny Trainer"], [/\AKiddo_/, "Kiddo"],
      [/\AGangster_/, :ashen_who_gangster], [/\Adoctorino_/, :ashen_who_doctor], [/\Afisherman_/, :ashen_who_fisherman],
      [/\ACostume_Bee/, :ashen_who_bee], [/\ADisguise_(?:Buizel|Mincino|Skitty)/, :ashen_who_lady],
      [/\ADisguise_/, :bdx_saturni_gentleman], [/\ACharacter_Casino/, :ashen_who_casino]
    ]

    # The Pokemon the game calls by a name of their own, as it writes it.
    NICKNAMES = ["Truffles", "Fearow", "Henrietta", "Mercury", "Snipsnaps", "Javier", "Fletch", "Mr. Nibbles", "Rose", "Gelato",
                 "Calisson", "Jellybean", "Marzipan", "Parfait", "Pecan", "Praline", "Pétit Four", "Soufflé", "Strudel",
                 "Tarte Au Sucre", "Tiramisu", "Trifle", "Nanaimo", "Éclaire", "Erable", "Deep Fried Pickle", "Ditto"]
    # The start of a Pokemon's sheet: its national number in $1 and, for a shape of its own, that shape's in $2.
    MON_SHEET = /\A(\d{3,4})[a-z]?(?:_(\d+))?/
    # Truffles' sheets, which the game's other Swinub share, by the number of who each draws.
    SWINUB_SHEET = /\ATruffles_walk(?:_(\d))?\z/
    SWINUB_LINE = { nil => "220", "1" => "221", "2" => "221", "3" => "473" }
    # Two Pokemon on one sheet, in the editor's words.
    PAIR = /\s(?:and|&)\s/
    # Sheets numbered as another species than the one they draw.
    MISNUMBERED = { "745" => "744", "770" => "769" }
    # Shapes of a Pokemon's sheet that are not to be told as it: an egg, one only guessed at in the dark.
    NOT_ITSELF = /\A(?:175_Egg|142_1_Shadow|399_appear|579_Tank|805_Brick)/
    # The sheet of the one in the dark that shows its eyes alone.
    EYES_SHEET = "142_1_Shadow"
    # The letters of Unown's sheets, by their shape number.
    LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ!?"

    # The mapper's notes in a name: what follows a name in parentheses, a copy's number or letter, a helper's mark.
    NOTE = /\s*\([^)]*\)?|\\.*\z|\.no\w+|\A(?:Temp|Intro|Final)\s+|\s+(?:Temp|Cutscene)\b/
    COPY = /\s+(?:\d+|[A-Z]|[IVX]+)\z/
    # An event with no sheet that is talked to for whoever stands behind it.
    SPOKEN_FOR = /\A(?:talk(?:ing)?|speak)\s+to\b|\b(?:talk|dialogue)\z/i
    # The statues of the chess board, named with the piece they stand for.
    CHESS_SHEET = /\AGhost_Chess_/
    # The sheets of things the editor's names or the sheet's own would file as people.
    THINGS = /\A(?:Smoke_|light3|Spotlight|Roulette_|Pipes_|Notes_|Machine_|Garbage|HiddenItem|TV_Weather|Pok.{1,2}dolls?_|
                 Suitcase_|Terrain_|Prints_|Poster_|Fireplace|Psychic_|Sign_|Void_|Unown_|Ghost_Eyes_|Ghost_Water_|Ultra_Eyes|
                 elevatorwall|Bold\sand\sBrash|175_Egg|eggmoving|805_Brick|rotom\sforms|Ghost_Chess_|
                 Character_Sylvester_(?:Hat|Clothes|Suitcase)|Character_Lucy_Bow)/x
    # Editor names of things that say what an event is for or how it was made, and the key of what is seen in its place.
    SEEN = [
      [/\Asleeping[\s_]event\z/i, :rea_ev_bed], [/\Asteal\z/i, :ashen_ev_dresser], [/\Afoox\z/i, :rem_o_food],
      [/\As o u\b/i, :ashen_ev_soup], [/\Atest\b/i, :em_dig_spot], [/\A(?:day 3 )?(?:foot)?prin(?:t|ts|s)\z/i, :if_ka_footprints],
      [/\Atp\z/i, :ashen_ev_paper]
    ]
    # Sheets of things whose editor name tells more than they show, or nothing, and the key of what is seen.
    SHEET_SEEN = [
      [/\AGarbage\z/, :bdx_trash_can], [/\AGhost_Eyes_/, :afg_fl_eyes], [/\APipes_/, :if_ho_pipe],
      [/\AObject_Snow_Dug\z/, :afc_smell_dug]
    ]
    # Editor names that tell nobody anything: a note of the scene the event was made for, or of the event itself.
    FILLER = Regexp.new('\A(?:case \w+ intro|(?:window )?climb(?:ing)?|moving on|find|fade out|freeze|pizza .*|take book|size|' \
                        'object|waking up|exploring|flip|help|check|confront|meeting|dialogue|full house|.* follow|moving grass|' \
                        'achoo!?|plot-convenient snow|why do we .*|hide[ -]n[ -]seek.*|elevator npcs|blank filler|return)\z', Regexp::IGNORECASE)
    # The boxes that hold an item, a move for Tutor.net or something else, in a colour each, drawn open on the lower half
    # of their sheet; and the balls that lie on the ground.
    CHEST_SHEET = /\AObjectball_(?:Gift(?:_TM)?|Ghost)\z/
    CHEST_OPEN = [6, 8]
    BALL_SHEET = /\AObject(?:ball_Serenity| ball)\z/
    # The script that teaches Tutor.net a move, the move in $1.
    MOVE_GIFT = /pbTutorNetAdd\(\s*:([A-Z0-9_]+)/
    # A thing's own sheet, what it draws in $1.
    OBJECT_SHEET = /\AObject_+(?!Siblings)([A-Za-z_]+)\z/
    # A door's editor name that tells the scene behind it.
    SCENE_DOOR = /\A(?:event door|alice leaves door|door (?:door|chestra))\z/i
    # The editor's name of the cave mouths that take the player out of one of them at random.
    RANDOM_CAVE = "Random Cave"
    # The elevators' walls, which slide past as they move.
    WALL_SHEET = "elevatorwall"
    # The window a grave's epitaph is read in.
    TOMBSTONE = /\\w\[Tombstone\]/i
    # The line of a spot the mining radar tells of.
    DIG_LINE = /The radar says I can dig here/

    # The name an event goes by in place of its editor's, once per live page; the editor's own for a trainer named for its
    # sight alone, which trainer_name says.
    def self.own_name(own, ev)
      loc = PokeAccess::Locator
      return own if loc.trainer_named?(own)
      loc.verdict(ev, :ashen_name) { name_uncached(own, ev) } || own
    end

    # The uncached name (see own_name). The steam of the spa is drawn with a smell's sheet, and keeps its own name.
    def self.name_uncached(own, ev)
      sheet = ev.character_name.to_s.sub(/\A.*\//, "")
      said = plain(own)
      return spot_name(said, ev) if sheet.empty?
      scent = said =~ /\Asmoke/i ? nil : PokeAccess::AshenScents.key(sheet)
      return PokeAccess::I18n.t(scent) if scent
      return spot_name(said, ev) if sheet =~ /\AHiddenItem/
      return said == "Lucile Obtain" ? PokeAccess::I18n.t(:afe_chess_lucile) : own if sheet =~ CHESS_SHEET
      return chest_name(ev) if sheet =~ CHEST_SHEET
      return PokeAccess::I18n.t(:ashen_ev_fainted) if sheet =~ /\AFainted/ && said =~ /\Afainted\z/i
      return PokeAccess::I18n.t(:afg_fl_eyes) if sheet == EYES_SHEET
      mon = pokemon_name(said, sheet)
      return mon if mon
      return talking_thing(ev, said, sheet) || thing_name(said, sheet, once_someone?(ev)) if thing?(sheet)
      who = identity(ev, said, sheet)
      who == :hidden ? "" : who
    end

    # Who a person is: by the boxes (speaker), else who their sheet draws or the word for an extra's, else the editor's name,
    # "" for one that tells nothing (FILLER); :hidden for one the game has not named yet. Whoever keeps a shop is said to.
    def self.identity(ev, said, sheet)
      who = speaker(ev, sheet)
      who ||= sheet =~ SHROUDED ? :hidden : cast_name(sheet)
      return who if who == :hidden
      shop = PokeAccess::Locator.shop_event?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : nil
      return shop && who !~ SELLER ? "#{who}, #{shop}" : who if who
      shop || extra_name(sheet) || (said =~ FILLER ? "" : said)
    end

    # Whether an event is someone whose name the game still hides.
    def self.hidden?(ev)
      sheet = ev.character_name.to_s.sub(/\A.*\//, "")
      return false if sheet.empty? || thing?(sheet) || sheet =~ MON_SHEET || sheet =~ SWINUB_SHEET
      PokeAccess::Locator.verdict(ev, :ashen_hidden) { identity(ev, plain(ev.name), sheet) == :hidden }
    end

    # An editor's name less its notes and the number or letter that told its copies apart.
    def self.plain(own)
      s = unnoted(own).sub(COPY, "")
      s.empty? ? own.to_s : s
    end

    # An editor's name less its notes.
    def self.unnoted(own); PokeAccess::Util.utf8(own.to_s).gsub(NOTE, "").strip; end

    # Whether a sheet draws a thing: one of THINGS, or what core files as an object.
    def self.thing?(sheet)
      loc = PokeAccess::Locator
      sheet =~ THINGS || sheet =~ loc::OBJECT_SPRITE_RE || loc.doorway_sprite?(sheet) || sheet =~ loc::THING_SHEET_RE ? true : false
    end

    # A thing that talks, by its own box, the one that shares a word with its editor's name and is nobody of the cast's; or
    # nil.
    def self.talking_thing(ev, said, sheet)
      live, before, after = page_sides(ev, sheet)
      [live].concat(before).concat(after).each do |page|
        hit = boxes(page.list).find { |name, _colours| shares_word?(name, said) }
        return hit[0] if hit
      end
      nil
    end

    # What a thing is said by: a key for a sheet or a name that has one (SHEET_SEEN, SEEN); nothing for what is there to be
    # taken, which core says by its item, nor for a note; a door as one; what its sheet draws where the editor's name is
    # someone's; else its name.
    # param sheet the sheet it wears, less its folder
    # param someone whether the editor's name is a person's, though none of the cast's
    def self.thing_name(said, sheet = "", someone = false)
      return "" if sheet =~ BALL_SHEET || said =~ FILLER
      hit = SHEET_SEEN.find { |re, _key| sheet =~ re } || SEEN.find { |re, _key| said =~ re }
      return PokeAccess::I18n.t(hit[1]) if hit
      someone ||= said =~ /\Ablock\b|\Ahidden\s?item\z/i || !(words(said) & CAST_WORDS).empty?
      untold = someone || said =~ SCENE_DOOR || said =~ /\A(?:EV\d+|\s*)\z/
      return PokeAccess::I18n.t(:rea_ev_door) if PokeAccess::Locator.doorway_sprite?(sheet) && untold && said !~ /'s\b/
      return PokeAccess::I18n.t(:loc_big_rock) if someone && sheet == "Psychic_Boulder"
      someone && sheet =~ OBJECT_SHEET ? $1.tr("_", " ") : said
    end

    # Whether an event is a person on another of its pages.
    def self.once_someone?(ev)
      PokeAccess.ivar(ev, :@event).pages.any? { |pg| !cast_name(worn(pg)).nil? || !extra_word(worn(pg)).nil? }
    end

    # A box as it is drawn, open or closed; a closed one by what it holds, where the player has items named.
    def self.chest_name(ev)
      t = PokeAccess::I18n
      return "#{t.t(:loc_chest)}, #{t.t(:loc_container_open)}" if CHEST_OPEN.include?(ev.direction)
      held = PokeAccess::Config.name_items ? held_name(ev) : nil
      held ? t.t(:loc_object_named, :name => held) : "#{t.t(:loc_chest)}, #{t.t(:loc_container_closed)}"
    end

    # The item or the move a box's live page hands over, or nil.
    def self.held_name(ev)
      loc = PokeAccess::Locator
      move = loc.script_call_find(ev, [PokeAccess.ivar(ev, :@list) || []]) { |s| s =~ MOVE_GIFT ? $1 : nil }
      move ? PokeAccess::Data.move_name(move.to_sym) : loc.item_name(ev)
    end

    # Whether the live page reads an epitaph, in the window drawn as a tombstone.
    def self.tombstone?(ev)
      PokeAccess::Locator.list_texts(PokeAccess.ivar(ev, :@list) || []).any? { |text| text =~ TOMBSTONE }
    end

    # What an event with no sheet, or a sparkle, is said by: whoever it is talked to for, a spot to dig, a grave, a sparkle
    # or nothing of its own for a spot the editor calls a hidden item, whoever is heard where one of the cast is talked to
    # unseen, else as a thing.
    def self.spot_name(said, ev)
      text = PokeAccess::Locator.live_text(ev)
      if said =~ SPOKEN_FOR
        who = text.empty? ? nil : speaker(ev, "")
        return who.is_a?(String) ? who : ""
      end
      return PokeAccess::I18n.t(:em_dig_spot) if text =~ DIG_LINE
      return PokeAccess::I18n.t(:hl_gravestone) if tombstone?(ev)
      drawn = !ev.character_name.to_s.empty?
      unnamed = said =~ /\Ahidden\s?item\z/i || (drawn && !(words(said) & CAST_WORDS).empty?)
      return drawn ? PokeAccess::I18n.t(:cons_sparkle) : "" if unnamed && !text.empty?
      name = thing_name(said)
      return unseen_voice(said, ev) if !drawn && name == said && said !~ /'s\b/ && !(words(said) & CAST_WORDS).empty?
      drawn && name.empty? ? PokeAccess::I18n.t(:cons_sparkle) : name
    end

    # Who answers where one of the cast is talked to with nobody drawn, by the live page's boxes: the one the editor's name
    # tells, else the last of several, as the first is whoever asks; "" where only one voice, or none, is heard.
    def self.unseen_voice(said, ev)
      names = boxes(PokeAccess.ivar(ev, :@list) || []).map { |name, _colours| name }
      names.find { |n| !(told_words(n) & words(said)).empty? } || (names.length > 1 ? names.last : "")
    end

    # A Pokemon's name: the one the game gives it (NICKNAMES), else its species by the number of its sheet, with its letter
    # for an Unown; nil for a sheet that draws none, or one not to be told (NOT_ITSELF).
    def self.pokemon_name(said, sheet)
      return nil if sheet =~ NOT_ITSELF
      number = sheet =~ SWINUB_SHEET ? SWINUB_LINE[$1] : nil
      shape = nil
      number, shape = $1, $2 if number.nil? && sheet =~ MON_SHEET
      return nil unless number
      nick = NICKNAMES.find { |n| said =~ /\A#{Regexp.escape(n)}\b/i }
      return said =~ PAIR ? said : nick if nick
      species = species_name(MISNUMBERED[number] || number)
      return nil unless species
      number == "201" ? "#{species} #{LETTERS[shape.to_i, 1]}" : species
    end

    # The species of a national number, or nil; asked of the data, as not every species has a sheet named by its number alone.
    def self.species_name(number)
      id = PokeAccess::Data.optional(:national_species, number.to_i)
      name = id ? PokeAccess::Data.species_name(id).to_s : ""
      name.empty? ? nil : name
    end

    # Who an event is, by the name boxes of its live page, else of the pages it wears the same sheet on: those before it, the
    # nearest first, and those after it only where the live one has no box. :hidden where the game still hides the name; nil
    # where no box tells, or where which one is the event's own cannot be told.
    def self.speaker(ev, sheet)
      live, before, after = page_sides(ev, sheet)
      alone = [before, after].map { |side| side.map { |pg| own_boxes(pg) }.select { |names| names.length == 1 }.flatten }
      [live].concat(before).concat(boxes(live.list).empty? ? after : []).each do |pg|
        name = page_speaker(ev, pg, alone)
        return name =~ HIDDEN ? :hidden : name if name
      end
      nil
    end

    # The box of a page that is the event's own (see speaker), or nil.
    # param alone the boxes that are the only ones it can have on a page before the live one, and on one after it
    def self.page_speaker(ev, page, alone)
      keys = own_words(worn(page))
      return cast_speaker(boxes(page.list).map { |name, _colours| name }, keys) if keys
      editor = unnoted(ev.name)
      exact = boxes(page.list).find { |name, _colours| name.downcase == editor.downcase }
      exact ? exact[0] : extra_speaker(ev, own_boxes(page), worn(page), alone)
    end

    # The box of one of the cast: the one with a word of theirs, or the hidden name said before it.
    # param keys what the boxes call them (see own_words)
    def self.cast_speaker(names, keys)
      names.find { |n| n =~ HIDDEN || keys.include?(n.downcase) || !(told_words(n) & keys).empty? }
    end

    # Which of the boxes an extra can have is theirs: the only one, or the first where it is hidden or no sheet tells more;
    # else the one that shares a word with the editor's name, that is the only one on a page before, that says what their
    # sheet draws or that is the only one on a page after; nil for none of them.
    def self.extra_speaker(ev, names, sheet, alone)
      return names[0] if names.length < 2 || names[0] =~ HIDDEN || sheet.empty?
      drawn = extra_word(sheet).to_s
      sells = drawn =~ SELLER || PokeAccess::Locator.shop_event?(ev)
      told(names.select { |n| shares_word?(n, unnoted(ev.name)) }) || names.find { |n| alone[0].include?(n) } ||
        told(names.select { |n| shares_word?(n, drawn) || (sells && n =~ SELLER) }) || names.find { |n| alone[1].include?(n) }
    end

    # The first of some boxes, less its letter or number where another differs from it by that alone, or nil for none.
    def self.told(names)
      alike = names.select { |n| plain(n) == plain(names[0]) }
      alike.length > 1 ? plain(names[0]) : names[0]
    end

    # The boxes of a page that can be an extra's: none of the cast's, nor one only ever in the colour of the other sex, nor,
    # for someone asleep whom others talk over, one that is not what their sheet draws.
    def self.own_boxes(page)
      sheet = worn(page)
      mine, other = sheet =~ WOMEN ? %w[r b] : %w[b r]
      drawn = extra_word(sheet)
      all = boxes(page.list)
      said = all.reject { |name, colours| cast?(name) || (drawn && colours.include?(other) && !colours.include?(mine)) }
      names = said.map { |name, _colours| name }
      sheet =~ ASLEEP && all.length > 1 ? names.select { |n| shares_word?(n, drawn) } : names
    end

    # Whether a box is no event's own on this map (NO_EVENT).
    def self.no_event?(name); (NO_EVENT[name] || []).include?($game_map.map_id); end

    # Whether a box is one of the cast's.
    def self.cast?(name); CAST_TITLES.include?(name) || !(told_words(name) & CAST_WORDS).empty?; end

    # Whether a box and other words that tell someone share one, the box not being one of the cast's.
    def self.shares_word?(name, others)
      !(told_words(name) & words(others)).empty? && !cast?(name)
    end

    # The names in a command list's boxes, in order and once each, less the player's own, each with the letters of the
    # colours its lines are written in (see BOX).
    def self.boxes(list)
      out = []
      PokeAccess::Locator.list_texts(list).each do |text|
        next unless text =~ BOX
        name, colour = $1.strip, $2.to_s.downcase
        next if name.length < 2 || name =~ PLAYER || PokeAccess::Locator.player_named?(name) || no_event?(name)
        out.push([name, ""]) unless out.assoc(name)
        out.assoc(name)[1] << colour
      end
      out
    end

    # An event's pages as its boxes are looked for: the live one, those before it, the nearest first, and those after it; of
    # these, only the ones on which it is still who the live one draws.
    def self.page_sides(ev, sheet)
      pages = PokeAccess.ivar(ev, :@event).pages
      live = PokeAccess.ivar(ev, :@page)
      at = pages.index { |pg| pg.equal?(live) } || 0
      sides = [pages[0...at].reverse, pages[(at + 1)..-1]].map { |side| side.select { |pg| same_wearer?(worn(pg), sheet) } }
      sides.unshift(live || pages[at])
    end

    # The sheet a page wears, less its folder.
    def self.worn(page); page.graphic.character_name.to_s.sub(/\A.*\//, ""); end

    # Whether two sheets draw the same one: one of the cast in other clothes, an extra in another pose; any does beside no
    # sheet.
    def self.same_wearer?(other, sheet)
      return true if sheet.empty?
      other[WEARER] == sheet[WEARER] || (!cast_name(other).nil? && cast_name(other) == cast_name(sheet))
    end

    # The words of a name that tell someone, in lower case.
    def self.words(name)
      list = PokeAccess::Util.utf8(name.to_s).downcase.split(/[^a-z0-9]+/)
      list.reject { |w| w.length < 2 || LOOSE_WORDS.include?(w) }
    end

    # The words of a box that tell who speaks, less whose they are ("Cordelia's Mom").
    def self.told_words(name); words(PokeAccess::Util.utf8(name.to_s).gsub(OWNER, "")); end

    # The words the boxes call the one a cast sheet draws by, or nil for another's sheet.
    def self.own_words(sheet)
      name = cast_name(sheet)
      return nil unless name
      words(name).concat(ALIASES[name] || []).concat(DISGUISES[sheet] || [])
    end

    # The name the game's boxes give who a cast sheet draws, or nil.
    def self.cast_name(sheet)
      hit = WALKERS.find { |re, _name| sheet =~ re }
      return hit[1] if hit
      return nil unless sheet =~ CAST_SHEET
      word = $1 || $2
      CALLED[word] || word
    end

    # What an extra is by their sheet, in words (see EXTRAS), or nil.
    def self.extra_name(sheet)
      hit = EXTRAS.find { |re, _word| sheet =~ re }
      return nil unless hit
      hit[1].is_a?(Symbol) ? PokeAccess::I18n.t(hit[1]) : hit[1]
    end

    # What an extra is by their sheet, in English, which is how the boxes write it; or nil.
    def self.extra_word(sheet)
      hit = EXTRAS.find { |re, _word| sheet =~ re }
      return nil unless hit
      hit[1].is_a?(Symbol) ? PokeAccess::I18n.entry(:en, hit[1].to_s, nil).to_s : hit[1]
    end

    # Who someone named for their sight alone is, by the boxes or their sheet; nil for a thing or one still hidden.
    def self.sight_identity(ev)
      sheet = ev.character_name.to_s
      return nil if sheet.empty? || thing?(sheet)
      who = pokemon_name("", sheet) || speaker(ev, sheet) || extra_name(sheet)
      who == :hidden ? nil : who
    end

    # A trainer as the boxes name them, beaten or not; nil where none does, or where the player has trainers unnamed.
    def self.trainer_name(ev)
      return nil unless (PokeAccess::Config.name_trainers rescue true)
      sheet = ev.character_name.to_s
      name = pokemon_name("", sheet) || speaker(ev, sheet) || cast_name(sheet) || extra_name(sheet)
      return nil if name.nil? || name == :hidden
      PokeAccess::Locator.trainer_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) : name
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::AshenNaming.own_name(original.call, args[0])
  end
  override("PokeAccess::Locator", :trainer_name) do |_mod, original, args|
    PokeAccess::AshenNaming.trainer_name(args[0]) || original.call
  end
  override("PokeAccess::Locator", :text_speaker) do |_mod, original, _args|
    name = original.call
    name && (PokeAccess::AshenNaming.cast?(name) || PokeAccess::AshenNaming.no_event?(name)) ? nil : name
  end
  override("PokeAccess::Locator", :sight_identity) do |_mod, original, args|
    PokeAccess::AshenNaming.sight_identity(args[0]) || original.call
  end
  event_name { |ev| PokeAccess::AshenNaming.hidden?(ev) ? PokeAccess::I18n.t(:msg_speaker_unknown) : nil }
  name_event("DemICE", :sprite => "Character_Dem")
  # The cave mouths of Shadebloom Woods East, each of which takes the player out of one of them at random, by a common
  # event no walk of the page can follow.
  override("PokeAccess::Locator", :transfers?) do |_mod, original, args|
    original.call || args[0].name.to_s == PokeAccess::AshenNaming::RANDOM_CAVE
  end
  name_event(:loc_passage, :map => 667, :event => 26..30, :editor => PokeAccess::AshenNaming::RANDOM_CAVE)
  # AshenNaming reads the numbered sheets itself: some draw another species, and the game's Zapdos is called Fearow.
  own_named_sheets(PokeAccess::AshenNaming::MON_SHEET)
  sheet_names("HiddenItem_Sparkle" => :cons_sparkle)
  event_category(:objects) { |ev| ev.character_name.to_s =~ PokeAccess::AshenNaming::THINGS }
  event_hidden { |ev| ev.character_name.to_s == PokeAccess::AshenNaming::WALL_SHEET }
end
