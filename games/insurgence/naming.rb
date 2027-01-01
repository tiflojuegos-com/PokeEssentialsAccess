module PokeAccess
  # Names for Insurgence's events whose names are the mappers' own labels: dormant Hoopa rings, Manaphy statues, the
  # Deep Cavern's currents, secret base doors and what Tesseract_Spot_2 holds; by place, Telnor's Town Hall folk (the
  # visitors by what a sighted player sees, not their role), Damian's scene there and the Lab's three starter balls by
  # where they lie, whatever starters they hold. Its clerks call Kernel.pbPokeMartWorker without brackets, its trainers'
  # sprite names add a variant number ("trchar050_1"), and its Delta Pokemon share the name of the species they vary.
  module InsurgenceNames
    # A current's name, by the way it carries the player.
    CURRENT = /\Acurrent_(up|down|left|right)\z/
    CURRENT_DIR = { "up" => :dir_up, "down" => :dir_down, "left" => :dir_left, "right" => :dir_right }
    # The common event every secret base door runs.
    SECRET_BASE_DOOR = 6

    # The texts a fingerprint scanner door's locked page opens with (door_bottom, lower_door and one unnamed).
    SCANNER_TEXTS = ["The door is locked, with a fingerprint scanner.",
                     "The door is locked.\\nInstead of a key lock, a"]
    # The common events the hieroglyph walls (genericruin) and the Pikataxi drivers call.
    HIEROGLYPHS = 57
    PIKATAXI = 32
    # The Darkrai cultists' robe, whose trainer type the game names "Darkrai"; the event named "darkrai" wearing it is
    # Darkrai itself, talking to the player in the Darkness.
    CULTIST_SHEET = "trchar163"
    # Sheets not named by their species' number, and that number: Meloetta, Delta Meloetta, Delta Regice and Giratina.
    ODD_SHEETS = { "648_a" => "648", "910_p" => "923", "delta regice" => "921", "big_giratina" => "487" }
    # What the game's sheets of townsfolk draw, by the word for it; the one in a costume is not listed.
    LOOKS = {
      :loc_look_guard => ["NPC 01", "NPC 02"], :loc_look_man => ["NPC 03", "NPC 04", "NPC 14", "NPC 15", "HGSS_000"],
      :loc_look_woman => ["NPC 05", "NPC 08", "NPC 09", "NPC 13"], :loc_look_girl => ["NPC 07"],
      :loc_look_old_man => ["NPC 10", "NPC 12", "NPC 17"], :loc_look_old_woman => ["NPC 11", "NPC 18"]
    }
    # The maps whose Manaphy statue no puzzle tells about: with the puzzle assist its name says what Heart Swap does.
    SWAP_MAPS = [111, 120, 393, 396, 401, 405, 451, 454, 471, 482, 520, 524, 527, 530, 563, 664, 691, 761]
    # The ritual on map 42: two tiles call Darkrai_Event (DARKRAI_EVENT) and the other three walk toward those tiles.
    DARKRAI_EVENT = 26
    RITUAL_STARTS = { 34 => "tempdark", 38 => "3" }
    RITUAL_APPROACHES = { 39 => ["EV039", [2, 0]], 40 => ["EV040", [3, 0]], 51 => ["EV051", [2, 2, 0]] }

    # The name to say for an event of these families, or nil to leave it to the core, which knows what a puzzle calls it.
    def self.name(ev)
      return nil if PokeAccess::Puzzles.piece_name(ev)
      landmark = landmark(ev)
      return PokeAccess::I18n.t(landmark) if landmark
      n = ev.name.to_s
      return fossil_name(ev) if midna_fossil?(ev)
      return current(n) if n =~ CURRENT
      return PokeAccess::I18n.t(:ins_hoopa_ring) if n == "Hoopa_Hole" && !PokeAccess::Locator.transfer_event?(ev)
      return PokeAccess::I18n.t(statue_key) if n.index("HeartSwap_S") == 0 && statue?(ev)
      return PokeAccess::I18n.t(:ins_sb_door) if secret_base_door?(ev)
      return nil unless n.index("HeartSwap_S") == 0 || n == "Tesseract_Spot_2"
      it = (PokeAccess::Config.name_items rescue true) ? PokeAccess::Locator.item_name(ev) : nil
      return PokeAccess::I18n.t(:loc_object_named, :name => it) if it
      (n == "Tesseract_Spot_2" && tesseract_find(ev)) || PokeAccess::I18n.t(:loc_object)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Midna Mine's four pickups have species names, three of them "kabutops". Only the current action page tells
    # which fossil is there. A species, a commented-out call or a page offering several items is not a pickup here.
    def self.midna_fossil?(ev)
      return false unless ev.name == "kabutops" || ev.name == "omastar"
      map = PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil)
      return false unless map == 111 && PokeAccess.ivar(ev, :@trigger) == 0
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      calls = PokeAccess::Locator.script_calls(list)
      calls.length == 1 && calls[0] =~ /\A\s*(?:Kernel\.)?pbItemBall\(\s*(?:PBItems::|:)[A-Z0-9_]+FOSSIL\s*\)\s*\z/
    end

    # As for other pickups, tell the item only when names are on and it is drawn or the player asked for hints.
    def self.fossil_name(ev)
      locator = PokeAccess::Locator
      if PokeAccess::Config.name_items && locator.item_told?(ev)
        item = locator.item_name(ev)
        return PokeAccess::I18n.t(:loc_object_named, :name => item) if item
      end
      PokeAccess::I18n.t(:loc_object)
    end

    # The key naming what a sighted player tells apart under a mapper's label: a fingerprint scanner door, a wall of
    # hieroglyphs, a bookshelf, Pikataxi and its driver, a Darkrai cultist that does not fight, and the Cult of
    # Darkrai's opening landmarks; nil for any other event.
    def self.landmark(ev)
      list = PokeAccess.ivar(ev, :@list)
      list = [] unless list.is_a?(Array)
      first = list[0]
      return :ins_scanner_door if PokeAccess.ivar(ev, :@trigger) == 0 && first && first.code == 101 &&
                                  SCANNER_TEXTS.any? { |t| first.parameters[0].to_s.index(t) == 0 }
      return :ins_hieroglyphs if calls_common?(list, HIEROGLYPHS)
      return :ins_pikataxi_driver if calls_common?(list, PIKATAXI)
      sheet = ev.character_name.to_s
      return :ins_pikataxi if sheet == "pikataxi"
      return :ins_bookshelf if ev.name == "boringbook"
      return :ins_cultist if sheet == CULTIST_SHEET && ev.name != "darkrai" && !PokeAccess::Locator.fights?(list)
      cult_landmark(ev)
    end

    # True when the page's commands call common event id.
    def self.calls_common?(list, id)
      list.any? { |c| c && c.code == 117 && c.parameters[0] == id }
    end

    # The Cult of Darkrai's opening landmarks whose active pages use internal labels.
    def self.cult_landmark(ev)
      return unless ev.respond_to?(:map_id)
      return :ins_cult_cloak if cult_cloak?(ev)
      return unless PokeAccess::Config.scene_triggers && PokeAccess.ivar(ev, :@trigger) == 1
      if ev.map_id == 70 && (11..14).include?(ev.id) &&
         PokeAccess::Locator.live_text(ev).start_with?("Mew is holding a small note!")
        return :ins_cult_note
      end
      :ins_cult_ritual if ev.map_id == 42 && ritual_entry?(ev)
    end

    # The same cloak remains on the table after its DNA is taken.
    def self.cult_cloak?(ev)
      ev.respond_to?(:map_id) && ev.map_id == 383 && ev.id == 13 && ev.name == "EV013" &&
        PokeAccess.ivar(ev, :@trigger) == 0 && ev.character_name.to_s == "darkrai_clothes" &&
        PokeAccess::Locator.live_text(ev).start_with?("A used Darkrai cloak lies on the table.")
    end

    # True for one of the ritual's five tiles on map 42, told by its name and by the common event it calls or the
    # walk toward the others it makes the player take.
    def self.ritual_entry?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      start = RITUAL_STARTS[ev.id]
      if start && ev.name == start
        return calls_common?(list, DARKRAI_EVENT)
      end
      approach = RITUAL_APPROACHES[ev.id]
      return false unless approach && ev.name == approach[0]
      move = list.find { |c| c.code == 209 && c.parameters[0] == -1 }
      route = move && move.parameters[1]
      route && route.list.map { |c| c.code } == approach[1]
    end

    # What a Tesseract spot holds that is no item: a wild Pokemon by the species its sprite shows, or a boulder that
    # rolls by itself as a pushable object; else nil.
    def self.tesseract_find(ev)
      sp = PokeAccess::Locator.sprite_species(ev.character_name.to_s)
      return sp if sp
      PokeAccess::Routes::Effects.self_pushed?(ev) ? PokeAccess::I18n.t(:loc_pushable) : nil
    end

    # "Current, <direction>".
    def self.current(n)
      PokeAccess::I18n.t(:ins_current, :dir => PokeAccess::I18n.t(CURRENT_DIR[n[CURRENT, 1]]))
    end

    # The key naming a Manaphy statue on the player's map.
    def self.statue_key
      told = PokeAccess::Puzzles.assist? && SWAP_MAPS.include?(($game_map.map_id rescue 0))
      told ? :ins_manaphy_statue_hint : :ins_manaphy_statue
    end

    # True for a Manaphy statue's sprite.
    def self.statue?(ev)
      ev.character_name.to_s == "manaphy_statue"
    end

    # True for a secret base door: its page only calls the secret base entrance common event.
    def self.secret_base_door?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      codes = list.map { |c| (c.code rescue 0) }.reject { |c| c == 0 }
      codes == [117] && (list.find { |c| (c.code rescue 0) == 117 }.parameters[0] rescue nil) == SECRET_BASE_DOOR
    end

    # The families that are things, not people: currents, rings, statues, the used cloak and Pikataxi.
    def self.object?(ev)
      return true if cult_cloak?(ev) || ev.character_name.to_s == "pikataxi"
      n = ev.name.to_s
      !!(n =~ CURRENT) || n == "Hoopa_Hole" || (n.index("HeartSwap_S") == 0 && statue?(ev))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True for the soaring maps' marker that sits under the player (a parallel event named soar_stalker).
    def self.hidden?(ev)
      (ev.name.to_s rescue "") == "soar_stalker"
    end

    # A trainer's sprite name with a trailing variant number dropped ("trchar050_1"), or nil without one.
    def self.base_sprite(g)
      g.to_s =~ /\A(trchar\d+)_\d+\z/ ? $1 : nil
    end

    # A species' name as said for its numbered sheet, with the game's word before a Delta's, whose sheets are drawn
    # apart from the species they share the name with.
    def self.species_shown(sheet, name)
      return name unless name && delta?(sheet[/\A\d+/].to_i)
      PokeAccess::I18n.t(:ins_delta, :name => name)
    end

    # Whether a species number is a Delta's (the game's getAllDeltas).
    def self.delta?(number)
      @deltas ||= Kernel.getAllDeltas
      @deltas.include?(number)
    end
  end
