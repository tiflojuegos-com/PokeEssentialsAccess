module PokeAccess
  # An options screen on the info key: the description it draws into @sprites["textbox"], with the focused row on
  # Ctrl+T.
  module OptionHelp
    # The focused row as the cursor says it, kept while its value stands; one with no label yet (a closing row before
    # the window paints it) is asked again.
    def self.focused_row(opt, idx, val)
      return nil unless idx && idx >= 0 && PokeAccess.ivar(opt, :@options).is_a?(Array)
      cached = PokeAccess.ivar(opt, :@access_help_row)
      return cached[2] if cached && cached[0] == idx && cached[1] == val
      row = PokeAccess::Menus.focused_text(opt)
      opt.instance_variable_set(:@access_help_row, [idx, val, row]) if row && !row.empty?
      row
    end

    # Puts the focused option on the keys: T says its description and Ctrl+T its row, or both the row until the textbox
    # proves to describe the option. In most gen-6 games it is the sample of the speech frame, so the proof is a new text
    # at another index, or at the same index and value, counted from the value the last text was written with: a frame's
    # sample may be written again once any value changes. A profile that knows its textbox is help sets
    # @access_help_ok.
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
        same = seen && seen[0] == idx && seen[2] == text
        scene.instance_variable_set(:@access_help_seen, [idx, val, text]) unless same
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

    # Reads a scene whose textbox has just been written by its own method, or holds nothing but help: the text is the
    # focused option's description, with no proof needed.
    def self.described(scene)
      scene.instance_variable_set(:@access_help_ok, true)
      read(scene)
    end
  end
end

# The selection change is pbChangeSelection in stock Essentials and updateDescription in some forks; both :optional
# (OptionHelp only stores, so a scene with both is harmless). A one-game scene is bound from its profile.
PokeAccess::Engine.scene_classes("PokemonOption_Scene", "PokemonOptionScene").each do |cn|
  # Opening the screen lets go of what was on the info key.
  PokeAccess::Hooks.before_hook(cn, :pbStartScene, :optional => true) { |_s, _a| PokeAccess::Info.set_info(nil, nil) }
  ["pbChangeSelection", "updateDescription"].each do |meth|
    PokeAccess::Hooks.after_hook(cn, meth.to_sym, :optional => true) do |scene, _r, _a|
      PokeAccess::OptionHelp.described(scene)
    end
  end

  # pbUpdate keeps the focused row's value as it stands, and serves the era with neither method. A container: it drives
  # the option window, whose own reader would be dropped as nested under a guard.
  PokeAccess::Hooks.after_hook(cn, :pbUpdate, :optional => true, :hook_container => true) do |scene, _r, _a|
    PokeAccess::OptionHelp.read(scene)
  end
end
PokeAccess::Engine.scene_classes("PokemonOption_Scene", "PokemonOptionScene").each do |cls|
  PokeAccess::Hooks.clear_info_on(cls, :pbEndScene)
end
