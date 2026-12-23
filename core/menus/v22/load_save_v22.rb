module PokeAccess
  # v22 load screen (UI::LoadVisuals) and save screen (UI::SaveVisuals): the focused command or save slot, with a
  # slot's summary from save_data ([filename, hash], the hash holding :player, :map_factory and :stats).
  module LoadSaveV22
    # A one-line summary of a save data hash as its panel shows it, top to bottom, with the saved team as its icons
    # show it, or the empty-slot label.
    # param clock the stats' time the panel writes: played (the load screen), or awake (the save screen)
    def self.slot_summary(hash, clock = :play_time)
      return new_slot unless hash.is_a?(Hash)
      pl = hash[:player]
      st = hash[:stats]
      parts = []
      parts.push(PokeAccess::I18n.t(:load_save, :name => pl.name)) if pl && (pl.name rescue nil)
      parts.push(place(hash))
      badges = (pl.badge_count rescue nil)
      parts.push(PokeAccess::LoadPanel.badges_text(badges)) if badges
      seen = (pl.pokedex.seen_count rescue nil)
      parts.push(PokeAccess::I18n.t(:load_dex, :n => seen)) if seen
      hm = PokeAccess::Util.playtime_parts((st.send(clock).to_i rescue (st.play_time.to_i rescue nil)))
      parts.push(PokeAccess::I18n.t(:load_play, :h => hm[0], :m => hm[1])) if hm
      parts.push(saved_on(st))
      team = (PokeAccess::LoadPanel.team(pl) if pl)
      parts.push(team) if team
      parts.compact!
      parts.empty? ? PokeAccess::I18n.t(:pc_empty) : parts.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The place a save was made in, with the names and figures its map's name asks for, or nil.
    def self.place(hash)
      name = pbGetMapNameFromId(hash[:map_factory].map.map_id).to_s
      name = name.gsub(/\\PN/) { hash[:player].name.to_s }
      name = name.gsub(/\\v\[(\d+)\]/) { hash[:variables][$~[1].to_i].to_s }
      name = PokeAccess.clean(name)
      name.empty? ? nil : PokeAccess::I18n.t(:load_at, :map => name)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The day a save was made, in the order its panel writes it, or nil when the save does not hold it.
    def self.saved_on(stats)
      at = (stats.real_time_saved rescue nil)
      return nil if at.nil? || at == 0
      us = (System.user_language[3..4] == "US" rescue false)
      time = Time.at(at)
      PokeAccess::I18n.t(:load_saved_on, :date => (us ? [time.month, time.day, time.year] : [time.day, time.month, time.year]).join("/"))
    end

    # What the free slot past the last save writes, or the empty-slot label.
    def self.new_slot
      t = PokeAccess.clean((_INTL("Create a new save file") rescue "").to_s)
      t.empty? ? PokeAccess::I18n.t(:pc_empty) : t
    end

    # What the save screen writes over its panels: before a file is chosen, when the game was last saved; while
    # choosing, how the focused file differs from this game, and its number.
    def self.save_header(rows)
      PokeAccess::PaintCapture.cells(rows).map { |c| c.join(". ") }.join(". ")
    end

    # The save screen's focused slot, or the game about to be saved before a slot is chosen, with what is written over
    # it.
    def self.save_line(vis, hash)
      header = PokeAccess.ivar(vis, :@access_save_header).to_s
      PokeAccess.sentences([slot_summary(hash, :real_play_time), header])
    end

    # Says the save screen's focused slot.
    def self.say_slot(vis, interrupt)
      sd = PokeAccess.ivar(vis, :@save_data)
      i  = (vis.index rescue nil)
      return unless sd && i
      PokeAccess.speak(save_line(vis, (sd[i] ? sd[i][1] : nil)), interrupt)
      PokeAccess::V22.heard(vis)
    end

    # The loop that chooses the slot taking the keys: the focused slot again, queued, unless it is still the last thing
    # said (back from a declined question), then the help line.
    def self.choosing_slot(vis)
      say_slot(vis, false) unless PokeAccess.ivar(vis, :@access_v22_heard) == PokeAccess.last_spoken
      PokeAccess.speak_clean(_INTL("Choose a file to save in."), false)
    end

    # The number of the save on the Continue panel, with their total from medium.
    def self.slot_number(slot, total)
      key = PokeAccess::Verbosity.keep?(:positions, :medium) ? :load_slot : :load_slot_bare
      PokeAccess::I18n.t(key, :n => slot + 1, :tot => total)
    end

    # The title screen's focused command, with the save it would load on Continue, numbered when there are several.
    def self.command_line(vis)
      cmds = PokeAccess.ivar(vis, :@commands)
      idx  = PokeAccess.ivar(vis, :@index)
      return nil unless cmds && idx
      parts = [cmds[idx]]
      if idx == :continue
        sd   = PokeAccess.ivar(vis, :@save_data)
        slot = (vis.slot_index rescue nil)
        hash = (sd && slot && sd[slot] ? sd[slot][1] : nil)
        parts.push(slot_number(slot, sd.length)) if hash && sd.length > 1
        parts.push(slot_summary(hash)) if hash
      end
      PokeAccess::Util.join_parts(parts)
    end
  end
