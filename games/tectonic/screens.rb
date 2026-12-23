# Tectonic's edits to stock screens, and the circuit puzzles' board: the splash's credits and the title's version
# labels, the speaker's name setSpeaker shows beside messages, the bag's pocket row (chosen before the item list wakes),
# Voltorb Flip's side panel when played for points (pbVoltorbFlip(false), its only call), the PC's box names, cursor
# modes, multiselection, dimmed icons and HP bar, the party showcase's icons, the options' titles and descriptions in
# its own scene base, the Totems on the town map (their names, and the jump keys through them), its credits text, the
# quest log's detail loop under its own name with the overview of the quest's stage and the reward always shown, the
# circuit board's cursor and switches (the assist's answer for it is in puzzles/circuit_board.rb), the PokEstate plot's
# sign, what the summary's pages paint of their own, the move panel's last row in its detail and on the info key, the
# binoculars' view, the controls help's Q and Space pictures, and the status icon (fear, a severe status) and shiny
# variant's star of the party, PC and summary.
module PokeAccess
  # The controls help's pictures that name a key core leaves unnamed (ButtonEventScene, page 4): help_q, the quicksave
  # button (AUX1), and help_space, the bicycle's (AUX2), each said as the key bound to that button now.
  module TecHelp
    KEYS = { "help_q" => [:l, "Q"], "help_space" => [:r, :key_space] }

    def self.key(file)
      k = KEYS[File.basename(file.to_s).downcase]
      return nil unless k
      PokeAccess::KeyHints.key(k[0], k[1].is_a?(Symbol) ? PokeAccess::I18n.t(k[1]) : k[1])
    end
  end

  # The title screen's labels (IntroEventScene#open_title_screen paints them through EventScene#addLabel): the
  # version and, when the game's server answers, whether it is out of date; said after the title's prompt, which
  # core's hook says once the opening is over.
  module TecTitle
    @labels = []

    # Runs the title's opening, keeping the labels it painted.
    def self.opened
      r = nil
      rows = PokeAccess::PaintCapture.sample { r = yield }
      @labels = rows.map { |x| PokeAccess.clean(x[0].to_s) }.reject { |t| t.empty? }
      r
    end

    # The labels the title painted.
    def self.labels; @labels.dup; end

    # The credits picture before the title (IntroEventScene::SPLASH_IMAGES), said from its transcription once per
    # Scene_Intro while its event scene is still on the splash; the scene is only set once the picture has faded in.
    def self.splash(scene)
      return unless defined?(::Scene_Intro) && scene.is_a?(::Scene_Intro)
      return if PokeAccess.ivar(scene, :@access_tec_splash)
      ev = PokeAccess.ivar(scene, :@eventscene)
      images = PokeAccess.const_at("IntroEventScene::SPLASH_IMAGES")
      return unless ev && images.is_a?(Array) && PokeAccess.ivar_i(ev, :@index) < images.length
      scene.instance_variable_set(:@access_tec_splash, true)
      PokeAccess::TitleScreen.splash(images)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end

  # The Totems the town map draws (PokemonRegionMap_Scene#addWaypoints) on its waypoint screen (mode 2) and, while its
  # action button shows them, on the plain map (mode 0): there the jump keys go from Totem to Totem, as they are what
  # the screen offers, and not through the healing spots fly mode marks.
  module TecTotems
    # The squares of the Totems drawn, or nil where none are (fly mode keeps its fly points).
    def self.squares(scene)
      mode = PokeAccess.ivar(scene, :@access_tec_mode)
      shown = mode == 2 || (mode == 0 && ($PokemonGlobal.town_map_waypoints_showing rescue false))
      return nil unless shown
      spots = ($waypoints_tracker.mapPositionHash rescue nil)
      return nil unless spots.is_a?(Hash)
      spots.values.map { |pos| [pos[1], pos[2]] }.uniq
    end
  end

  # The bag's pocket step (pbChooseItem picks a pocket with the item list asleep): the pocket the overlay names, with
  # the word the list paints in one that holds nothing. A pocket said here leads no row of its list.
  module TecBag
    def self.pocket(scene)
      list = PokeAccess.sprite(scene, "itemlist")
      return if list.nil? || list.active
      bag = PokeAccess.ivar(scene, :@bag)
      names = PokemonBag.pocketNames
      i = bag.lastpocket.to_i
      empty = list.itemCount == 1
      said = PokeAccess::Cursor.announce(scene, :tec_pocket, [i, empty]) do
        name = [names[i].to_s, empty ? PokeAccess::Tectonic.intl("EMPTY") : nil].compact.join(", ")
        PokeAccess::Verbosity.list_entry(name, i, names.length - 1)
      end
      PokeAccess::Menus.mark_bag_pocket(list) if said
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The list was closed: the pocket is due again, and so is the row it opens on.
    def self.closed(scene)
      PokeAccess::Cursor.reset(scene, :tec_pocket)
      PokeAccess::Cursor.reset(PokeAccess.sprite(scene, "itemlist"), :cmd_focus)
    end

    # The pocket step taken up again after an item's menu, which repaints nothing: the pocket is said, unless the list
    # opens at once or has not been read since the pocket was said.
    def self.back(scene, opens)
      list = PokeAccess.sprite(scene, "itemlist")
      return if opens || list.nil? || PokeAccess::Cursor.pending?(list, :cmd_focus)
      closed(scene)
      pocket(scene)
    end
  end

  # What Tectonic's summary paints of its own: where a Pokemon was obtained and at what level on page one, and its
  # Style Points (kept as EVs) and tribes beside the stats.
  module TecSummary
    # Where and at what level it was obtained, as page one painted it: the line for the level and the one under it.
    # param rows the strings the page painted
    def self.obtained(pk, rows)
      rows = Array(rows).map { |r| PokeAccess.clean(r.to_s) }
      i = rows.index(PokeAccess.clean(PokeAccess::Tectonic.intl("Obtained at level {1} in", pk.obtain_level)))
      i ? "#{rows[i, 2].join(' ')}." : nil
    end

    # The Style Points the stats page writes beside each stat, those at 0 left out, or nil when all are.
    def self.style_points(pk)
      rows = []
      GameData::Stat.each_main { |s| rows.push("#{s.name} #{pk.ev[s.id]}") unless pk.ev[s.id].to_i == 0 }
      rows.empty? ? nil : "#{PokeAccess::Tectonic.intl('Style Points')}: #{rows.join(', ')}."
    end

    # The tribes the stats page lists, as it writes them: none, all of them, or each by its name.
    def self.tribes(pk)
      list = pk.tribes
      names = if list.empty? then PokeAccess::Tectonic.intl("None")
              elsif list.length == GameData::Tribe.legal_tribes_count then PokeAccess::Tectonic.intl("All")
              else list.map { |t| getTribeName(t) }.join(", ")
              end
      "#{PokeAccess::Tectonic.intl('Tribes')}: #{names}."
    end
  end

  # The icons at the foot of a party showcase (drawPartyShowcase), as words: the one ahead of the tribal bonuses on
  # every page and, on the player's own, a randomizer run and, on the snapshot of a victory, one won under a curse and a
  # perfect one.
  module TecShowcase
    # Names, ahead of the bonuses the page writes next, the icon it draws for them.
    # param images the rows of a pbDrawImagePositions call
    def self.tribal(images)
      return unless PokeAccess::PaintCapture.armed?(:showcase) && images.is_a?(Array)
      return unless images.any? { |r| r.is_a?(Array) && r[0].to_s =~ /icon_tribal_bonus\z/ }
      PokeAccess::PaintCapture.note(PokeAccess::I18n.t(:tec_show_tribal), :icons)
    end

    def self.icons(scene)
      return [] if PokeAccess.ivar(scene, :@npcTrainer)
      flags = Array(PokeAccess.ivar(scene, :@flags))
      out = []
      out.push(:tec_show_randomizer) if (::Randomizer.on? rescue false)
      out.push(:tec_show_cursed) if flags.include?("cursed")
      out.push(:tec_show_perfect) if flags.include?("perfect")
      out.map { |k| PokeAccess::I18n.t(k) }
    end
  end

  # The circuit puzzles (CircuitPuzzle_Screen#startPuzzle): an 8 by 6 board, the cursor at @cursorX and @cursorY, and
  # the component under it with the position it is turned to; said again when a press turns it.
  module TecCircuit
    SLOT = :tec_circuit
    @screen = nil
    @opening = false

    # The component on a cell, or nil.
    def self.component(screen, x, y)
      list = PokeAccess.ivar(screen, :@components)
      list.is_a?(Array) ? list.find { |c| c.x == x && c.y == y } : nil
    end

    # A cell as said: where it is, then its component and the position it is turned to, or empty. The game keeps no
    # kind on a component, so it comes from the board's definition (puzzles/circuit_board.rb).
    def self.line(screen)
      x = PokeAccess.ivar_i(screen, :@cursorX)
      y = PokeAccess.ivar_i(screen, :@cursorY)
      cell = PokeAccess::I18n.t(:tec_circ_cell, :x => x + 1, :y => y + 1)
      c = component(screen, x, y)
      return [cell, PokeAccess::I18n.t(:tec_circ_empty), assist(screen, nil)].compact.join(", ") unless c
      kind = kind(PokeAccess.ivar(screen, :@components), c)
      defs = PokeAccess.const_at("CIRCUIT_COMPONENTS") || {}
      states = (defs[kind][:states] rescue nil)
      name = kind ? PokeAccess::I18n.t(:"tec_circ_#{kind}") : nil
      pos = states ? PokeAccess::I18n.t(:tec_circ_state, :n => c.state.to_i + 1, :tot => states) : nil
      [cell, name, pos, assist(screen, c)].compact.join(", ")
    end

    def self.watch(screen)
      @screen = screen
      @opening = true
      PokeAccess::Cursor.reset(self, SLOT)
    end

    def self.unwatch
      @screen = nil
      PokeAccess::Cursor.reset(self, SLOT)
    end

    def self.poll
      s = @screen
      return unless s
      x = PokeAccess.ivar_i(s, :@cursorX)
      y = PokeAccess.ivar_i(s, :@cursorY)
      c = component(s, x, y)
      said = PokeAccess::Cursor.announce(self, SLOT, [x, y, c ? c.state : nil], !@opening) { line(s) }
      @opening = false if said
    end
  end

  # The PokEstate's sign (LocationWindow): the plot's number and the box's name when it has its own, the plot being a
  # PC box, while the map is one of the landscapes plots share, whose own name numbers the landscape. The sign stands
  # for the map's name while the player is on that map in the estate, and a drive to another plot of the same
  # landscape, which keeps the map, is said as a map change.
  module TecEstate
    @sign = nil

    # A sign made on the map: kept and the map said again when it is an estate plot's, not the map's own name.
    def self.shown(text)
      return unless in_estate?
      label = PokeAccess.clean(text.to_s)
      return if label.empty? || label == PokeAccess.clean(($game_map.name rescue "").to_s)
      @sign = [$game_map.map_id, label]
      PokeAccess::Locator.forget_map
    end

    # The sign kept for a map while the player is on it in the estate, or nil.
    def self.name(map_id)
      @sign && @sign[0] == map_id && ($game_map.map_id rescue nil) == map_id && in_estate? ? @sign[1] : nil
    end

    def self.in_estate?
      ($PokEstate.isInEstate? rescue false) ? true : false
    end
  end

  # Tectonic's PC: a box's name, which its boxes give by getName, and its padlock, the plus each selected slot shows,
  # kept by the screen as [box, slot] pairs (box -1 for the party), the icons a choice among the boxes dims
  # (pbChooseBoxPokemon's ableProc, PokemonBoxIcon#faded), and the panel's HP bar and star, the plain one for a shiny
  # variant too.
  module TecStorage
    # The box's name as painted, with the word for the padlock beside it while the box is locked to sorting.
    def self.box_name(storage, box)
      return "" unless box.is_a?(Integer) && box >= 0 && storage[box]
      name = storage[box].getName(box).to_s
      storage[box].isLocked? ? "#{name}, #{PokeAccess::I18n.t(:tec_pc_locked)}" : name
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # The panel's HP bar, which draws no figures and nothing at 0, as a detail of the panel; none while it is not drawn.
    def self.hp_bar(pk)
      return [] unless pk.hp > 0
      [[PokeAccess::Battle.hp_phrase(pk.hp, pk.totalhp, true), :full]]
    end

    # Whether the slot shows the plus.
    def self.selected?(scene, box, slot)
      sel = (PokeAccess.ivar(scene, :@screen).multiSelectedSlots rescue nil)
      sel.is_a?(Array) && sel.any? { |s| s[0] == box && s[1] == slot }
    end

    # Whether the slot's icon is drawn dimmed, in the box shown or in the party column.
    def self.dimmed?(scene, box, slot)
      sprites = PokeAccess.ivar(scene, :@sprites)
      holder = sprites ? sprites[box == -1 ? "boxparty" : "box"] : nil
      icons = PokeAccess.ivar(holder, :@pokemonsprites)
      icon = icons && slot.is_a?(Integer) ? icons[slot] : nil
      !icon.nil? && PokeAccess.ivar(icon, :@faded) == true
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The slot's marks with the plus's word added when it shows, and the dimmed icon's.
    def self.marks(scene, box, slot, marks)
      marks.push(PokeAccess::I18n.t(:tec_pc_selected)) if selected?(scene, box, slot)
      marks.push(PokeAccess::I18n.t(:tec_pc_dimmed)) if dimmed?(scene, box, slot)
      marks
    end

    # A toggle's result, said as the plus comes or goes.
    def self.toggled(screen, slot)
      on = (screen.multiSelectedSlots rescue []).any? { |s| s[0] == slot[0] && s[1] == slot[1] }
      PokeAccess.speak(PokeAccess::I18n.t(on ? :tec_pc_selected : :tec_pc_unselected), true)
    end

    # The panel's details with the shiny variant's word as the plain star the PC draws for it.
    def self.plain_star(details)
      variant = PokeAccess::I18n.t(:tec_shiny_variant)
      details.map { |part| part[0] == variant ? [PokeAccess::I18n.t(:pk_shiny), part[1]] : part }
    end
  end

  # The binoculars (binocularPreview: Game_Map#controlledCameraPreview, a camera the arrows pan a few tiles around a
  # spot, the map frame asleep): what the locator lists within the screen around the camera, said as the view opens
  # and as panning brings it in, each once with where it lies from the player.
  module TecBinoculars
    # The tiles centerCameraOnSpot puts on the 16 by 12 tile screen, from the spot it centres: 7 left to 8 right,
    # 7 up to 4 down.
    VIEW_X = -7..8
    VIEW_Y = -7..4
    @seen = nil

    def self.during
      @seen = {}
      yield
    ensure
      @seen = nil
    end

    # The camera centred on (x, y): the listed events now in view and not said yet, queued.
    def self.centred(x, y)
      return unless @seen && $game_map
      cx = x.to_f.round
      cy = y.to_f.round
      out = []
      $game_map.events.each_value do |ev|
        next if @seen[ev.id] || !VIEW_X.include?(ev.x - cx) || !VIEW_Y.include?(ev.y - cy)
        next unless PokeAccess::CameraText.listed?(ev)
        @seen[ev.id] = true
        out.push("#{PokeAccess::Locator.target_name(ev)}, #{PokeAccess::CameraText.from_player(ev.x, ev.y)}")
      end
      PokeAccess.speak(PokeAccess.sentences(out), false) unless out.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::SceneWatcher.wire("CircuitPuzzle_Screen", :startPuzzle, PokeAccess::TecCircuit)

