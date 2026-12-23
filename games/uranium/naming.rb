# Uranium's events where the editor's own name misleads: notes and shorthand, copies still named for someone else, what
# a disguise hides, and scenery and Pokemon said by their sheet.
module PokeAccess
  module UraniumNaming
    # Sheets of things, by the label they are said and filed as an object under; an item lying there keeps its own name.
    THINGS = {
      "PU-fire gym5" => :ura_pp_aotius_wall, "campfireanimation" => :ura_n_campfire, "crystals" => :ura_n_crystals,
      "PU-Coral" => :ura_n_dead_coral, "PU-Bubbles" => :ura_n_bubbles, "PU-pillarlights" => :ura_n_pillar_light,
      "PU-Cassino Lights" => :ura_n_bulbs,
      "AnM prophecy" => :ura_n_mirror, "PU-MegaStone" => :ura_n_sparkle, "PU-QuantumLeap" => :ura_n_leap,
      "PU-Laser" => :ura_n_laser, "fiber" => :ura_n_cables, "tentacle" => :ura_n_tentacle, "iceberg" => :ura_n_iceberg,
      "ice2" => :ura_n_ice, "ice obstacles" => :ura_n_ice, "thwop" => :ura_n_ice, "ztree" => :ura_n_glowing_tree,
      "statue" => :ura_n_statue, "statues pseudos" => :ura_n_statue, "ice statues" => :ura_n_ice_statue,
      "plushies" => :ura_n_plush, "plushies2" => :ura_n_plush, "Hazma_plush" => :ura_n_plush,
      "monkey_treasure" => :ura_n_idol, "pirate_treasure" => :ura_n_treasure, "PU-Crown" => :ura_n_treasure,
      "lamp" => :ura_n_lamp, "globe" => :ura_n_globe, "tv" => :loc_sign_tv, "taomasking2" => :ura_n_floor_drawing,
      "clockanimation" => :ura_n_clock, "DockShips" => :ura_n_ship, "PU-NuclearBoat" => :ura_n_ship,
      "PU-PirateShip" => :ura_n_ship, "PU-TitaniceStatic" => :ura_n_ship, "boat" => :ura_n_ship,
      "speedboat" => :ura_n_ship, "whirlpool" => :ura_n_whirlpool, "memory1" => :ura_n_memory,
      "memory2" => :ura_n_memory, "memory3" => :ura_n_memory, "memory4" => :ura_n_memory,
      "PU-Dream-Misc" => :ura_n_machine, "PU-Shadow" => :ura_n_shadow, "PU-5gym" => :ura_n_shadow,
      "PU-Panel" => :ura_n_panel, "PU-Fountain" => :ura_n_fountain, "syrenfountain" => :ura_n_fountain,
      "PU-BurolePillar" => :ura_n_pillar, "PU-EmptyHazardsuit" => :ura_n_suit, "motorcycle" => :ura_n_motorcycle,
      "motorcycle_road" => :ura_n_road, "ddr" => :ura_n_dance_machine, "shooter" => :ura_n_arcade,
      "Ropeswing" => :ura_n_rope, "frontloader" => :ura_n_bulldozer, "krakanao glow" => :ura_n_glow,
      "flower anniversary" => :ura_n_flower, "PU-LaventVent" => :ura_n_crack, "maskingegg" => :ura_n_egg,
      "hgss_195b" => :ura_n_block, "CocancerPalm" => :ura_n_palm, "PU-Door_black" => :ura_n_door_black,
      "PU-Door_white" => :ura_n_door_white, "door2" => :ura_n_door, "PU-doorsdew" => :ura_n_door,
      "FKdoors1" => :ura_n_door, "door habidome" => :ura_n_door, "steam" => :ura_n_steam,
      "fk107-rocksmash" => :loc_rock_smash, "poacher" => :ura_n_canister, "PU-helmetCurie" => :ura_n_helmet,
      "tao symbols" => :ura_n_symbol, "light" => :ura_n_light, "moonlight" => :ura_n_light,
      "forestchars" => :zo_flower, "berrytreeYACHEBERRY" => :loc_berry_plant
    }
    # Sheets that hold several things, by the frame shown: [direction, pattern] to the label.
    FRAMES = {
      "urayne_lights" => { [2, 0] => :ura_n_light_off, [2, 1] => :ura_n_light_green, [2, 2] => :ura_n_light_blue,
                           [2, 3] => :ura_n_light_red, [4, 0] => :ura_n_light_yellow },
      "urayne accessories" => { [2, 0] => :ura_n_teleporter, [4, 0] => :ura_n_node, [4, 1] => :ura_n_node,
                                [6, 0] => :loc_lever, [8, 0] => :loc_lever },
      "pirate accessories" => { [2, 0] => :ura_n_hatch, [2, 1] => :ura_n_anchor, [2, 2] => :ura_n_gem,
                                [4, 1] => :ura_n_sword, [4, 2] => :ura_n_sword, [6, 3] => :ura_n_plaque,
                                [8, 3] => :ura_n_rope },
      "angelure misc" => { [2, 0] => :ura_n_poster, [2, 1] => :ura_n_poster, [2, 2] => :ura_n_poster,
                           [6, 0] => :ura_n_berry },
      "currents" => { [2, 0] => :ura_n_current_down, [4, 0] => :ura_r3_tide_left, [6, 0] => :ura_r3_tide_right,
                      [8, 0] => :ura_n_current_up }
    }
    # Ambient light and the healing machine's balls, drawn over other things, which nothing is done with.
    AMBIENCE = ["light", "moonlight", "pokeballs on left", "pokeballs on right"]
    # The sheet of the bushes of the four berries the Baykali grew.
    BUSH = "PU-Guara Berry"
    # The sheets of a Poke Ball on the floor.
    BALLS = %w[PU-POKEBALL itemball]
    BALL_WORDS = /\A(?:Urayne Memory|HiddenItem|Triad ?Card|Book|Wire)/i
    # Sheets whose name holds a species they do not show, or show with someone's own name.
    NOT_SPECIES = %w[aotius_npc mutios_npc dramsama2 dramsama3]
    # A Pokemon turned by the nuclear accident, by its sheet.
    NUCLEAR = /\APU-Nuc[A-Z]|Nuclear|\APU-Corsola\z/
    # Editor names that say nothing of who stands there or give away what a disguise hides.
    NOTES = /\A(?:guy|blahj?|[AM]|NPC(?:blocker|plaza)|AlwaysRender|Event[ ]\d+|EVO\d+|Villain[ ]or[ ]Hero|
              Larkspur[ ]trap|False[ ](?:Nurse|Old[ ]Lady)|Fake[ ]Leader|(?:Gillian-)?decoy(?:[ ]Antarki)?|discuss\d*|
              Cry[ ]Boy|Compensation[ ]Man|Man[ ](?:contest|regular)|anniversary[ ]man|Map[ ]piece|Space[ ]Leprechaun|
              Ranger[ ]?Mission|Stage[ ]\d[ ]Master(?:[ ]\w+)?|Dream[ ]?ball\d*(?:[ ]trigger)?|JV|Antarki[ ]?(?:\d\w*|final)|Fennel[ ]Guide)\z/ix
    # The game's own people, whose name opens an editor name with a note after it ("TheoQuest", "Lily54").
    CAST = ["Theo", "Bamb'o", "Bambo", "Lily", "Lucille", "Kellyn", "Kellin", "Cameron", "Cam", "Wendy", "Hinata", "Kaito",
            "Hokage", "Gillian", "Curie", "Pike", "Auntie", "Jack", "Silva", "Chloe", "Max", "Fennel", "Nikki"]
    CAST_SAID = { "Bambo" => "Bamb'o", "Kellin" => "Kellyn" }
    # What someone is, by the word that opens an editor name the same way ("RANGER48", "Doctor47").
    TRADES = {
      "Ranger" => :zn_ranger, "Nurse" => :loc_look_nurse, "Acolyte" => :ss2_pz_acad_acolyte, "Elder" => :ura_n_elder,
      "Biker" => :ura_n_biker, "Doctor" => :ura_n_doctor, "Receptionist" => :if_receptionist, "Crowd" => :zn_crowd,
      "Student" => :rea_ev_student, "Poacher" => :ura_n_poacher, "Contestant" => :ura_n_contestant,
      "Pirate" => :zn_pirate
    }
    # The words an editor name may open with.
    OPENERS = CAST.dup.concat(TRADES.keys)
    # Editor names said by another word.
    SAID = { "RANGERGuide" => :zn_ranger, "Larkspurr" => "Larkspur", "Cam" => "Cameron", "ninjascene" => :ura_n_ninja }
    # What each receptionist of a Pokemon Center's upper floor is for, by the common event she calls: she wears the same
    # sheet as her sisters, and her first line tells.
    DESKS = { 4 => :ura_n_desk_gts, 5 => :ura_n_desk_vt, 6 => :ura_n_desk_lobby }
    # The people two Legendary Pokemon walk among as, whom only their sheets give away.
    HUMANS = %w[aotius_npc mutios_npc]
    # A mapper's note before a name, and after one: a parenthesis, a number, a side.
    NOTE_BEFORE = /\A(?:postgame|mission|urayne|spooky|core|friendly|final|waiting room|lifeguard)[\s_]*(?=[a-z])/i
    NOTE_AFTER = /(?:\s*\([^)]*\)|[\s#]+(?:\d+|[ns]?[ew]|[ns]|left|right))\z/i
    # Sheets of the game's people that always show them, and what the others are said by where no name tells: a name of
    # the game's or a key of lang/.
    PEOPLE = { "Rivaltheo" => "Theo", "Rivaltheo2" => "Theo", "PU-TheoGasmask" => "Theo",
               "PU-TheoCutsceneAnimation" => "Theo", "ZP- Professor" => "Bamb'o", "ZP- Professor2" => "Bamb'o",
               "PU-Cam" => "Cameron", "PU-CamComa" => "Cameron", "Twitch" => "Twitch", "PU-JV" => "JV" }
    SHEETS = { "PU-CamYoung" => "Cameron", "PU-LucilleYoung" => "Lucille", "PU-Lucille-offset" => "Lucille",
               "CoreLucille" => "Lucille", "PU-CURIE" => "CURIE", "PU-CURIEend" => "CURIE", "PU-Nikki-Wake" => "Nikki",
               "PU-TikoCutscene" => "Tiko", "PU-Fennel-Animation" => "Fennel", "PU-JackSurf" => "Jack",
               "PU-SilvaSurf" => "Silva", "PU-CaliBeach" => "Cali", "fk087-machop" => "Machop",
               "dramsama" => "King of Dreams", "PU-Ninja" => :ura_n_ninja, "PU-NinjaLand" => :ura_n_ninja,
               "PU-NinjaKen" => :ura_n_ninja, "PU-PirateA" => :zn_pirate, "PU-PirateB" => :zn_pirate,
               "PU-PirateC" => :zn_pirate, "PU-PirateD" => :zn_pirate, "PU-PirateE" => :zn_pirate,
               "PU-PirateF" => :zn_pirate, "PU-PirateG" => :zn_pirate, "PU-PirateMale" => :zn_pirate,
               "PU-PirateASurf" => :zn_pirate, "PU-PirateCSurf" => :zn_pirate, "PU-PirateDSurf" => :zn_pirate,
               "drinkingPirate" => :zn_pirate, "PU-RangerMale" => :zn_ranger, "PU-RangerFemale" => :zn_ranger,
               "PU-RangerGasmask" => :zn_ranger, "PU-RangerGasmaskF" => :zn_ranger, "PU-ActorMale" => :arm_n_actor,
               "PU-ActorFemale" => :arm_n_actor, "PU-Diver" => :rea_ev_diver, "PU-Diver_u" => :rea_ev_diver,
               "PU-Crowd" => :zn_crowd, "PU-Acolyte" => :ss2_pz_acad_acolyte, "clown" => :z_spa_clown,
               "hero" => :ura_n_hero, "hero-surf" => :ura_n_hero, "heroine" => :ura_n_heroine,
               "heroine-run" => :ura_n_heroine }

    # The name for an event that leads nowhere, no puzzle names and no field move clears, or nil to leave it to core.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return PokeAccess::I18n.t(:loc_scene_trigger) if unseen_fight?(ev)
      return nil if locator.transfer_event?(ev) || locator.locked_door?(ev) || locator.fieldmove_label(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      own = locator.own_name(ev)
      return PokeAccess::I18n.t(:ura_n_fish) if own =~ /\AOverworld fish/
      desk = desk_label(ev)
      return PokeAccess::I18n.t(desk) if desk
      return own_words?(own) && own =~ /\d\z/ && !locator.pc_event?(ev) ? tidy(own) : nil if sheet.empty?
      return unseen_name(ev, own) unless locator.visible?(ev)
      thing = thing_label(ev)
      return thing == :loc_berry_plant ? berry_plant(ev) : PokeAccess::I18n.t(thing) if thing
      return bush(ev, own) if sheet == BUSH
      return ball_name(ev, own) if BALLS.include?(sheet)
      return berry_plant(ev) if sheet =~ /\Aberrytree/ && !own_words?(own)
      mon = pokemon_name(ev, sheet)
      return mon if mon
      return nil if locator.trainer_named?(own)
      return PEOPLE[sheet] if PEOPLE.key?(sheet) && !locator.shop_event?(ev)
      return PokeAccess::I18n.t(:loc_person) if HUMANS.include?(sheet) && !own_words?(own)
      return fighter(ev, own) if own =~ NOTES
      own_words?(own) ? tidy(own) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The key saying what the receptionist whose live page calls a common event of DESKS is for, or nil.
    def self.desk_label(ev)
      list = PokeAccess.ivar(ev, :@list)
      call = list.is_a?(Array) ? list.find { |c| c.code == 117 && DESKS.key?(c.parameters[0]) } : nil
      call && DESKS[call.parameters[0]]
    end

    # Whether an editor name is one to say: neither a mapper's placeholder, a note nor a trainer's sight mark.
    def self.own_words?(own)
      locator = PokeAccess::Locator
      !locator.placeholder_name?(own) && !locator.trainer_named?(own)
    end

    # The label a thing's sheet is said by, nil for any other sheet and for an item lying there.
    def self.thing_label(ev)
      sheet = ev.character_name.to_s
      label = THINGS[sheet] || (FRAMES[sheet] || {})[[ev.direction.to_i, (ev.pattern rescue 0).to_i]]
      label && !PokeAccess::Locator.item_ball?(ev) ? label : nil
    end

    # Whether the event wears a thing's sheet, of one thing or of several.
    def self.thing?(ev)
      sheet = ev.character_name.to_s
      THINGS[sheet] || FRAMES.key?(sheet) || BALLS.include?(sheet) || sheet == BUSH ? true : false
    end

    # A berry plant with the berry its sheet draws.
    def self.berry_plant(ev)
      PokeAccess::I18n.t(:loc_berry_plant) + PokeAccess::Berry.state_suffix(ev)
    end

    # A bush of the Baykali berries, whose one sheet draws the four kinds: its editor name says which ("Guara Berry"), said
    # as the bag calls it.
    def self.bush(ev, own)
      name = PokeAccess::Data.item_name(own.delete(" ").upcase.to_sym).to_s
      name = own if name.empty?
      "#{PokeAccess::I18n.t(:loc_berry_plant)}, #{name}"
    end

    # What a sheet left transparent stands for: the words read there, or nil where the editor named it.
    def self.unseen_name(ev, own)
      return tidy(own) if own_words?(own)
      PokeAccess::Locator.shows_text?(ev) ? PokeAccess::I18n.t(:loc_sign) : nil
    end

    # A Poke Ball on the floor: what its own name says or, for core to say, the item it holds, or only that there is an
    # object, as one that hides a Pokemon or a dream looks like any other.
    def self.ball_name(ev, own)
      return nil if own =~ BALL_WORDS || PokeAccess::Locator.item_ball?(ev)
      return nil if PokeAccess::Locator.placeholder_name?(own) && own !~ NOTES
      PokeAccess::I18n.t(:loc_object)
    end

    # The Pokemon a sheet shows, nuclear where it is one, and beaten once its battle is over; nil for any other sheet
    # and for one that keeps a shop.
    def self.pokemon_name(ev, sheet)
      return nil if NOT_SPECIES.include?(sheet) || PokeAccess::Locator.shop_event?(ev)
      name = sheet_species(sheet)
      return nil unless name
      name = PokeAccess::I18n.t(:ura_n_nuclear, :name => name) if sheet =~ NUCLEAR
      return name unless PokeAccess::Locator.trainer_named?(PokeAccess::Locator.own_name(ev))
      PokeAccess::Locator.trainer_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) : name
    end

    # The first word of a sheet's file name that is a species, as the game spells it ("PU-NucArbok", "floatzel2").
    def self.sheet_species(sheet)
      @species ||= {}
      @species[sheet] = find_species(sheet) unless @species.key?(sheet)
      @species[sheet]
    end

    # The uncached name (see sheet_species).
    def self.find_species(sheet)
      sheet.scan(/[A-Z]?[a-z]+/).each do |word|
        key = PokeAccess::Locator.species_key(word.upcase)
        name = key ? PokeAccess::Data.species_name(key).to_s : ""
        return name unless name.strip.empty?
      end
      nil
    end

    # The class someone with only a note for a name fights as, beaten once they are; nil for who fights no one, whom
    # core names by their sheet, and for the actor who passes for a Leader.
    def self.fighter(ev, own)
      return nil if own =~ /\AFake/i
      name = PokeAccess::Locator.battle_class(ev)
      return name unless name && PokeAccess::Locator.trainer_beaten?(ev)
      PokeAccess::I18n.t(:loc_trainer_beaten, :name => name)
    end

    # An editor name less the mapper's notes, or the person of the game or the trade it opens with.
    def self.tidy(own)
      s = own.sub(NOTE_BEFORE, "")
      s = s.sub(NOTE_AFTER, "") while s =~ NOTE_AFTER
      s = s.sub(/\d+\z/, "")
      return word(SAID[s]) if SAID.key?(s)
      who = OPENERS.find { |n| s =~ /\A#{n}(?![a-z'])/ || s =~ /\A#{n}(?:\d|\z)/i }
      return word(TRADES[who] || CAST_SAID[who] || who) if who && s !~ /'s|\b(?:mom|dad)\b/i
      s = own if s.empty?
      PokeAccess::Locator.said_name(PokeAccess::Locator.unnumbered(s[0, 1].upcase + s[1..-1].to_s))
    end

    # A label as said: a key of lang/ in the player's language, a name as it is.
    def self.word(label)
      label.is_a?(Symbol) ? PokeAccess::I18n.t(label) : label
    end

    # Pages with no graphic that say something where no one is seen: the ninja already gone from the water routes (87,
    # 142), the finalists not in the waiting room yet (131), the far half of each berry bush (143) and Pike once run off
    # (223).
    LEFT_BEHIND = { 87 => [12, 26], 131 => [6, 8, 9, 10], 142 => [35, 36], 143 => [42, 44, 46, 50, 52, 54, 56, 58],
                    223 => [94] }
    # The people who wait transparent for their scene, by map.
    WAITING = { 75 => [34], 99 => [12], 136 => [15], 202 => [10] }
    # The Pokemon hidden in the ground until their spot is tried, listed with the assist alone.
    BURIED = { 223 => [178, 249] }

    # Whether an event is someone a sighted player does not see now, and does not know to be there, or a square of the
    # bingo card (map 226), which is read whole.
    def self.gone?(ev)
      map = $game_map.map_id
      return true if map == 226 && ev.character_name.to_s =~ /\Abingo/
      return true if (LEFT_BEHIND[map] || []).include?(ev.id) && ev.character_name.to_s.empty?
      unseen = PokeAccess::Puzzles.assist? ? WAITING[map] : (WAITING[map] || []).dup.concat(BURIED[map] || [])
      (unseen || []).include?(ev.id) && !PokeAccess::Locator.visible?(ev)
    end

    # Whether an event is an unseen mark that starts a battle by sight and then takes the player elsewhere, whose
    # trainer the core would name beforehand.
    def self.unseen_fight?(ev)
      locator = PokeAccess::Locator
      locator.trainer_named?(locator.own_name(ev)) && !locator.visible?(ev) && locator.transfer_event?(ev) &&
        !locator.battle_class(ev).nil?
    end
  end
end

PokeAccess::Game.define("uranium") do
  sheet_names(PokeAccess::UraniumNaming::SHEETS)
  stock_crowd(:set => :hgss)
  hazard(/\Asteam\z/, :ura_n_steam)
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::UraniumNaming::NOTES ? true : original.call
  end
  event_name { |ev| PokeAccess::UraniumNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::UraniumNaming.thing?(ev) }
  event_hidden { |ev| PokeAccess::UraniumNaming.gone?(ev) }
  event_hidden do |ev|
    PokeAccess::UraniumNaming::AMBIENCE.include?(ev.character_name.to_s) && !PokeAccess::Locator.interactable?(ev)
  end
  name_event(:loc_sign, :map => 174, :event => [19, 20], :editor => "Zephy")
  name_event(:loc_scene_trigger, :map => 196, :event => 4)
end
