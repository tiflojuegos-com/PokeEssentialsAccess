module PokeAccess
  # Voltseon's Pause Menu, a carousel of icons replacing the field menu: the focused entry is named, with the panels
  # painted around it, where the plugin settles on a selection; 1.x (Essentials 20) refreshes in refreshMenu with
  # @currentSelection and entry objects, 2.x (Essentials 21) in refresh_menu with @current_selection and hashes.
  module VoltseonMenu
    # The name of the focused entry, or nil when the menu has nothing usable.
    def self.focused_name(menu)
      entries = PokeAccess.ivar(menu, :@entries)
      idx = PokeAccess.ivar(menu, :@currentSelection) || PokeAccess.ivar(menu, :@current_selection)
      return nil unless entries.is_a?(Array) && idx.is_a?(Integer)
      e = entries[idx]
      nm = e.is_a?(Hash) ? e[:name] : (e.name rescue nil)
      (nm.nil? || nm.to_s.empty?) ? nil : nm.to_s
    rescue StandardError => err
      PokeAccess.swallowed(err)
      nil
    end

    # Speaks the focused entry when it changes, deduped on the menu instance.
    def self.read(menu)
      nm = focused_name(menu)
      return if nm.nil?
      PokeAccess::Cursor.announce(menu, :voltseon_entry, nm, true, false) { PokeAccess::Menus.button_label(nm) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Collects the panels the menu paints around the carousel in one refresh: the map's name and whichever of
    # its components are showing (the Safari's balls and steps, the date and time, the count of new quests...); a refresh
    # that paints leaves them, with the party's, to the info key.
    def self.capture_panels(scene = nil)
      PokeAccess::PaintCapture.arm(:voltseon_panels)
      yield
    ensure
      @panels = PokeAccess::PaintCapture.text(PokeAccess::PaintCapture.take(:voltseon_panels))
      keep_panels(scene) unless @panels.to_s.empty?
    end

    # Leaves the panels just painted, and the party's after them, to the info key.
    def self.keep_panels(scene)
      whole = PokeAccess.sentences([@panels, party_panel(scene)])
      PokeAccess::Info.set_info(:text, whole, whole)
    end

    # The party panel, which the menu draws with no words, member by member: the species its icon shows and what its
    # tint tells, the shares of its HP and Exp bars, its state icon, and its shiny and held item marks; "" where the menu
    # shows none.
    def self.party_panel(scene)
      shown = Array(PokeAccess.ivar(scene, :@components)).any? { |c| c.class.name.to_s =~ /PokemonPartyHud\z/ }
      who = PokeAccess::Engine.player
      return "" unless shown && who
      PokeAccess.sentences(who.party.compact.map { |pk| member(pk) })
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # The state icon a member's panel draws; none for one asleep in the later versions (their classes named VPM_), which
    # skip the first icon of the strip.
    def self.state(pk)
      return nil if Object.const_defined?(:VPM_PokemonPartyHud) && (pk.status rescue nil) == :SLEEP && (pk.hp rescue 1).to_i > 0
      PokeAccess::Party.menu_state(pk)
    end

    # One member of the party panel.
    def self.member(pk)
      party = PokeAccess::Party
      return party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      parts = [PokeAccess::Data.species_name(pk.species), party.icon_tint(pk), party.hp_share(pk),
               PokeAccess::Battle.exp_share(pk), state(pk), party.held_icon(pk)]
      parts.push(party.shiny_word(pk)) if party.shiny?(pk)
      parts.compact.map { |t| t.to_s }.reject { |t| t.empty? }.join(", ")
    end

    # Says the panels of the menu just opened, once, queued behind the focused entry it reads first.
    def self.say_panels
      t = @panels
      @panels = nil
      PokeAccess.speak(t, false) if t && !t.empty?
    end

    @scene = nil

    def self.watch(scene); @scene = scene; end
    def self.unwatch; @scene = nil; end

    # On MenuReturn's signal while the menu's loop is held, clears the entry dedup so the next refresh says it again.
    def self.returned
      menu = (PokeAccess.ivar(@scene, :@pauseMenu) || PokeAccess.ivar(@scene, :@pause_menu)) if @scene
      PokeAccess::Cursor.reset(menu, :voltseon_entry) if menu
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

[:refreshMenu, :refresh_menu].each do |meth|
  PokeAccess::Hooks.after_hook("VoltseonsPauseMenu", meth, :optional => true) do |menu, _r, _a|
    PokeAccess::VoltseonMenu.read(menu)
  end
end

# Around: the panels are painted inside, and the capture has to bracket exactly that paint.
PokeAccess::Hooks.around_hook("VoltseonsPauseMenu_Scene", :pbRefresh, :optional => true) do |scene, nxt, _a|
  PokeAccess::VoltseonMenu.capture_panels(scene) { nxt.call }
end

# Opening refreshes the panels, then settles the carousel (which says the entry); the panels follow it.
PokeAccess::Hooks.around_hook("VoltseonsPauseMenu_Scene", :pbStartScene, :optional => true) do |_s, nxt, _a|
  r = nxt.call
  PokeAccess::VoltseonMenu.say_panels
  r
end

# The scene's update is the menu's loop, so it is held: that is what tells the return that the menu is up.
PokeAccess::Hooks.around_hook("VoltseonsPauseMenu_Scene", :update, :optional => true) do |scene, nxt, _a|
  PokeAccess::VoltseonMenu.watch(scene)
  PokeAccess::MenuReturn.reset_nesting
  begin; nxt.call; ensure; PokeAccess::VoltseonMenu.unwatch; end
end

PokeAccess::Hooks.clear_info_on("VoltseonsPauseMenu_Scene", :pbEndScene)
PokeAccess::MenuReturn.on_return { PokeAccess::VoltseonMenu.returned }
