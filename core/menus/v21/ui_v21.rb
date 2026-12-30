module PokeAccess
  # GameData-era screens the command-window readers miss: the focused party member, the move reminder, the region
  # map's location and name, and the pokegear option, each deduped (these games re-assert the selection every frame).
  module UIV21
    # Speaks text when it changes for a tag, on Cursor's module-wide table; true when spoken.
    # param tag a symbol naming the source, so different screens do not shadow each other
    # param key identifies the focus where the text cannot (two eggs read alike); joins the dedup key, unspoken
    def self.speak_changed(tag, text, key = nil, interrupt = true)
      return if text.nil? || text.to_s.empty?
      said = PokeAccess::Cursor.announce(nil, tag, key.nil? ? text : [key, text], interrupt) { text }
      @party_said = true if said && tag == :party
      said
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A Pokegear opens: no button focused yet, no clock painted.
    def self.gear_opened
      reset(:pokegear)
      @gear_button = nil
      @gear_clock = nil
    end

    # The Pokegear's focused button, said and published as it changes, or only published where a reader of its own
    # said it (a launcher's rearranged apps); the same one again leaves the info key to the app open over it.
    def self.gear_button(name)
      said = speak_changed(:pokegear, name)
      return if name.empty? || (!said && name == @gear_button)
      @gear_button = name
      publish_gear
    end

    # The clock a Pokegear paints over its buttons, each time it is repainted.
    def self.gear_clock(text)
      @gear_clock = text
      publish_gear
    end

    # The info key says a Pokegear's clock where it paints one, else the focused button; Ctrl+T, always the button.
    def self.publish_gear
      PokeAccess::Info.set_info(:text, @gear_clock || @gear_button, @gear_button)
    end

    # Runs a party screen's opening with its reads queued, so the first member follows the help line set inside it.
    def self.opening_party
      @party_opening = true
      @party_fresh = true
      yield
    ensure
      @party_opening = false
    end

    # The Box Link line a party screen writes for the button that opens the boxes, whether it names the button
    # ("[Special]: To Boxes") or its key ("[D]: Cajas del PC"), with the key the player has it on once moved.
    def self.box_link_hint(scene)
      line = PokeAccess.clean((PokeAccess.sprite(scene, "storagetext").text rescue "").to_s)
      line.sub(/\A\[([^\]]+)\]/) { "[#{PokeAccess::KeyHints.key(:z, $1)}]" }
    end

    # Whether a party read interrupts: every cursor move does, the opening's own read does not.
    def self.party_interrupt?; !@party_opening; end

    # The name a region map's bar writes at its top, queued on open; a later change waits for the next frame, so it
    # follows the location the same move speaks.
    def self.region_name(text)
      t = PokeAccess.clean(text.to_s)
      return if t.empty?
      return speak_changed(:regionname, t, nil, false) if PokeAccess::Cursor.current(nil, :regionname).nil?
      @region_name = t if PokeAccess::Cursor.changed?(nil, :regionname, t)
    end

    # From the frame poller: the region name held by region_name.
    def self.flush_region_name
      t = @region_name
      @region_name = nil
      PokeAccess.speak(t, false) if t
    end

    # Clears a dedup tag so the next read speaks even on unchanged text (a screen reopening on the same item).
    def self.reset(tag); PokeAccess::Cursor.reset(nil, tag); end

    # Whether the classic party scene reports cursor moves itself (then the panel hooks keep quiet); resolved once.
    @scene_reports = nil

    def self.scene_reports_party?
      @scene_reports = PokeAccess::Engine.has?("PokemonScreen_Scene#pbChangeSelection") if @scene_reports.nil?
      @scene_reports
    end

    # A party member as its panel shows it (Party.member_line, pokerus in the state slot, its annotation where one
    # applies); an egg as an egg, since Pokemon#name gives an egg's species.
    # param annotation the panel's annotation text, or nil/blank when none applies
    # param chosen true for the panel a destination mode tints as its origin
    def self.party_member(pk, annotation = nil, chosen = false)
      return nil unless pk
      if (pk.egg? rescue false)
        t = PokeAccess::Party.egg_word(pk)
        t += ", " + annotation.to_s if annotation && !annotation.to_s.empty?
        t += ", " + PokeAccess::I18n.t(:swap_chosen) if chosen
        return t
      end
      PokeAccess::Party.member_line(pk, :annotation => annotation, :pokerus_slot => true, :chosen => chosen)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Detail of a move from its id (symbol), via the agnostic MoveInfo.by_id (GameData lookup).
    def self.move_by_id(id)
      PokeAccess::MoveInfo.by_id(id)
    end

    # A reminder entry ([move_id, label] pair, id or move object) at the learn move reading's level: the row label
    # first from medium, the move with pk's display_* values (Hidden Power's own type) and its row's place after its
    # name; the info key keeps the move whole.
    # param pk the Pokemon the list is for, or nil for the move's plain data
    # param place the row's index and how many the list has, or nil to leave its place out
    def self.move_from_entry(m, pk = nil, place = nil)
      return nil unless m
      id = m.is_a?(Array) ? m[0] : (m.id rescue m)
      lbl = m.is_a?(Array) ? entry_label(m) : ""
      data = (GameData::Move.get(id) rescue nil)
      return move_by_id(id) unless data
      ty = (GameData::Type.get(shown(data, :display_type, pk) || data.type).name rescue nil)
      pw = shown(data, :display_power, pk)
      pw = PokeAccess.attr_of(data, :power, :base_damage) if pw.nil?
      acc = shown(data, :display_accuracy, pk)
      acc = (data.accuracy rescue 0) if acc.nil?
      cat = shown(data, :display_category, pk)
      cat = (data.category rescue nil) if cat.nil?
      tot = PokeAccess.attr_of(data, :total_pp, :totalpp)
      args = [(data.name rescue "").to_s, ty, pw || 0, acc,
              { :pp => tot, :total_pp => tot, :cat => PokeAccess::MoveInfo.category_word(cat),
                :desc => (data.description rescue "") }]
      full = PokeAccess::MoveInfo.line(*args)
      PokeAccess::Info.set_info(:text, lbl.empty? ? full : "#{lbl}. #{full}")
      line = PokeAccess::MoveInfo.leveled(:learn_move, *args)
      line = PokeAccess::MoveList.placed(line, args[0], *place) if place
      lbl = "" unless PokeAccess::Verbosity.keep?(:learn_move, :medium)
      lbl.empty? ? line : "#{lbl}. #{line}"
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A move property as the screen shows it for pk (data.meth(pk)), or nil without pk or such a method.
    def self.shown(data, meth, pk)
      return nil if pk.nil?
      data.respond_to?(meth) ? (data.send(meth, pk) rescue nil) : nil
    end

    # The label a reminder row paints beside its move; a game painting something else overrides this.
    def self.entry_label(m)
      PokeAccess.clean(m[1].to_s)
    end

    # A new choice after a sub-screen or command: says the member under the cursor again, queued; quiet on the
    # opening's own choice or when a member was said since the last choice.
    # param initial pbChoosePokemon's initialsel, where the cursor goes
    # param switching pbChoosePokemon's switching, which tints the slot the cursor was on once this has spoken
    def self.retake_party(scene, initial = nil, switching = false)
      if @party_fresh
        @party_fresh = false
        return
      end
      return if @party_said || scene_reports_party?
      idx = (initial.is_a?(Integer) && initial >= 0) ? initial : PokeAccess.ivar(scene, :@activecmd)
      sprite = PokeAccess.sprite(scene, "pokemon#{idx}")
      return unless sprite
      reset(:party)
      pk = PokeAccess.ivar(sprite, :@pokemon)
      if pk && PokeAccess::Party.party_slot?(PokeAccess.ivar(scene, :@party), idx)
        say_member(sprite, pk, false, switching && idx == PokeAccess.ivar(scene, :@activecmd))
      else
        say_button(sprite, sprite.object_id, false)
      end
    end

    # A choice ended: from here on, a member said is one the next choice need not repeat.
    def self.party_choice_done; @party_said = false; end

    # A party panel the cursor landed on: the member it shows, set for the info key and said once per landing.
    def self.say_panel(panel)
      pk = PokeAccess.ivar(panel, :@pokemon)
      say_member(panel, pk, party_interrupt?) if pk
    end

    # Says the member a panel shows, with the panel at hand for what a game draws on it (Party.panel).
    # param chosen whether the panel is the origin a destination mode tints: its tint, unless a choice is about to paint it
    def self.say_member(panel, pk, interrupt, chosen = (panel.preselected rescue false))
      ann = PokeAccess.ivar(panel, :@text)
      PokeAccess::Party.reading_panel(panel) do
        whole = proc do
          PokeAccess::Party.reading_panel(panel) do
            PokeAccess::Verbosity.whole { party_member(pk, ann, chosen) }
          end
        end
        PokeAccess::Info.set_info(:pokemon, pk, whole)
        speak_changed(:party, party_member(pk, ann, chosen), panel.object_id, interrupt)
      end
    end

    # Says a button past the last member, its row kept for the info key and Ctrl+T; key is its slot for the dedup.
    def self.say_button(sprite, key, interrupt)
      label = PokeAccess::Party.button_label(sprite)
      speak_changed(:party, PokeAccess::Party.plain_row(label), key, interrupt) if label
    end

    # The move reminder's opening read, dedup cleared: the Pokemon it paints above the list, then its first move, queued.
    def self.reminder_opening(screen)
      UIV21.reset(:reminder)
      moves = PokeAccess.ivar(screen, :@moves)
      return unless moves.is_a?(Array) && moves[0]
      head = PokeAccess::MoveList.pokemon_head(screen)
      PokeAccess.speak(head) if head
      say_reminder(move_from_entry(moves[0], PokeAccess.ivar(screen, :@pokemon), [0, moves.length]), head.nil?)
    end

    # Says a move of the reminder when it changes, keeping it as the last line said for its list.
    def self.say_reminder(text, interrupt = true)
      @reminder_heard = PokeAccess.last_spoken if speak_changed(:reminder, text, nil, interrupt)
    end

    # The reminder's list taking the keys: its focused move again, queued, unless it is still the last thing said (the
    # opening, or a move just taught); a declined question goes back to the list and repaints nothing.
    def self.reminder_looped(vis)
      return if @reminder_heard == PokeAccess.last_spoken
      reset(:reminder)
      say_reminder(reminder_move(vis), false)
    end

    # The focused move in the move reminder visuals (its list holds [move_id, "Nv. X"] pairs).
    def self.reminder_move(vis)
      moves = PokeAccess.ivar(vis, :@moves)
      idx = (vis.index rescue (vis.instance_variable_get(:@index) rescue 0))
      return nil unless moves && idx && idx >= 0 && idx < moves.length
      move_from_entry(moves[idx], PokeAccess.ivar(vis, :@pokemon), [idx, moves.length])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# UI::BaseScreen#show_message is read only in menus/v22/screen_v22, through say_dialogue (the repeat key's feed).

