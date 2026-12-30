module PokeAccess
  # Per-option help: the description an Options scene draws into @sprites["textbox"] on selection change, offered on
  # the info key.
  module OptionHelp
    # Read the same row as navigation. Reuse it while the focused value stays put, but retry a closing row
    # until the window has painted its label.
    def self.focused_row(opt, idx, val)
      return nil unless idx && idx >= 0 && PokeAccess.ivar(opt, :@options).is_a?(Array)
      cached = PokeAccess.ivar(opt, :@access_help_row)
      return cached[2] if cached && cached[0] == idx && cached[1] == val
      row = PokeAccess::Menus.focused_text(opt)
      opt.instance_variable_set(:@access_help_row, [idx, val, row]) if row && !row.empty?
      row
    end

    # A stock speech-frame sample is not help. Until the textbox proves it describes the option, both keys
    # repeat the row. With help, T reads the description and Ctrl+T still reads the current value.
    def self.read(scene)
      opt = PokeAccess.sprite(scene, "option")
      return if opt && opt.respond_to?(:active) && !opt.active
      idx = (opt.index rescue nil)
      val = (opt[idx] rescue nil)
      row = focused_row(opt, idx, val)
      d = (PokeAccess.sprite(scene, "textbox").text rescue nil)
      text = PokeAccess.clean(d.to_s)
      proven = PokeAccess.ivar(scene, :@access_help_ok)
      unless text.empty?
        seen = PokeAccess.ivar(scene, :@access_help_seen)
        scene.instance_variable_set(:@access_help_seen, [idx, val, text])
        if !proven && seen && seen[2] != text && (seen[0] != idx || seen[1] == val)
          proven = scene.instance_variable_set(:@access_help_ok, true)
        end
      end
      help = PokeAccess::KeyHints.localize(text, nil, true) if proven && !text.empty?
      PokeAccess::Info.set_info(:text, help || row, row) if row || help
      PokeAccess::Info.set_info(nil, nil) if proven && !row && !help
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# The selection change is pbChangeSelection in stock Essentials and updateDescription in some forks; both :optional
# (OptionHelp.read only stores, so a scene with both is harmless), and both write the focused option's own description,
# which needs no proof. A one-game scene is bound from its profile.
PokeAccess::Engine.scene_classes("PokemonOption_Scene", "PokemonOptionScene").each do |cn|
  # Opening clears the previous screen's information before the first option is read.
  PokeAccess::Hooks.before_hook(cn, :pbStartScene, :optional => true) { |_s, _a| PokeAccess::Info.set_info(nil, nil) }
  ["pbChangeSelection", "updateDescription"].each do |meth|
    PokeAccess::Hooks.after_hook(cn, meth.to_sym, :optional => true) do |scene, _r, _a|
      scene.instance_variable_set(:@access_help_ok, true)
      PokeAccess::OptionHelp.read(scene)
    end
  end

  # pbUpdate, for the era with neither method: per frame, so read's proof matters. A container: pbUpdate drives the
  # option window, whose own reader would be dropped as nested under a guard.
  PokeAccess::Hooks.after_hook(cn, :pbUpdate, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::OptionHelp.read(scene)
  end
end
PokeAccess::Engine.scene_classes("PokemonOption_Scene", "PokemonOptionScene").each do |cls|
  PokeAccess::Hooks.clear_info_on(cls, :pbEndScene)
end
