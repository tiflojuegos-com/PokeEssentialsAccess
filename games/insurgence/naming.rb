module PokeAccess
  # Names for Insurgence's events whose names are the mappers' own labels: dormant Hoopa rings, Manaphy statues, the
  # Deep Cavern's currents, secret base doors and what Tesseract_Spot_2 holds. Its clerks call Kernel.pbPokeMartWorker
  # without brackets, and its sprite names add a variant or form number ("trchar050_1", "718_3").
  module InsurgenceNames
    # A current's name, by the way it carries the player.
    CURRENT = /\Acurrent_(up|down|left|right)\z/
    CURRENT_DIR = { "up" => :dir_up, "down" => :dir_down, "left" => :dir_left, "right" => :dir_right }
    # The common event every secret base door runs.
    SECRET_BASE_DOOR = 6

    # The text a fingerprint scanner door's locked page opens with (door_bottom, lower_door and one unnamed).
    SCANNER_TEXT = "The door is locked, with a fingerprint scanner."
    # The common events the hieroglyph walls (genericruin) and the Pikataxi drivers call.
    HIEROGLYPHS = 57
    PIKATAXI = 32
    # The Darkrai cultists' robe, whose trainer type the game names "Darkrai"; the event named "darkrai" wearing it is
    # Darkrai itself, talking to the player in the Darkness.
    CULTIST_SHEET = "trchar163"
    # The ritual on map 42: two tiles call Darkrai_Event (DARKRAI_EVENT) and the other three walk toward those tiles.
    DARKRAI_EVENT = 26
    RITUAL_STARTS = { 34 => "tempdark", 38 => "3" }
    RITUAL_APPROACHES = { 39 => ["EV039", [2, 0]], 40 => ["EV040", [3, 0]], 51 => ["EV051", [2, 2, 0]] }
    TELNOR_TOWN_HALL = 88
    TELNOR_PEOPLE = {
      8 => ["assassin_abyssal", "trchar044", 0, :ins_telnor_visitor],
      9 => ["assassin_infernal", "trchar044", 0, :ins_telnor_visitor],
      12 => ["rival_assignment", "trchar004", 3, :ins_telnor_damian],
      14 => ["momma", "trchar050_1", 0, :ins_telnor_mother]
    }
    TELNOR_LAB = 87
    TELNOR_STARTER_BALLS = {
      12 => :dh_starter_ball_left, 13 => :dh_starter_ball_middle, 14 => :dh_starter_ball_right
    }

    # The name to say for an event of these families, or nil to leave it to the core.
    def self.name(ev)
      landmark = landmark(ev)
      return PokeAccess::I18n.t(landmark) if landmark
      n = ev.name.to_s
      return current(n) if n =~ CURRENT
      return PokeAccess::I18n.t(:ins_hoopa_ring) if n == "Hoopa_Hole" && !PokeAccess::Locator.transfer_event?(ev)
      return PokeAccess::I18n.t(:ins_manaphy_statue) if n.index("HeartSwap_S") == 0 && statue?(ev)
      return PokeAccess::I18n.t(:ins_sb_door) if secret_base_door?(ev)
      return nil unless n.index("HeartSwap_S") == 0 || n == "Tesseract_Spot_2"
      it = (PokeAccess::Config.name_items rescue true) ? PokeAccess::Locator.item_name(ev) : nil
      return PokeAccess::I18n.t(:loc_object_named, :name => it) if it
      (n == "Tesseract_Spot_2" && tesseract_find(ev)) || PokeAccess::I18n.t(:loc_object)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The key naming what a sighted player tells apart under a mapper's label: a fingerprint scanner door, a wall of
    # hieroglyphs, a bookshelf, Pikataxi and its driver, a Darkrai cultist that does not fight, and the Cult of
    # Darkrai's opening landmarks; nil for any other event.
    def self.landmark(ev)
      list = PokeAccess.ivar(ev, :@list)
      list = [] unless list.is_a?(Array)
      first = list[0]
      return :ins_scanner_door if PokeAccess.ivar(ev, :@trigger) == 0 && first && first.code == 101 &&
                                  first.parameters[0].to_s.index(SCANNER_TEXT) == 0
      return :ins_hieroglyphs if calls_common?(list, HIEROGLYPHS)
      return :ins_pikataxi_driver if calls_common?(list, PIKATAXI)
      sheet = ev.character_name.to_s
      return :ins_pikataxi if sheet == "pikataxi"
      return :ins_bookshelf if ev.name == "boringbook"
      return :ins_cultist if sheet == CULTIST_SHEET && ev.name != "darkrai" && !PokeAccess::Locator.fights?(list)
      starter_ball(ev) || town_hall_landmark(ev) || cult_landmark(ev)
    end

    # These three visible balls can offer classic, Delta, or randomized starters.
    def self.starter_ball(ev)
      return unless ev.respond_to?(:map_id) && ev.map_id == TELNOR_LAB && ev.name == "pokeball" &&
                    ev.character_name.to_s == "Object ball" && PokeAccess.ivar(ev, :@trigger) == 0
      TELNOR_STARTER_BALLS[ev.id]
    end

    # Telnor's visitors have identical public dialogue. Only name the original visible page of each character.
    def self.town_hall_landmark(ev)
      return unless ev.respond_to?(:map_id) && ev.map_id == TELNOR_TOWN_HALL
      return :ins_telnor_assignment if PokeAccess::Config.scene_triggers && town_hall_assignment?(ev)
      name, sheet, trigger, label = TELNOR_PEOPLE[ev.id]
      return label if label && ev.name == name && ev.character_name.to_s == sheet && PokeAccess.ivar(ev, :@trigger) == trigger
    end

    # Damian is at event 12. The assignment starts when the player walks onto event 15.
    def self.town_hall_assignment?(ev)
      ev.respond_to?(:map_id) && ev.map_id == TELNOR_TOWN_HALL && ev.id == 15 && ev.name == "event_assign" &&
        PokeAccess.ivar(ev, :@trigger) == 1 && ev.character_name.to_s.empty? &&
        PokeAccess::Locator.live_text(ev).start_with?("\\bI finished cleaning up the road,")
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

    # A sprite name with a trailing variant or form number dropped ("trchar050_1", "718_3"), or nil without one.
    def self.base_sprite(g)
      g.to_s =~ /\A(trchar\d+|\d{3})_\d+\z/ ? $1 : nil
    end
  end
