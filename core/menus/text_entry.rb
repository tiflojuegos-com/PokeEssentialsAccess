module PokeAccess
  # Keyboard text entry (naming). With USEKEYBOARDTEXTENTRY the player types on the physical keyboard,
  # so typed/deleted characters are echoed and the mod's global keys are suppressed while a field is active.
  module TextEntry
    # Runs a naming screen with Input.text_input on (modern mkxp-z starts it off and gen-6 scripts never set it),
    # restoring it afterwards; a runtime without the switch is left alone.
    def self.with_keyboard_input
      return yield unless Input.respond_to?(:text_input=)
      was = (Input.respond_to?(:text_input) ? Input.text_input : false) rescue false
      Input.text_input = true unless was
      begin
        yield
      ensure
        Input.text_input = false unless was
      end
    end

    # Speaks the character under a moved cursor while the text length is unchanged (plain left/right navigation).
    def self.cursor_read(win)
      helper = win.instance_variable_get(:@helper)
      return unless helper
      cur = (helper.cursor rescue nil)
      return if cur.nil?
      txt = (helper.text rescue "")
      len = txt.scan(/./m).length
      lastcur = win.instance_variable_get(:@access_cursor)
      lastlen = win.instance_variable_get(:@access_textlen)
      if !lastcur.nil? && cur != lastcur && len == lastlen
        c = txt.scan(/./m)[cur]
        PokeAccess.speak(c.nil? ? PokeAccess::I18n.t(:te_end) : char_text(c, win), true)
      end
      win.instance_variable_set(:@access_cursor, cur)
      win.instance_variable_set(:@access_textlen, len)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The signs the games' letter grids hold that no key types, by code point, each with the key of its spoken name; the
    # brackets and the four zodiac signs as the games' font draws them (a leaf, a flame, a drop and a bolt).
    SIGNS = {
      0x25 => :sgn_percent, 0x26 => :sgn_ampersand, 0x28 => :sgn_paren_open, 0x3E => :sgn_greater, 0x40 => :sgn_at,
      0x5F => :sgn_underscore, 0xB1 => :sgn_plus_minus, 0xB3 => :sgn_cubed, 0xB6 => :sgn_pilcrow,
      0xB9 => :sgn_superscript_one, 0xBB => :sgn_guillemet_close, 0xBC => :sgn_quarter, 0xBD => :sgn_half,
      0xBE => :sgn_three_quarters, 0xD7 => :sgn_times, 0xF7 => :sgn_divided, 0x2018 => :sgn_single_quote_open,
      0x2019 => :sgn_single_quote_close, 0x201C => :sgn_quote_open, 0x201D => :sgn_quote_close, 0x2022 => :sgn_bullet,
      0x2026 => :sgn_ellipsis, 0x25A1 => :mk_square, 0x25B3 => :mk_triangle, 0x25CB => :mk_circle,
      0x25CE => :sgn_double_circle, 0x2605 => :mk_star, 0x263D => :sgn_moon_waxing, 0x263E => :sgn_moon_waning,
      0x2648 => :sgn_leaf, 0x264C => :sgn_flame, 0x2650 => :sgn_bolt, 0x2652 => :sgn_drop, 0x2660 => :sgn_spade,
      0x2663 => :sgn_club, 0x2665 => :mk_heart, 0x2666 => :sgn_diamond, 0x2669 => :sgn_quarter_note,
      0x266A => :sgn_eighth_note, 0x266B => :sgn_beamed_notes, 0x2728 => :sgn_sparkles, 0xFD3E => :sgn_paren_open,
      0xFD3F => :key_paren_close
    }

    # A character as said: a space and a sign, which a screen reader leaves unsaid, by its name; any other as itself.
    # param win the field that holds it, whose masked text (hidden?) is said as the asterisks it paints
    def self.char_text(c, win = nil)
      return PokeAccess::I18n.t(:key_asterisk) if hidden?(win)
      return PokeAccess::I18n.t(:te_space) if c == " "
      code = (c.unpack("U*") rescue [])
      return c unless code.length == 1
      name = SIGNS[code[0]] || PokeAccess::ConfigMenu::CHAR_NAMES[code[0]]
      name ? PokeAccess::I18n.t(name) : c
    end

    @hiding = false

    # Whether a field masks its text, a password's: by its own mask character, or for being up in a password box's call.
    def self.hidden?(win)
      return true if @hiding
      win.respond_to?(:passwordChar) && !win.passwordChar.to_s.empty?
    end

    # Whether a password box's call is running (see hiding).
    def self.hiding?; @hiding; end

    # Runs a password box's call with what it holds kept from the voice, the painted strings and the session recorder.
    def self.hiding
      was = @hiding
      @hiding = true
      PokeAccess::Keys.typing!
      PokeAccess::PaintCapture.unseen { yield }
    ensure
      @hiding = was
    end

    # Runs a free-text field's call: what it already holds is said as it opens, or, in a password box, hidden (hiding).
    def self.free_text(current, password)
      return hiding { yield } if password
      free_text_opened(current)
      yield
    end

    # What a free-text field over a message (pbFreeText) already holds as it opens, queued behind the question; an
    # empty field says nothing.
    def self.free_text_opened(current)
      t = current.to_s
      PokeAccess.speak(PokeAccess::I18n.t(:nm_current, :t => t), false) unless t.strip.empty?
    end

    # What a deletion says: the character it took away, or that something was deleted when that is not known.
    # param win the field it was in (see char_text)
    def self.deleted_text(c, win = nil)
      return PokeAccess::I18n.t(:te_deleted) if c.nil? || c.empty?
      PokeAccess::I18n.t(:te_deleted_char, :c => char_text(c, win))
    end

    # The first character of before that after lost, the one a single deletion took away; nil if none was.
    def self.removed_char(before, after)
      a = before.to_s.scan(/./m)
      b = after.to_s.scan(/./m)
      return nil unless b.length < a.length
      i = 0
      i += 1 while i < b.length && a[i] == b[i]
      a[i]
    end

    # Runs a keyboard field's deletion (Window_TextEntry#delete, Backspace and Del alike), then says what it took
    # away (deleted) unless it answered false.
    def self.deleting(win)
      before = (win.instance_variable_get(:@helper).text rescue nil)
      r = yield
      deleted(win, before) unless r == false
      r
    end

    # Says the character a deletion took from a field whose text was before, or that something was deleted where the
    # field keeps no helper to tell; nothing when its text did not shrink.
    def self.deleted(win, before)
      PokeAccess::Keys.typing!
      after = (win.instance_variable_get(:@helper).text rescue nil)
      known = !(before.nil? || after.nil?)
      c = known ? removed_char(before, after) : nil
      PokeAccess.speak(deleted_text(c, win), true) unless known && c.nil?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Speaks a keyboard naming screen's opening around its opener: the caption from its arguments, then the text it
    # paints (hint sentences gated), minus the question or sign a build also paints.
    # param args the opener's (helptext, minlength, maxlength, initialText, subject, pokemon)
    def self.opening(args)
      PokeAccess.speak(PokeAccess::CursorNaming.caption(args[0], args[3], args[4], args[5]), false)
      PokeAccess::PaintCapture.arm(:entry_caption)
      begin
        yield
      ensure
        q = PokeAccess.clean(args[0].to_s)
        sign = args[4].to_i == 2 ? PokeAccess.clean(PokeAccess::Party.sign((args[5].gender rescue nil)).to_s) : nil
        rows = (PokeAccess::PaintCapture.take(:entry_caption) || []).reject do |r|
          c = PokeAccess.clean(r.to_s)
          c == q || (sign && !sign.empty? && c == sign)
        end
        t = PokeAccess::KeyHints.gate_sentences(PokeAccess::PaintCapture.text(rows))
        PokeAccess.speak(t, false) unless t.to_s.strip.empty?
      end
    end
  end
