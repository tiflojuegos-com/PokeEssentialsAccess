module PokeAccess
  # Emerald's event names where the editor's mislead: copies still named for who they were copied from (said by the
  # sheet they wear), notes, numbers and roles of the mapper's, a disguise or a trap given away, and scenery filed as
  # people. The masked Sky Leader and the Hoopa rings are said as what is seen.
  module EmeraldNaming
    # Editor names that name nobody: numbers, a trainer's or a grunt's place in a row, what an event does or gives.
    FILLER = Regexp.new('\A(?:\d+|exit|(?:old\s)?event|item|posters|shadow|grave|carry|aid|cosmos|cipher\s\d|' \
                        '(?:(?:male|female|wailmer|magma)\s)?grunt(?:\s\d+)?(?:\saqua)?|aqua(?:\sgrunt)?|magma|plasma|' \
                        'traine(?:r|\sr)\s?\d+|(?:double|set|shadow)\strainer.*|boss(?:\s\d+|\sarea)?|final\sboos|' \
                        'blocker|(?:trainer\shill|mt\sbattle)\sblock|mart(?!\ssign).*|trader?\s.*|gift\s.*|random\sperson|' \
                        'furycutter|double\sedge\stm|tm\ssubstitute|lotad\ssidequest|form\schange|ev\schecker|' \
                        'level\scao\sgy|t\d+\s?guy|trick\shouse\sguy.*|bulbasaur\sevent|lobbytrainer|one\stime\sheal|' \
                        '(?!(?:single|double)\sbattles).*\snpc)\z', Regexp::IGNORECASE)
    # Editor names that spell the class their sheet already tells, some of them badly.
    CLASS_WORD = Regexp.new('\A(?:bug\s?catcher|school\s?boy|fisher|be[au]+ty|(?:nerdy\s)?worker|scientist|biker|belt|' \
                            'maniac|epokemon\sranger|coslplayer)(?:\s\d+)?\z', Regexp::IGNORECASE)
    # A copy's number, side, kind or place in the story after a name.
    NOTE = /\s+(?:-\s+)?(?:\d+|left|middle|right|top|bottom|basic|advanced|backup|npc|pre|finale|initial|battle|final battle)\z/i
    # The sheets of one character, whose name closes the file's.
    CHARACTER = Regexp.new('\A(?:trainer_(?:LEADER|ELITEFOUR|SALONMAIDEN)_|Npc ?- ?)(Anabel|Bea|Blaine|Blue|Brandon|Brawly|' \
                           'Brock|Bugsy|Burgh|Byron|Cam|Chuck|Clair|Cole|Courtney|Cynthia|Dexio|Drake|Erika|Falkner|' \
                           'Flannery|Flint|Gardenia|Giovanni|Glacia|Gladion|Hala|Janine|Jasmine|Juan|Leon|Lillie|Liza|' \
                           'Looker|Lusamine|Marley|Matt|Maylene|Misty|Morty|Norman|Phoebe|Pryce|Red|Roark|Roxanne|' \
                           'Sabrina|Shelly|Sidney|Silver|Surge|Tabitha|Tate|Volkner|Wallace|Wattson|Whitney|Winona|' \
                           'Zinnia)\z')
    # The sheets whose file does not close with the name the game gives who wears them.
    PEOPLE = { "npc-Aiden(Past)" => "Aiden", "Npc-Ryuga" => "Moore", "Npc - Syna" => "Sina",
               "trainer_STEVEN" => "Steven", "trainer_ARCHIE" => "Archie", "trainer_MAXIE" => "Maxie",
               "trainer_WALLY" => "Wally", "NPC_Scott" => "Scott", "trainer_POKEMONTRAINER_Brendan" => "Brendan",
               "trainer_POKEMONTRAINER_Leaf" => "May", "trainer_POKEMONTRAINER_May" => "May" }
    # The sheet of the one the game calls Aiden and, in some scenes, still Landon.
    AIDEN_SHEET = "Npc-Landon"
    AIDEN_NAMES = /\b(?:Aiden|Landon)\b/
    # Those who wait on a map for the scene, another event's, that opens with "???:" and names them, by map and event.
    UNMET = { 169 => [3, 5], 209 => [39], 377 => [15], 622 => [67], 638 => [39], 689 => [29], 735 => [2], 825 => [17] }
    # Single misspelled or cut names, by the editor's (lower case).
    SPELLED = { "baobad" => "Baobab", "briney" => "Mr. Briney", "ray" => "Mega Rayquaza" }
    # Someone in disguise and the plain sheet the disguise looks like.
    DISGUISES = { "trainer_AQUAGRUNT_F-Zinnia" => "trainer_AQUAGRUNT_F" }
    # Things drawn on sheets of their own, no one to talk to; the ship's sheet is numbered like a person's.
    THINGS = ["e4_light", "Mauville Gym Lightning", "Mauvile Gym Lightning Up", "Cable_Car", "NPC 37", "Npc-Ship 1",
              "Moving Truck 1", "Murial", "Sootopolis Gym Boulders", "Sparkles", "poppables", "breakables", "Npc-Egg"]
    BALL = "Object ball"
    # The starters' and the gifts' balls, told apart by a sign or a table.
    BALL_NAME = /\A(?:grass|fire|water|mud) ball\z/i
    # The tile of the hoenn_tiles tileset with nothing drawn, which the invisible Kecleon stand on.
    BLANK_TILE = 2395
    # Leftover events nobody sees: in the void of their maps, a test, a second Ho-Oh far from the one that comes down.
    LEFTOVERS = [[43, 16], [127, 7], [145, 13], [566, 28], [717, 6]]
    # Scenery with nothing to do on it: the lava's moving floor and a lift's walls.
    SCENERY = ["Fiery Path Animated Tile", "elevatorwall"]
    WORLD_MAP = 905

    # An event's own name as said: n less what misleads, "" for one that names nobody (core then says who it is).
    def self.own_name(n, ev)
      sheet = ev.character_name.to_s
      return n if PokeAccess::Locator.trainer_named?(n) || (n.empty? && sheet != BALL)
      return ball_name(n) if sheet == BALL
      who = person(ev, sheet) || species(n, sheet)
      return who if who
      return battler(ev) if n =~ FILLER || (n =~ CLASS_WORD && class_sheet?(sheet))
      SPELLED[n.downcase] || n.sub(NOTE, "")
    end

    # The character an event's sheet shows, Aiden by the name its live page writes first, or nil.
    def self.person(ev, sheet)
      return PokeAccess::Locator.live_text(ev)[AIDEN_NAMES] || "Aiden" if sheet == AIDEN_SHEET
      PEOPLE[sheet] || (sheet =~ CHARACTER ? $1 : nil)
    end

    # What someone the game has not named yet is said as (Locator.stranger_name), or nil for anyone else.
    def self.unmet_name(ev)
      sheet = ev.character_name.to_s
      sheet.empty? || !unmet?(ev) ? nil : PokeAccess::Locator.stranger_name(sheet)
    end

    # Whether someone waits for the scene that names them (UNMET) or core finds that the game hides who speaks.
    def self.unmet?(ev)
      (UNMET[map_id(ev)] || []).include?(ev.id) || PokeAccess::Locator.stranger?(ev, ev.character_name.to_s)
    end

    # The species a named Pokemon's sheet shows, whatever it was copied from; nil for a mega, which its name tells.
    def self.species(n, sheet)
      return nil if n =~ /\Amega /i || !PokeAccess::Config.name_species
      PokeAccess::Locator.sprite_species_named(sheet)
    end

    def self.class_sheet?(sheet)
      !PokeAccess::Locator.sprite_trainer_class(sheet).nil?
    end

    # What someone with no name of their own is called by: as a trainer where they battle (core's own word, which adds
    # that they are beaten), else nothing.
    def self.battler(ev)
      PokeAccess::Locator.battle_class(ev) ? "Trainer" : ""
    end

    # An item ball's name: none, so that core says the item or an object, but for the starters' and gifts' balls.
    def self.ball_name(n); n =~ BALL_NAME ? n : ""; end

    # Who a disguise passes for, or nil for a sheet with none.
    def self.disguise(ev)
      seen = DISGUISES[ev.character_name.to_s]
      seen ? PokeAccess::Locator.sprite_trainer_class(seen) || PokeAccess::Locator.sheet_words(seen) : nil
    end

    # True for an event drawn with the blank tile: the invisible Kecleon.
    def self.unseen_blocker?(ev)
      ev.character_name.to_s.empty? && ev.tile_id.to_i == BLANK_TILE && PokeAccess::Locator.shows_text?(ev)
    end

    # A landing place of the World Map the player has not been to, whose live page only refuses.
    def self.unvisited?(ev)
      map_id(ev) == WORLD_MAP && PokeAccess::Locator.sign_event?(ev)
    end

    # True for what the lists leave out: scenery with no commands; the World Map's sparkles, drawn over a place listed
    # already; an invisible blocker, but with the assist; a lobby trainer not there yet; leftovers.
    def self.hidden?(ev)
      sheet = ev.character_name.to_s
      return true if SCENERY.include?(sheet) && !PokeAccess::Locator.has_commands?(ev)
      return true if sheet == "Object Small Sparkle" && map_id(ev) == WORLD_MAP
      return !PokeAccess::Puzzles.assist? if unseen_blocker?(ev)
      sheet.empty? && (ev.name.to_s == "LobbyTrainer" || LEFTOVERS.include?([map_id(ev), ev.id]))
    end

    def self.map_id(ev)
      PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil)
    end
  end
