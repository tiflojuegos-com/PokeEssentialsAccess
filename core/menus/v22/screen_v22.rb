module PokeAccess
  # Shared v22 UI:: helpers: screens drive inactive windows the generic reader skips, so each screen's cursor
  # callback is hooked (on_nav) and its input loops' starts (on_loop), and UI::BaseScreen's show_* messages are read
  # for all of them.
  module V22
    # Speaks reader.call(visuals) after a visuals class's cursor callback, deduped per instance on [index, text];
    # binds nothing where the class is absent.
    # param method the cursor-moved method (set_index where a navigate loop skips refresh_on_index_changed)
    # param opts :looped => true for a screen that also moves the cursor while it is built, or as another screen gives
    #   it back: its line is left to on_loop until the first loop has started
    def self.on_nav(class_name, method = :refresh_on_index_changed, opts = {}, &reader)
      return unless PokeAccess::Engine.has?(class_name)
      PokeAccess::Hooks.after_hook(class_name, method) do |vis, _ret, _args|
        next if opts[:looped] && PokeAccess.ivar(vis, :@access_v22_looped).nil?
        say_entry(vis, (reader.call(vis) rescue nil))
      end
    end

    # Says a visuals' focused entry as each of its input loops starts, queued: the opening, and what a menu, a message
    # or a move just closed left under the cursor; silent while that line is still the last thing said.
    # param title a lambda giving what the first loop says before the entry, for a screen that has it written
    def self.on_loop(class_name, methods, title = nil, &reader)
      return unless PokeAccess::Engine.has?(class_name)
      methods.each do |meth|
        PokeAccess::Hooks.before_hook(class_name, meth, :optional => true) do |vis, _args|
          first = PokeAccess.ivar(vis, :@access_v22_looped).nil?
          vis.instance_variable_set(:@access_v22_looped, true)
          t = (reader.call(vis) rescue nil)
          next if t.nil? || t.to_s.empty? || (!first && still_heard?(vis, t))
          mark_entry(vis, t)
          lead = first && title ? (title.call(vis) rescue nil) : nil
          PokeAccess.speak(PokeAccess.sentences([lead, t].compact), false, :menu)
          heard(vis)
        end
      end
    end

    # Speaks t for the visuals' focused entry, interrupting, unless it is the [index, text] last said for them.
    def self.say_entry(vis, t)
      return if [(vis.index rescue nil), t] == PokeAccess.ivar(vis, :@access_v22_key)
      mark_entry(vis, t)
      PokeAccess.speak(t, true, :menu)
      heard(vis)
    end

    # Keeps t as the line said for the visuals' focused entry ([index, text]), so the cursor callback that follows on
    # the same entry stays silent (say_entry).
    def self.mark_entry(vis, t)
      vis.instance_variable_set(:@access_v22_key, [(vis.index rescue nil), t])
    end

    # Says what the action button does here ("Z: Sort pocket"), as the screen writes it beside the button's picture,
    # queued, when it differs from the last one said for these visuals and key hints are said.
    def self.say_action_hint(vis, painted)
      t = PokeAccess.clean(painted.to_s).sub(PokeAccess::KeyHints::KEY_TOKEN, "")
      return unless PokeAccess::Cursor.changed?(vis, :action_hint, t)
      return if t.empty? || !PokeAccess::Verbosity.hints?
      PokeAccess.speak("#{PokeAccess::KeyHints.key(:a, 'Z')}: #{t}", false, :menu)
      heard(vis)
    end

    # Says the mode a screen's own menu put it in, or that it left it, which only the cursor's picture shows.
    # param words the key said for each mode; leaving them all is normal mode
    def self.on_mode(class_name, words)
      return unless PokeAccess::Engine.has?(class_name)
      PokeAccess::Hooks.before_hook(class_name, :set_sub_mode, :optional => true) do |_vis, args|
        PokeAccess.speak(PokeAccess::I18n.t(words[args[0]] || :pc_mode_normal), true, :menu)
      end
    end

    # Marks what was just said as the screen's own reading of its focused entry, its last piece included (a price).
    def self.heard(vis)
      vis.instance_variable_set(:@access_v22_heard, PokeAccess.last_spoken)
    end

    # Whether the visuals' focused entry was last read as t and nothing else has been said since.
    def self.still_heard?(vis, t)
      said = PokeAccess.ivar(vis, :@access_v22_heard)
      return false if said.nil? || said != PokeAccess.last_spoken
      PokeAccess.ivar(vis, :@access_v22_key) == [(vis.index rescue nil), t]
    end
  end