# Tectonic's town map, the classic one with Totems: its cursor and points as core's, its jump set the Totems shown.
classic = PokeAccess::TownMap.providers.find { |p| p[0] == :classic }
if classic
  PokeAccess::TownMap.register(
    :tectonic,
    lambda { |s| !PokeAccess.ivar(s, :@mapX).nil? && PokeAccess.ivar(s, :@waypoints).is_a?(Array) },
    classic[2], classic[3], classic[4],
    lambda { |s| PokeAccess::TecTotems.squares(s) }
  )
end

PokeAccess::Game.define("tectonic") do
  after("PokemonBag_Scene", :pbRefreshIndexChanged) { |scene, _r, _a| PokeAccess::TecBag.pocket(scene) }
  override("PokeAccess::Menus", :bag_again) { |_mod, _original, args| PokeAccess::TecBag.back(args[0], args[1][0]) }
  after("PokemonBag_Scene", :pbChooseItemEx, :hook_container => true) do |scene, item, _a|
    PokeAccess::TecBag.closed(scene) if item.nil?
  end
  # The key items a use spends keep their count in the bag, though not in the item storage nor the ready menu.
  override("PokeAccess::Menus", :bag_row_hides_qty?) do |_mod, original, args|
    (GameData::Item.get(args[0]).is_consumable_key_item? rescue false) ? false : original.call
  end
  override("PokeAccess::Menus", :bag_close_label) { |_m, _original, _a| PokeAccess::Tectonic.intl("CLOSE POCKET") }

  around("PokemonStorageScene", :pbSetCursorMode) do |scene, nxt, _a|
    was = PokeAccess.ivar(scene, :@cursormode)
    ret = nxt.call
    now = PokeAccess.ivar(scene, :@cursormode)
    if now != was
      key = { :MultiSelect => :pc_mode_multi, :QuickSwap => :pc_mode_quick }[now] || :pc_mode_normal
      PokeAccess::StorageModes.say(scene, key)
    end
    ret
  end

  override("PokeAccess::Party", :painted_box_name) do |_mod, _original, args|
    PokeAccess::TecStorage.box_name(args[0], args[1])
  end
  override("PokeAccess::Party", :slot_marks) do |_mod, original, args|
    box = (PokeAccess.ivar(args[0], :@storage).currentBox rescue nil)
    PokeAccess::TecStorage.marks(args[0], box, args[1], original.call)
  end
  override("PokeAccess::Party", :party_slot_marks) do |_mod, original, args|
    PokeAccess::TecStorage.marks(args[0], -1, args[1], original.call)
  end
  around("PokemonStorageScreen", :toggleMultiSelection) do |screen, nxt, args|
    before = (screen.multiSelectedSlots rescue []).length
    result = nxt.call
    changed = (screen.multiSelectedSlots rescue []).length != before
    PokeAccess::TecStorage.toggled(screen, args[0]) if changed && args[0].is_a?(Array)
    result
  end

  before("PokemonOption_Scene_Base", :pbStartScene) { |_s, _a| PokeAccess::Info.set_info(nil, nil) }
  before("PokemonOption_Scene_Base", :pbUpdate) { |scene, _a| PokeAccess::ScreenTitle.say(scene, "title") }
  after("PokemonOption_Scene_Base", :pbUpdate, :hook_container => true) do |scene, _r, _a|
    scene.instance_variable_set(:@access_help_ok, true)
    PokeAccess::OptionHelp.read(scene)
  end
  PokeAccess::Hooks.wrap_singleton("System", :show_settings, "tec_controls", :before) do |_args, _r|
    PokeAccess.speak(PokeAccess::I18n.t(:controls_window), true)
  end
  clear_info_on("PokemonOption_Scene_Base")

  before("PokemonRegionMap_Scene", :pbMapScene) do |scene, args|
    scene.instance_variable_set(:@access_tec_mode, args[0] || 0)
  end
  after("MapBottomSprite", :waypointName=) do |sprite, _r, args|
    name = PokeAccess::KeyHints.gate_sentences(PokeAccess.clean(args[0].to_s))
    if PokeAccess::Cursor.changed?(sprite, :tec_waypoint, name) && !name.empty?
      PokeAccess.speak(name, false)
    end
  end

  around("QuestList_Scene", :pbQuestDetailsScreen) do |scene, nxt, _a|
    begin
      nxt.call
    ensure
      PokeAccess::Cursor.reset(PokeAccess.sprite(scene, "itemlist"), :cmd_focus)
    end
  end
  message_speaker do
    w = $SpeakerNameWindow
    w.nil? || (w.disposed? rescue true) || !(w.visible rescue false) ? nil : (w.text rescue nil)
  end
  picture_texts("splash1" => "Pokémon Essentials. 2011-2021 Maruno. 2007-2010 Peter O. Based on work by Flameguru")
  poll_each_frame { PokeAccess::TecTitle.splash($scene) }
  around("IntroEventScene", :open_title_screen) { |_s, nxt, _a| PokeAccess::TecTitle.opened { nxt.call } }
  override("PokeAccess::TitleScreen", :prompt) do |_mod, original, _args|
    PokeAccess.sentences([original.call].concat(PokeAccess::TecTitle.labels))
  end
  override("PokeAccess::Minigames", :vf_status) do |mod, original, args|
    next original.call unless PokeAccess.ivar(args[0], :@forCoins) == false
    out = [PokeAccess::I18n.t(:mg_level, :n => PokeAccess.ivar_i(args[0], :@level))]
    coins = mod.held_coins
    out.push("#{PokeAccess::Tectonic.intl('Total points')}: #{coins}") if coins
    out.push("#{PokeAccess::Tectonic.intl('New points')}: #{PokeAccess.ivar_i(args[0], :@points)}") if args[1] != false
    out
  end
  override("PokeAccess::QuestUI", :overview) do |_mod, _original, args|
    $quest_data.getQuestDescription(args[0], args[1])
  end
  override("PokeAccess::QuestUI", :reward) do |mod, _original, args|
    mod.shown(($quest_data.getQuestReward(args[0]) rescue nil))
  end
  override("PokeAccess::QuestUI", :stage_line) { |_mod, _original, _args| nil }
  override("PokeAccess::QuestUI", :empty_text) { |_mod, _original, _args| PokeAccess::Tectonic.intl("None") }

  override("PokeAccess::Party", :status_slot) do |_mod, original, args|
    next PokeAccess::I18n.t(:tec_afraid) if (args[0].afraid? rescue false)
    next original.call if (args[0].hp rescue 1).to_i <= 0
    words = PokeAccess::TecStatus.words(args[0])
    words.empty? ? original.call : words.join(", ")
  end
  override("PokeAccess::Party", :fainted_suffix) do |mod, _original, args|
    st = mod.status_slot(args[0])
    st ? ", " + st : ""
  end
  override("PokeAccess::Party", :shiny_word) do |_mod, original, args|
    (args[0].shiny_variant? rescue false) ? PokeAccess::I18n.t(:tec_shiny_variant) : original.call
  end
  override("PokeAccess::Party", :pc_details) do |_mod, original, args|
    PokeAccess::TecStorage.hp_bar(args[0]).concat(PokeAccess::TecStorage.plain_star(original.call))
  end

  kernel("pbDrawImagePositions") { |args, _r| PokeAccess::TecShowcase.tribal(args[1]) }
  after("PokemonPartyShowcase_Scene", :drawPartyShowcase, :hook_container => true) do |scene, _r, _a|
    PokeAccess::TecShowcase.icons(scene).each { |t| PokeAccess::PaintCapture.note(t, :icons) }
  end

  override("PokeAccess::RegionMap", :fly_here?) do |_mod, original, args|
    pt = PokeAccess.sprite(args[0], "point0")
    totems = PokeAccess.ivar(args[0], :@waypoints)
    next false if pt && totems.is_a?(Array) && totems.any? { |w| w.equal?(pt) }
    original.call
  end

  after("LocationWindow", :initialize) { |_w, _r, args| PokeAccess::TecEstate.shown(args[0]) }
  around("Game_Map", :controlledCameraPreview) { |_m, nxt, _a| PokeAccess::TecBinoculars.during { nxt.call } }
  after("Game_Map", :centerCameraOnSpot) { |_m, _r, args| PokeAccess::TecBinoculars.centred(args[0], args[1]) }
  override("PokeAccess::Locator", :map_name) do |_mod, original, args|
    renamed = (PokeAccess::MapNames.get(args[0]) rescue nil)
    (renamed.nil? || renamed.to_s.empty? ? PokeAccess::TecEstate.name(args[0]) : nil) || original.call
  end

  # The page with the move cursor draws no types of the Pokemon's own; the one that lists the moves, their names alone,
  # in their type's colour. Page one paints every original trainer in one colour.
  override("PokeAccess::Summary", :detail_types) { |_mod, _original, _args| [] }
  override("PokeAccess::Summary", :listed_pp) { |_mod, _original, _args| nil }
  override("PokeAccess::Summary", :ot_sex) { |_mod, _original, _args| nil }
  override("PokeAccess::SummaryGameData", :page_text) do |_mod, original, args|
    text = original.call
    next text unless text && args[1] == 1
    [text, PokeAccess::TecSummary.obtained(PokeAccess.ivar(args[0], :@pokemon), args[3])].compact.join(" ")
  end
  override("PokeAccess::SummaryGameData", :stats_extras) do |_mod, original, args|
    original.call.concat([PokeAccess::TecSummary.style_points(args[0]), PokeAccess::TecSummary.tribes(args[0])].compact)
  end
  override("PokeAccess::SummaryGameData", :move_detail) do |_mod, original, args|
    PokeAccess::Tectonic.with_panel(original.call, PokeAccess::MoveInfo.id_of(args[1]), :summary_move)
  end
  override("PokeAccess::Info", :move_info) do |_mod, original, args|
    PokeAccess::Tectonic.with_panel(original.call, PokeAccess::MoveInfo.id_of(args[0]), args[1])
  end

  override("PokeAccess::Credits", :raw_lines) do |_mod, original, args|
    original.call || (::CHASM_CREDITs.split(/\n/) rescue nil)
  end

  override("PokeAccess::ControlsHelp", :picture_key) do |_mod, original, args|
    PokeAccess::TecHelp.key(args[0]) || original.call
  end
end
