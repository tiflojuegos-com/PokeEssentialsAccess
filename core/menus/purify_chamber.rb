module PokeAccess
  # The Purify Chamber (Shadow Pokemon games), drawn as gauges and moving dots: the focused set's overview in the set
  # list and the focused slot of a set's ring.
  module PurifyChamber
    # What the flow gauge is painted out of: 6 up to v19, 7 from v20 on.
    def self.max_flow
      PokeAccess::Engine.version < 20 ? 6 : 7
    end

    # Chamber set i at the PC reading's level: the set, its Shadow Pokemon with its level, purifiable and switching
    # always, the count, types and heart from medium, the flow and tempo at full; the info key keeps it whole.
    # param switching whether this set is the one being moved
    def self.set_text(chamber, i, switching = false)
      return nil unless chamber
      parts = [[PokeAccess::I18n.t(:pchm_set, :n => i.to_i + 1), :brief]]
      cnt = (chamber.setCount(i) rescue nil)
      cnt = (chamber[i].length rescue nil) if cnt.nil?
      sh = (chamber.getShadow(i) rescue nil)
      sh = nil if sh && sh.name.to_s.empty?
      if cnt && cnt.to_i <= 0 && sh.nil?
        parts.push([PokeAccess::I18n.t(:pchm_empty), :brief])
      else
        parts.push([PokeAccess::I18n.t(:pchm_count, :n => cnt), :medium]) if cnt
        parts.concat(shadow_parts(chamber, i, sh, PokeAccess::I18n.t(:pchm_shadow, :name => sh.name, :level => sh.level))) if sh
        parts.push([tempo_text(chamber, i), :full])
        parts.push([PokeAccess::I18n.t(:pchm_purifiable), :brief]) if (chamber.isPurifiable?(i) rescue false)
      end
      parts.push([PokeAccess::I18n.t(:pchm_switching), :brief]) if switching
      PokeAccess::Verbosity.info_line(:pc_slot, parts)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What the view paints of set i's Shadow Pokemon sh after its head: its types, heart gauge and flow gauge.
    def self.shadow_parts(chamber, i, sh, head)
      parts = [[head, :brief]]
      types = PokeAccess::Data.pokemon_types(sh)
      parts.push([PokeAccess::I18n.t(:pc_types, :t => types.join(" ")), :medium]) unless types.empty?
      hg = heart_of(sh)
      parts.push([PokeAccess::I18n.t(:pchm_heart, :n => hg, :max => heart_max(sh)), :medium]) if hg
      flow = (chamber.chamberFlow(i) rescue nil)
      parts.push([PokeAccess::I18n.t(:pchm_flow, :n => flow, :max => max_flow), :full]) if flow
      parts
    end

    # Set i's tempo gauge, or nil where it paints none.
    def self.tempo_text(chamber, i)
      tempo = (chamber[i].tempo rescue nil)
      maxt = (chamber.class.maximumTempo rescue nil)
      tempo && maxt ? PokeAccess::I18n.t(:pchm_tempo, :n => tempo, :max => maxt) : nil
    end

    # The heart gauge of a shadow Pokemon, engine-agnostic (heartgauge in gen-6, heart_gauge in v21+).
    def self.heart_of(pk)
      return nil unless pk
      PokeAccess.attr_of(pk, :heartgauge, :heart_gauge)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The full size of a shadow Pokemon's heart gauge: its own (max_gauge_size, v21), else the engine's constant.
    def self.heart_max(pk)
      own = PokeAccess.attr_of(pk, :max_gauge_size)
      return own if own
      return PokeBattle_Pokemon::HEARTGAUGESIZE if defined?(PokeBattle_Pokemon::HEARTGAUGESIZE)
      return Pokemon::HEART_GAUGE_SIZE if defined?(Pokemon::HEART_GAUGE_SIZE)
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ring cursor at the PC reading's level: 0 is the centre's Shadow Pokemon with what the view paints of it and the
    # one it faces; slot cursor - 1 holds setList[slot / 2] on even slots and a gap on odd ones, as the view places its
    # icons (the position from medium), with the flow drawn from it. Then the Pokemon in hand, drawn over the cursor. The
    # info key keeps it whole.
    def self.ring_text(view)
      cur = (view.cursor rescue nil)
      return nil if cur.nil? || cur < 0
      chamber = view.instance_variable_get(:@chamber)
      set = (view.set rescue nil)
      return nil unless chamber && set
      whole = PokeAccess::Verbosity.whole { PokeAccess::Verbosity.full_line(ring_parts(view, chamber, set, cur)) }
      PokeAccess::Info.set_info(:text, whole, whole)
      PokeAccess::Verbosity.line(:pc_slot, ring_parts(view, chamber, set, cur))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The parts of what the ring's cursor stands on, and of the Pokemon in hand.
    def self.ring_parts(view, chamber, set, cur)
      parts = cur == 0 ? centre_parts(chamber, set) : slot_parts(chamber, set, cur)
      held = (view.heldpkmn rescue nil)
      parts.push([PokeAccess::I18n.t(:pchm_held, :name => held.name), :brief]) if held
      parts
    end

    # The centre of set: its Shadow Pokemon, the gauges and the one it faces, or that it is empty.
    def self.centre_parts(chamber, set)
      sh = (chamber.getShadow(set) rescue nil)
      return [[PokeAccess::I18n.t(:pchm_centre_empty), :brief]] unless sh
      parts = shadow_parts(chamber, set, sh, PokeAccess::I18n.t(:pchm_centre, :name => sh.name, :level => sh.level))
      parts.push([tempo_text(chamber, set), :full])
      faced = (chamber.setList(set)[chamber[set].facing] rescue nil)
      strong = (chamber[set].shadowAffinity rescue 0).to_i == 2
      parts.push([PokeAccess::I18n.t(strong ? :pchm_faces_strong : :pchm_faces_weak, :name => faced.name), :medium]) if faced
      parts
    end

    # Slot cur of set's ring: its Pokemon, the flow drawn from it to the next one and whether the centre's faces it, or
    # that it is empty.
    def self.slot_parts(chamber, set, cur)
      points = [((chamber.setCount(set) rescue 0) * 2), 1].max
      slot = cur - 1
      list = (chamber.setList(set) rescue nil) || []
      occupant = slot % 2 == 0 && slot < points ? list[slot / 2] : nil
      medium = PokeAccess::Verbosity.keep?(:pc_slot, :medium)
      unless occupant
        return [[medium ? PokeAccess::I18n.t(:pchm_pos_empty, :n => cur, :tot => points) : PokeAccess::I18n.t(:pc_empty), :brief]]
      end
      parts = [[medium ? PokeAccess::I18n.t(:pchm_pos, :n => cur, :tot => points, :name => occupant.name) : occupant.name.to_s, :brief]]
      flow = (chamber[set].affinity(slot / 2) rescue 0).to_i
      following = list[(slot / 2 + 1) % list.length]
      parts.push([PokeAccess::I18n.t(flow == 2 ? :pchm_flow_strong : :pchm_flow_weak, :name => following.name), :full]) if flow > 0
      faced = (chamber.getShadow(set) rescue nil) && (chamber[set].facing rescue nil) == slot / 2
      parts.push([PokeAccess::I18n.t(:pchm_faced), :full]) if faced
      parts
    end

    @open_ring = nil

    # A set's ring is up for a key (pbSetScreen, which returns on each choice): what its cursor stands on, queued, when it
    # changed since it was last said; led by its number, cutting in, when the page keys turned to another set.
    def self.ring_opened(scene)
      view = PokeAccess.sprite(scene, "setview")
      return unless view
      @open_ring = view
      set = view.set
      was = PokeAccess::Cursor.current(scene, :pchm_set)
      turned = was.is_a?(Integer) && was != set && PokeAccess.ivar(scene, :@access_pchm_ring)
      PokeAccess::Cursor.store(scene, :pchm_set, set)
      scene.instance_variable_set(:@access_pchm_ring, true)
      say_ring(view, turned ? true : false, turned ? PokeAccess::I18n.t(:pchm_set, :n => set + 1) : nil)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ring let go of its key loop.
    def self.ring_left; @open_ring = nil; end

    # A set opens from the list: its ring is read anew, with no number of its own, the list having said it.
    def self.ring_reset(scene)
      scene.instance_variable_set(:@access_pchm_ring, false)
      view = PokeAccess.sprite(scene, "setview")
      PokeAccess::Cursor.reset(view, :pchm_ring) if view
    end

    # The ring redrew under its own keys: what the cursor moved onto.
    def self.ring_moved(view)
      say_ring(view, true) if view.equal?(@open_ring)
    end

    # Says what the ring's cursor stands on, when it or what is said of it changed.
    # param lead what goes before it, or nil
    def self.say_ring(view, interrupt, lead = nil)
      text = ring_text(view)
      PokeAccess::Cursor.announce(view, :pchm_ring, [view.set, view.cursor, text], interrupt) do
        [lead, text].compact.join(", ")
      end
    end
  end
