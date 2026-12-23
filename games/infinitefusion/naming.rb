# Kanto's and Johto's map events by what the game draws, where the editor's own name is a note, a code, a copy of someone
# else's or tells what the sprite hides: people by their class or their looks, as the numbered sheets ("BW (55)", "BW037")
# say nothing, Pokemon by the species or the fusion of their sheet, and things as what they are, filed with the objects.
module PokeAccess
  module KantoNaming
    # The looks of the two numbered families of people, "BW (n)" and "BWn": a trainer class's constant, named by the game,
    # or a key.
    LOOKS = [
      ["YOUNGSTER", [19], [4]], ["LASS", [23], [8]], ["BEAUTY", [33], [15]], ["COOLTRAINER_M", [41], [23]],
      ["COOLTRAINER_F", [42], [24]], ["POKEMONBREEDER", [45, 46], [27, 28]], ["POKEMONRANGER_M", [47], [29]],
      ["POKEMONRANGER_F", [48], [30]], ["SWIMMER_M", [51], [33]], ["SWIMMER_F", [52], [34]], ["GENTLEMAN", [55], [37]],
      ["BLACKBELT", [57], [39]], ["CRUSHGIRL", [58], [40]], ["ROUGHNECK", [69], [54]], ["BIKER", [], [55]],
      ["FISHERMAN", [71], [56]], ["HIKER", [72], [57]], ["WORKER", [75], [60]], ["DELIVERYMAN", [78], []],
      ["POLICE", [80], [65]], ["SCIENTIST", [81, 82], [66, 67]], ["CLOWN", [65], [47]], ["NURSE", [], [44]],
      ["TEAMPLASMA_M", [107, 108], []], ["PSYCHIC_M", [], [115]], ["PSYCHIC_F", [], [116]],
      [:if_ka_little_boy, [16], [108]], [:if_ka_little_girl, [17], [2, 109]], [:if_ka_boy, [18, 21], [3, 6]],
      [:if_ka_girl, [22, 24, 97, 136], [7, 9, 81, 103, 104, 107]],
      [:if_ka_young_man, [20, 29, 30, 44], [5, 11, 12, 26, 51, 165]],
      [:if_ka_young_woman, [28], [10]], [:if_man, [31, 35, 36, 43, 96], [13, 17, 18, 25, 52, 125]],
      [:if_ka_woman, [32, 34, 37, 38, 73], [14, 16, 19, 20, 77]], [:if_old_man, [39, 77], [21, 62, 94]],
      [:if_old_woman, [40, 56], [22, 38]], [:if_ka_man_glasses, [92], [76, 117]], [:if_ka_waiter, [53], [35]],
      [:if_ka_waitress, [54], [36]], [:if_ka_cook, [74], [59]], [:if_ka_backpacker, [59, 60], [41, 42]],
      [:if_ka_cyclist, [49, 50], [32]], [:if_businessman, [63], [45]], [:if_businesswoman, [64], [46]],
      [:if_ka_dancer, [66], [48]], [:if_ka_musician, [67, 132], [124]], [:if_ka_basketball, [133], []],
      [:if_ka_baseball, [], [50]], [:if_ka_guard, [79], [64]], [:if_ka_attendant, [76, 83, 84], [61, 69]],
      [:loc_shopkeeper, [85], []], [:if_receptionist, [89, 90], [72, 73, 74, 75]]
    ]
    NUMBERED = /\ABW ?(\()?(\d+)\)?\z/
    # The sheets with a name that is no words for who wears them.
    PEOPLE = {
      "BW2_rocket(male)" => "TEAMROCKET_M", "BW2_rocket(female)" => "TEAMROCKET_F", "BW2_rocket2(female)" => "TEAMROCKET_F",
      "rocket_archer - fainted" => "TEAMROCKET_M", "rocket_swim" => "TEAMROCKET_M", "BW2 (16)" => :if_ka_attendant,
      "LASS_blue" => "LASS_blue", "petrel_disguised" => :loc_shopkeeper, "fossil_nerd" => "SUPERNERD",
      "YOUNGSTER_LeagueHat" => "YOUNGSTER", "engineer" => "ENGINEER", "fisherman-fishing" => "FISHERMAN",
      "piano" => :if_ka_musician, "flute" => :if_ka_musician, "harp" => :if_ka_musician, "violin_f" => :if_ka_musician,
      "violin_m" => :if_ka_musician, "cello" => :if_ka_musician, "NPC_maid" => :if_ka_waitress,
      "BW_kimono" => "KIMONOGIRL", "BW_Sailor" => "SAILOR", "BW_Skier" => "SKIER_F", "BW_oldman-drunk" => :if_old_man,
      "cooltrainer_surf" => "COOLTRAINER_M", "johtomom" => :if_ka_woman, "ashmom" => :if_ka_woman,
      "BWAssistant_male" => "SCIENTIST", "BWAssistant_female" => "SCIENTIST", "BW_Assistant_female" => "SCIENTIST",
      "BWBugCatcher_male" => "BUGCATCHER", "BWBugCatcher_female" => "BUGCATCHER_F", "BWAomalady" => "AROMALADY",
      "BWBreader_male" => "POKEMONBREEDER", "BWBreader_female" => "POKEMONBREEDER", "BWBattleGirl" => "CRUSHGIRL",
      "BWBlackbelt" => "BLACKBELT", "BWSwimmerLand" => "SWIMMER_M", "BWSwimmer_female2" => "SWIMMER_F",
      "BWGentleman" => "GENTLEMAN", "BWFisherman" => "FISHERMAN", "BWRoughneck" => "ROUGHNECK", "BWBiker" => "BIKER",
      "BWPyro" => "PYROMANIAC", "BWBackpacker_male" => :if_ka_backpacker, "BWBoy" => :if_ka_little_boy,
      "BWTuber_male" => :if_ka_little_boy, "BWTuber_female" => :if_ka_little_girl,
      "BWSchoolKid_female" => :if_ka_little_girl, "BWFlowerHair" => :if_ka_young_woman,
      "BWMan1" => :if_man, "BWMan2" => :if_man, "BWDancer" => :if_ka_dancer,
      "BWOldWoman" => :if_old_woman, "BWClerk" => :if_ka_man_glasses, "BWClerk_male2" => :if_businessman,
      "BWClerk_female" => :if_businesswoman
    }
    DRESSED = /\Awalk(?:_\d)?\z/
    # The characters the game calls by name, by sheet; the rival by the name the player gave (RIVAL_SHEET).
    CHARACTERS = {
      "BW-oak" => "Professor Oak", "BW126" => "Cynthia", "BW090" => "Alder", "BW_Blaine" => "Blaine", "BW_koga" => "Koga",
      "BW_koga2" => "Koga", "BW_Janine" => "Janine", "BW_brock" => "Brock", "BW_Sabrina" => "Sabrina", "BW096" => "N",
      "rocket_archer" => "Archer", "rocket_petrel" => "Petrel", "Misty_swim" => "Misty",
      "Elm_overworld_by_Knuckles" => "Professor Elm", "Kurt_overworld_by_Knuckles" => "Kurt"
    }
    RIVAL_SHEET = /\Agary_oak_overworld/
    RIVAL_NAME = 12
    # The sheet of someone fainted in Team Rocket's black, whom only the editor's name tells to be Archer.
    FAINTED = "rocket_archer - fainted"
    # The people whose pages also cut hair or sell something, whom the core would take for shopkeepers, by map and event.
    NOT_KEEPERS = { [3, 3] => :if_mom, [43, 3] => :if_mom, [76, 2] => :if_rival_mom, [308, 1] => :if_day_care_woman }
    # The robot dressed in blue, whose editor name is its own, as those of its three companions are.
    BLUE_ROBOT = "trchar010"
    # Editor names left on copies of their event, by the sheets they are right for.
    COPIED = { "Nurse" => /nurse|\ABW044\z/i, "archer" => /archer/, "Ball" => /\ABW153\z|\ABWPokeball\z/ }
    # Editor names that name nobody, or somebody else: parts in a scene, notes on when or where it stands, codes.
    NOTES = Regexp.new('\A(?:grunt.*|bully\W?\w*|police.*|(?:start|stat)\s.*|rocket(?:\d|\s?(?:exec|grunt|admin.*)|' \
                       '\s?recruiter)|recruiter|rock\set|plasma\s\d|petrel_disguised|fake\skid|poke\d?|lookout|guard|' \
                       'admin|exec|tr\sthug|(?:waterfall|mtn)\s(?:tr|cop)\sbattle|berry\str\s\d|npc|mart_npc|shirtnpc|' \
                       '(?:bottom|dropped)\sberry\s\d|single\sbattles\snpc|quest\sman|quest\sbike|old\sdude|' \
                       '(?:strength\sitem|boulder|lapras|fossil)\s?guy|(?:spa|blocking|boutique|ghost)\s?girl.*|' \
                       'orphanage\slady|lavender\sseller|gallery\smanager|silph\sscientist|pc\sranger|ranger\sback|' \
                       'happiness\scheck|mt\.silver\s-\s.*|oak(?:-necrozma|\spostgame.*)|brock(?:-rematch|2)|koga_2|' \
                       'sabrina_old|blue(?:2|_waiting)?|gary|rival|[ae]guitar|flute|harp|maro|ori|(?:pk|tr)\d|event|' \
                       '\.|[A-Z]|celadon_copy|exotic\spokemon\squests)\z', Regexp::IGNORECASE)
    # Pokemon drawn on a sheet that says no species, by sheet and row (nil: any).
    CREATURES = { ["BW (14)", 4] => :SNORLAX, ["BW (120)", nil] => :KYUREM, ["BW (130)", nil] => :MINCCINO,
                  ["pidgey-flying", nil] => :PIDGEY, ["CARPINK", nil] => :CARBINK, ["CARPINK2", nil] => :CARBINK }
    # The sheet a club's Pokemon of the day gets as its map loads, from a folder: by the game's own number (the Fan Club's
    # "Overworld") or by its species (Kin Island's "Followers").
    OF_THE_DAY = /\A(?:Overworld[\\\/](\d+)|Followers[\\\/](\w+))\z/
    FUSED_NUMBERS = /\A\d{3}(?:[_.]\d{3})+\z/
    FUSED_NAMES = /\A(?:fusion_)?([A-Za-z]+)[_-]([A-Za-z]+)(?:\.png)?\z/
    # The sheets of Pokemon said by a key of their own.
    LIKENESSES = [[/\Apinkboss\d\z/, :if_ka_pink_fusion], [/\Aband_/, :if_ka_band],
                  [/\Agyarados_red\z/, :if_ka_red_gyarados], [/\A518\z/, :if_ka_musharna]]
    # The things of a sheet of their own.
    SHEETS = {
      "footsteps" => :if_ka_footprints, "lilypad" => :if_lilypad, "pumpkin" => :if_ka_pumpkin,
      "flowers" => :if_ka_flowers, "light02" => :if_ka_light, "fountain" => :if_fountain, "cake" => :if_cake,
      "police_boat" => :if_ka_boat_police, "rocket_boat" => :if_ka_boat_rocket, "seagallop" => :if_ka_boat,
      "silhouette" => :if_ka_silhouette, "bw157" => :if_jo_web_plain,
      "bw154" => :ifq_sky_crack, "bw158" => :if_ka_cone, "bw153" => :if_ka_ball, "bwpokeball" => :if_ka_ball,
      "regineric" => :if_ka_statue, "regifusions" => :if_ka_statue, "bwtaxidriver" => :loc_object,
      "whirlpool" => :if_ka_whirlpool, "lunarfeather" => :if_ka_lunar_feather,
      "berrytreeliechiberry" => :loc_berry_plant
    }
    # The things of a sheet that draws another on each frame, by its row and column; a column left out draws the row's.
    FRAMES = {
      "bwobjects" => { 2 => :if_ka_ball, 4 => :if_ka_ball, [4, 3] => :if_bag, 6 => :if_ka_ball, [6, 2] => :if_ka_trophy,
                       [6, 3] => :if_ka_cone, 8 => :if_ka_ball },
      "bw (8)" => { [2, 2] => :if_ka_ball, [2, 3] => :if_ka_ball, 4 => :if_ka_diploma, [4, 2] => :if_ka_sphere,
                    [4, 3] => :if_ka_sphere, 6 => :if_ka_trophy, [6, 3] => :if_ka_cone, [8, 0] => :if_ka_gift,
                    [8, 2] => :if_ka_ball, [8, 3] => :if_ka_egg },
      "food" => { 2 => :if_ka_plate, [2, 3] => :if_ka_plate_empty, [4, 0] => :if_ka_drink, [4, 1] => :if_ka_bottles,
                  6 => :if_ka_dessert, 8 => :if_ka_menu },
      "nests" => { 2 => :if_nest_egg, 4 => :if_nest_empty, 6 => :if_nest_egg, 8 => :if_nest_empty },
      "prisms" => { 2 => :if_ka_prism, 4 => :if_ka_prism, 6 => :if_ka_prism, [8, 0] => :if_ka_pedestal,
                    [8, 1] => :if_ka_pedestal_prism }
    }
    # The things a map tile draws, by the editor's name in lower case, by the tile of the woods' tileset, and by what
    # their live page first says.
    TILES = { "ex1" => :if_ka_rocks, "ex2" => :if_ka_rocks, "trainercardbackground" => :if_ka_card_printer }
    WOODS_TILESET = "Outdoor2"
    WOODS_TILES = { 2695 => :if_mushroom, 534 => :if_ka_shadow }
    TEXTS = [[/\A\s*It's a Pinkan Berry bush/, :if_ka_pinkan_bush], [/\A\s*It's a meteor/, :if_meteorite],
             [/\A\\PN inspected the web/, :if_jo_web_plain], [/\A(?:\\G)?What would you like to buy\?/, :if_ka_vending]]
    # What the mapper alone sees: the picture that covers a change of scene and an event that runs others.
    COVER = "hide_ugly_transitions"
    CONTROLLER = "diglettController"

    # The editor's name for an event, less one that is no name of whoever its sheet shows (NOTES, misplaced?).
    def self.own_name(name, ev)
      n = name.to_s
      (n =~ NOTES && ev.character_name.to_s != BLUE_ROBOT) || misplaced?(n, ev) ? "" : n
    end

    # True for a name copied from another event onto one of another sheet (COPIED).
    def self.misplaced?(name, ev)
      right = COPIED[name]
      return false if right.nil?
      sheet = ev.character_name.to_s
      !sheet.empty? && !(sheet =~ right)
    end

    # What an event shows, or nil to leave it to the core: nothing that leads elsewhere, a trainer or a wild Pokemon that
    # attacks on sight by its battle, a piece of a puzzle nor what holds an item.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev) || (locator.transfer_event?(ev) && !locator.transfer_person?(ev))
      return nil if locator.fieldmove_label(ev)
      key = thing_key(ev)
      return thing_name(ev, key) if key
      no_keeper(ev) || character(ev) || (locator.trainer_named?(locator.own_name(ev)) ? nil : creature(ev))
    end

    # The name of someone in NOT_KEEPERS, or nil.
    def self.no_keeper(ev)
      key = NOT_KEEPERS[[($game_map.map_id rescue nil), ev.id]]
      key && !ev.character_name.to_s.empty? ? PokeAccess::I18n.t(key, :name => rival_name) : nil
    end

    # Whether an event's live page may give more than one item, by chance or by what the player has: which one it holds
    # cannot be said before it is taken.
    def self.items_vary?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      calls = PokeAccess::Locator.script_calls(list)
      calls.map { |s| s.scan(PokeAccess::Locator::ITEM_GIFT_ID_RE) }.flatten.uniq.length > 1
    end

    # What a thing is called: the item it gives, as the core says the others, else what it is.
    def self.thing_name(ev, key)
      item = (PokeAccess::Config.name_items rescue true) ? PokeAccess::Locator.item_name(ev) : nil
      item ? PokeAccess::I18n.t(:loc_object_named, :name => item) : PokeAccess::I18n.t(key)
    end

    # The key of the thing an event is, or nil for someone.
    def self.thing_key(ev)
      sheet = ev.character_name.to_s.downcase
      return tile_key(ev) if sheet.empty?
      frames = FRAMES[sheet]
      return SHEETS[sheet] unless frames
      frames[[ev.direction, (ev.pattern rescue 0).to_i]] || frames[ev.direction]
    end

    # The key of a thing drawn by a map tile (TILES, WOODS_TILES, TEXTS), or nil.
    def self.tile_key(ev)
      named = TILES[PokeAccess::Locator.own_name(ev).downcase]
      return named if named
      drawn = ($game_map.tileset_name rescue nil) == WOODS_TILESET ? WOODS_TILES[(ev.tile_id rescue nil)] : nil
      return drawn if drawn
      text = first_text(ev)
      hit = TEXTS.find { |re, _key| text =~ re }
      hit && hit[1]
    end

    # The first message of an event's live page, empty with none.
    def self.first_text(ev)
      list = PokeAccess.ivar(ev, :@list)
      line = list.is_a?(Array) ? list.find { |c| (c.code rescue 0) == 101 } : nil
      line ? line.parameters[0].to_s : ""
    end

    # The name of a character the game calls by it (CHARACTERS), or nil; a trainer's is left to the core.
    def self.character(ev)
      sheet = ev.character_name.to_s
      return nil if PokeAccess::Locator.trainer_named?(PokeAccess::Locator.own_name(ev))
      return ev.name.to_s =~ /admin/i ? CHARACTERS["rocket_archer"] : nil if sheet == FAINTED
      sheet =~ RIVAL_SHEET ? rival_name : CHARACTERS[sheet]
    end

    # The rival's name as the player gave it, his own before that.
    def self.rival_name
      name = PokeAccess.clean(($game_variables[RIVAL_NAME] rescue nil).to_s)
      name.empty? || name == "0" ? "Blue" : name
    end

    # The Pokemon an event's sheet shows, a fusion by those it joins; nil for a sheet of no Pokemon.
    def self.creature(ev)
      sheet = ev.character_name.to_s
      like = LIKENESSES.find { |re, _key| sheet =~ re }
      return PokeAccess::I18n.t(like[1]) if like
      fused = of_the_day(sheet) || fused_name(sheet)
      return fused if fused
      species = CREATURES[[sheet, ev.direction]] || CREATURES[[sheet, nil]]
      return PokeAccess::Data.species_name(species) if species
      PokeAccess::Locator.sprite_species(sheet) || PokeAccess::Locator.sprite_species_named(sheet)
    end

    # The species a sheet of OF_THE_DAY shows, or nil.
    def self.of_the_day(sheet)
      return nil unless sheet =~ OF_THE_DAY
      $1 ? PokeAccess::Data.species_name($1.to_i) : PokeAccess::Locator.sprite_species_named($2)
    end

    # The words of a fusion's sheet, which names the Pokemon it joins or their numbers, or nil.
    def self.fused_name(sheet)
      names = if sheet =~ FUSED_NUMBERS
        sheet.split(/[_.]/).map { |n| PokeAccess::Locator.sprite_species(n) }
      elsif sheet =~ FUSED_NAMES
        [$1, $2].map { |w| PokeAccess::Locator.sprite_species_named(w.upcase) }
      end
      return nil if names.nil? || names.include?(nil)
      last = names.pop
      PokeAccess::I18n.t(:if_ka_fusion, :names => names.join(", "), :last => last)
    end

    # True for an event that shows a Pokemon.
    def self.creature?(ev)
      !ev.character_name.to_s.empty? && !creature(ev).nil?
    end

    # The class or look of a person's sheet, or nil.
    def self.person(sheet)
      return PokeAccess::I18n.t(:loc_person) if sheet =~ DRESSED
      look = PEOPLE[sheet] || numbered_look(sheet)
      return nil unless look
      look.is_a?(Symbol) ? PokeAccess::I18n.t(look) : PokeAccess::Locator.trainer_class_name(look)
    end

    # The look of a numbered sheet (LOOKS), or nil.
    def self.numbered_look(sheet)
      return nil unless sheet =~ NUMBERED
      family = $1 ? 1 : 2
      number = $2.to_i
      row = LOOKS.find { |r| r[family].include?(number) }
      row ? row[0] : nil
    end

    # True for what only the mapper sees.
    def self.hidden?(ev)
      ev.character_name.to_s == COVER || PokeAccess::Locator.own_name(ev) == CONTROLLER
    end
  end
end

PokeAccess::Game.define("infinitefusion") do
  naming = PokeAccess::KantoNaming
  override("PokeAccess::Locator", :own_name) { |_mod, original, args| naming.own_name(original.call, args[0]) }
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    naming.person(args[0].to_s) || original.call
  end
  override("PokeAccess::Locator", :item_name) { |_mod, original, args| naming.items_vary?(args[0]) ? nil : original.call }
  event_name { |ev| naming.event_name(ev) }
  event_category(:people) { |ev| naming.creature?(ev) && !PokeAccess::Locator.fieldmove_label(ev) }
  event_category(:objects) { |ev| !ev.character_name.to_s.empty? && !naming.thing_key(ev).nil? }
  event_hidden { |ev| naming.hidden?(ev) }
end