end

PokeAccess::Game.define("insurgence") do
  event_name { |ev| PokeAccess::InsurgenceNames.name(ev) }
  event_category(:objects) { |ev| PokeAccess::InsurgenceNames.object?(ev) }
  event_hidden { |ev| PokeAccess::InsurgenceNames.hidden?(ev) }
  override("PokeAccess::SceneTriggers", :inspect_record) do |_mod, original, args|
    record = args[0]
    if record.page && PokeAccess::InsurgenceNames.town_hall_assignment?(record.ev) &&
       !PokeAccess::World::Events.visible?(record) && PokeAccess::Routes::Effects.fires_on_arrival?(record.ev)
      :onto
    else
      original.call
    end
  end
  override("PokeAccess::Locator", :shop_event?) do |_mod, original, args|
    original.call || !!PokeAccess::Locator.script_call_find(args[0]) { |s| s =~ /\bpbPokeMartWorker\b/ }
  end
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    base = PokeAccess::InsurgenceNames.base_sprite(args[0])
    args[0] = base if base && base.index("trchar") == 0
    original.call
  end
  override("PokeAccess::Locator", :sprite_species) do |_mod, original, args|
    base = PokeAccess::InsurgenceNames.base_sprite(args[0])
    args[0] = base if base && base =~ /\A\d{3}\z/
    original.call
  end
end
