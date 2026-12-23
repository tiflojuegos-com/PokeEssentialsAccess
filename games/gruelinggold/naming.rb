# What Grueling Gold's locator calls people and things its editor names after a note, a role or someone else: a
# character's own sheet says who they are (Clair on the event named Brock, Janine on the Dojo Master's), but the two
# rivals keep a plain word until their first battle; numbered townsfolk are said by what their sheet draws; the machines
# on the floor with the move they teach; and the stove over the hideout's stairs, the password doors and the balls on
# Elm's table as they look. What nobody sees (a beaten grunt's old line, the elevators' walls) is left out.
module PokeAccess
  module GgNaming
    # Editor notes that name nobody, and roles the game shows no name for: what the sheet draws is said instead.
    FILLER = Regexp.new('\A(?:block|contestant \d+|man (?:contest|regular)|coin case giver|egg guy|iv and nature|' \
                        'fossil reviver|old rod|mart|dude|mlo|nlo|occifer)\z', Regexp::IGNORECASE)
    # A copy's number or place after what it is: "Slot Machine 3", "Cashier top".
    COPY = /\A(Slot Machine|Cashier|Prize vendor)\s+(?:\d+|top|bottom|left|middle|right)\z/
    # The name a character gives in their own lines, by the editor's word for them.
    OWN_WORDS = { "Fossil combiner" => "Carl Ess", "Lottery" => "Felicity", "Voltorb Flip man" => "Mr. Game",
                  "Level Trainer 1" => "EV Trainer", "Mr Pokemon" => "Mr. Pokémon" }
    # The sheet of a gym leader or of the Elite Four, with their name.
    LEADER = /\Atrainer_(?:LEADER|ELITEFOUR)_([A-Z][a-z]+)\z/
    # The other characters with a sheet of their own.
    CHARACTERS = { "trainer_CYNTHIA" => "Cynthia", "trainer_STEVEN" => "Steven", "trainer_PROTON" => "Proton",
                   "trainer_PETREL" => "Petrel", "trainer_ARCHER" => "Archer", "trainer_ARIANA" => "Ariana",
                   "trainer_ROCKETBOSS" => "Giovanni", "trainer_EUSINE" => "Eusine" }
    # The rivals' sheets: the switch their first battle leaves on, their name, and the word for them until then.
    RIVALS = { "trainer_RIVAL" => [61, "Silver", :loc_look_boy], "trainer_RIVAL3" => [103, "Kris", :loc_look_girl] }
    STONE_SHEET = "MEGASTONE"
    WALL_SHEET = "elevatorwall"
    # A machine on the floor, given by the move it teaches or by its own id.
    MACHINE_RE = /\bpbFindTM\(\s*:([A-Z]\w*)|\bpbItemBall\(\s*:((?:TM|HM|TR)\d+)\b/
    # Invisible events with a line or a step back that the player meets as nothing on the map, by [map, event].
    UNSEEN = [[181, 7], [189, 12]]

    @machines = {}

    # An editor name as said: empty for a note (FILLER) or a character's word that their sheet gives better.
    def self.own_name(name)
      return "" if name =~ FILLER
      return $1 if name =~ COPY
      OWN_WORDS[name] || name
    end

    # The character an event's sheet draws, or nil: a leader keeps the editor's name where it says more ("Lt. Surge"),
    # and the rivals their plain word until their first battle.
    def self.character(ev)
      sheet = ev.character_name.to_s
      rival = RIVALS[sheet]
      return $game_switches[rival[0]] ? rival[1] : PokeAccess::I18n.t(rival[2]) if rival
      who = sheet =~ LEADER ? $1 : CHARACTERS[sheet]
      return nil unless who
      own = PokeAccess::Locator.own_name(ev)
      own.include?(who) ? own : who
    end

    # A character's name, said as beaten where the editor names them as any trainer and their battle is over.
    def self.character_name(ev)
      who = character(ev)
      loc = PokeAccess::Locator
      return who unless who && loc.trainer_named?(loc.own_name(ev)) && loc.trainer_beaten?(ev)
      PokeAccess::I18n.t(:loc_trainer_beaten, :name => who)
    end

    # The mart's clerk, whose shop opens in a common event, and the Bug Contest's entrants, whose own lines name them;
    # nil for anyone else.
    def self.role_name(ev)
      case ev.name.to_s
      when "Mart" then PokeAccess::I18n.t(:loc_shopkeeper)
      when /\AContestant \d+\z/ then PokeAccess::Locator.text_speaker(ev)
      end
    end

    # What lies on the floor, by the item it holds where the player has items named (a machine with the move it teaches),
    # else a Mega Stone by its sparkle; a hidden heart scale as any hidden item; nil for the rest.
    def self.item_name(ev)
      return PokeAccess::I18n.t(:loc_hidden_item) if ev.name.to_s == "HeartScale"
      stone = ev.character_name.to_s == STONE_SHEET
      held = PokeAccess::Config.name_items ? held_item(ev, stone) : nil
      return PokeAccess::I18n.t(:loc_object_named, :name => held) if held
      stone ? PokeAccess::I18n.t(:gg_mega_stone) : nil
    end

    # The item a Mega Stone's event or a machine's gives, or nil.
    def self.held_item(ev, stone)
      return PokeAccess::Locator.item_name(ev) if stone
      PokeAccess::Locator.script_call_find(ev, [PokeAccess.ivar(ev, :@list) || []]) do |s|
        next nil unless s =~ MACHINE_RE
        machine_name($1 ? machine_for($1.to_sym) : GameData::Item.try_get($2.to_sym))
      end
    end

    # A machine as the game's line for finding it names it, "TM55 Scald", or nil for none.
    def self.machine_name(item)
      item && [item.name.to_s, PokeAccess::Data.move_name(item.move).to_s].reject { |s| s.empty? }.join(" ")
    end

    # The machine that teaches a move, the last one as the game's pbFindTM takes it, or nil; kept per move.
    def self.machine_for(move)
      return @machines[move] if @machines.key?(move)
      found = nil
      GameData::Item.each { |i| found = i if i.is_machine? && i.move == move }
      @machines[move] = found
    end

    # True for what no one sees: the elevators' walls, a grunt with no picture left, and the events in UNSEEN.
    def self.unseen?(ev)
      sheet = ev.character_name.to_s
      return !PokeAccess::Locator.has_commands?(ev) if sheet == WALL_SHEET
      return false unless sheet.empty? && ev.tile_id.to_i == 0
      ev.name.to_s == "Grunt" || UNSEEN.include?([$game_map.map_id, ev.id])
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  drawn = lambda { |ev| ev.tile_id.to_i > 0 }
  name_event(:gg_stove, :map => 278, :event => 3, :when => drawn)
  name_event(:loc_sign_locked, :map => 280, :event => [11, 12], :when => drawn)
  name_event(:loc_sign_locked, :map => 281, :event => [5, 6], :when => drawn)
  name_event(:loc_sign_locked, :map => 221, :event => 16)
  name_event(lambda { |_ev| PokeAccess::I18n.t(:loc_entrance_to, :map => PokeAccess::Locator.map_name(230)) },
             :map => 221, :event => 8, :when => lambda { |ev| !PokeAccess::Locator.transfers?(ev) })
  name_event(:loc_sign_computer, :map => 184, :event => 9)
  name_event(:gg_ball_left, :map => 184, :event => 3)
  name_event(:gg_ball_middle, :map => 184, :event => 4)
  name_event(:gg_ball_right, :map => 184, :event => 6)
  event_name { |ev| PokeAccess::GgNaming.role_name(ev) || PokeAccess::GgNaming.character_name(ev) }
  event_name { |ev| PokeAccess::GgNaming.item_name(ev) }
  event_category(:objects) { |ev| ev.character_name.to_s == PokeAccess::GgNaming::STONE_SHEET }
  event_hidden { |ev| PokeAccess::GgNaming.unseen?(ev) }
  override("PokeAccess::Locator", :own_name) { |_m, original, _a| PokeAccess::GgNaming.own_name(original.call) }
  stock_crowd
  sheet_names("trchar022" => :loc_look_man)
end