end

# The first stock sheet of townsfolk is a child of the game's own; those it adds, two numbered on and Hoenn's under a copy
# mark, go by what they draw. The beds named heal the party, in the Weather Institute.
PokeAccess::Game.define("emerald") do
  stock_crowd(:except => [1])
  { :loc_look_little_boy => ["NPC 01", "NPC 01 (2)"], :loc_look_little_girl => ["NPC 02 (2)"],
    :loc_look_boy => ["NPC 05 (2)", "NPC 05 (3)"], :loc_look_girl => ["NPC 06 (2)", "NPC 09 (2)"],
    :loc_look_man => ["NPC 03 (2)", "NPC 07 (2)", "NPC 08 (2)", "NPC 14 (2)", "NPC 24 (2)", "NPC 25 (2)"],
    :loc_look_woman => ["NPC 34", "NPC 26 (2)", "NPC 27 (2)", "NPC 27 (3)"], :loc_look_cook => ["NPC 12 (2)"],
    :loc_look_old_man => ["NPC 10 (2)", "NPC 18 (2)", "NPC 22 (2)", "NPC 23 (2)"],
    :loc_look_old_woman => ["NPC 11 (2)"], :loc_look_officer => ["NPC 35"] }.each do |word, sheets|
    sheets.each { |sheet| sheet_names(sheet => word) }
  end
  names = PokeAccess::EmeraldNaming
  name_event(:em_masked, :sprite => "Npc-Sky Leader_masked")
  name_event(:em_ring, :sprite => "Npc-Hoopa Rings", :category => :objects,
                       :when => lambda { |ev| !PokeAccess::Locator.transfer_event?(ev) })
  ["Mauville Gym Lightning", "Mauvile Gym Lightning Up"].each { |sheet| name_event(:em_mauville_barrier, :sprite => sheet) }
  name_event(:zn_bed, :map => 324, :event => [9, 10])
  name_event(:zn_bed, :map => 326, :event => [5, 6])
  name_event(:em_mural, :sprite => "Murial", :category => :objects)
  name_event(:loc_big_rock, :sprite => "Sootopolis Gym Boulders", :category => :objects)
  name_event(:em_dig_spot, :sprite => "Sparkles", :category => :objects)
  %w[trainer_POKEMONTRAINER_Red_5 trainer_POKEMONTRAINER_Leaf_5].each do |sheet|
    name_event(:em_moving_truck, :sprite => sheet, :category => :objects)
  end
  name_event(lambda { |ev| PokeAccess::Locator.gift_line(ev) || :loc_object }, :sprite => "megastone", :category => :objects)
  sheet_names("npc- male sky grunt" => "Sky Grunt", "npc-teamate " => "Teammate", "npc- teamate " => "Teammate",
              "trainer_aquagrunt_m" => "Aqua Grunt", "trainer_aquagrunt_f" => "Aqua Grunt",
              "trainer_magmagrunt_m" => "Magma Grunt", "trainer_magmagrunt_f" => "Magma Grunt",
              "trainer_plasmagrunt_m" => "Plasma Grunt", "trainer_plasmagrunt_f" => "Plasma Grunt",
              "trainer_acetrainersnow_m" => "Ace Trainer")
  event_name { |ev| names.disguise(ev) }
  event_name { |ev| names.unseen_blocker?(ev) ? PokeAccess::I18n.t(:em_unseen_kecleon) : nil }
  event_name { |ev| names.unvisited?(ev) ? PokeAccess::I18n.t(:em_unvisited) : nil }
  event_name { |ev| names.unmet_name(ev) }
  event_category(:objects) { |ev| names::THINGS.include?(ev.character_name.to_s) }
  event_hidden { |ev| names.hidden?(ev) }
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    names.own_name(original.call, args[0])
  end
end
