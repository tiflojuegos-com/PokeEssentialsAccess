module PokeAccess
  # Shared v22 UI:: helpers: screens drive inactive windows the generic reader skips, so each screen's cursor
  # callback is hooked (on_nav), and UI::BaseScreen's show_* messages are read for all of them.
  module V22
    # Speaks reader.call(visuals) after a visuals class's cursor callback, deduped per instance on [index, text];
    # binds nothing where the class is absent.
    # param method the cursor-moved method (set_index where a navigate loop skips refresh_on_index_changed)
    def self.on_nav(class_name, method = :refresh_on_index_changed, &reader)
      return unless PokeAccess::Engine.has?(class_name)
      PokeAccess::Hooks.after_hook(class_name, method) do |vis, _ret, _args|
        say_entry(vis, (reader.call(vis) rescue nil))
      end
    end

    # Speaks t for the visuals' focused entry, interrupting, unless it is the [index, text] last said for them.
    def self.say_entry(vis, t)
      return if [(vis.index rescue nil), t] == PokeAccess.ivar(vis, :@access_v22_key)
      mark_entry(vis, t)
      PokeAccess.speak(t, true, :menu)
    end

    # Keeps t as the line said for the visuals' focused entry ([index, text]), so the cursor callback that follows on
    # the same entry stays silent (say_entry).
    def self.mark_entry(vis, t)
      vis.instance_variable_set(:@access_v22_key, [(vis.index rescue nil), t])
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

# The v22 party screen's help line ("Choose a Pokemon.", "Move to where?"), said on change, queued, as the older
# screens' pbSetHelpText.
PokeAccess::Hooks.after_hook("UI::PartyVisuals", :set_help_text, :optional => true) do |vis, _r, args|
  PokeAccess.say_party_help(vis, args[0])
end if PokeAccess::Engine.has?("UI::PartyVisuals")
