# The names of Fire Ash's and Platinum Dawn's events where the editor's own mislead: words that name nobody ("Pokemon",
# "Item"), a Pokemon called by another's name or by its trainers', a trainer class where a character stands, notes left
# after a name, and the scenery filed among the people.
module PokeAccess
  module FireAshNaming
    # Editor words that stand in for a name, once their note is gone.
    FILLER = Regexp.new('\A(?:(?:gift |starter |encou?n?ter )?pok.{1,2}mon(?: ball)?|starter ball|items?|gift egg|mart|shop|' \
                        'block|release|reward|event|controlling event|day care|exotic tip|enemy trainer|' \
                        'text formatting npc|unlock|evil|future|np4|chefmart|admin|(?:old|good|super) rod|coin case|' \
                        'trader?|fossil reviver)\z',
                        Regexp::IGNORECASE)
    # What the editor notes after a name: how a gift or a trade is written, which side or copy of a thing an event is.
    NOTE = /\s*-\s*(?:basic|advanced|\d+)\z|\s+(?:left|right|top|bottom|middle|fix)\z/i
    # A stadium's officers, told apart in the editor alone.
    COP = /\A(?:doubles|top \d+|elim\.) cop\z/i
    # Someone who heals, or the spot that does, where the page heals; a letter tells the copies apart.
    HEAL = /\Aheal(?:ing)?\s*[a-z]?\z/i
    # A role the editor writes for someone the game names in their own line.
    ROLE = /\Aprofessor\z/i
    # What speaks in a line that is not the one standing there.
    DEVICE = /\Arotom |\Aa word /i
    # The editor's word for a thing or a place, worn by someone who stands there on one of the event's pages.
    PLACE = /\A(?:sign|gate)\z/i
    # The sheets of a gift lying on the floor, which keep the editor's word.
    EGG_SHEET = "Object egg"
    # An item ball's sheet: a name on it that speaks of no ball is of the Pokemon or the person its event was copied from,
    # or of the Pokemon hiding as one.
    BALL_SHEET = "Object ball"
    # A Pokemon's own nicknames and a disguise its lines explain, which stay on its sheet.
    NICKNAMES = %w[snowy sandy nebby bill]
    # A regional form's word before its species, which its sheet draws.
    REGIONAL = /\A(?:Alolan|Galarian|Hisuian)\s+/i
    # Someone who sells, by the editor's word.
    SELLER = /\A(?:vendor|mart)\z/i
    # A shiny Pokemon's sheet.
    SHINY = /[\s_]shiny\z/i
    # The numbered sheets of Pokemon: the species of each frame of the top row, or the one all four draw.
    SHEET_POKEMON = {
      "Pokemon 01" => [:PIKACHU, :MEOWTH, :POLIWRATH, :VOLTORB],
      "Pokemon 03" => [:CLEFAIRY, :JIGGLYPUFF, :WIGGLYTUFF, :CHANSEY],
      "Pokemon 05" => [:PSYDUCK, :SEEL, :SLOWPOKE, :SLOWBRO],
      "Pokemon 06" => [:MACHOP, nil, :CUBONE, :DODUO],
      "Pokemon 11" => [:SNORLAX, nil, :LUGIA, :HOOH],
      "Pokemon 12" => [:DEOXYS, :DEOXYS, :DEOXYS, :WINGULL],
      "Pokemon 20" => :SQUIRTLE,
      "Pokemon 21" => :BLASTOISE,
      "Pokemon 22" => :WARTORTLE,
      "Pokemon 24" => [:RALTS, :SHELLDER, :SUDOWOODO, nil],
      "Pokemon 28" => [:ALAKAZAM, :ALAKAZAM, :AMPHAROS, :UMBREON],
      "Pokemon 31" => :BULBASAUR,
      "Pokemon 32" => :WOBBUFFET,
      "Pokemon 33" => :JYNX,
      "Pokemon 38" => [nil, :BEAUTIFLY, :DUSTOX, :CHIMCHAR],
      "Pokemon 39" => [:ALTARIA, :SKARMORY, :XATU, :KROKOROK],
      "Pokemon 52" => [:ELECTABUZZ, :URSARING, :HONCHKROW, :ELECTIVIRE],
      "Pokemon 83" => [:MEOWSTIC, :MEOWSTIC, nil, :LUCARIO],
      "Pokemon 88" => [:YVELTAL, nil, :HEATRAN, :SHAYMIN],
      "Pokemon 106" => :MRMIME,
      "Pokemon 109" => [nil, :NIHILEGO, :SOLGALEO, :BUZZWOLE]
    }
    # A trainer class of one character: its constant ends in their name, N's in the letter alone.
    CHARACTER = /_([A-Z][a-z]\w*?|N)\d*\z/
    # A character's own sheet, told by the family of trainer classes it belongs to.
    CHARACTER_SHEET = /\A(?:SECRET|SYGNA|ANNI|ARC|NC|DOJO|LEADER)_(?:[A-Z][a-z]|N(?:_|\z))/
    # A numbered sheet and its other clothes ("trchar059_1"); sheet 0 is the player's.
    NUMBERED = /\Atrchar0*([1-9]\d*)(?:_\d+)?\z/
    SWAPPED = { 77 => 78, 78 => 77 }
    # The characters whose class names a family or a mask: Team Rocket's pair and the Masked Royal.
    CLASS_PEOPLE = { "TEAMROCKET1" => :fac_jessie, "TEAMROCKET2" => :fac_james, "MASKEDROYAL" => :fac_masked_royal }
    # What the numbered sheets of the townsfolk ("NPC 04") show where they are not Essentials' own or are worn as
    # something else (Locator::STOCK_CROWD), by the key of the word for it, or of their name for a sheet of one character.
    LOOKS = { 14 => nil, 19 => :loc_shopkeeper, 29 => :loc_look_man, 32 => :fac_steven, 53 => :fac_chloe,
              55 => :fac_hitsukid, 58 => :loc_look_girl, 61 => :fac_dj_mary, 63 => :loc_look_girl,
              65 => :fac_eusine, 76 => :fac_hop }
    # The sheets of things filed among the people, and of walls that do nothing.
    MACHINE_SHEET = "VEND"
    WALL_SHEETS = %w[e4wall elevatorwall]
    # What runs unseen under the editor's own word, and by [map, event] what the page leaves without a picture: a
    # Kecleon gone unseen.
    UNSEEN = /\A(?:controlling event|event|zephyr badge fix)\z/i
    UNSEEN_PLACES = { [515, 27] => true }

    # An editor name as said, less its note: a Pokemon's sheet's by its species (pokemon_name); empty for one that names
    # nobody (FILLER), but a gift lying on the floor, for a healer's on someone who heals nobody, or that a character's
    # own sheet belies; a trainer's mark stays.
    def self.own_name(name, ev)
      return name if PokeAccess::Locator.trainer_named?(name)
      sheet = ev.character_name.to_s
      n = name.sub(NOTE, "")
      species = sheet.empty? ? nil : species_of(sheet, column(ev))
      return pokemon_name(n, species, sheet, ev) if species
      return "Cop" if n =~ COP
      return "Vending Machine" if n =~ /\Avending mach\z/i
      return "" if (n =~ PLACE && !sheet.empty?) || (sheet == BALL_SHEET && n !~ /ball/i)
      return "" if n =~ FILLER && !(n =~ /egg/i && sheet == EGG_SHEET)
      return "" if n =~ HEAL && !PokeAccess::HealingFloors.may_heal?(PokeAccess.ivar(ev, :@list))
      belied?(n, sheet) ? "" : n
    rescue StandardError => e
      PokeAccess.swallowed(e)
      name
    end

    # A Pokemon's name: its nickname (NICKNAMES) or its species as a regional form's (REGIONAL), else its species, with the
    # shiny word where its sheet is the shiny one and the shopkeeper's where it sells.
    def self.pokemon_name(name, species, sheet, ev)
      regional = name =~ REGIONAL && $'.casecmp(species) == 0
      said = regional || NICKNAMES.include?(name.downcase) ? name : species
      said = "#{said}, #{PokeAccess::Party.shiny_word(nil)}" if sheet =~ SHINY
      said = "#{said}, #{PokeAccess::I18n.t(:loc_shopkeeper)}" if name =~ SELLER && PokeAccess::Locator.shop_event?(ev)
      said
    end

    # The frame of its sheet's row an event's live page shows.
    def self.column(ev)
      page = PokeAccess.ivar(ev, :@page)
      page ? page.graphic.pattern.to_i : 0
    end

    # The species a Pokemon's sheet draws, or nil for anyone else's: by its frame where the sheet holds four
    # (SHEET_POKEMON), else by the constant it is named after. Kept per sheet and frame.
    # param column the frame the event's page shows
    def self.species_of(sheet, column)
      @species ||= {}
      key = [sheet, column]
      @species[key] = find_species(sheet, column) unless @species.key?(key)
      @species[key]
    end

    # The uncached species_of.
    def self.find_species(sheet, column)
      loc = PokeAccess::Locator
      listed = SHEET_POKEMON[sheet]
      bare = sheet.sub(SHINY, "")
      ids = listed ? [listed.is_a?(Array) ? listed[column] : listed] : [bare, bare.upcase]
      listed ||= loc.sprite_species_named(bare)
      return listed if listed.is_a?(String)
      id = ids.compact.find { |i| loc.species_key(i) }
      id ? PokeAccess::Data.species_name(id.to_sym) : nil
    end

    # Whether a character's own sheet shows someone else than the editor name says; a sheet named after them gives their
    # name in full, so there the editor's holds only when it says more ("Luc-ker").
    def self.belied?(name, sheet)
      person = name.empty? || sheet.empty? ? nil : sheet_character(sheet)
      return false unless person
      own = sheet =~ CHARACTER_SHEET ? true : false
      same = plain(name) == plain(person)
      return false if same ? !own : names?(name, person)
      own || !plain(person).include?(plain(name))
    end

    # Whether an editor name says a person's among its words: "Luc-ker" says Luc, "Mayhem2" neither May nor N.
    def self.names?(name, person)
      name =~ /(?:\A|[^A-Za-z])#{Regexp.escape(person)}(?![A-Za-z])/i ? true : false
    end

    # A name by its letters alone, so "Mr Mime" is "Mr. Mime".
    def self.plain(name)
      name.to_s.downcase.gsub(/[^a-z0-9]/, "")
    end

    # The trainer type number a numbered sheet shows: the sheet's own, but for the two Orange Islands leaders drawn on
    # each other's (77 is Rudy, 78 Danny).
    def self.sheet_type(number); SWAPPED.fetch(number, number); end

    # What a trainer class is called: the character it belongs to (CLASS_PEOPLE, CHARACTER), or nil for a class of many.
    # param id the class's constant, or its number
    def self.character_name(id)
      key = id.is_a?(Integer) ? type_key(id) : id.to_s
      return nil if key.nil?
      known = CLASS_PEOPLE[key]
      return PokeAccess::I18n.t(known) if known
      name = key[CHARACTER, 1]
      name ? PokeAccess::Locator.said_name(name.gsub(/([a-z])and([A-Z])/, '\1 and \2')) : nil
    end

    # The constant of a trainer class by its number, or nil.
    def self.type_key(number)
      type = GameData::TrainerType.try_get(number)
      type ? type.id.to_s : nil
    end

    # The character a sheet shows, by its trainer type (sheet_type) where it is numbered and by its name where it is
    # theirs alone; nil for a class of many and for a sheet the game lacks, which shows no one.
    def self.sheet_character(sheet)
      return nil unless PokeAccess::Locator.sheet_file?(sheet)
      number = sheet[NUMBERED, 1]
      return character_name(sheet_type(number.to_i)) if number
      sheet =~ CHARACTER_SHEET ? character_name(sheet) : nil
    end

    # Who a sheet shows: its character, else a numbered one's trainer class; nil for any other.
    def self.sheet_person(sheet)
      number = sheet[NUMBERED, 1]
      sheet_character(sheet) || (number && PokeAccess::Locator.trainer_class_name(sheet_type(number.to_i)))
    end

    # Whether an event is scenery that does nothing, or draws nothing and says so (UNSEEN, UNSEEN_PLACES).
    def self.unseen?(ev)
      sheet = ev.character_name.to_s
      return true if WALL_SHEETS.include?(sheet)
      return false unless sheet.empty? && ev.tile_id.to_i <= 0 && !PokeAccess::Locator.transfer_event?(ev)
      ev.name.to_s =~ UNSEEN || UNSEEN_PLACES.key?([$game_map.map_id, ev.id]) ? true : false
    end

    # Who stands under no name of their own, a role or the word "Heal": the one their own line names (own_line_name), else
    # for "Heal" the attendant, or the spot where nobody stands; nil for anyone else.
    def self.unnamed_person(ev)
      own = PokeAccess::Locator.own_name(ev)
      heals = own =~ HEAL
      return PokeAccess::I18n.t(:loc_healing_zone) if heals && ev.character_name.to_s.empty?
      named = heals || own =~ ROLE || PokeAccess::Locator.placeholder_name?(own) ? own_line_name(ev) : nil
      named || (heals ? PokeAccess::I18n.t(:loc_healing_attendant) : nil)
    end

    # The speaker the live page of someone on a person's sheet names first, or nil: not a device's, nor on a character's
    # own sheet, which says who it is.
    def self.own_line_name(ev)
      loc = PokeAccess::Locator
      sheet = ev.character_name.to_s
      return nil if sheet.empty? || sheet !~ loc::CHARACTER_SHEET_RE || sheet_character(sheet) || PokeAccess::Puzzles.piece_name(ev)
      name = loc.text_speaker(ev)
      name =~ DEVICE ? nil : name
    end

    # The word for what a townsfolk's sheet shows (LOOKS, else Essentials' own), or nil for another sheet.
    def self.look(sheet)
      number = sheet[/\ANPC 0*(\d+)\z/, 1].to_i
      key = LOOKS.key?(number) ? LOOKS[number] : PokeAccess::Locator::STOCK_CROWD[number]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # An egg on the floor with no name of its own, or nil for anything else.
    def self.egg_name(ev)
      return nil unless ev.character_name.to_s == EGG_SHEET
      PokeAccess::Locator.placeholder_name?(PokeAccess::Locator.own_name(ev)) ? PokeAccess::I18n.t(:pty_egg) : nil
    end
  end
