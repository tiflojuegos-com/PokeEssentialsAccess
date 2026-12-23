# The names of Nightmare's events where the editor's own mislead: a Pokemon called by the species its event was copied
# from, a character by a role or a scene's word, a role that gives away who has not said their name yet, and words that
# name nobody; townsfolk with no name are said by what their sheet shows. The scenery filed among the people goes to the
# objects, and what the developer left out of sight for testing stays out of the lists.
module PokeAccess
  module NightmareNaming
    # The sheet of one character ("trainer_LEADER_Nix", "trainer_RIVAL_Xavier_Dark"): the name in it is said.
    CHARACTER_SHEET = /\Atrainer_(?:RIVAL|LEADER|ELITEFOUR|CHAMPION|POKEMONTRAINER)_([A-Z][a-z]+)/
    # Prof. Parsley's sheet, which nobody else wears; some of his events say nothing that names him.
    PROFESSOR = { "trainer_PROFESSOR" => "Prof. Parsley" }
    # Editor words that stand in for a name: the rows of extras, the quests' givers, the villains' numbers, and the names
    # of someone else than the sheet shows.
    FILLER = /\A(?:npc\strainer|trainer\snpc|trainer\s\d+|mart|quest|package\squest|mareaniequest|temple\smission|
                   gymchallenger|(?:epi[a-z]+\s)?grunt[\s_]?[ab\d]*|teg(?:runt)?\d*|cutter|swanna|youngerbrother|joy|
                   triad|coin\scase\sgiver|ditto|gamblerv\d*|(?:xavier|vivian|virgil)\d*)\z/ix
    # What the editor notes after a name: which copy of a thing an event is.
    NOTE = /(?:_f|\s+(?:left|middle|right))\z/i
    # An item ball's sheet, whose event may be named after what comes out of it, which nothing shows.
    BALL_SHEET = /\AObject ball/
    # Two characters whom the game calls ??? until they give their name: by the editor's name, the switch their meeting
    # turns on and the name they give.
    INTRODUCED = { "Rival Dad" => [65, "Curtis"], "Fossil Guy" => [98, "Caleb"] }
    # Who the editor calls by another name than they give themselves.
    CALLED = { "Mystery Gift Master" => "Mystery Man" }
    # What the game's own numbered sheets of townsfolk show ("NPC_49"), after Essentials' (Locator::STOCK_CROWD), by the
    # key of the word for it.
    LOOKS = {
      :loc_look_little_boy => [30, 31, 45, 53, 54], :loc_look_little_girl => [32, 33, 64],
      :loc_look_boy => [34, 35, 59, 60], :loc_look_girl => [55], :loc_look_man => [38, 39, 49, 51, 56, 57, 63],
      :loc_look_woman => [36, 37, 40, 46, 50], :loc_look_old_man => [47, 61, 100], :loc_look_old_woman => [48, 65],
      :nmr_look_scientist => [58, 66], :nmr_look_bundled => [41, 42, 43, 44]
    }
    LOOK_SHEET = /\ANPC[ _]0*(\d+)\z/
    SHOP_SHEET = /\ANPC_Shopkeeper\d*\z/
    # The sheets of things filed among the people, the wings Cresselia brings by the item each is, and the elevator's
    # walls, which do nothing.
    THINGS = ["Sparkle-large--ccoa", "Moonstone", "LUNARWING", "[SL] PC Screen", "Lazer-0", "Lazer-1"]
    WALL_SHEET = "elevatorwall"
    # Events left for testing past the walls of the Nightmare Dimension, and Nix waiting in a corner of Nivium Town for
    # her scene, by map.
    UNSEEN = { 48 => [17], 87 => [16, 18, 20, 21] }

    # An editor name as said: a trainer's mark stays; a character's sheet gives the name, a Pokemon's its species; empty
    # for a word that names nobody or a ball named after what it hides.
    def self.own_name(name, ev)
      return name if PokeAccess::Locator.trainer_named?(name)
      met = INTRODUCED[name]
      return $game_switches[met[0]] ? met[1] : "" if met
      return CALLED[name] if CALLED[name]
      sheet = ev.character_name.to_s
      return name if sheet.empty?
      shown = shown_as(sheet)
      return shown if shown
      return "" if name =~ FILLER || (sheet =~ BALL_SHEET && name !~ /ball|item/i)
      name.sub(NOTE, "")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      name
    end

    # The character or the species a sheet shows, or nil for anyone else's; kept per sheet.
    def self.shown_as(sheet)
      @shown ||= {}
      unless @shown.key?(sheet)
        @shown[sheet] = sheet[CHARACTER_SHEET, 1] || PROFESSOR[sheet] || PokeAccess::Locator.sprite_species_named(sheet)
      end
      @shown[sheet]
    end

    # The word for what a townsfolk's sheet shows (LOOKS, SHOP_SHEET), or nil for another sheet.
    def self.look(sheet)
      return PokeAccess::I18n.t(:loc_shopkeeper) if sheet =~ SHOP_SHEET
      return nil unless sheet =~ LOOK_SHEET
      n = $1.to_i
      key = PokeAccess::Locator::STOCK_CROWD[n] || LOOKS.keys.find { |k| LOOKS[k].include?(n) }
      key ? PokeAccess::I18n.t(key) : nil
    end

    # Whether an event is one nobody is meant to see (UNSEEN), or a wall of the elevator.
    def self.unseen?(ev)
      ev.character_name.to_s == WALL_SHEET || (UNSEEN[$game_map.map_id] || []).include?(ev.id)
    end
  end
