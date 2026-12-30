module PokeAccess
  # Uranium's Black/White options: its own SliderOption can paint a word instead of its floor (lowtext: the
  # autosave slider's "Off"), and the scene writes each row's help from its @HELPTEXT list, not into a textbox.
  module UraniumOptions
    # The word a slider paints at its floor, or nil where it paints the number.
    def self.floor_word(o, v)
      low = (o.lowtext rescue nil)
      (low && v == o.optstart) ? low.to_s : nil
    end

    # Puts the focused row's help from the scene's @HELPTEXT on T, and the row on Ctrl+T; while descriptions are said,
    # the help is spoken after the row as it changes. nil where the scene keeps no such list.
    def self.help(scene)
      list = PokeAccess.ivar(scene, :@HELPTEXT)
      return nil unless list.is_a?(Array)
      opt = PokeAccess.sprite(scene, "option")
      return true if opt.respond_to?(:active) && !opt.active
      idx = (opt.index rescue nil)
      text = idx ? PokeAccess.clean(list[idx].to_s) : ""
      return true if text.empty?
      PokeAccess::Info.set_info(:text, text, PokeAccess::OptionHelp.focused_row(opt, idx, (opt[idx] rescue nil)))
      fresh = PokeAccess::Cursor.changed?(scene, :ura_opt_help, idx)
      PokeAccess.speak(text, false) if fresh && PokeAccess::Verbosity.descriptions?
      true
    end
  end
end

PokeAccess::Game.define("uranium") do
  override("PokeAccess::Options", :value_of) do |_mod, original, args|
    PokeAccess::UraniumOptions.floor_word(args[0], args[1]) || original.call
  end
  override("PokeAccess::OptionHelp", :read) do |_mod, original, args|
    PokeAccess::UraniumOptions.help(args[0]) || original.call
  end
end