end

# The ring (PurifyChamberSetView), a sprite with its own cursor that redraws on each move; its keys are pbSetScreen's.
PokeAccess::Hooks.after_hook("PurifyChamberSetView", :refresh, :optional => true) do |view, _r, _a|
  PokeAccess::PurifyChamber.ring_moved(view)
end
PokeAccess::Hooks.before_hook("PurifyChamberScene", :pbSetScreen, :optional => true) do |scene, _a|
  PokeAccess::PurifyChamber.ring_opened(scene)
end
PokeAccess::Hooks.after_hook("PurifyChamberScene", :pbSetScreen, :optional => true, :hook_container => true) do |_s, _r, _a|
  PokeAccess::PurifyChamber.ring_left
end
PokeAccess::Hooks.after_hook("PurifyChamberScene", :pbOpenSetDetail, :optional => true) do |scene, _r, _a|
  PokeAccess::PurifyChamber.ring_reset(scene)
end

PokeAccess::Hooks.clear_info_on("PurifyChamberScene", :pbEnd)

# The set list (Window_PurifyChamberSets), drawn as gauges: the focused set's overview, said again as the list takes the
# keys back with what a swap, the ring or a question left in it.
PokeAccess::Hooks.before_hook("PurifyChamberScene", :pbChooseSet, :optional => true) do |scene, _a|
  win = PokeAccess.sprite(scene, "setwindow")
  PokeAccess::Cursor.reset(win, :cmd_focus) if win
end
PokeAccess::Menus.def_extractor("Window_PurifyChamberSets") do |win, i|
  PokeAccess::PurifyChamber.set_text(win.instance_variable_get(:@chamber), i, win.instance_variable_get(:@switching) == i)
end