end

# The free-text field (pbFreeText(msgwindow, currenttext, ...)). The password flag is its one true or false argument:
# third in the stock order, last in Rejuvenation's (after maxlength and width).
PokeAccess::Hooks.wrap_kernel("pbFreeText", "free_text_current", :around) do |args, nxt|
  password = (args[2..-1] || []).find { |a| a == true || a == false }
  PokeAccess::TextEntry.free_text(args[1], password) { nxt.call }
end

# Echo each inserted character (insert is inherited by the keyboard window); one a full field turned away (false)
# is not said.
PokeAccess::Hooks.after_hook("Window_TextEntry", :insert) do |w, r, args|
  PokeAccess::Keys.typing!
  c = args[0].to_s
  PokeAccess.speak(PokeAccess::TextEntry.char_text(c, w), true) unless c.empty? || r == false
end

# Announce deletions with the character deleted (TextEntry.deleting).
PokeAccess::Hooks.around_hook("Window_TextEntry", :delete) do |w, nxt, _a|
  PokeAccess::TextEntry.deleting(w) { PokeAccess::Hooks.guarded(:delete) { nxt.call } }
end

# Suppresses mod commands while a text field updates (the keyboard subclass overrides update without super). A
# container: update calls insert and delete, whose hooks would be dropped as nested under a guard.
["Window_TextEntry_Keyboard", "Window_TextEntry"].each do |cn|
  PokeAccess::Hooks.after_hook(cn, :update, :hook_container => true) do |win, _r, _a|
    if (win.active rescue true)
      PokeAccess::Keys.typing!
      PokeAccess::TextEntry.cursor_read(win)
    end
  end
end

