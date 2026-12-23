# The per-key searcher of La Base de Sky (WindowTextEntryKeyboardPerKey), whose insert and delete bypass the keyboard
# window's, so its echoes are hooked by its own name; a character a full field turned away (false, or nil) is not said. Its
# insert is a hook_container, as the search it runs is hooked below.
PokeAccess::Hooks.after_hook("WindowTextEntryKeyboardPerKey", :insert, :optional => true,
                             :hook_container => true) do |w, r, args|
  PokeAccess::Keys.typing!
  c = args[0].to_s
  PokeAccess.speak(PokeAccess::TextEntry.char_text(c, w), true) if r && !c.empty?
end

PokeAccess::Hooks.around_hook("WindowTextEntryKeyboardPerKey", :delete, :optional => true) do |w, nxt, _a|
  PokeAccess::TextEntry.deleting(w) { nxt.call }
end

# What the field already holds as it opens over its question, or its text hidden all the while in a password box:
# pb_free_text_with_on_input(msgwindow, text, password, ...).
PokeAccess::Hooks.wrap_kernel("pb_free_text_with_on_input", "per_key_text_current", :around) do |args, nxt|
  PokeAccess::TextEntry.free_text(args[1], args[2]) { nxt.call }
end

# A copy that redefines update without super (the Sky fork) gets core's per-frame typing suppression and caret
# read here; hook_container, as update drives the insert and delete hooks above.
own_update = (PokeAccess.const_at("WindowTextEntryKeyboardPerKey").instance_methods(false).map { |m| m.to_sym }.include?(:update) rescue false)
if own_update
  PokeAccess::Hooks.after_hook("WindowTextEntryKeyboardPerKey", :update, :hook_container => true, :optional => true) do |win, _r, _a|
    if (win.active rescue true)
      PokeAccess::Keys.typing!
      PokeAccess::TextEntry.cursor_read(win)
    end
  end
end

# The list behind the question, which a search moves to the first match on each key (PokedexSearcher, BagSearcher): its
# lit row, said on the next frame, queued behind the key's own echo, and only when it changed.
module PokeAccess
  module SearchedList
    @list = nil

    # Notes the list a searcher has just looked through.
    def self.searched(searcher)
      dex = PokeAccess.ivar(searcher, :@dex_instance)
      @list = dex ? PokeAccess.sprite(dex, "pokedex") : PokeAccess.ivar(searcher, :@itemwindow)
    end

    # From the frame poller: says the noted list's row.
    def self.flush
      win = @list
      return unless win
      @list = nil
      PokeAccess::Menus.queue_next_read(win)
      PokeAccess::Menus.read_focus(win)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.after_hook("PokedexSearcher", :search_by_name, :optional => true) do |searcher, _r, _a|
  PokeAccess::SearchedList.searched(searcher)
end
PokeAccess::Hooks.after_hook("BagSearcher", :search_by_name, :optional => true) do |searcher, _r, _a|
  PokeAccess::SearchedList.searched(searcher)
end
PokeAccess::Frame.each_pulse { PokeAccess::SearchedList.flush }
