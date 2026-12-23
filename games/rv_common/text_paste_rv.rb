module PokeAccess
  # Ctrl+V in the keyboard fields of the engine Reborn and Rejuvenation share, which sets the field's text whole with
  # the clipboard's in it, none of the insertions core echoes: what was pasted is said, or how many characters in a
  # masked field, and what the field was cut to when it did not all fit.
  module TextPasteRV
    # Keeps what a field held and where its cursor stood before its text is first set in a frame.
    def self.setting(win)
      return if PokeAccess.ivar(win, :@access_text_set)
      helper = PokeAccess.ivar(win, :@helper)
      win.instance_variable_set(:@access_text_set, [helper.text.to_s, helper.cursor])
    end

    # Says what Ctrl+V left in a field on the frame that pasted it, cutting in; nothing where it changed nothing. The
    # cursor's new place counts as heard, as a full field keeps its length and the paste would pass for a move of it.
    def self.follow(win)
      was = PokeAccess.ivar(win, :@access_text_set)
      return unless was
      win.instance_variable_set(:@access_text_set, nil)
      helper = PokeAccess.ivar(win, :@helper)
      return if !Input.triggerex?(:V) || helper.text == was[0]
      win.instance_variable_set(:@access_cursor, helper.cursor)
      PokeAccess.speak(pasted(win, was, helper), true)
    end

    # The line for a paste: the clipboard's characters the cursor went over, then the field's length when some were lost.
    def self.pasted(win, was, helper)
      clip = Input.clipboard.to_s.scan(/./m)
      moved = helper.cursor - was[1]
      shown = moved > 0 ? clip[0, moved] : clip
      line = if PokeAccess::TextEntry.hidden?(win)
               PokeAccess::I18n.t(:te_pasted_hidden, :n => shown.length)
             else
               PokeAccess::I18n.t(:te_pasted, :t => shown.join)
             end
      size = helper.text.scan(/./m).length
      lost = was[0].scan(/./m).length + clip.length - size
      lost > 0 ? "#{line}. #{PokeAccess::I18n.t(:te_pasted_cut, :n => size)}" : line
    end

    # Hooks the text a field is given whole and the keyboard field's frame.
    def self.bind
      PokeAccess::Hooks.before_hook("Window_TextEntry", :text=, :optional => true) do |win, _a|
        PokeAccess::TextPasteRV.setting(win)
      end
      PokeAccess::Hooks.after_hook("Window_TextEntry_Keyboard", :update, :optional => true,
                                   :hook_container => true) do |win, _r, _a|
        PokeAccess::TextPasteRV.follow(win)
      end
    end
  end
end

PokeAccess::TextPasteRV.bind if PokeAccess::DataRV.engine?