end

# The in-screen messages, confirmations and choice prompts every v22 screen inherits from UI::BaseScreen. show_menu
# (also behind show_choice_from_menu_handler's question) and the price-multiplied quantity prompt paint their question
# through the visuals, past show_choice_message, so each is read on its own; the absent ones bind nothing. The older
# names the base keeps as aliases (pbDisplay, pbConfirm, pbShowCommands), which item effects and plugins call with the
# screen as their scene, run the bodies the aliases copied, past those hooks, so they are hooked by name too; so is the
# party screen's own pbShowCommands where it keeps one, its alias of the show_menu it inherits (its Evolve and Apply
# Status choices).
if PokeAccess::Engine.has?("UI::BaseScreen")
  [:show_message, :show_confirm_message, :show_confirm_serious_message, :show_choice_message].each do |meth|
    PokeAccess::Hooks.before_hook("UI::BaseScreen", meth) do |_screen, args|
      PokeAccess.say_screen_message(args)
    end
  end
  [:show_menu, :choose_number_as_money_multiplier].each do |meth|
    PokeAccess::Hooks.before_hook("UI::BaseScreen", meth, :optional => true) do |_screen, args|
      PokeAccess.say_screen_message(args)
    end
  end
  [:pbDisplay, :pbConfirm, :pbShowCommands].each do |meth|
    PokeAccess::Hooks.before_hook("UI::BaseScreen", meth, :optional => true) do |_screen, args|
      PokeAccess.say_screen_message(args)
    end
  end
  PokeAccess::Hooks.before_hook("UI::Party", :pbShowCommands, :optional => true) do |_screen, args|
    PokeAccess.say_screen_message(args)
  end if PokeAccess::Engine.has?("UI::Party") && UI::Party.instance_methods(false).map { |m| m.to_s }.include?("pbShowCommands")
end

# The questions the PC's visuals ask past the screen's own prompts: which box to jump to or store in, which wallpaper.
[:choose_box, :choose_box_wallpaper].each do |meth|
  PokeAccess::Hooks.before_hook("UI::PokemonStorageVisuals", meth, :optional => true) do |_vis, args|
    PokeAccess.say_screen_message(args)
  end
end

# And the one the Pokedex entry's area page asks: which region's map to see.
PokeAccess::Hooks.before_hook("UI::PokedexEntryVisuals", :show_choice_message, :optional => true) do |_vis, args|
  PokeAccess.say_screen_message(args)
end

# The v22 list of Pokedexes (UI::PokedexDexesVisuals), a command window its own reader says: each loop after the first,
# back from the Pokedex chosen, forgets the row it said, so it is said again.
PokeAccess::Hooks.before_hook("UI::PokedexDexesVisuals", :navigate, :optional => true) do |vis, _a|
  list = PokeAccess.sprite(vis, :dex_list)
  PokeAccess::Cursor.reset(list, :cmd_focus) if list && PokeAccess.ivar(vis, :@access_dex_list_ran)
  vis.instance_variable_set(:@access_dex_list_ran, true)
end

# The v22 party screen's help line ("Choose a Pokemon.", "Move to where?"), said on change, queued, as the older
# screens' pbSetHelpText.
PokeAccess::Hooks.after_hook("UI::PartyVisuals", :set_help_text, :optional => true) do |vis, _r, args|
  PokeAccess.say_party_help(vis, args[0])
end if PokeAccess::Engine.has?("UI::PartyVisuals")