# Party panels: the member the cursor lands on, also set for the info key; stands down where the classic scene
# reports cursor moves itself (pbChangeSelection), since both would speak.
PokeAccess::Hooks.after_hook("PokemonPartyPanel", :selected=) do |panel, _r, args|
  PokeAccess::UIV21.say_panel(panel) if args[0] && !PokeAccess::UIV21.scene_reports_party?
end

# A focused panel's annotation changing (the Battle Tower's entry order), said through the same landing and dedup.
PokeAccess::Hooks.after_hook("PokemonPartyPanel", :text=, :optional => true) do |panel, _r, _a|
  PokeAccess::UIV21.say_panel(panel) if (panel.selected rescue false) && !PokeAccess::UIV21.scene_reports_party?
end

# The Cancel and Confirm buttons (PokemonPartyConfirmCancelSprite, not panels), keyed by sprite like the panels.
PokeAccess::Hooks.after_hook("PokemonPartyConfirmCancelSprite", :selected=, :optional => true) do |sprite, _r, args|
  if args[0] && !PokeAccess::UIV21.scene_reports_party?
    PokeAccess::UIV21.say_button(sprite, sprite.object_id, PokeAccess::UIV21.party_interrupt?)
  end
end

# pbSelect's jumps (the cursor restored on open or after a move), said here under the same sprite key, since its
# guard mutes the sprite hooks; stands down where the classic scene reports the cursor.
PokeAccess::Hooks.after_hook("PokemonParty_Scene", :pbSelect, :optional => true) do |scene, _r, args|
  next if PokeAccess::UIV21.scene_reports_party?
  idx = args[0]
  sprite = (PokeAccess.ivar(scene, :@sprites)["pokemon#{idx}"] rescue nil)
  if PokeAccess::Party.party_slot?(PokeAccess.ivar(scene, :@party), idx)
    PokeAccess::UIV21.say_panel(sprite) if sprite
  else
    PokeAccess::UIV21.say_button(sprite, sprite ? sprite.object_id : idx, PokeAccess::UIV21.party_interrupt?)
  end