end

PokeAccess::Game.define("fireash_common") do
  [/\ATrainer\d*\)\z/i, /\ADouble trainer [MF]\z/i, /\ALeague Battle\z/i].each do |mark|
    PokeAccess::Locator.register_trainer_name(mark)
  end

  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::FireAshNaming.own_name(original.call, args[0])
  end

  override("PokeAccess::Locator", :trainer_class_name) do |_mod, original, args|
    PokeAccess::FireAshNaming.character_name(args[0]) || original.call
  end

  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    sheet = args[0].to_s
    named = PokeAccess::FireAshNaming.sheet_person(sheet)
    named || (sheet =~ PokeAccess::FireAshNaming::NUMBERED ? nil : original.call)
  end

  override("PokeAccess::Locator", :sheet_name) do |_mod, original, args|
    said = original.call
    said == PokeAccess::I18n.t(:loc_person) ? PokeAccess::FireAshNaming.look(args[1].to_s) || said : said
  end

  event_name { |ev| PokeAccess::FireAshNaming.unnamed_person(ev) || PokeAccess::FireAshNaming.egg_name(ev) }
  event_category(:objects) { |ev| ev.character_name.to_s == PokeAccess::FireAshNaming::MACHINE_SHEET }
  event_hidden { |ev| PokeAccess::FireAshNaming.unseen?(ev) }

  name_event(lambda { |ev| PokeAccess::Locator.text_speaker(ev) }, :map => 95, :event => [4, 6, 7], :sprite => "trchar007")
  name_event(:loc_person, :map => 557, :event => 2, :sprite => "NPC 16", :editor => "League")
  name_event(lambda { |_ev| PokeAccess::Locator.trainer_class_name(7) }, :map => 430, :event => 14, :sprite => "trchar007")
  name_event(:loc_hidden_item, :map => 412, :event => 17, :sprite => "", :category => :extras)
end
