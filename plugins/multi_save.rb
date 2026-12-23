module PokeAccess
  # Multi Save ("Auto Multi Save" and "Multi Save"): the detail box beside the slot list (empty, or the save's date,
  # map and play time), rebuilt every frame and said queued after the slot label; and the load screen's Continue row.
  module MultiSave
    # The Continue row as most copies write it, the file between two arrows: " <- File A -> ".
    FILE_ROW = /\A\s*<-\s*(.+?)\s*->\s*\z/

    # The Continue row in words, the arrows, written in it or drawn beside it (beside?), as the keys that change the file;
    # any other row untouched.
    def self.file_row(text, win = nil)
      row = text.to_s.strip
      return text if row.empty?
      file = row[FILE_ROW, 1] || (beside?(win) ? row : nil)
      file ? PokeAccess::I18n.t(:ams_file_row, :file => file) : text
    end

    # Hands the load menu's window its scene, where there is a save to continue, for beside? to look for the arrows.
    def self.menu_built(scene, continue)
      win = PokeAccess.sprite(scene, "cmdwindow")
      win.instance_variable_set(:@access_load_scene, scene) if win && continue
    end

    # Whether the window's cursor is on the Continue row, its first, with the arrows drawn beside it as sprites. They are
    # looked for as the first row is said: Infinite Fusion hides them on the other rows, and shows them only after.
    def self.beside?(win)
      scene = win ? PokeAccess.ivar(win, :@access_load_scene) : nil
      return false unless scene
      if PokeAccess.ivar(win, :@access_arrows).nil?
        arrow = PokeAccess.sprite(scene, "leftarrow")
        win.instance_variable_set(:@access_arrows, arrow && arrow.visible ? true : false)
      end
      PokeAccess.ivar(win, :@access_arrows) && win.index == 0
    end

    # Says the slot's detail box, its markup-separated fields turned into pauses (clean_fields).
    def self.slot_info(scene, text)
      t = PokeAccess.clean_fields(text)
      return if t.empty?
      PokeAccess::Cursor.reset(scene, :ams_slot) if moving?
      PokeAccess::Cursor.announce(scene, :ams_slot, t, false) { t }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Arms or disarms the slot submenu's question: the first message window slotSelectCommands lays out is its own.
    def self.asking(on); @asking = on; end

    # Says, queued ahead of the slot list, the question the submenu opens its message window with ("Which slot to
    # save in?", each copy in its own words); only the first window laid out after asking.
    def self.question(text)
      return unless @asking
      @asking = false
      t = PokeAccess.clean(text.to_s)
      PokeAccess.speak(t, false) unless t.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The keys the slot list moves on (a vertical Window_CommandPokemonEx that also pages with JUMPUP/JUMPDOWN).
    KEYS = [:UP, :DOWN, :JUMPUP, :JUMPDOWN]

    # Whether the cursor just moved (one of KEYS pressed this frame), which tells a new slot from a redraw, since
    # every empty slot reads alike (the index is a local of the plugin's loop).
    def self.moving?
      KEYS.any? do |name|
        k = (Input.const_get(name) rescue nil)
        k && (Input.trigger?(k) || Input.repeat?(k))
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

# The slot submenu (slotSelectCommands, shared by every copy) resets the dedup on entry and exit, so the detail is
# read again under its question and back on the list; the question is armed to be said as its window is laid out.
PokeAccess::Hooks.around_hook("PokemonSaveScreen", :slotSelectCommands, :optional => true) do |screen, nxt, _a|
  scene = PokeAccess.ivar(screen, :@scene)
  PokeAccess::Cursor.reset(scene, :ams_slot) if scene
  PokeAccess::MultiSave.asking(true)
  begin
    nxt.call
  ensure
    PokeAccess::MultiSave.asking(false)
    PokeAccess::Cursor.reset(scene, :ams_slot) if scene
  end
end

# Every copy lays its question window out with pbBottomLeftLines as soon as it is built.
PokeAccess::Hooks.wrap_kernel("pbBottomLeftLines", "multi_save_question", :before) do |args, _r|
  PokeAccess::MultiSave.question((args[0].text rescue nil))
end

PokeAccess::Hooks.before_hook("PokemonSave_Scene", :pbUpdateSlotInfo, :optional => true) do |scene, args|
  PokeAccess::MultiSave.slot_info(scene, args[0])
end

# A container, as core's own hook on it: the panels painted inside are read from their paint.
PokeAccess::Hooks.after_hook("PokemonLoad_Scene", :pbStartScene, :optional => true, :hook_container => true) do |scene, _r, args|
  PokeAccess::MultiSave.menu_built(scene, args[1])
end
PokeAccess::Hooks.override(PokeAccess::Menus, :focused_text, :tag => "multi_save") do |_m, original, args|
  PokeAccess::MultiSave.file_row(original.call, args[0])
end
