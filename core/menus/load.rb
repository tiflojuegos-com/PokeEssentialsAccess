# Load screen: the continue panel is spoken as the screen opens, from its own paint (else a summary composed from
# the save), then the saved team; opening also forgets the current map, so loading onto it still announces it.
module PokeAccess
  module LoadPanel
    # The map id of the save: always the final argument.
    def self.map_id(args); args.last; end

    # The play time in seconds, from whichever middle argument carries it, or nil.
    def self.seconds(args)
      (args[3..-2] || []).each do |a|
        s = PokeAccess::Util.playtime_seconds_of(a)
        return s if s
      end
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The badge count as the composed summary words it.
    def self.badges_text(nb); PokeAccess::I18n.t(:tr_badges, :n => nb); end

    # Parts a profile appends: what its own panel draws that is not text (icons). Empty by default.
    def self.extras(_trainer, _args); []; end

    # Whether a panel is the one that continues the save: by its flag, or by the id Rejuvenation 14 gives each panel.
    def self.continue?(panel)
      (PokeAccess.ivar(panel, :@isContinue) || PokeAccess.ivar(panel, :@id) == :Continue) ? true : false
    end

    # Brackets a panel's refresh: a continue panel keeps its painted lines, minus its title (the focused command).
    def self.capture(panel)
      return yield unless continue?(panel)
      ret = nil
      pairs = PokeAccess::PaintCapture.sample { ret = yield }
      title = PokeAccess.clean(PokeAccess.ivar(panel, :@title).to_s)
      lines = lines_of(pairs.reject { |p| PokeAccess.clean(p[0].to_s) == title })
      panel.instance_variable_set(:@access_lines, lines) unless lines.empty?
      ret
    end

    # The panel's lines from its paint, each row joined left to right; a profile may split a shared row.
    def self.lines_of(pairs)
      PokeAccess::PaintCapture.lines(pairs)
    end

    # The lines the scene's continue panel painted, or an empty list.
    def self.painted(scene)
      sprites = PokeAccess.ivar(scene, :@sprites)
      return [] unless sprites.is_a?(Hash)
      panel = sprites.values.find { |s| PokeAccess.ivar(s, :@access_lines) }
      panel ? PokeAccess.ivar(panel, :@access_lines) : []
    end

    # The saved team as its icons show it: the species, or an egg.
    # param shiny true where the screen's icons show a shiny one in its colours
    def self.team(trainer, shiny = false)
      team_line((trainer.party rescue nil), shiny)
    end

    # The team line for the Pokemon a screen draws as icons, species (with what its icon's colour tells, Party.icon_tint)
    # or egg each (with the marks its icon carries, Party.egg_word); nil for none.
    # param shiny true where the icons show a shiny one in its colours (Party.shiny_icon?), which it then says
    def self.team_line(party, shiny = false)
      return nil unless party.is_a?(Array) && !party.empty?
      names = party.map do |pk|
        next PokeAccess::Party.egg_word(pk) if (pk.egg? rescue false)
        name = [PokeAccess::Data.species_name(pk.species), PokeAccess::Party.icon_tint(pk)].compact.join(" ")
        told = shiny && PokeAccess::Party.shiny?(pk) && PokeAccess::Party.shiny_icon?(pk)
        told ? "#{name} #{PokeAccess::I18n.t(:pk_shiny)}" : name
      end
      PokeAccess::I18n.t(:load_party, :list => names.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Continue has its own painted summary. When the game opens a separate save chooser (or has no save yet),
    # the title menu has no summary. Keep its actual command available until the chooser takes over.
    def self.publish(scene)
      win = PokeAccess.sprite(scene, "cmdwindow")
      return if win && win.respond_to?(:active) && !win.active
      index = (win.index rescue nil)
      summary = PokeAccess.ivar(scene, :@access_summary).to_s
      return unless PokeAccess::Cursor.changed?(scene, :load_info, [win, index, summary])
      text = summary if index == 0 && !summary.empty?
      if summary.empty? && index && index >= 0
        text = PokeAccess.clean(PokeAccess::Menus.row_words(PokeAccess::Menus.focused_text(win)).to_s)
      end
      text && !text.empty? ? PokeAccess::Info.set_info(:text, text, text) : PokeAccess::Info.clear_text
    end

    # The menu's command loop starts over its window: from the second time on, back from what a row opened, its row is
    # forgotten, so that it is said again.
    def self.menu_runs(win)
      return if win.nil?
      PokeAccess::Cursor.reset(win, :cmd_focus) if PokeAccess.ivar(win, :@access_menu_ran)
      win.instance_variable_set(:@access_menu_ran, true)
    end

    # The spoken summary of the save on offer, or nil when there is none to continue.
    def self.summary(args, scene = nil)
      return nil unless args[1] && args[2]
      trainer = args[2]
      lines = painted(scene)
      parts = lines.empty? ? [composed(trainer, args)] : lines.dup
      parts.push(team(trainer, true))
      parts.concat((extras(trainer, args) rescue []))
      parts.compact.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The panel's content worded by the mod, from the save's own data.
    def self.composed(trainer, args)
      parts = [PokeAccess::I18n.t(:load_save, :name => trainer.name)]
      nb = PokeAccess.attr_of(trainer, :numbadges, :badge_count)
      parts.push(badges_text(nb)) if nb
      seen = (trainer.pokedex.seen_count rescue nil)
      parts.push(PokeAccess::I18n.t(:load_dex, :n => seen)) if seen
      hm = PokeAccess::Util.playtime_parts(seconds(args))
      parts.push(PokeAccess::I18n.t(:load_play, :h => hm[0], :m => hm[1])) if hm
      nm = (PokeAccess::Locator.map_name(map_id(args)) rescue nil)
      parts.push(PokeAccess::I18n.t(:load_at, :map => nm)) if nm && !nm.to_s.empty?
      parts.join(", ")
    end
  end
end

PokeAccess::Hooks.around_hook("PokemonLoadPanel", :refresh, :optional => true) do |panel, nxt, _a|
  PokeAccess::LoadPanel.capture(panel) { nxt.call }
end

PokeAccess::Engine.scene_classes("PokemonLoadScene", "PokemonLoad_Scene").each do |cls|
  PokeAccess::Hooks.before_hook(cls, :pbStartScene) { |_s, _a| PokeAccess::Locator.forget_map rescue nil }

  # A container: the panels are built and painted inside, and a guard would skip their capture.
  PokeAccess::Hooks.after_hook(cls, :pbStartScene, :hook_container => true) do |scene, _r, args|
    t = PokeAccess::LoadPanel.summary(args, scene)
    scene.instance_variable_set(:@access_summary, t)
    PokeAccess.speak(t, false)
  end
end

# Back from the Mystery Gift, the list of other saves or the debug menu, the command loop runs again on the row it left.
PokeAccess::Engine.scene_classes("PokemonLoadScene", "PokemonLoad_Scene").each do |cls|
  PokeAccess::Hooks.before_hook(cls, :pbChoose, :optional => true) do |scene, _a|
    PokeAccess::Cursor.reset(scene, :load_info)
    PokeAccess::LoadPanel.menu_runs(PokeAccess.sprite(scene, "cmdwindow"))
  end
end

# pbUpdate runs each frame of the command loop and updates the command window and the panels inside: a container,
# so their own readers still speak, and the summary stays on the info key while Continue has the cursor.
PokeAccess::Hooks.after_hook("PokemonLoadScene", :pbUpdate, :optional => true, :hook_container => true) do |s, _r, _a|
  PokeAccess::LoadPanel.publish(s)
end
PokeAccess::Hooks.after_hook("PokemonLoad_Scene", :pbUpdate, :optional => true, :hook_container => true) do |s, _r, _a|
  PokeAccess::LoadPanel.publish(s)
end