end

PokeAccess::Hooks.around_hook("PokemonParty_Scene", :pbChoosePokemon, :optional => true) do |scene, nxt, args|
  PokeAccess::UIV21.retake_party(scene, args[1], args[0])
  begin; nxt.call; ensure; PokeAccess::UIV21.party_choice_done; end
end

# Opening the party screen: resets its dedup, queues the opening read behind the help line, then says the Box Link
# key line ("[D]: Cajas del PC") while key hints are said.
PokeAccess::Hooks.around_hook("PokemonParty_Scene", :pbStartScene) do |scene, nxt, _a|
  PokeAccess::UIV21.reset(:party)
  r = PokeAccess::UIV21.opening_party { nxt.call }
  hint = PokeAccess::UIV21.box_link_hint(scene)
  PokeAccess.speak(hint, false) if PokeAccess::Verbosity.hints? && !hint.empty?
  r
end

# Move reminder (UI::MoveReminderVisuals): the focused move on each index change, and on going back to the list; the
# first is read on open (menus/v21/move_reminder_open_v21).
PokeAccess::Hooks.after_hook("UI::MoveReminderVisuals", :refresh_on_index_changed) do |vis, _r, _a|
  PokeAccess::UIV21.say_reminder(PokeAccess::UIV21.reminder_move(vis))
