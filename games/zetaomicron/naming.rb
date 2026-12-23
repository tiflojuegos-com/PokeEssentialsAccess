# Zeta's and Omicron's events where the editor's own name misleads: copied events still named for the Pokemon or the
# trainer they were copied from, Team Olympus's members under the names Team Asgard had, the professor and the rival
# under a generic word, editor shorthand and notes on where someone stands.
module PokeAccess
  module ZetaomicronNaming
    # A single trainer battle with its class constant and the trainer's name written in the call; a double battle,
    # which names two, is left out.
    NAMED_BATTLE = /\bpb(?!Double)\w*TrainerBattle\w*\s*\(\s*PBTrainers::([A-Z]\w*)\s*,\s*"([^"\\]+)"/
    # Editor names the game copied onto other trainers, Delta, Gym and Elite Four leaders, whom their battles name.
    COPIED = %w[bruce miranda champion]
    # The characters the game names in its battles and dialogue whom the editor calls by Team Asgard's old names or a
    # generic word, by sheet: the label (nil for the class the sheet's wearers fight as) and the editor names (lower
    # case, a position note left out) it replaces.
    CHARACTERS = {
      "trchar075" => [nil, %w[thor]],
      "trchar076" => [:zo_zeus, %w[odin]],
      "bawse" => [:zo_maxie, %w[maxie ev001]],
      "600_REAL" => [:loc_person, ["\\"]],
      "trchar026" => [nil, %w[snubbull]],
      "trchar004" => [:zo_jake, ["rival", "jake", "exit north"]],
      "trchar148" => [:zo_apollo, %w[thor]],
      "trchar149" => [:zo_artemis, %w[thor loki]],
      "trchar074" => [:zo_athena, %w[thor freyja frejya]],
      "trchar024" => [:zo_professor_oak, %w[oak]],
      "phone001" => [:zo_professor_oak, %w[professor oak]]
    }
    # Single events the editor named with a word of its own, by map and editor name (lower case): what a sighted
    # player sees there. Zeta's Meteor Landing (map 251, which Omicron's route leaves for its Volcano Core) still calls
    # Zeus by his old name, Odin, in its battle and its lines.
    PLACES = {
      [251, "odin"] => :zo_odin,
      [76, "startingflower"] => :zo_flower,
      [105, "hauntedtv"] => :loc_sign_tv,
      [215, "kabuto"] => :loc_sign,
      [173, "turk"] => :zo_turkana_stone,
      [219, "little id"] => :zo_little_girl,
      [214, "press_door"] => :loc_sign_locked,
      [93, "interviewer"] => :own
    }
    # A copy number the editor left after the name of a machine or a door that is one of many alike.
    COPY_NUMBER = /\A((?:slot|vending)[\s_]machine|house[\s_]doors?)[\s_]+\d+\z/i
    # Team Olympus's sheets, whose numbers name other trainer types than the ones their wearers fight as.
    SHEET_CLASSES = { "trchar074" => "TEAMASGARD_F", "trchar075" => "TEAMASGARD_M", "trchar148" => "TEAMASGARD_F",
                      "trchar149" => "TEAMASGARD_F" }
    # An editor's name that only says what the event does for the mapper ("Warp NPC", "Duel NPC"): who stands there is
    # said by the sheet (sheet_person).
    ROLE_NOTE = /\A(?:warp|duel|time-dependent|choices|text[\s_]formatting)[\s_]+npc\z/i
    # An editor's note after a name on where its event stands or what it is for the mapper.
    POSITION_NOTE = /\A(.+?)[\s_-]+(?:left|right|top|bottom|middle|outside|important|npc)\z/i
    # Editor shorthand that names no one: single letters (N, the character, aside), rows of grunts, abbreviations and
    # jokes.
    LABELS = /\A(?:[a-mo-z]|le|hi|move|talker|introduce|yoloswag|other[\s_]swaggie|baser[\s_]*\d*|misc[\s_-](?:guy|grunt)|
               gruntup|intro[\s_]event|main|[cm]grunt|grunt-shedinja|\d+r?o?w|rocketrow\d*|poke[\s_]*\d*|asgard[\s_]agent(?:[\s_]important)?)\z/ix
    # A Shadow Pokemon's sheet, the species after its mark: "shadowlugia".
    SHADOW_SHEET = /\Ashadow([a-z]+)\z/i
    # The Poke Ball sheet, and a name for one that says which ball it is ("Grass ball", a starter's).
    BALL_SHEET = "Object ball"
    BALL_NAME = /\A\S+ ball\z/i

    # The name for an event that leads nowhere and no puzzle names: a single event by its place (PLACES); on a sheet,
    # the species its Pokemon sheet shows, the trainer its battle fights (battle_name), a character the game names
    # (CHARACTERS) or what a Poke Ball holds (ball_name); else its editor name less a position note or a copy number;
    # nil leaves it to core.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if locator.transfer_event?(ev) || PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      own = locator.own_name(ev)
      place = place(ev)
      return place == :own ? locator.said_name(own) : PokeAccess::I18n.t(place) if place
      note = POSITION_NOTE.match(own) || COPY_NUMBER.match(own)
      key = note ? note[1] : own
      unless sheet.empty?
        species = locator.sprite_species(sheet) || (sheet =~ SHADOW_SHEET && locator.sprite_species_named($1.upcase))
        return species if species
        fought = battle_name(ev)
        return fought if fought
        return sheet_person(sheet) if own =~ ROLE_NOTE
        known = CHARACTERS[sheet]
        if known && known[1].include?(key.tr("_", " ").strip.downcase)
          return known[0] ? PokeAccess::I18n.t(known[0]) : locator.sprite_trainer_class(sheet)
        end
        return ball_name(ev, own) if sheet == BALL_SHEET
      end
      note && !locator.placeholder_name?(key) ? locator.said_name(key) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Who a sheet shows: the class a trainer sheet fights as, what a townsperson's sheet draws (stock_crowd), else a
    # person.
    def self.sheet_person(sheet)
      loc = PokeAccess::Locator
      loc.sprite_trainer_class(sheet) || loc.declared_words(sheet) || PokeAccess::I18n.t(:loc_person)
    end

    # The PLACES entry of an event on the map shown, or nil.
    def self.place(ev)
      PLACES[[($game_map.map_id rescue nil), PokeAccess::Locator.own_name(ev).downcase]]
    end

    # "<class> <name>" for the trainer an event fights, as the battle introduces them: the first battle its live page
    # calls, else the one battle among its pages, beaten once its page is the one the battle leaves. A trainer named for
    # its sight ("Trainer(3)") is left to core; else only where the editor name says nothing, is one the game copied
    # (COPIED) or the name of one of its battles' trainers, or the sheet is the class the battle fights as, so someone
    # who calls another to fight keeps their own name.
    def self.battle_name(ev)
      locator = PokeAccess::Locator
      own = locator.own_name(ev)
      return nil if locator.trainer_named?(own)
      live, all = locator.verdict(ev, :zo_named_battles) { [named_battles(ev, true), named_battles(ev)] }
      chosen = live[0] || (all.length == 1 ? all[0] : nil)
      return nil unless chosen
      klass = locator.trainer_class_name(chosen[0]).to_s
      fits = locator.placeholder_name?(own) || COPIED.include?(own.downcase) ||
             all.any? { |battle| battle[1].downcase == own.downcase } ||
             (!klass.empty? && locator.sprite_trainer_class(ev.character_name.to_s) == klass)
      return nil unless fits
      full = klass.empty? ? chosen[1] : "#{klass} #{chosen[1]}"
      locator.trainer_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => full) : full
    end

    # The distinct [class constant, trainer name] pairs of the single trainer battles an event's pages call, in order;
    # with live, its live page's alone.
    def self.named_battles(ev, live = false)
      locator = PokeAccess::Locator
      found = []
      lists = live ? [PokeAccess.ivar(ev, :@list)].select { |l| l.is_a?(Array) } : locator.event_command_lists(ev)
      lists.each do |list|
        locator.script_calls(list).each { |s| found.concat(s.scan(NAMED_BATTLE)) }
      end
      found.uniq
    end

    # What a Poke Ball named for something else is: the one item its live page hands over, else an object; a name
    # that says which ball it is stays.
    def self.ball_name(ev, own)
      locator = PokeAccess::Locator
      return nil if locator.placeholder_name?(own) || own =~ BALL_NAME
      list = PokeAccess.ivar(ev, :@list)
      picks = list.is_a?(Array) ? locator.script_calls(list).select { |s| s =~ PokeAccess::Locator::PICKUP_ID_RE } : []
      item = picks.length == 1 ? locator.item_name(ev) : nil
      item ? PokeAccess::I18n.t(:loc_object_named, :name => item) : PokeAccess::I18n.t(:loc_object)
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  stock_crowd
  sheet_names("NPC 01" => :zo_guard)
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s.strip =~ PokeAccess::ZetaomicronNaming::LABELS ? true : original.call
  end
  override("PokeAccess::Locator", :sprite_trainer_class) do |locator, original, args|
    type = PokeAccess::ZetaomicronNaming::SHEET_CLASSES[args[0].to_s]
    type ? locator.trainer_class_name(type) : original.call
  end
  event_name { |ev| PokeAccess::ZetaomicronNaming.event_name(ev) }
  # The nurse's sheet on one the mapper did not name, outside the Pokemon Centres.
  unnamed = lambda { |ev| PokeAccess::Locator.placeholder_name?(PokeAccess::Locator.own_name(ev)) }
  name_event(:loc_healing_attendant, :sprite => "NPC 16", :when => unnamed)
  event_category(:objects) { |ev| %w[e4wall elevatorwall].include?(ev.character_name.to_s) }
  event_category(:people) { |ev| PokeAccess::ZetaomicronNaming.place(ev) == :own }
end
