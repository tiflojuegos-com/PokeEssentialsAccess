# What Golden Crown's maps are named by: a Pokemon by the species its sheet draws, a character by the name their battle or
# their own line gives, the nectar and honey trees, berry plots and signs drawn on the map as what they are, the item balls
# beside a false one alike, and nothing for the editor's notes and the unseen edges of the sea.
module PokeAccess
  module GoldenCrownNaming
    # What the editor notes after a name: how a gift or a trade is written, how far someone sees.
    NOTE = /\s+-\s+(?:basic|advanced)\z|\(\d+\)\z/i
    # Four meteors the editor named alike, each of which gives Deoxys another form.
    METEOR = /\Adefense meteor\z/i
    # Editor words that name nobody: what an event was copied from, or what it is about to give.
    FILLER = /\A(?:npc|professor|rotom basic|dex access|coin case giver|controlling event)\z/i
    # The editor's word for the trees that take nectar or honey, and what the second kind asks the bag for.
    BAIT_TREE = /\Ahoentree\z/i
    HONEY = /:HONEY\b/
    # The only line of the unseen edges of the sea, which send the player back.
    SEA_EDGE = /\A(?:too far away!?|too deep)\z/i
    # A fight with a wild Pokemon that stands on the map.
    WILD_FIGHT = /WildBattle|EliteBattle\.bossBattle/
    # Someone who says who they are: "I am prof. Birch and", "My name is Thaddeus,".
    INTRODUCTION = /\b(?:[Mm]y\ name(?:'s|\ is)|I\ am|I'm)\ (?!Mr\b)
                    ((?:prof(?:es+or)?\.?\ )?[A-Z][a-z]+(?:\ [A-Z][a-z]+)*)(?=[,.!?]|\ and\ |\s*\z)/x
    # A trainer class of one character: its constant opens like this, or is one of these.
    LEADER_CLASS = /\ALEADER_/
    NAMED_CLASSES = %w[TRAINER N GRANDDUCHESS RIVAL2]
    # A class whose sheet and battles are all another class's character: Gary's first one, which keeps the stock Blue too.
    SAME_CHARACTER = { "RIVAL1" => "RIVAL2" }
    # Team Rocket's pair share these sheets: Jessie on the first two frames of the rows that face down and left, James on
    # the rest. Their classes give their names.
    ROCKET_SHEET = /\Atrchar0(?:7[345]|79|80)\z/
    JESSIE = :ROCKETTRAINER_Jessie
    JAMES = :ROCKETTRAINER_James
    # The professors, by the sheet each wears on every map; their own lines name them on their first page alone.
    PROFESSORS = { "NPC 30" => "Prof. Elm", "NPC 32" => "Prof. Birch", "NPC 33" => "Prof. Rowan",
                   "NPC 35" => "Prof. Sycamore", "BW098" => "Prof. Juniper" }
    # What the game's own sheets of townsfolk show, by the word for it; a sheet that leaves it in doubt is not listed.
    LOOK_SHEETS = {
      :loc_look_little_boy => %w[BW001],
      :loc_look_little_girl => %w[BW002 BW009],
      :loc_look_boy => %w[BW003 BW004 BW005 BW006 BW023],
      :loc_look_girl => %w[BW008 BW010 BW014 BW015 BW024 BW028 BW040],
      :loc_look_man => %w[BW011 BW013 BW017 BW018 BW025 BW035 BW037 BW039 BW041 BW045 BW048 BW049 BW051 BW052 BW054 BW056
                          BW057 BW070 BW074 BW076 BW102],
      :loc_look_woman => %w[BW016 BW019 BW020 BW030 BW036 BW042 BW044 BW046 BW053 BW058 BW072 BW073 BW075
                            BW077],
      :loc_look_old_man => %w[BW021 BW094],
      :loc_look_old_woman => %w[BW022 BW038],
      :loc_look_officer => %w[BW064 BW065],
      :loc_look_guard => %w[BW061],
      :loc_look_cook => %w[BW059],
      :loc_look_captain => %w[BW100]
    }
    # A sheet to the key of its word: Essentials' own (Locator::STOCK_CROWD) and the game's (LOOK_SHEETS).
    LOOKS = {}
    PokeAccess::Locator::STOCK_CROWD.each { |number, key| LOOKS["NPC %02d" % number] = key }
    LOOK_SHEETS.each { |key, sheets| sheets.each { |sheet| LOOKS[sheet] = key } }
    # The sheets of a lab coat, a scientist's, by the game's own word.
    LAB_COATS = %w[BW066 BW067]

    # An editor name as said: on a Pokemon's sheet its species, unless the name says it already ("Raticate Totem"); the
    # bait trees by what they take and the meteors as what they are; less NOTE, and empty for one that names
    # nobody (FILLER).
    def self.own_name(name, ev)
      return name if PokeAccess::Locator.trainer_named?(name)
      return PokeAccess::I18n.t(honey_tree?(ev) ? :perseida_honey_tree : :gcr_nectar_tree) if name =~ BAIT_TREE
      return PokeAccess::I18n.t(:rbe_meteor) if name =~ METEOR
      species = drawn_species(ev)
      return plain(name).include?(plain(species)) ? name : species if species
      n = name.sub(NOTE, "")
      n =~ FILLER ? "" : n
    end

    # Whether a bait tree asks for honey, by any of its pages.
    def self.honey_tree?(ev)
      loc = PokeAccess::Locator
      loc.verdict(ev, :gcr_honey) { loc.script_call_find(ev) { |s| s =~ HONEY } ? true : false }
    end

    # The species an event's sheet draws, or nil.
    def self.drawn_species(ev)
      sheet = ev.character_name.to_s
      return nil if sheet.empty?
      PokeAccess::Locator.sprite_species(sheet) || PokeAccess::Locator.sprite_species_named(sheet)
    end

    # A name by its letters alone, so "VikavoltTotem" holds "Vikavolt".
    def self.plain(name)
      PokeAccess::Util.utf8(name).downcase.gsub(/[^a-z0-9]/, "")
    end

    # The character a trainer class belongs to, by the one name all its trainers fight under, or nil for a class of many:
    # a leader's, one of NAMED_CLASSES, or a constant that holds that name (ILIMA, DUKEGRANT).
    # param id the class's constant, or its number
    def self.character_of(id)
      type = GameData::TrainerType.try_get(id.is_a?(Integer) ? id : id.to_s.to_sym)
      key = type ? type.id.to_s : nil
      key = SAME_CHARACTER[key] || key
      name = key ? class_people[key] : nil
      return nil unless name
      key =~ LEADER_CLASS || NAMED_CLASSES.include?(key) || plain(key).include?(plain(name)) ? name : nil
    end

    # By trainer class, the name its trainers fight under where they all bear the same one. Read once.
    def self.class_people
      return @class_people if @class_people
      names = Hash.new { |h, k| h[k] = [] }
      GameData::Trainer.each { |t| names[t.trainer_type.to_s].push(t.real_name.to_s) }
      @class_people = {}
      names.each { |key, list| @class_people[key] = list[0] if list.uniq.length == 1 }
      @class_people
    end

    # Which of Team Rocket's pair an event's page draws (ROCKET_SHEET), or nil for any other sheet.
    def self.rocket(ev)
      return nil unless ev.character_name.to_s =~ ROCKET_SHEET
      graphic = PokeAccess.ivar(ev, :@page).graphic
      jessie = [2, 4].include?(graphic.direction.to_i) && graphic.pattern.to_i < 2
      character_of(jessie ? JESSIE : JAMES)
    end

    # The character an event is (find_person), kept while its page lasts.
    def self.person(ev)
      PokeAccess::Locator.verdict(ev, :gcr_person) { find_person(ev) }
    end

    # The uncached person: someone else on a fighter's event (stand_in), else Team Rocket's pair by their frame, else the
    # one its battle is fought as, else a professor by the sheet, else, with no name of its own, the one its lines name;
    # nil for anyone else and for a trainer named for its sight, whom core calls by the battle.
    def self.find_person(ev)
      return nil if ev.character_name.to_s.empty?
      other = stand_in(ev)
      return other if other
      loc = PokeAccess::Locator
      return nil if loc.trainer_named?(loc.own_name(ev)) || drawn_species(ev)
      known = rocket(ev) || fought_as(ev) || PROFESSORS[ev.character_name.to_s]
      known || (unnamed?(ev) ? loc.text_speaker(ev) || introduced(ev) : nil)
    end

    # Who a fighter's event shows on a page where it does not fight and wears a sheet none of its battles is fought in:
    # a Pokemon by its species, someone of the town by their own line or their sheet (LOOKS); nil for any other sheet,
    # which is the fighter's own in other clothes, and for an event that fights no trainer.
    def self.stand_in(ev)
      sheet = ev.character_name.to_s
      shown = drawn_species(ev) || look(sheet)
      return nil unless shown
      loc = PokeAccess::Locator
      fights = (PokeAccess.ivar(ev, :@event).pages rescue []).select do |pg|
        loc.script_call_find(ev, [pg.list]) { |s| s =~ loc::BATTLE_CALL_RE }
      end
      return nil if fights.empty? || fights.any? { |pg| pg.graphic.character_name.to_s == sheet }
      drawn_species(ev) ? shown : loc.text_speaker(ev) || introduced(ev) || shown
    end

    # The character an event's battle is fought as, or nil.
    def self.fought_as(ev)
      loc = PokeAccess::Locator
      loc.script_call_find(ev, loc.battle_lists(ev)) { |s| s =~ loc::BATTLE_CALL_RE ? character_of($1) : nil }
    end

    # Whether the editor left an event with no name.
    def self.unnamed?(ev)
      own = PokeAccess::Locator.own_name(ev)
      own =~ /\Asize\(/i || PokeAccess::Locator.placeholder_name?(own) ? true : false
    end

    # The name someone gives as theirs in their live page's text, as they write it, or nil.
    def self.introduced(ev)
      loc = PokeAccess::Locator
      name = loc.live_text(ev).gsub(loc::TEXT_CODE_RE, " ")[INTRODUCTION, 1]
      name ? name.sub(/\A./) { |c| c.upcase } : nil
    end

    # The word for what a townsfolk's sheet shows (LOOKS, LAB_COATS), or nil for another sheet.
    def self.look(sheet)
      return PokeAccess::Locator.trainer_class_name(:SCIENTIST) if LAB_COATS.include?(sheet)
      LOOKS.key?(sheet) ? PokeAccess::I18n.t(LOOKS[sheet]) : nil
    end

    # Someone with no name and no word on their sheet: the class they fight as on their live page, as the challengers of
    # the World Coronation do, else what the sheet shows (look); nil for neither.
    def self.stranger(ev)
      loc = PokeAccess::Locator
      list = PokeAccess.ivar(ev, :@list) || []
      fought = loc.script_call_find(ev, [list]) { |s| s =~ loc::BATTLE_CALL_RE ? loc.trainer_class_name($1) : nil }
      fought || look(ev.character_name.to_s)
    end

    # What a tile of the map with an event over it is: ground to plant berries in, where no plant is ever drawn (the
    # game gives a plant's sprite to the events called BerryPlant alone), or nil.
    def self.plot(ev)
      return nil unless ev.character_name.to_s.empty? && unnamed?(ev)
      list = PokeAccess.ivar(ev, :@list) || []
      found = PokeAccess::Locator.script_call_find(ev, [list]) { |s| s =~ /\bpbBerryPlant\b/ }
      found ? PokeAccess::I18n.t(:loc_berry_patch) : nil
    end

    # Whether an event is one of the unseen edges of the sea (SEA_EDGE).
    def self.sea_edge?(ev)
      ev.character_name.to_s.empty? && PokeAccess::Locator.live_text(ev).strip =~ SEA_EDGE ? true : false
    end

    # Whether an event is a wild Pokemon that stands on the map.
    def self.wild?(ev)
      return false unless drawn_species(ev)
      PokeAccess::Locator.script_call_find(ev) { |s| s =~ WILD_FIGHT } ? true : false
    end
  end
end

PokeAccess::Game.define("goldencrown") do
  naming = PokeAccess::GoldenCrownNaming

  override("PokeAccess::Locator", :own_name) { |_mod, original, args| naming.own_name(original.call, args[0]) }

  override("PokeAccess::Locator", :trainer_class_name) do |_mod, original, args|
    naming.character_of(args[0]) || original.call
  end

  override("PokeAccess::Locator", :battle_class) { |_mod, original, args| naming.rocket(args[0]) || original.call }

  override("PokeAccess::Locator", :sheet_name) do |_mod, original, args|
    said = original.call
    said == PokeAccess::I18n.t(:loc_person) ? naming.stranger(args[0]) || said : said
  end

  override("PokeAccess::Locator", :sign_event_uncached?) do |_mod, original, args|
    args[0].name.to_s =~ naming::BAIT_TREE ? false : original.call
  end

  event_name { |ev| naming.person(ev) || naming.plot(ev) }
  event_category(:objects) { |ev| naming.wild?(ev) }
  event_hidden { |ev| naming.sea_edge?(ev) }
  sheet_names("OW_Laveton" => "Laventon", "phone" => "Oak")
  name_event(:loc_sign, :map => 44, :event => 15)
  name_event(:gcr_contest_desk, :map => 689, :event => 11)
  name_event(lambda { |_ev| naming.character_of(:LEADER_Bede) }, :map => 2, :event => 22)
end