end
PokeAccess::Hooks.before_hook("UI::MoveReminderVisuals", :navigate, :optional => true) do |vis, _a|
  PokeAccess::UIV21.reminder_looped(vis)
end

# Region map: the bottom bar's location text changes as the cursor moves over the map (deduped).
PokeAccess::Hooks.after_hook("MapBottomSprite", :maplocation=) do |_s, _r, args|
  PokeAccess::UIV21.speak_changed(:regionmap, PokeAccess.clean(args[0].to_s)) unless PokeAccess::RegionMap.building?
end

# The region's name, written at the bar's top on open and when a multi-region map switches.
PokeAccess::Hooks.after_hook("MapBottomSprite", :mapname=) do |_s, _r, args|
  PokeAccess::UIV21.region_name(args[0])
end
PokeAccess::Frame.each_pulse { PokeAccess::UIV21.flush_region_name }

# Opening the region map resets its dedup, under both scene spellings; scene_classes, not era_scene, since the reset
# is the same in either era.
PokeAccess::Engine.scene_classes("PokemonRegionMapScene", "PokemonRegionMap_Scene").each do |cn|
  PokeAccess::Hooks.before_hook(cn, :pbStartScene) do |_s, _a|
    PokeAccess::UIV21.reset(:regionmap)
    PokeAccess::UIV21.reset(:regionname)
  end
end

# Pokegear: each option button is (re)selected every frame; read the focused one's name (deduped), or the name it
# paints where name is never set (Rejuvenation 14's CyberNav keeps it in @displayname).
PokeAccess::Hooks.after_hook("PokegearButton", :selected=) do |btn, _r, args|
  next unless args[0]
  name = (btn.name rescue nil)
  name = PokeAccess.ivar(btn, :@displayname) if name.nil? || name.to_s.empty?
  PokeAccess::UIV21.gear_button(name.to_s)
end

# Opening the pokegear resets its dedup. The modern scene is PokemonPokegear_Scene, or Scene_Pokegear in a gen-6 fork
# that rebuilt it with pbStartScene and pbScene (scene_classes keeps the parent of an empty alias). :optional, as an
# RMXP-style copy has only Scene_Pokegear#main (below).
PokeAccess::Engine.scene_classes("PokemonPokegear_Scene", "Scene_Pokegear").each do |cn|
  PokeAccess::Hooks.clear_info_on(cn)
  PokeAccess::Hooks.before_hook(cn, :pbStartScene, :optional => true) { |_s, _a| PokeAccess::UIV21.gear_opened }
  PokeAccess::Hooks.before_hook(cn, :pbScene, :optional => true) do |scene, _a|
    PokeAccess::UIV21.reset(:pokegear) if PokeAccess.ivar(scene, :@access_scene_seen)
    scene.instance_variable_set(:@access_scene_seen, true)
  end
end
# The menu under a Pokegear may publish nothing anew when it comes back, so it finds the info key as it left it.
PokeAccess::Hooks.around_hook("PokemonPokegearScreen", :pbStartScreen, :optional => true) do |_s, nxt, _a|
  PokeAccess::Info.kept { nxt.call }
end
PokeAccess::Hooks.around_hook("Scene_Pokegear", :main, :optional => true) do |_s, nxt, _a|
  PokeAccess::UIV21.gear_opened
  PokeAccess::Info.kept { nxt.call }
end

# Back on an RMXP-style Scene_Pokegear from an app it opened in place (the map, the phone, a quest log), the buttons
# are reselected as they were: the dedup is reset so the focused one is said again.
PokeAccess::MenuReturn.on_return do
  gear = PokeAccess.const_at("Scene_Pokegear")
  PokeAccess::UIV21.reset(:pokegear) if gear && $scene.is_a?(gear)
end

# Scene_Pokegear hides an active command window under its buttons: claimed before every update, the first one
# included (dedicate is idempotent). A before hook, so update runs unguarded: it opens each app in place, and the
# buttons' and the apps' readers speak inside it.
PokeAccess::Hooks.before_hook("Scene_Pokegear", :update, :optional => true) do |scene, _a|
  PokeAccess.dedicate(PokeAccess.sprite(scene, "command_window"))
end