end

# In-game save: the game about to be saved as the screen opens, the focused slot's summary as the cursor moves and on
# going back to the loop that chooses the slot, and that loop's help line. Once saved, the slot is shown again under
# "X saved the game.", which is said alone, its summary having been read already.
if PokeAccess::Engine.has?("UI::SaveVisuals")
  PokeAccess::Hooks.on_paint("UI::SaveVisuals", :refresh_overlay, :optional => true) do |vis, rows, _args|
    vis.instance_variable_set(:@access_save_header, PokeAccess::LoadSaveV22.save_header(rows))
  end
  PokeAccess::Hooks.before_hook("UI::Save", :start_screen, :optional => true) do |screen, _args|
    data = PokeAccess.ivar(screen, :@current_save_data)
    PokeAccess.speak(PokeAccess::LoadSaveV22.save_line(PokeAccess.ivar(screen, :@visuals), data[1]), false) if data
  end
  PokeAccess::Hooks.around_hook("UI::Save", :save_game, :optional => true) do |screen, nxt, _args|
    vis = PokeAccess.ivar(screen, :@visuals)
    begin
      vis.instance_variable_set(:@access_saving, true) if vis
      nxt.call
    ensure
      vis.instance_variable_set(:@access_saving, nil) if vis
    end
  end
  PokeAccess::Hooks.after_hook("UI::SaveVisuals", :set_index, :hook_container => true) do |vis, _ret, _args|
    PokeAccess::LoadSaveV22.say_slot(vis, true) unless PokeAccess.ivar(vis, :@access_saving)
  end
  PokeAccess::Hooks.before_hook("UI::SaveVisuals", :navigate, :optional => true) do |vis, _args|
    PokeAccess::LoadSaveV22.choosing_slot(vis)
  end
end

# Title screen: the focused command (Continue/New Game/Options...), plus the save summary on Continue, as the cursor
# moves and as the screen takes the keys, on opening and back from a command's own screen.
PokeAccess::V22.on_nav("UI::LoadVisuals", :set_index) { |vis| PokeAccess::LoadSaveV22.command_line(vis) }
PokeAccess::V22.on_loop("UI::LoadVisuals", [:navigate]) { |vis| PokeAccess::LoadSaveV22.command_line(vis) }

# Left/right on Continue cycle the slot (set_slot_index): its number (and total from medium) and its summary.
PokeAccess::Hooks.after_hook("UI::LoadVisuals", :set_slot_index) do |vis, _ret, _args|
  sd   = PokeAccess.ivar(vis, :@save_data)
  slot = (vis.slot_index rescue nil)
  next unless sd && slot
  hash = (sd[slot] ? sd[slot][1] : nil)
  number = PokeAccess::LoadSaveV22.slot_number(slot, sd.length)
  PokeAccess.speak("#{number}. #{PokeAccess::LoadSaveV22.slot_summary(hash)}", true)
end if PokeAccess::Engine.has?("UI::LoadVisuals")

# A save deleted: the cursor's setting to what is left is mute (the guard of an after hook), as the loop that starts
# again says it behind the message.
PokeAccess::Hooks.after_hook("UI::LoadVisuals", :refresh_after_save_file_deleted, :optional => true) do |_v, _r, _a|
  nil
end
