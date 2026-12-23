module PokeAccess
  # The PC of the engine Reborn, Rejuvenation and Desolation share: the grab button with Ctrl held (or Deselect in a
  # marked slot's menu) marks and unmarks box slots for a multiselection, the scene's @aMultiSelectedMons of [box,
  # index] pairs, painted as an overlay on each marked Pokemon; Move multiselection and Mass Release act on them.
  module StorageRV
    # The marked slots, or nil where the PC keeps none.
    def self.marked(scene)
      m = PokeAccess.ivar(scene, :@aMultiSelectedMons)
      m.is_a?(Array) ? m : nil
    end

    # The word a box slot's line adds while the slot is marked, or nil.
    def self.mark_word(scene, index)
      m = marked(scene)
      box = (PokeAccess.ivar(scene, :@storage).currentBox rescue nil)
      (m && m.include?([box, index])) ? PokeAccess::I18n.t(:rv_pc_marked) : nil
    end

    # Says what the multiselection came to and leaves it as the slot's line, so that the box, taking the keys back, does
    # not cut it to say the slot again (Party.pc_still_heard?).
    def self.say(scene, key, vars = nil)
      PokeAccess.speak(PokeAccess::I18n.t(key, vars), true)
      scene.instance_variable_set(:@access_pc_line, PokeAccess.last_spoken)
    end

    # Says whether the slot the grab button toggled is marked now, its row kept for Ctrl+T as it stands.
    def self.toggled(scene, selected)
      box, index = selected
      pk = (PokeAccess.ivar(scene, :@storage)[box, index] rescue nil)
      PokeAccess::Party.slot_line(scene, index, nil, pk, nil, "") if pk
      say(scene, marked(scene).include?([box, index]) ? :rv_pc_marked : :rv_pc_unmarked)
    end

    # Select All (selectAll), which marks or unmarks each slot of the box with a grab of its own: how many it left
    # marked or unmarked, said once in place of a word per slot.
    def self.all_toggled(scene)
      before = (marked(scene) || []).length
      @batch = true
      r = yield
      n = (marked(scene) || []).length - before
      say(scene, n > 0 ? :rv_pc_all_marked : :rv_pc_all_unmarked, :n => n.abs) unless n == 0
      r
    ensure
      @batch = false
    end

    # Whether Select All is running.
    def self.batch?; @batch ? true : false; end

    # Hooks the grab, which marks or unmarks instead of taking the Pokemon when the multiselection changes, and Select
    # All.
    def self.bind
      PokeAccess::Hooks.around_hook("PokemonStorageScreen", :pbHold, :optional => true) do |screen, nxt, args|
        scene = PokeAccess.ivar(screen, :@scene)
        before = (PokeAccess::StorageRV.marked(scene) || []).dup
        r = nxt.call
        after = PokeAccess::StorageRV.marked(scene)
        changed = after && after != before && args[0].is_a?(Array) && !PokeAccess::StorageRV.batch?
        PokeAccess::StorageRV.toggled(scene, args[0]) if changed
        r
      end
      PokeAccess::Hooks.around_hook("PokemonStorageScreen", :selectAll, :optional => true) do |screen, nxt, _a|
        PokeAccess::StorageRV.all_toggled(PokeAccess.ivar(screen, :@scene)) { nxt.call }
      end
    end
  end
end

PokeAccess::StorageRV.bind if PokeAccess::DataRV.engine?

# A marked slot's line says so; a PC that keeps no multiselection marks nothing.
PokeAccess::Hooks.override(PokeAccess::Party, :slot_marks, :tag => "rv_common") do |_mod, original, args|
  word = PokeAccess::StorageRV.mark_word(args[0], args[1])
  word ? original.call + [word] : original.call
end
