# What Reborn's object sheets draw. The editor leaves most of them unnamed or under a mapper's note ("Yum", "Exegg",
# "MR", "Pinball2C"), so they were said by their file's name and filed with people: here each is said and filed as what
# is drawn, and a Pokemon dressed as something else stays what it looks like unless the puzzle assist tells.
module PokeAccess
  module RebornThings
    # Sheet => what it draws.
    SHEETS = {
      "applications" => :rbn_applications, "arrow" => :rbn_arrow, "block" => :rbn_garbage, "bloodstain" => :rbn_blood,
      "bridgetiles" => :rbn_bridge, "brokencage" => :rbn_broken_cage, "cart" => :rbn_cart, "cart2" => :rbn_cart,
      "cart2b" => :rbn_cart, "charousdragon" => :rbn_statue, "chrystree1" => :rbn_tree, "chrystree2" => :rbn_tree,
      "columnindi" => :rbn_light_column, "conveyor2" => :rbn_conveyor, "crystaldoor1" => :rbn_gate_red,
      "crystaldoor2" => :rbn_gate_blue,
      "crystaldoor3" => :rbn_gate_green, "crystaldoor4" => :rbn_gate_purple, "crystaldoor5" => :rbn_gate_white,
      "crystaldoor6" => :rbn_gate_orange, "crystalwall" => :rbn_ice_crystals, "dancefloor" => :rbn_dance_floor,
      "dancefloor2" => :rbn_dance_floor, "dancefloor3" => :rbn_dance_floor, "dancefloor4" => :rbn_floor_panel,
      "dancefloor5" => :rbn_dance_floor, "e4extras" => :rbn_platform, "e4extras2" => :rbn_moth,
      "e4wings" => :rbn_moth_wings, "electricky" => :rbn_current, "electricky2" => :rbn_current,
      "energyaura" => :rbn_aura, "energyaura2" => :rbn_aura, "energyaura3" => :rbn_aura,
      "energysphere" => :rbn_sphere, "energysphereice" => :rbn_sphere, "ferriswheel" => :rbn_ferris_wheel,
      "ferriswheel2" => :rbn_ferris_wheel, "geyser" => :rbn_geyser, "giftbox" => :rbn_gift_box,
      "glass doors" => :rbn_glass_door, "glassbeds" => :rbn_glass_bed, "glassrails" => :rbn_rails,
      "glassrails2" => :rbn_rails, "gymtelecom" => :rbn_video_phone, "helicopter2" => :rbn_helicopter,
      "hit_targetA" => :rbn_target, "hit_targetB" => :rbn_target, "ice3" => :rbn_ice_bridge,
      "manaphy_door" => :rbn_door, "meteora" => :rbn_meteor, "miragesmol" => :rbn_mirage_tower,
      "minecart1" => :rbn_minecart, "invisible" => :loc_sign, "mirrorpanel" => :rbn_mirror,
      "mirrorpanel2" => :rbn_mirror_outline, "mosswaterkeyboard" => :rbn_monitor, "nightclub arenas" => :rbn_arena,
      "nightclub arenas 2" => :rbn_arena, "nightclub arenas 3" => :rbn_arena, "obelisk" => :rbn_light_shard,
      "orb2" => :rbn_orb, "platform" => :rbn_platform, "platform2" => :rbn_platform, "platform3" => :rbn_platform,
      "platform4" => :rbn_platform, "platform6" => :rbn_platform, "pokeballs on left" => :rbn_healing_balls,
      "pokeballs on right" => :rbn_healing_balls, "posters" => :rbn_posters, "rocksundae" => :rbn_rock,
      "rocksmash6smooth" => :rbn_rock, "rubble" => :rbn_rubble, "scaffold" => :rbn_scaffold,
      "scaffold2" => :rbn_scaffold, "sewerpipe" => :rbn_pipe, "shadow" => :rbn_shadow, "sparkle" => :rbn_sparkle,
      "sparkle2" => :rbn_sparkle, "springy_grass" => :rbn_springy_grass, "springy_grass2" => :rbn_springy_grass,
      "stone1" => :rbn_relic_stone, "stone2" => :rbn_relic_stone, "stone3" => :rbn_relic_stone,
      "stone4" => :rbn_relic_stone, "subwaysign" => :rbn_station_sign, "throne_hole" => :rbn_hole,
      "vine1" => :rbn_vine, "vine6" => :rbn_vine, "warp" => :rbn_warp, "warp2" => :rbn_warp, "warp3" => :rbn_warp,
      "zybarrier" => :rbn_green_barrier, "zycell" => :rbn_zygarde_cell, "pkmn_steelix2" => :rbn_rock,
      "pkmn_steelix8" => :rbn_rubble
    }
    # The families whose sheets draw one thing: the glows, the portals of the New World, the trains, the eggs, the rocks
    # with something inside and what is left of one once mined.
    FAMILIES = [[/\A(?:light\d|shadow\d)\z/, :rbn_light], [/\Alightdoor/, :rbn_light_door],
                [/\Asubway(?:locomotive|train)/, :rbn_train], [/\Aegg\d+\z/, :rbn_egg],
                [/\Arock[B-F]?\z/, :rbn_mining_rock], [/\Arock[B-E]?2\z/, :rbn_rock_base],
                [/\Aelectricky[45]\z/, :rbn_crack]]
    # The sheets that keep unrelated pictures in one file: [sheet, facing and pattern pairs, what they draw].
    FRAMES = [
      ["cracks1", [[2, 0], [2, 1], [2, 2], [2, 3]], :rbn_crack], ["cracks1", [[4, 0]], :rbn_broken_doorway],
      ["cracks1", [[4, 1]], :rbn_ice_cream], ["cracks1", [[4, 2]], :rbn_cave_mouth],
      ["cracks1", [[4, 3]], :rbn_reactor_column], ["cracks1", [[6, 0]], :rbn_tree],
      ["cracks1", [[6, 1]], :rbn_platform], ["cracks1", [[6, 2]], :rbn_wall], ["cracks1", [[6, 3]], :rbn_bridge],
      ["cracks1", [[8, 0], [8, 1]], :rbn_crystals], ["cracks1", [[8, 2]], :rbn_puddle],
      ["cracks1", [[8, 3]], :rbn_lava_rocks], ["cracks2", [[2, 0]], :rbn_mart], ["cracks2", [[2, 1]], :rbn_house],
      ["cracks2", [[2, 3], [4, 0]], :rbn_light_column], ["cracks2", [[2, 2], [4, 2]], :rbn_wall],
      ["cracks2", [[4, 1]], :rbn_wall_hole], ["cracks2", [[4, 3]], :rbn_shore],
      ["cracks2", [[6, 0], [6, 1]], :rbn_crystals], ["cracks2", [[6, 2], [6, 3]], :rbn_walkway],
      ["cracks2", [[8, 0], [8, 1]], :rbn_monitor], ["cracks2", [[8, 2]], :rbn_speaker],
      ["cracks2", [[8, 3]], :rbn_radio],
      ["cracks3", [[2, 0], [2, 1], [2, 2], [2, 3], [4, 0], [4, 1], [4, 2], [4, 3]], :rbn_vine],
      ["cracks3", [[6, 0], [6, 1], [6, 2], [8, 0], [8, 1], [8, 2]], :rbn_tree], ["cracks3", [[6, 3]], :rbn_bridge],
      ["cracks3", [[8, 3]], :rbn_ladder], ["cracks4", [[2, 0]], :rbn_bridge], ["cracks4", [[2, 1]], :rbn_fountain],
      ["cracks4", [[2, 2]], :rbn_puddle], ["cracks4", [[8, 0], [8, 1]], :rbn_cable], ["cracks4", [[8, 2]], :rbn_light],
      ["giratina bits", [[2, 0], [2, 1]], :rbn_statue], ["giratina bits", [[6, 0], [6, 1]], :rbn_slash],
      ["obsidia park", [[2, 0], [2, 1], [2, 2], [2, 3]], :rbn_undergrowth],
      ["obsidia park", [[4, 0], [4, 1], [4, 2], [6, 0], [6, 1]], :rbn_darkness],
      ["obsidia park", [[4, 3]], :rbn_picnic], ["ice2", [[2, 0], [2, 1], [2, 2]], :rbn_ice_bridge],
      ["vrgate", [[2, 0]], :rbn_gate_closed], ["vrgate", [[4, 0]], :rbn_gate_open], ["chest", [[2, 0]], :rbn_chest],
      ["chest", [[4, 0]], :rbn_chest_open], ["mirageblock", [[6, 0], [6, 1], [6, 2], [6, 3]], :rbn_ladder],
      ["asylum2", [[8, 0]], :rbn_window], ["asylum2", [[8, 1], [8, 2]], :rbn_stall]
    ]
    # The big screens' tiles of cracks4, any facing left over.
    LEFTOVER = { "cracks4" => :rbn_monitor, "giratina bits" => :rbn_floor_panel, "ice2" => :rbn_snowdrift }
    # The PULSE machines, with the species strapped in each; nil for an empty one.
    PULSE = {
      "pulseabra" => "ABRA", "pulseabra4" => "ABRA", "pulseavalugg" => "AVALUGG", "pulsecamerupt" => "CAMERUPT",
      "pulseclawitzer" => "CLAWITZER", "pulsehypno" => "HYPNO", "pulsemagnezone" => "MAGNEZONE", "pulsemuk" => "MUK",
      "pulseswalot" => "SWALOT", "pulsefriend" => "MRMIME", "vines4" => "TANGROWTH", "vines4b" => "TANGROWTH",
      "vines4c" => "TANGROWTH", "pulseabra2" => nil, "pulseavalugg2" => nil, "pulsecamerupt2" => nil,
      "pulseclawitzer2" => nil, "pulsehypno2" => nil, "pulsemagnezone2" => nil, "pulsemuk2" => nil, "vines5" => nil
    }
    # The sheet of the plain item ball.
    RED_BALL = "itemball"
    # The Pokemon dressed as an item ball, by the species that attacks.
    BALLS = { "pkmn_electrode1" => "ELECTRODE", "pkmn_foongus" => "FOONGUS" }
    # The Pokemon sheets whose file name misspells the species, and Kanto's Mewtwo drawn as in the first games.
    MISSPELT = { "pkmn_whimsur" => "WHISMUR", "pkmn_carvanah" => "CARVANHA",
                 "pkmn_magerna" => "MAGEARNA", "pkmn_kommo2" => "KOMMOO", "rby_mewtwo" => "MEWTWO" }
    # The Pokemon drawn shut in a cage.
    CAGED = %w[pkmn_shinx1 pkmn_pichu1 pkmn_geodude1]
    # The vending machines, numbered by the editor.
    VENDING = /\Avending machine/i
    # An item ball the editor named after the Pokemon inside.
    HELD_POKEMON = /Greninja/
    # The Exeggutor buried to look like palm trees.
    PALM = "totallyapalmtree"
    # Chess pieces by the number of their sheet, whose b ones are black.
    CHESS = { "1" => :pawn, "2" => :bishop, "3" => :rook, "4" => :knight, "5" => :queen, "6" => :king }
    # Who hangs tangled in the vines of Obsidia Park.
    TANGLED = { "vine2" => "Florinia", "vine3" => "Amaria" }
    # The digits Mosswater's monitors leave glowing beside them, one a frame from 1 up.
    DIGITS = "mosswaternumbers"
    # The things the map's own tiles or nothing draw, by map and editor name (downcased, its copy number left out): what
    # they are, :item for one that hands over an item, :unseen for what nobody sees before touching it, a species, or
    # one of these by the tile its page draws (0 for none).
    PLACES = {
      [9, "he"] => :rbn_case, [12, "case"] => :rbn_case, [407, "he"] => :rbn_case, [462, "he"] => :rbn_case,
      [637, "he"] => :rbn_case, [774, "he"] => :rbn_case, [846, "he"] => :rbn_case,
      [71, "p1l"] => :rbn_monitor, [71, "p2l"] => :rbn_monitor,
      [71, "p3l"] => :rbn_monitor, [71, "p4u"] => :rbn_monitor, [150, "taillow"] => :unseen,
      [150, "crim's friend rock"] => :loc_sign, [207, "e"] => :rbn_machine,
      [207, "f"] => :rbn_machine, [233, "anitem"] => :item, [331, "cell"] => :rbn_cell_bars, [377, "toto"] => :unseen,
      [382, "rock"] => { 911 => :rbn_frozen_wall, 0 => :rbn_wall_hole }, [417, "jesus"] => :rbn_control_panel,
      [713, "blocker (head)"] => "KOMMOO",
      [764, "kqnotebook"] => :rbn_notebook, [775, "the holy spoop"] => :rbn_control_panel, [780, "chesta"] => :rbn_chest,
      [807, "item"] => :item, [808, "item"] => :item, [809, "item"] => :item, [810, "item"] => :item,
      [826, "tier jump"] => :loc_sign, [840, "blocker"] => :rbn_cage, [841, "l"] => :rbn_lever, [862, "proxy"] => :item,
      [871, "cell"] => :rbn_cell_bars, [887, "blocker"] => :rbn_ice_crystals, [895, "uwu"] => :loc_sign,
      [897, "blockerl"] => :rbn_stall, [901, "blocker"] => :loc_sign
    }
    # What a Kecleon standing unseen on a tile says when used, wherever it stands.
    UNSEEABLE = /unseeable is in the way/i
    # The sheets it wears unseen: none, or the empty one its scene leaves it in.
    CLEAR = ["", "invisible"]
    # Switches hidden behind the Peridot gym's roof and on a desk of the Grand Hall, by map.
    UNSEEN = { 37 => [154, 161, 165], 764 => [87] }
    # The map whose floor draws the region's map, and the square of the town map each mark on it stands for, by event;
    # the Mirage Tower, which the town map does not name, by its own map.
    REGION_FLOOR = 827
    MARKS = {
      40 => [1, 13], 41 => [8, 16], 42 => [9, 1], 43 => [5, 15], 44 => [8, 9], 45 => [9, 6], 46 => [12, 4], 47 => [13, 3],
      48 => [11, 6], 49 => [2, 16], 50 => [12, 12], 52 => [14, 1], 53 => [0, 8], 54 => [13, 4], 55 => [13, 12],
      56 => [13, 6], 59 => [12, 9], 60 => [12, 15], 61 => [5, 8], 63 => [4, 13], 64 => [14, 8], 65 => [2, 10],
      67 => [8, 4], 68 => 668, 69 => [0, 1], 70 => [12, 18], 72 => [2, 5], 73 => [11, 10], 86 => [14, 14], 87 => [0, 17],
      89 => [11, 1], 119 => [0, 12], 124 => [6, 14]
    }
    # A sheet with nothing drawn.
    BLANK = "trfront"
    # The maps whose letters of a cipher, named by the letter each decodes, lie unseen until they glow as spheres.
    CIPHER = [857, 859]
    BERRY_TREE = /\Aberrytree([A-Z]+BERRY)\z/
    # Sheets the core already names by what the player does with them.
    CORE_NAMED = /\A(?:rocksmash(?!6smooth)|rockstrength|Object\ boulder|cuttree|berrytree|itemball|rby_pokeball|
                     manaphy_gem|crystal\ blister)/x

    # What the locator calls a thing or a Pokemon, by its sheet, or by its place where the map draws it; nil where a
    # puzzle names it, for an exit, an item or an obstacle the core names, and for anything else.
    def self.event_name(ev)
      sheet = ev.character_name.to_s
      return nil if PokeAccess::Puzzles.piece_name(ev)
      return PokeAccess::I18n.t(:rbj_ur_kecleon_wall) if kecleon?(ev)
      return PokeAccess::I18n.t(:rbn_vending) if sheet.empty? && PokeAccess::Locator.own_name(ev) =~ VENDING
      return PokeAccess::I18n.t(:loc_object) if sheet =~ /\Aitemball/ && bare_ball?(ev)
      return berry(ev, sheet) if sheet =~ BERRY_TREE
      return nil if sheet =~ CORE_NAMED
      return place(ev) if sheet.empty?
      loc = PokeAccess::Locator
      return nil if loc.transfer_event?(ev) || loc.item_ball?(ev) || loc.fieldmove_label(ev)
      return PokeAccess::I18n.t(:rbn_digit, :n => (ev.direction / 2 - 1) * 4 + ev.pattern + 1) if sheet == DIGITS
      mark(ev) || disguise(sheet) || pokemon(sheet) || TANGLED[sheet] || thing(ev, sheet) || climb(sheet)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A berry tree that is no plant to pick from, by the berry its sheet grows; nil for the plants the core reads.
    def self.berry(ev, sheet)
      return nil if PokeAccess::Locator.fieldmove_label(ev)
      PokeAccess::Data.item_name(sheet[BERRY_TREE, 1].to_sym)
    end

    # True for a Kecleon standing unseen, told by what it says when used.
    def self.kecleon?(ev)
      CLEAR.include?(ev.character_name.to_s) && PokeAccess::Locator.live_text(ev) =~ UNSEEABLE ? true : false
    end

    # The PLACES entry of an event with no sheet, or nil.
    def self.placed(ev)
      return nil unless ev.character_name.to_s.empty?
      map = ($game_map.map_id rescue nil)
      own = PokeAccess::Locator.own_name(ev)
      return :unseen if CIPHER.include?(map) && own =~ /\A[A-Z]\z/
      entry = PLACES[[map, own.sub(/[\s\d]+\z/, "").downcase]]
      entry.is_a?(Hash) ? entry[ev.tile_id.to_i] : entry
    end

    # What something the map draws, or nothing does, is called (PLACES), or nil; an item by its name only where it may be
    # told (Locator.item_told?).
    def self.place(ev)
      entry = placed(ev)
      return nil if entry.nil? || entry == :unseen
      return species_name(entry) if entry.is_a?(String)
      return PokeAccess::I18n.t(entry) unless entry == :item
      item = PokeAccess::Locator.item_name(ev)
      return nil unless item
      told = PokeAccess::Config.name_items && PokeAccess::Locator.item_told?(ev)
      told ? PokeAccess::I18n.t(:loc_object_named, :name => item) : PokeAccess::I18n.t(:loc_object)
    end

    # True for what nobody sees before touching it (PLACES' :unseen, UNSEEN, a sheet with nothing drawn and an unseen
    # Kecleon), while the assist does not tell.
    def self.unseen?(ev)
      return false if PokeAccess::Puzzles.assist?
      (UNSEEN[($game_map.map_id rescue nil)] || []).include?(ev.id) || ev.character_name.to_s == BLANK ||
        placed(ev) == :unseen || kecleon?(ev)
    end

    # True for the middle of a wall to climb, one event a tile, of which only the two ends do anything.
    def self.wall_middle?(ev)
      ev.character_name.to_s =~ /\Aclimb\d/ && !PokeAccess::Locator.has_commands?(ev) ? true : false
    end

    # A Rock Climb spot, whose editor name may carry the letter of its group.
    def self.climb(sheet)
      sheet =~ /\Aclimb\d/ ? PokeAccess::I18n.t(:loc_rock_climb) : nil
    end

    # Whether an item ball's item goes unsaid: one the editor named after the Pokemon inside, and without the assist, every
    # red ball of a map where a Pokemon still poses as one, or naming the rest would tell it apart (theirs is orange; the
    # other colours are told from it at sight).
    def self.bare_ball?(ev)
      return true if PokeAccess::Locator.own_name(ev) =~ HELD_POKEMON
      return false if PokeAccess::Puzzles.assist? || ev.character_name.to_s != RED_BALL
      ($game_map.events || {}).values.any? { |e| BALLS.key?(e.character_name.to_s) }
    end

    # A mark on the Nightclub's floor map, with the place it stands on (MARKS); nil for anything else.
    def self.mark(ev)
      spot = ($game_map.map_id rescue nil) == REGION_FLOOR ? MARKS[ev.id] : nil
      return nil unless spot
      place = spot.is_a?(Array) ? town_place($cache.town_map[spot]) : PokeAccess::Locator.map_name(spot)
      PokeAccess::I18n.t(:rbn_sparkle_at, :place => place)
    end

    # A square of the town map as the game's map screen names it: the place and its point of interest.
    def self.town_place(square)
      named = [[MessageTypes::PlaceNames, square.name], [MessageTypes::PlaceDescriptions, square.poi]]
      named.reject { |_type, text| text.to_s.empty? }.map { |type, text| pbGetMessageFromHash(type, text) }.join(", ")
    end

    # Someone dressed as something else: what it looks like, and with the assist who it is.
    def self.disguise(sheet)
      species = sheet == PALM ? "EXEGGUTOR" : BALLS[sheet]
      return nil unless species
      looks = PokeAccess::I18n.t(sheet == PALM ? :rbn_palm_tree : :loc_object)
      return looks unless PokeAccess::Puzzles.assist?
      PokeAccess::I18n.t(:rbn_disguised, :look => looks, :name => species_name(species))
    end

    # The species a Pokemon's sheet draws, whatever the editor called it, while the player has species named.
    def self.pokemon(sheet)
      return nil if SHEETS.key?(sheet) || !PokeAccess::Config.name_species
      name = MISSPELT[sheet] ? species_name(MISSPELT[sheet]) : PokeAccess::Locator.sprite_species_named(sheet)
      name && CAGED.include?(sheet) ? PokeAccess::I18n.t(:rbn_caged, :name => name) : name
    end

    # What a thing's sheet draws, by its own entry, its frame, its family, a PULSE machine or a chess piece; nil for a
    # sheet none of them knows.
    def self.thing(ev, sheet)
      return pulse(sheet) if PULSE.key?(sheet)
      return chess(sheet) if sheet =~ /\Achess\d/
      key = SHEETS[sheet] || frame(ev, sheet) || LEFTOVER[sheet]
      key ||= (FAMILIES.find { |re, _k| sheet =~ re } || [])[1]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # What the frame an event shows of a mixed sheet draws, or nil.
    def self.frame(ev, sheet)
      at = [ev.direction, ev.pattern]
      hit = FRAMES.find { |name, frames, _k| name == sheet && frames.include?(at) }
      hit && hit[2]
    end

    # A PULSE machine, with the Pokemon in it or empty.
    def self.pulse(sheet)
      return PokeAccess::I18n.t(:rbn_pulse_empty) unless PULSE[sheet]
      PokeAccess::I18n.t(:rbn_pulse, :name => species_name(PULSE[sheet]))
    end

    # A chess piece and its colour.
    def self.chess(sheet)
      piece = CHESS[sheet[/\d/]]
      piece && PokeAccess::I18n.t("rbn_chess_#{piece}_#{sheet =~ /b\z/ ? 'black' : 'white'}")
    end

    # A species' name as the game's data gives it.
    def self.species_name(constant)
      key = PokeAccess::Locator.species_key(constant)
      (key && PokeAccess::Data.species_name(key)) || PokeAccess::Util.capitalized(constant)
    end

    # True for a sheet that draws a thing, or a Pokemon that looks like one.
    def self.thing_sheet?(sheet)
      return false if sheet.empty? || sheet =~ /\Arby_(?!pokeball)/ || TANGLED.key?(sheet)
      return true if sheet == PALM || BALLS.key?(sheet) || SHEETS.key?(sheet)
      return false if sheet =~ /\Apkmn_/
      !PokeAccess::RebornPeople.person_sheet?(sheet)
    end
  end
end

PokeAccess::Game.define("reborn") do
  event_name { |ev| PokeAccess::RebornThings.event_name(ev) }
  event_hidden { |ev| PokeAccess::RebornThings.unseen?(ev) || PokeAccess::RebornThings.wall_middle?(ev) }
  event_category(:objects) { |ev| PokeAccess::RebornThings.thing_sheet?(ev.character_name.to_s) }
end
