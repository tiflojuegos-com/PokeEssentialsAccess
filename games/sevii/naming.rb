# Sevii's event names. The editor calls almost anything "tree" (steam, doors, bookshelves, statues), an item ball
# "pokeball" and a cast that shares an event by all its members, and some names tell who is in disguise: an event is said
# by what its live sheet draws, and an item ball by what it holds.
module PokeAccess
  module SeviiNaming
    # The name the mapper copied onto events of every kind; only the ones their script cuts down are trees.
    TREE = /\Atree\z/i
    # Editor names that say nothing of the event: the copied ones, grunts by number and what a clerk is there for.
    TEMPLATES = /\A(?:tree(?:_waves)?|pokeball|pokemon|battling|trading|mart[ ]guy|
                    rocket[\s_]*\d*|(?:team[\s_]\w+[\s_])?(?:(?:aqua|magma)[\s_])?grunt[\s_]*(?:\d+|[mf]|friend|marill)?)\z/xi
    # A cast sharing an event, one after another ("Crobat/Archie"), as against the editor's flags ("Statue/noShadow/").
    CAST = /\A[^\/]+\/(?!no\w+\/)[A-Z]/
    # The four Rocket Brothers by their initials.
    BROTHERS = /\A(?:RB[\s_]*\d|Rocket Bro)\z/
    # A name with the mapper's own note after it: the number of the machine it was copied from, what a vendor sells.
    NOTED = /\A(Slot Machine|Prize vendor)[\s_]\w+\z/

    # Who a sheet of one character's own draws, whatever name its event has.
    WHO = {
      "HGSS_187" => "Eusine", "Eusine_Team Rocket" => "Eusine", "HGSS_244" => "Petrel", "Looker" => "Looker",
      "HGSS_159" => "Mom", "Mr. Briney" => "Mr. Briney", "Team Aqua Boss Archie" => "Archie",
      "Team Magma Boss Maxie" => "Maxie", "Team Rocket Boss Giovanni" => "Giovanni",
      "Team Galactic Boss Cyrus" => "Cyrus", "Team Plasma Boss Ghetsis" => "Ghetsis",
      "Team Flare Boss Lysandre" => "Lysandre", "Team Skull Boss Guzma" => "Guzma", "Team Yell Boss Piers" => "Piers",
      "Elite Four Drake" => "Drake", "Elite Four Lorelei" => "Lorelei", "Palace Maven Spenser" => "Spenser",
      "Wally" => "Wally", "NPC_138_Prof_Rowan" => "Professor Rowan", "HGSS_160" => "Professor Oak",
      "Gym Leader Lenora" => "Lenora", "Gym Leader Norman" => "Norman",
      "Commission - Colress (Gen. 7 Outfit)" => "Colress", "Team Plasma Leader Colress (Animations)" => "Colress",
      "245_1" => "Walking Wake", "075_1" => "Alolan Graveler", "Looker_Croagunk" => "Croagunk", "352_MD" => "Kecleon"
    }
    # The player's friend, whose event takes either sheet by the player's sex.
    FRIENDS = { "trchar000" => "Gold", "trchar001" => "Lyra" }
    # An editor name on a sheet of someone or something else's, and what is seen instead ("" for the sheet's own words).
    STAND_INS = { ["Mr. Briney", "278"] => "Peeko", ["Petrel", "HGSS_028"] => "", ["Samurai", "eusine_sleep"] => "Sword" }

    # The trainer class whose clothes a sheet draws, as its wearers fight.
    CLASSES = {
      "HGSS_005" => "LASS", "HGSS_006" => "CRUSHGIRL", "HGSS_013" => "BEAUTY", "HGSS_028" => "LADY",
      "HGSS_033" => "PSYCHIC_M", "HGSS_035" => "HIKER", "HGSS_041" => "WORKER", "Worker1" => "WORKER",
      "HGSS_045" => "PAINTER", "HGSS_046" => "JOGGER", "HGSS_047" => "RUINMANIAC", "HGSS_048" => "BLACKBELT",
      "HGSS_049" => "CAMPER", "HGSS_050" => "PICNICKER", "HGSS_052" => "PARASOL", "HGSS_083" => "MEDIUM",
      "HGSS_115" => "YOUNGSTER", "HGSS_116" => "BUGCATCHER", "HGSS_122" => "ACETRAINER_M", "HGSS_123" => "AROMALADY",
      "HGSS_125" => "ACETRAINER_F", "HGSS_138" => "SWIMMER_M", "HGSS_139" => "SWIMMER_F",
      "Swimmer_Full_offset" => "SWIMMER_M", "HGSS_143" => "FISHERMAN", "fisherman" => "FISHERMAN",
      "fisherman_offset" => "FISHERMAN", "HGSS_144" => "SAILOR", "HGSS_173" => "TEAMROCKET_F",
      "HGSS_174" => "TEAMROCKET_M", "HGSS_245" => "TEAMROCKET_M", "eusine_sleep" => "TEAMROCKET_M",
      "DPPt_046" => "TUBER_F", "DPPt_047" => "TUBER_M", "Bird Keeper Male" => "BIRDKEEPER",
      "Bird Keeper Female" => "BIRDKEEPER_F", "Psychic Female" => "PSYCHIC_F", "Ninja Boy" => "NINJABOY",
      "Team Aqua Grunt Male" => "AQUA_M", "Team Aqua Grunt Female" => "AQUA_F", "Team Magma Grunt Male" => "MAGMA_M",
      "Team Magma Grunt Female" => "MAGMA_F", "Commission - Dragon Tamer" => "TAMER",
      "Commission - Breeder Male" => "BREEDER_M", "Commission - Breeder Female" => "BREEDER_F",
      "Commission - Veteran" => "VETERAN"
    }
    # What other people's sheets are said by, in place of their file names: a text key, or the words themselves.
    PEOPLE = { "MartWorkerMale" => :loc_shopkeeper, "MartWorkerFemale" => :loc_shopkeeper,
               "DPPt_Tower Old Guy" => :rem_n_elder_m, "Commission - Private Investigator" => "Private Investigator" }

    # What the sheets of things are said by. A Ninja Boy hides behind the board of a tree or a rock until he jumps out.
    THINGS = {
      "Steam" => :sv_ev_steam, "Steam_hot springs" => :sv_ev_steam, "torch2" => :rea_ev_torch,
      "statue" => :arm_origen_statue, "Steven STONE" => :arm_origen_statue, "Elite4" => :loc_sign_locked,
      "Elite4_1" => :sv_ev_elevator, "Elite4_2" => :sv_ev_elevator, "Elite4_3" => :sv_ev_elevator,
      "machines1" => :deso_lab_machine, "machines2" => :deso_lab_machine, "pcs" => :loc_sign_computer,
      "TV" => :loc_sign_tv, "trchar000_5" => :sv_ev_boat, "Boat" => :sv_ev_boat, "Boat2" => :sv_ev_boat,
      "water_fountain" => :rea_ev_fountain, "crowd_back" => :sv_ev_crowd, "crowd_front" => :sv_ev_crowd,
      "crowd_left" => :sv_ev_crowd, "crowd_right" => :sv_ev_crowd, "stuff" => :mk_heart,
      "Object_Bag" => :sv_ev_suitcase, "waves_offset" => :sv_ev_waves, "DW" => :sv_ev_floating_rock,
      "DW2" => :sv_ev_floating_rock, "DW3" => :sv_ev_floating_rock, "DW4" => :sv_ev_floating_rock,
      "bike_slide" => :sevii_altering_hole, "HGSS_093" => :loc_cut_tree, "Mega Stone" => :cons_sparkle,
      "HGSS_094" => :rel_item_ball, "HGSS_268" => :nmr_pz_victoria_rock,
      "HGSS_196" => :deso_rotom_mower, "HGSS_197" => :deso_rotom_fridge, "HGSS_198" => :deso_rotom_fan,
      "HGSS_199" => :deso_rotom_washer, "HGSS_200" => :deso_rotom_microwave,
      "Ninja Boy_Tree Disguise" => :loc_cut_tree, "Ninja Boy_Rock Disguise" => :nmr_pz_victoria_rock
    }
    # The Ninja Boys' sheets while they pass for a tree or a rock.
    DISGUISE = /_(?:Tree|Rock) Disguise\z/
    # The sheet that draws the bicycle ramp in its first column and the holes in the others.
    RAMP_SHEET = "bike_slide"
    # The sheets of the doors, and the line of one that asks for its key.
    DOOR = /\Adoors?(?:[\d_]|\z)/
    KEY_DOOR = /\AYou need an? .+ to open th(?:e|is) door/
    # The stone over Birth Island, a sheet for each of its colours.
    TRIANGLE = /\Atriangle\d*\z/
    # The Pokemon a frame of a shared sheet draws, by national number: the pattern's column, then the direction's row.
    SHARED = {
      "Pokemon 01" => { [0, 2] => 25, [1, 2] => 52 }, "Pokemon 02" => { [1, 2] => 18, [3, 2] => 22 },
      "Pokemon 03" => { [1, 2] => 39, [2, 2] => 40, [3, 2] => 113 }, "Pokemon 04" => { [0, 2] => 29, [1, 2] => 32 },
      "Pokemon 05" => { [0, 2] => 54, [1, 2] => 86, [2, 2] => 79, [3, 2] => 80 }, "Pokemon 11" => { [1, 2] => 131 }
    }
    # The Pokemon an unnamed event draws from the Pokemon_Various sheets, by the event's map.
    VARIOUS = { 409 => 129, 533 => 481, 535 => 480, 536 => 482 }
    # The sheets whose Pokemon are all dolls: Lorelei's and the shop's.
    DOLL = /\APokemon (?:\d+)\z|\APokemon_(?!Various)([A-Z][a-z]+)\z/
    # What the map draws under an event with no sprite, by the script the event runs; the vending machines run a common
    # event.
    SPOTS = [[/\bpbShowMap\b/, :rea_ev_town_map], [/\bpbBrailleMessage\b/, :ifp_braille], [/\bWheel\(/, :sv_ev_prize_wheel],
             [/\bpbMiningGame\b/, :edas_corr_crack], [/\bpbDrawer\b/, :edas_mansion_drawer], [/\bpbDrakeBook\b/, :rea_ev_book]]
    VENDING_EVENT = 21
    CALL_COMMON_EVENT = 117
    # What the map draws under an event with no sprite, by how the line it answers with begins, its text codes out.
    LINES = [
      [/\AIt's full of Pokémon items/, :loc_sign_shelf], [/\AThis vase/, :sv_ev_vase], [/\AIt's a toilet/, :sv_ev_toilet],
      [/\A(?:It's a|A squeaky-clean) sink/, :sv_ev_sink], [/\A(?:It's a|This) bed/, :rea_ev_bed], [/\AIt's a machine to heal/, :sv_ev_healer],
      [/\AIt's where you insert the password/, :op_code_panel], [/\AA variety of fossils/, :sv_ev_display],
      [/\AThere are lots and lots of (?:stolen Pokémon|Poké Balls)/, :sv_ev_balls],
      [/\AIt's a big, beautiful tree/, :loc_cut_tree], [/\A\(?(?:(?:It's a|This) painting|This artpiece|It's a beautiful green scenery)/, :rea_painting],
      [/\AIt's an? \S+ Ball\.\s*Inside is a stolen Pokémon/, :rel_item_ball],
      [/\AIt's a (?:strange )?mural/, :deso_photo_mural], [/\AThe board is filled/, :sv_ev_board],
      [/\ALooks like blueprints/, :sv_ev_blueprints], [/\AIt's a strange ornament/, :sv_ev_ornament],
      [/\A\(It's a medieval coat of arms/, :sv_ev_coat_of_arms], [/\A(?:This rock has DNA|It's a white rock)/, :nmr_pz_victoria_rock],
      [/\A(?:Deoxys is reacting to the meteor|\(Those are Professor Cozmo's meteorites)/, :if_meteorite],
      [/\A(?:It's coffee|A cup of coffee)/, :anil_cup], [/\AIt's (?:a|.+ best friend, a) radio/, :sv_ev_radio],
      [/\A(?:It's a blank chart|The biggest Heracross)/, :sv_ev_record_chart], [/\AIt's a Wii/, :arm_n_console],
      [/\ACinnabar Volcano Burger/, :rem_o_food], [/\AWhat's in the fridge/, :rea_ev_fridge],
      [/\A(?:A book titled|There's a book|It's a book about|The book is open)/, :rea_ev_book],
      [/\A(?:This notebook is blank|It's this student's notebook)/, :rbn_notebook], [/\ASome kind of device/, :deso_lab_machine],
      [/\AThe passage is sealed off/, :sv_ev_sealed_passage], [/\ASound(?:ing)? the bell/, :anil_bell],
      [/\AThe secret switch on this \w+ has already been pressed/, :zlair_t_switch],
      [/\AIt's displaying a jumbled mess/, :arm_n_screen], [/\AIt's a powered-down intercom/, :sv_ev_intercom],
      [/\AThe paper is filled/, :rbn_papers], [/\AIt's a dusty, empty plate/, :sv_ev_plate],
      [/\AA dusty model of a big ship/, :sv_ev_ship_model], [/\AThe warp tile has already been activated/, :sevii_box_warp_switch]
    ]
    # The line of a doll with no sprite.
    DOLL_LINE = /\AIt's an? (\S+) doll/
    # A spot whose item is gone, or that never held one, answers only this.
    NOTHING = "There's nothing here..."
    # The sheets an item lies on the ground as, its script handing it over with Kernel.pbReceiveItem.
    PICKUPS = ["HGSS_094", "Mega Stone"]
    # Sheets that are no one's: a Pokemon's form by number, the shared ones, the turning doors, the doors, the orbs, the
    # lab's tanks and the treasures.
    THING_SHEETS = /\A(?:\d{3}f?s?_\w+|Pokemon[ _].+|rotate\d|door\w*|Orbs|Mew_+|Treasure_Chest|Arceus_Ranger\ Games|
                      Looker_Croagunk|giratina\w*|SleepingEevee|DistortionWorld_\w+|Ultra_Wormhole|HGSS_(?:091|093|267))\z/x

    # The name an event goes by before its sheet is asked: who its sheet draws, else the editor's own, less the ones that
    # say nothing or name someone else.
    def self.own_name(own, ev)
      return own if PokeAccess::Locator.trainer_named?(own)
      sheet = ev.character_name.to_s
      return WHO[sheet] if WHO.key?(sheet)
      return STAND_INS[[own, sheet]] if STAND_INS.key?([own, sheet])
      return FRIENDS[sheet].to_s if PokeAccess::Util.utf8(ev.name) =~ CAST
      return "" if own =~ TEMPLATES
      return PokeAccess::I18n.t(:sv_ev_rocket_brother) if own =~ BROTHERS
      return $1 if own =~ NOTED
      own =~ /\A[a-z]+\z/ ? PokeAccess::Util.capitalized(own) : own
    end

    # The field-move label of an event named "tree": what its script clears it with, or nil.
    def self.tree_label(ev)
      PokeAccess::Locator.pageless?(ev) ? nil : PokeAccess::Routes::Effects.scripted_gate_label(ev)
    end

    # The words a sheet's wearer is said by: their trainer class, the ones PEOPLE gives, or nil.
    def self.sheet_words(sheet)
      type = CLASSES[sheet]
      return PokeAccess::Locator.trainer_class_name(type) if type
      words = PEOPLE[sheet]
      words.is_a?(Symbol) ? PokeAccess::I18n.t(words) : words
    end

    # The name of a thing or a shared sheet's Pokemon, or nil: an exit, a puzzle's piece, an item on the ground, an
    # obstacle and a shut door keep their own.
    def self.thing_name(ev)
      loc = PokeAccess::Locator
      sheet = ev.character_name.to_s
      return nil if loc.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      return spot_name(ev) if sheet.empty?
      return nil if loc.fieldmove_label(ev) || pickup?(ev) || loc.locked_door?(ev)
      key = sheet =~ DOOR ? :rea_ev_door : THINGS[sheet]
      key = :sevii_ramp if sheet == RAMP_SHEET && ev.pattern.to_i == 0
      key = :sv_ev_triangle if sheet =~ TRIANGLE
      key = :awk_orb_pedestal if sheet == "Orbs" && ev.pattern.to_i == 0
      return PokeAccess::I18n.t(key) if key
      species = shown_species(ev, sheet)
      return nil unless species
      sheet =~ DOLL ? PokeAccess::I18n.t(:sv_ev_doll, :name => species) : species
    end

    # The name of what an event with no sprite stands on, by what it runs (SPOTS, the vending machines) or by the line it
    # answers with (LINES), or nil.
    def self.spot_name(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      if list.any? { |c| c.code == CALL_COMMON_EVENT && c.parameters[0] == VENDING_EVENT }
        return PokeAccess::I18n.t(:afd_center_vending)
      end
      scripts = PokeAccess::Locator.script_calls(list)
      line = PokeAccess::Locator.sign_head(PokeAccess::Locator.list_texts(list)[0].to_s)
      return PokeAccess::I18n.t(:sv_ev_doll, :name => $1) if line =~ DOLL_LINE
      spot = SPOTS.find { |re, _key| scripts.any? { |s| s =~ re } } || LINES.find { |re, _key| line =~ re }
      spot ? PokeAccess::I18n.t(spot[1]) : nil
    end

    # The Pokemon a shared sheet's frame draws, or nil.
    def self.shown_species(ev, sheet)
      return $1 if sheet =~ DOLL && $1
      n = (SHARED[sheet] || {})[[ev.pattern.to_i, ev.direction.to_i]]
      n ||= VARIOUS[$game_map.map_id] if sheet =~ /\APokemon_Various/
      n ? PokeAccess::Data.species_name(n) : nil
    end

    # Whether an event is a door that leads nowhere until its key is found, as its line says.
    def self.key_door?(ev)
      loc = PokeAccess::Locator
      return false unless ev.character_name.to_s =~ DOOR
      loc.verdict(ev, :sv_key_door) { !loc.transfers?(ev) && loc.live_text(ev) =~ KEY_DOOR ? true : false }
    end

    # Whether an event is an item lying on the ground, which its live page hands over with no word first.
    def self.pickup?(ev)
      return false unless PICKUPS.include?(ev.character_name.to_s)
      PokeAccess::Locator.verdict(ev, :sv_pickup) { gift(ev) ? true : false }
    end

    # The id of the item an event's live page hands over with Kernel.pbReceiveItem, or nil.
    def self.gift(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array) && PokeAccess::Locator.list_texts(list).empty?
      PokeAccess::Locator.script_call_find(ev, [list]) { |s| s =~ PokeAccess::Locator::ITEM_GIFT_ID_RE ? $1 : nil }
    end

    # The name of the item an event on the ground holds, or nil.
    def self.gift_name(ev)
      id = pickup?(ev) ? gift(ev) : nil
      name = id ? PokeAccess::Data.item_id(id)[1] : nil
      name.to_s.empty? ? nil : name
    end

    # Whether an event with no sprite only says that there is nothing there.
    def self.nothing_here?(ev)
      return false unless ev.character_name.to_s.empty? && ev.tile_id.to_i == 0
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && PokeAccess::Locator.list_texts(list) == [NOTHING] && PokeAccess::Locator.script_calls(list).empty?
    end
  end
end

PokeAccess::Game.define("sevii") do
  naming = PokeAccess::SeviiNaming

  override("PokeAccess::Locator", :own_name) { |_mod, original, args| naming.own_name(original.call, args[0]) }
  override("PokeAccess::Locator", :fieldmove_label) do |_mod, original, args|
    args[0].name.to_s =~ PokeAccess::SeviiNaming::TREE ? naming.tree_label(args[0]) : original.call
  end
  override("PokeAccess::Locator", :sheet_words) { |_mod, original, args| naming.sheet_words(args[0].to_s) || original.call }
  # A speaker who is only "Grunt" is said by the team their clothes tell.
  override("PokeAccess::Locator", :sheet_name) do |_mod, original, args|
    said = original.call
    said =~ PokeAccess::SeviiNaming::TEMPLATES ? (naming.sheet_words(args[1].to_s) || said) : said
  end
  # The battle introduces them as "Arceus Acolyte", the class's name and the trainer's.
  override("PokeAccess::Locator", :trainer_class_name) do |_mod, original, args|
    name = original.call
    name && args[0].to_s == "ACOLYTE" ? "#{name} Acolyte" : name
  end
  override("PokeAccess::Locator", :locked_door?) { |_mod, original, args| original.call || naming.key_door?(args[0]) }
  override("PokeAccess::Locator", :item_ball?) { |_mod, original, args| original.call || naming.pickup?(args[0]) }
  override("PokeAccess::Locator", :item_name) { |_mod, original, args| original.call || naming.gift_name(args[0]) }

  # A disguised trainer gives nothing away: the routes and the free camera do not count what it watches.
  override("PokeAccess::Locator", :sight_role) do |_mod, original, args|
    args[0].character_name.to_s =~ PokeAccess::SeviiNaming::DISGUISE ? :plain : original.call
  end

  stock_crowd(:set => :hgss)
  sheet_names("NPC_094" => :loc_look_boy, "NPC_101" => :loc_look_old_woman)
  event_name { |ev| naming.thing_name(ev) }
  # A grave with a lemonade on it, an engraved stone, Mr. Stone at his desk, the Fossil Maniac's drawer once used, the
  # Hallowed Tower and Giratina: spots whose live line does not tell what they are.
  name_event(:deso_depths_grave, :map => 150, :event => 10)
  name_event(:loc_sign, :map => 357, :event => 4)
  name_event("Mr. Stone", :map => 524, :event => 12)
  # The two balls of the Rocket HQ that are an Electrode, as any there whose item is not told; the assist names them.
  name_event(:loc_object, :map => 99, :event => [3, 5], :sprite => "HGSS_094", :when => lambda { !PokeAccess::Puzzles.assist? })
  name_event(:edas_mansion_drawer, :map => 322, :event => 2)
  name_event("Hallowed Tower", :map => 422, :event => [37, 38])
  name_event(lambda { PokeAccess::Data.species_name(487) }, :map => 274, :event => 31)
  event_category(:objects) do |ev|
    sheet = ev.character_name.to_s
    naming::THINGS.key?(sheet) || sheet =~ naming::THING_SHEETS || sheet =~ naming::TRIANGLE
  end
  event_hidden { |ev| naming.nothing_here?(ev) }
end