end

PokeAccess::Game.define("insurgence") do
  name_event(:ins_telnor_visitor, :map => 88, :event => 8, :sprite => "trchar044", :editor => "assassin_abyssal")
  name_event(:ins_telnor_visitor, :map => 88, :event => 9, :sprite => "trchar044", :editor => "assassin_infernal")
  name_event(:ins_telnor_damian, :map => 88, :event => 12, :sprite => "trchar004", :editor => "rival_assignment")
  name_event(:ins_telnor_mother, :map => 88, :event => 14, :sprite => "trchar050_1", :editor => "momma")
  name_event(:ins_telnor_assignment, :map => 88, :event => 15, :editor => "event_assign")
  name_event(:ins_telnor_professor, :map => 87, :event => 6, :sprite => "trainer_sylvan", :editor => "professor")
  name_event(:starter_ball_left, :map => 87, :event => 12, :sprite => "Object ball", :editor => "pokeball")
  name_event(:starter_ball_middle, :map => 87, :event => 13, :sprite => "Object ball", :editor => "pokeball")
  name_event(:starter_ball_right, :map => 87, :event => 14, :sprite => "Object ball", :editor => "pokeball")
  PokeAccess::InsurgenceNames::LOOKS.each { |word, sheets| sheets.each { |sheet| sheet_names(sheet => word) } }
  event_name { |ev| PokeAccess::InsurgenceNames.name(ev) }
  event_category(:objects) { |ev| PokeAccess::InsurgenceNames.object?(ev) }
  event_hidden { |ev| PokeAccess::InsurgenceNames.hidden?(ev) }
  override("PokeAccess::Locator", :shop_event?) do |_mod, original, args|
    original.call || !!PokeAccess::Locator.script_call_find(args[0]) { |s| s =~ /\bpbPokeMartWorker\b/ }
  end
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    base = PokeAccess::InsurgenceNames.base_sprite(args[0])
    args[0] = base if base
    original.call
  end
  override("PokeAccess::Locator", :sprite_species) do |_mod, original, args|
    sheet = args[0].to_s
    args[0] = PokeAccess::InsurgenceNames::ODD_SHEETS[sheet] || sheet
    PokeAccess::InsurgenceNames.species_shown(args[0], original.call)
  end
end