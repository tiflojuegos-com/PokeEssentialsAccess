module PokeAccess
  # User settings in a key=value settings.ini, applied after the per-game constants so the player's choices win. Every
  # value is checked against its setting's kind: an unknown key or a value its kind does not take is dropped, and the
  # file is rewritten whenever it differs from what the settings now hold.
  module Settings
    FILE = "#{PokeAccess::Paths::DATA}/settings.ini"
    # The keys of the ini's bindings, a game button's and a mod key's.
    BIND_LINE = /\Abind_(\w+)\z/
    KEY_LINE = /\Akey_(\w+)\z/

    # Loads the ini over Config (creating it when missing) and rewrites it when it is not what Config now holds; one
    # that cannot be read is left as it is for the session (write). key_* lines override only the mod's own hotkeys; an
    # unknown action is ignored.
    def self.apply
      data = read
      @unread = data.nil?
      return if @unread
      PokeAccess::Config.settings.each do |s|
        v = data.key?(s.key.to_s) ? (PokeAccess::Config.parse(s, data[s.key.to_s]) rescue nil) : nil
        PokeAccess::Config.send("#{s.key}=", v) unless v.nil?
      end
      rb = {}
      data.each { |k, v| rb[$1.to_sym] = v.to_i if k =~ BIND_LINE && free_code?(v) }
      PokeAccess::Config.rebinds = rb unless rb.empty?
      set = {}
      data.each do |k, v|
        next unless k =~ KEY_LINE && mod_key?(sym = $1.to_sym, v)
        PokeAccess::Config.keys[sym] = v.to_i
        set[sym] = true
      end
      drop_taken_defaults(set)
      @own = lines
      held = checked(data)
      @sync = PokeAccess::KVSync.new(FILE, held)
      write unless (File.read(FILE) rescue nil) == render(filled(held), @sync.number)
    rescue StandardError => e
      PokeAccess.write_marker("settings apply: #{e.message}\n")
    end

    # True for a saved key code a binding may take: a key that no engine answer or fixed gesture reserves.
    def self.free_code?(value)
      key = PokeAccess::Keyboard.key_of(value.to_i)
      value.to_i > 0 && key > 0 && !PokeAccess::Remap::RESERVED.key?(key)
    end

    # True for a saved key code one of the mod's actions may take: its modifiers, no key with Alt.
    def self.mod_key?(sym, value)
      return false unless free_code?(value) && PokeAccess::Config::KEY_DEFAULTS.key?(sym)
      !(PokeAccess::Remap::PLAIN_KEYS.include?(sym) && PokeAccess::Keyboard.alt_code?(value.to_i))
    end

    # Unbinds each mod key still on its default that a saved binding already uses (a default new in this version on
    # a key the player gave to something else), so the saved binding keeps working; the remap menu can bind it again.
    # param set the mod keys the ini sets itself
    def self.drop_taken_defaults(set)
      keys = PokeAccess::Config.keys
      taken = (PokeAccess::Config.rebinds || {}).values
      keys.each { |s, c| taken.push(c) if set[s] }
      keys.keys.each { |s| keys[s] = nil if !set[s] && !keys[s].nil? && taken.include?(keys[s]) }
    end

    # Parses the ini into a string hash, nil when it cannot be read.
    def self.read
      h = {}
      PokeAccess::KVFile.each(FILE) { |k, v| h[k] = v } ? h : nil
    rescue StandardError => e
      PokeAccess.log_once("settings_read", e)
      nil
    end

    # The ini's data as the settings now stand, {key => text}: every setting, the rebinds and only the mod hotkeys moved
    # off their defaults, so a later default change still reaches every player.
    def self.lines
      out = {}
      PokeAccess::Config.settings.each { |s| out[s.key.to_s] = PokeAccess::Config.send(s.key).to_s }
      (PokeAccess::Config.rebinds || {}).each { |sym, code| out["bind_#{sym}"] = code.to_s }
      (PokeAccess::Config.keys || {}).each do |sym, code|
        out["key_#{sym}"] = code.to_s if code && PokeAccess::Config.key_defaults[sym] != code
      end
      out
    end

    # The ini's text for data like lines and the number of its save: every setting in declaration order, then the
    # rebinds and the mod hotkeys, each by name, and the last line (KVSync).
    def self.render(data, number)
      out = "# Configuracion del mod de accesibilidad\n" \
            "# volumenes 0-100; sound_nav off/basic/full; hide_unreachable off/unreachable/room/other_rooms; " \
            "route_limit effort/time/none; language auto o es/en/fr/pt/de/pl\n" \
            "#{PokeAccess::KVSync.number_line(number)}\n"
      PokeAccess::Config.settings.each { |s| out << "#{s.key}=#{data[s.key.to_s]}\n" }
      out << "# remap de controles (accion=codigo de tecla virtual de Windows, mas 4608 si es con Alt)\n"
      [BIND_LINE, KEY_LINE].each do |kind|
        data.keys.select { |k| k =~ kind }.sort.each { |k| out << "#{k}=#{data[k]}\n" }
      end
      out << "#{PokeAccess::KVSync::LAST_LINE}\n"
    end

    # Writes the ini as the settings now stand, joined with what it changed meanwhile (join); true once written, false
    # when it could not be, or when it could not be read either, so what it holds is not lost.
    # param reset :settings or :bindings when these have just been put back whole, which counts as setting them all here
    def self.write(reset = nil)
      data = @unread ? nil : read
      return false if data.nil?
      now = lines
      out = join(data, now, reset)
      @sync.write(out) { |number| PokeAccess::KVFile.write(FILE) { |f| f.write(render(out, number)) } }
      @own = now
      true
    rescue StandardError => e
      PokeAccess.log_once("settings_write", e)
      false
    end

    # The ini's lines, as read (KVSync), with those the session changed since its last write, or put back by a reset,
    # which leaves the language; the session itself goes on with its own. Of two bindings on one key, the one just
    # given it here stays.
    def self.join(data, now, reset)
      @own ||= {}
      @sync ||= PokeAccess::KVSync.new(FILE, {})
      (PokeAccess::VerbositySchemes.join_file rescue nil)
      out = @sync.join(checked(data))
      changed = now.keys.concat(@own.keys).concat(out.keys).uniq.select do |k|
        now[k] != @own[k] || (reset && k != "language" && reset == (binding?(k) ? :bindings : :settings))
      end
      changed.each { |k| out[k] = now[k] }
      given = changed.select { |k| binding?(k) }.map { |k| now[k] }
      out.delete_if { |k, v| v.nil? || (binding?(k) && !changed.include?(k) && given.include?(v)) }
      filled(out)
    end

    # The ini's lines with each setting they lack as it now stands.
    def self.filled(held)
      out = held.dup
      lines.each { |k, v| out[k] ||= v unless binding?(k) }
      out
    end

    # Whether a line of the ini is a binding's.
    def self.binding?(key)
      !!(key =~ BIND_LINE || key =~ KEY_LINE)
    end

    # The lines read from the ini that the settings would hold, as they would write them.
    def self.checked(data)
      out = {}
      data.each do |k, v|
        text = checked_line(k, v)
        out[k] = text unless text.nil?
      end
      out
    end

    # A line of the ini as the settings would write it, nil for one they would not hold: an unknown setting, a value its
    # kind does not take, a key no action can have, a mod hotkey on its default. A scheme's name stays while the file
    # of the schemes cannot be read.
    def self.checked_line(key, value)
      return free_code?(value) ? value.to_i.to_s : nil if key =~ BIND_LINE
      if key =~ KEY_LINE
        sym = $1.to_sym
        return mod_key?(sym, value) && PokeAccess::Config.key_defaults[sym] != value.to_i ? value.to_i.to_s : nil
      end
      row = PokeAccess::Config.settings.find { |s| s.key.to_s == key }
      parsed = row ? (PokeAccess::Config.parse(row, value) rescue nil) : nil
      return value if parsed.nil? && key == "verbosity" && PokeAccess::VerbositySchemes.unread?
      parsed.nil? ? nil : parsed.to_s
    end
  end
end