end

PokeAccess::Game.define("nightmare") do
  naming = PokeAccess::NightmareNaming
  sheet_names("lotadglasses" => "Lotad", "trainer_crushgirl" => "Crush Girl")

  override("PokeAccess::Locator", :own_name) { |_mod, original, args| naming.own_name(original.call, args[0]) }

  override("PokeAccess::Locator", :sheet_name) do |mod, original, args|
    mod.text_speaker(args[0]) || naming.look(args[1].to_s) || original.call
  end
  override("PokeAccess::Locator", :stranger_name) { |_mod, original, args| naming.look(args[0].to_s) || original.call }

  event_category(:objects) { |ev| naming::THINGS.include?(ev.character_name.to_s) }
  event_hidden { |ev| naming.unseen?(ev) }

  name_event(:nmr_look_museum, :sprite => "NPC_Museum")
  name_event(:nmr_sparkle, :sprite => "Sparkle-large--ccoa")
  name_event(lambda { |_ev| PokeAccess::Data.item_name(:MOONSTONEWING) }, :sprite => "Moonstone")
  name_event(lambda { |_ev| PokeAccess::Data.item_name(:LUNARWING) }, :sprite => "LUNARWING")
  name_event(:nmr_rivals_mom, :map => 4, :event => 4)
  name_event(lambda { |_ev| PokeAccess::Data.item_name(:POKEBALL) }, :map => 5, :event => [7, 8, 10])
  name_event(lambda { |ev| PokeAccess::Locator.text_speaker(ev) }, :map => 6, :event => [4, 5])
  name_event("Trainers' School", :map => 10, :event => 7)
  name_event(:loc_sign_locked, :map => 35, :event => 5)
  name_event(:loc_sign_locked, :map => 66, :event => [2, 4, 6, 7, 8, 9])
  name_event(:loc_look_girl, :map => 66, :event => 33, :when => lambda { !$game_switches[120] })
  name_event(:loc_healing_zone, :map => 95, :event => [4, 5])
  name_event(:nmr_lottery_clerk, :map => 98, :event => 17)
  name_event("Mr. Game", :map => 98, :event => 18)
  name_event(:ap_ev_elevator_panel, :map => 131, :event => 1)
end