module PokeAccess
  # Cursor-mode naming (PokemonEntryScene2): a character grid with mode tabs and Back/OK, driven by @cursorpos and
  # @mode with no command window.
  module CursorNaming
    # The mode tabs by layout size: four in the modern layout, three (no accents) in the gen-6 one.
    MODE_KEYS = { 3 => [:nm_upper, :nm_lower, :nm_symbols],
                  4 => [:nm_upper, :nm_lower, :nm_accents, :nm_symbols] }

    # Speaks the focused character or control on a cursor or mode change, and echoes an insert or delete (the
    # character deleted), then any cursor move it caused (onto OK when the name is full); a letter put in a full name
    # takes the last one's place, its length the same. A tab changed under the cursor is named first.
    def self.poll(scene)
      mode = PokeAccess.ivar_i(scene, :@mode)
      pos = PokeAccess.ivar(scene, :@cursorpos)
      txt = (scene.instance_variable_get(:@helper).text rescue "").to_s
      len = txt.scan(/./m).length
      lastlen = scene.instance_variable_get(:@access_len)
      lastpos = scene.instance_variable_get(:@access_pos)
      lastmode = scene.instance_variable_get(:@access_mode)
      lasttext = scene.instance_variable_get(:@access_text)
      if !lastlen.nil? && txt != lasttext
        say = if len >= lastlen
                PokeAccess::TextEntry.char_text(txt.scan(/./m)[-1].to_s)
              else
                PokeAccess::TextEntry.deleted_text(PokeAccess::TextEntry.removed_char(lasttext, txt))
              end
        PokeAccess.speak(say, true)
        tab = (lastmode.nil? || mode == lastmode) ? nil : mode_key(scene, mode)
        if tab && !pos.nil?
          PokeAccess.speak("#{PokeAccess::I18n.t(tab)}. #{focus_text(scene, mode, pos)}", false)
        elsif !pos.nil? && pos != lastpos
          PokeAccess.speak(focus_text(scene, mode, pos), false)
        end
      elsif !pos.nil? && (pos != lastpos || mode != lastmode)
        t = focus_text(scene, mode, pos)
        tab = (lastpos.nil? || mode == lastmode || pos < 0) ? nil : mode_key(scene, mode)
        PokeAccess.speak(tab ? "#{PokeAccess::I18n.t(tab)}. #{t}" : t, !lastpos.nil?)
      end
      scene.instance_variable_set(:@access_pos, pos)
      scene.instance_variable_set(:@access_mode, mode)
      scene.instance_variable_set(:@access_len, len)
      scene.instance_variable_set(:@access_text, txt)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The screen's opening line from pbStartScene's arguments: its help text, a Pokemon's sex sign and the box's
    # starting text, labelled as such.
    # param subject the screen's subject kind (2 is a Pokemon)
    def self.caption(helptext, initial, subject, pokemon)
      parts = [PokeAccess.clean(helptext.to_s)]
      parts.push(PokeAccess::Party.gender_glyph(pokemon).to_s) if subject.to_i == 2
      parts.push(PokeAccess::I18n.t(:nm_current, :t => initial.to_s)) unless initial.to_s.strip.empty?
      parts.reject { |p| p.strip.empty? }.join(" ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The spoken label of the focused element: a control name, or the grid character at the cursor.
    def self.focus_text(scene, mode, pos)
      if pos.to_i < 0
        k = control_key(scene, pos)
        return k ? PokeAccess::I18n.t(k) : ""
      end
      chars = (scene.class.send(:class_variable_get, :@@Characters)[mode][0] rescue nil)
      PokeAccess::TextEntry.char_text(chars ? chars[pos].to_s : "")
    end

    # The i18n key of a character tab by its mode number, from the tabs this layout has; nil past them.
    def self.mode_key(scene, mode)
      n = (scene.class.send(:class_variable_get, :@@Characters).length rescue 4)
      keys = MODE_KEYS[n]
      keys ? keys[mode.to_i] : nil
    end

    # The i18n key for a control by its negative cursor position: -2 Back, -1 OK, and before them the tabs, counted
    # from the game's @@Characters (-6..-3 for four, -5..-3 for three).
    def self.control_key(scene, pos)
      return :nm_back if pos == -2
      return :nm_ok if pos == -1
      n = (scene.class.send(:class_variable_get, :@@Characters).length rescue 4)
      keys = MODE_KEYS[n]
      return nil unless keys
      i = pos + n + 2
      (i >= 0 && i < n) ? keys[i] : nil
    end
  end
end

PokeAccess::Hooks.after_hook("PokemonEntryScene2", :pbUpdate) do |scene, _r, _a|
  (PokeAccess::Keys.typing! rescue nil)
  PokeAccess::CursorNaming.poll(scene)
end

# The whole naming screen runs inside PokemonEntry#pbStartScreen, so the keyboard switch wraps it there; not
# guarded, since the hooks it drives must fire.
PokeAccess::Hooks.around_hook("PokemonEntry", :pbStartScreen, :optional => true) do |_s, nxt, _a|
  PokeAccess::TextEntry.with_keyboard_input { nxt.call }
end

# The keyboard screen's opening caption and painted text (TextEntry.opening).
PokeAccess::Hooks.around_hook("PokemonEntryScene", :pbStartScene, :optional => true) do |_s, nxt, args|
  PokeAccess::TextEntry.opening(args) { nxt.call }
end
PokeAccess::Hooks.around_hook("PokemonEntryScene2", :pbStartScene, :optional => true) do |_scene, nxt, args|
  PokeAccess.speak(PokeAccess::CursorNaming.caption(args[0], args[3], args[4], args[5]), false)
  nxt.call
end
