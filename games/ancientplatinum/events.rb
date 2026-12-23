# The people and things of Ancient Platinum by what they are to the player, where the editor's name or the sheet would
# say otherwise. Not here: the scientist left as "Test" (map 42, event 2) and another on map 144 (event 8), whose empty
# second page always wins, so the player never meets them.
module PokeAccess
  # What the events of Ancient Platinum call on: its trainers' battles, held in the game's dialogue script out of the
  # events' sight, its clerks' common events, and who stands on the map before the game says who they are.
  module APEvents
    # The game's dialogue call, by who speaks. A trainer's lines end in their battle.
    DIALOGUE_RE = /\bDialogue\.call\(\s*:(\w+)/
    # The trainer types of the speakers not filed under their type's own name.
    TYPES = { "AceTrainer_M" => "COOLTRAINER_M", "AceTrainer_F" => "COOLTRAINER_F", "AceTrainer2_M" => "COOLTRAINER2_M",
              "AceTrainer2_F" => "COOLTRAINER2_F", "Veteran_M" => "VETERANM" }
    # Those the game has not named yet where they stand, by map and event, each with the event whose self switch A says
    # they have introduced themselves, for the ones who stay on. Two are never named (map 126, event 5; map 272).
    UNMET = { 42 => { 11 => nil, 12 => nil }, 91 => { 4 => nil }, 118 => { 23 => 38 }, 120 => { 16 => nil, 17 => nil },
              122 => { 13 => nil }, 126 => { 5 => nil, 6 => nil }, 145 => { 3 => nil }, 147 => { 3 => 18 },
              157 => { 21 => nil }, 195 => { 8 => nil }, 196 => { 16 => nil, 17 => nil }, 215 => { 24 => nil },
              272 => { 2 => nil }, 285 => { 2 => nil } }
    # Actors a scene brings in, by map and event, with the corner or wall they wait at until then.
    PARKED = { 94 => [17, 71, 31], 123 => [9, 40, 40], 154 => [12, 0, 0], 183 => [23, 79, 0], 193 => [7, 59, 53],
               194 => [15, 0, 0], 208 => [8, 24, 0], 255 => [7, 30, 17] }
    # Editor names that say what someone gives or does before they have, or that are the editor's own joke or label.
    NOTES = /\A(?:Mythical|Roadblock|Gogita|Rod|Coin Case giver|Voltorb Flip man)\z/
    # What the sheets draw where nobody's name is to be said, by the key of the word for it.
    LOOKS = { "dp_galactic_boss" => :loc_look_man, "dp_champion" => :loc_look_woman, "dp_woman_17" => :loc_look_woman,
              "dp_woman_18" => :loc_look_woman, "dp_man_23" => :loc_look_man, "dp_professor" => :loc_look_old_man,
              "dp_heroine" => :loc_look_girl, "dp_cheryl" => :loc_look_woman, "dp_mira" => :loc_look_girl,
              "dp_riley" => :loc_look_man, "dp_buck" => :loc_look_man, "dp_marley" => :loc_look_woman,
              "dp_gym_01" => :loc_look_man, "dp_gym_02" => :loc_look_woman, "dp_gym_08" => :loc_look_man,
              "dp_elite_4_03" => :loc_look_man, "NPC 84" => :loc_look_old_man, "NPC_097" => :loc_look_girl,
              "NPC_135_Looker" => :loc_look_man }
    # A counter drawn over two tiles, each half named after its side.
    SIDE = /\A(Cashier|Prize vendor) (?:top|bottom|left|right)\z/
    # The common events of the clerks: the shops, and the Pokemon Centers' desk, which asks for something only once
    # talked to.
    SHOPS = [9, 18]
    CENTER_DESK = 6
    # The page of one of the Elite Four with their battle ahead, whose first line gives their name; and the switch of the
    # League won, which leaves that page live again.
    ELITE_RE = /\bpbTrainerIntro\(\s*:ELITEFOUR_/
    CHAMPION = 12
    # What a script on an unseen spot offers.
    SPOTS = [[/\bpbHoneyTree\b/, :ap_ev_honey_tree], [/\bpbMiningGame\b/, :ap_ev_mining_wall]]
    # The sheets of what lies on the floor to be picked up: the item balls and the Mega Stones.
    FLOOR_SHEETS = ["Object ball", "MEGASTONE"]
    # What picking them up gives: a machine, asked for by the move it teaches, or an item.
    HELD_RE = /\bpb(FindTM|ReceiveItem)\(\s*:([A-Z]\w*)/

    @machines = {}

    # The battle a dialogue call leads to, as the call that starts one, or nil for a speaker who is no trainer type.
    def self.battle_call(script)
      speaker = script[DIALOGUE_RE, 1]
      return nil unless speaker
      type = TYPES[speaker] || speaker.upcase
      PokeAccess::Locator.trainer_class_name(type) ? "TrainerBattle.start(:#{type})" : nil
    end

    # An editor name less the notes that name nobody and the sides of a counter.
    def self.own_name(name)
      return "" if name =~ NOTES
      name =~ SIDE ? $1 : name
    end

    # Whether an event is someone of UNMET who has not said their name.
    def self.unmet?(ev)
      map = ($game_map.map_id rescue nil)
      here = UNMET[map]
      return false unless here && here.key?(ev.id)
      here[ev.id].nil? || !$game_self_switches[[map, here[ev.id], "A"]]
    end

    # Whether an event is an actor of PARKED still waiting at their spot.
    def self.parked?(ev)
      PARKED[($game_map.map_id rescue nil)] == [ev.id, ev.x, ev.y]
    end

    # Whether an event is one of the Elite Four who has not said their name.
    def self.elite_ahead?(ev)
      return false if $game_switches[CHAMPION]
      PokeAccess::Locator.script_calls(PokeAccess.ivar(ev, :@list) || []).any? { |s| s =~ ELITE_RE }
    end

    # What an event is said as: someone unmet by their looks, a clerk by what their common event sells, an unseen spot
    # by what its script offers, what lies on the floor by the item it gives; nil for the rest.
    def self.name(ev)
      return PokeAccess::Locator.stranger_name(ev.character_name.to_s) if unmet?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      sheet = ev.character_name.to_s
      return spot(ev, list) if sheet.empty?
      FLOOR_SHEETS.include?(sheet) ? held(ev, list) : clerk(ev, list)
    end

    # A clerk's name: a shopkeeper for a shop of the common events or a till's own, a clerk at the Centers' desk.
    def self.clerk(ev, list)
      loc = PokeAccess::Locator
      called = list.select { |c| c.code == 117 }.map { |c| c.parameters[0] }
      if called.any? { |id| SHOPS.include?(id) } || (loc.own_name(ev) == "Cashier" && loc.shop_event?(ev))
        return PokeAccess::I18n.t(:loc_shopkeeper)
      end
      called.include?(CENTER_DESK) ? PokeAccess::I18n.t(:ap_ev_desk) : nil
    end

    # What an unseen spot's script offers, or nil.
    def self.spot(ev, list)
      key = PokeAccess::Locator.script_call_find(ev, [list]) do |s|
        hit = SPOTS.find { |re, _key| s =~ re }
        hit && hit[1]
      end
      key && PokeAccess::I18n.t(key)
    end

    # What lies on the floor as an item's ball is said while the player has items named; or nil.
    def self.held(ev, list)
      return nil unless PokeAccess::Config.name_items
      name = PokeAccess::Locator.script_call_find(ev, [list]) do |s|
        next nil unless s =~ HELD_RE
        $1 == "FindTM" ? machine_name($2.to_sym) : PokeAccess::Data.item_name($2.to_sym)
      end
      name && PokeAccess::I18n.t(:loc_object_named, :name => name)
    end

    # The machine that teaches a move, the last one as the game's pbFindTM takes it, by the name its line for finding it
    # writes ("TM55 Scald"); kept per move.
    def self.machine_name(move)
      return @machines[move] if @machines.key?(move)
      found = nil
      GameData::Item.each { |i| found = i if i.is_machine? && i.move == move }
      @machines[move] = found && "#{found.name} #{PokeAccess::Data.move_name(move)}"
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  events = PokeAccess::APEvents
  sheet_names(events::LOOKS)
  stock_crowd(:set => :redrawn)
  name_event(:ap_ev_volkner, :map => 250, :event => 2, :sprite => "dp_gym_08", :editor => "Maylene")
  name_event(:ap_ev_byron, :map => 248, :event => 27, :sprite => "dp_gym_06", :editor => "Maylene")
  name_event(:ap_ev_man, :map => 150, :event => 10, :sprite => "dp_man_08", :editor => "Ghost Item")
  name_event(:ap_ev_move_tutor, :map => 162, :event => 2, :sprite => "dp_man_08", :editor => "Ghost Item")
  name_event(:ap_ev_elevator_panel, :map => 244, :event => 2, :editor => "Controls")
  name_event(:ap_ev_elevator_wall, :sprite => "elevatorwall", :category => :objects)
  name_event(:ap_ev_galactic_grunt, :map => 122, :event => 18, :sprite => "dp_galactic_grunt_m", :editor => "Block")
  name_event(:ap_ev_galactic_grunt, :map => 203, :event => 8, :sprite => "dp_galactic_grunt_m", :editor => "Block")
  name_event(:ap_ev_worker, :map => 170, :event => 12..15, :sprite => "dp_man_10", :editor => "Block")
  name_event(:ap_ev_worker, :map => 173, :event => 13..20, :sprite => "dp_man_10", :editor => "My dude")
  name_event(:loc_sign_locked, :map => 80, :event => 13..14)
  name_event(:loc_sign, :map => 120, :event => 19, :when => lambda { |ev| PokeAccess::Locator.item_name(ev) })
  name_event(:ap_ev_rocks, :sprite => "Object boulder", :category => :objects,
             :when => lambda { |ev| !PokeAccess::Locator.has_commands?(ev) })
  name_event(lambda { |_ev| PokeAccess::Locator.trainer_class_name("ELITEFOUR_Aaron") }, :map => 251,
             :event => [13, 14, 16], :when => lambda { |ev| events.elite_ahead?(ev) })
  event_name { |ev| events.name(ev) }
  event_category(:objects) { |ev| ev.character_name.to_s == "MEGASTONE" }
  event_hidden { |ev| events.parked?(ev) }
  override("PokeAccess::Locator", :own_name) { |_mod, original, _args| events.own_name(original.call) }
  override("PokeAccess::Locator", :script_calls) do |_mod, original, _args|
    original.call.map do |script|
      battle = events.battle_call(script)
      battle ? "#{script}\n#{battle}" : script
    end
  end
end
