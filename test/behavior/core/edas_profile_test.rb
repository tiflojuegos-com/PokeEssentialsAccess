# The Pokemon Edas profile loaded whole, over doubles with the shape of its scripts: its rules for the field moves and
# the Blood Medallion's vampire, the Eye of Truth, the pictures with no text, the load screen's Continue row, the pause
# menu and the debt, the quest log, the PC's IV stars, the boss's box and the rhythm game. In a process of its own, since
# its overrides would reach every other test here.
class EdasProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # The boss's switch, as 0211_2 vs 1 names it.
    NO_CAPTURES_SWITCH = 99
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The maps whose water the action key does nothing on (0228_Finales).
    NO_SURF_MAPS = [7]

    # The Eye of Truth's module and the flag it keeps on Scene_Map (0192_Eye of Truth).
    module LensOfTruth
      RANGE = 3
    end

    class Scene_Map
      attr_accessor :eye_of_truth
    end

    # The moves the party knows, as the game's finder asks for them: a function defined at the top level, public in the
    # game, which calls it on Kernel.
    $party_moves = []
    def pbCheckMove(move); $party_moves.include?(move) ? :a_pokemon : nil; end
    Object.send(:public, :pbCheckMove)

    def drawFormattedTextEx2(_bitmap, _x, _y, _width, _height, _text, _base = nil, _shadow = nil, _outline = true); end

    # The debt the pause menu paints, kept by the game's global.
    def $PokemonGlobal.deuda; @deuda.to_i; end
    def $PokemonGlobal.deuda=(v); @deuda = v; end

    # The pause menu and the clock its entry opens with no fade, each a class of its own: entries [icon, label, function],
    # drawn as icons; their loop, a frame, the entry chosen and the redraw.
    module IconLoop
      def initialize(items, selected)
        @items = items
        @selected_item = selected
      end

      def redrawSelector; end

      def pbUpdate
        [false, true, false, false].each do |chosen|
          Input.update
          yield if chosen
          redrawSelector
        end
      end
    end

    class Menu2; include IconLoop; end
    class ItemsM; include IconLoop; end

    # The command window of the load screen.
    class LoadWindow
      attr_accessor :index, :active

      def initialize(index)
        @index = index
        @active = true
      end

      def update; end
    end

    Shade = Struct.new(:red, :green, :blue)
    Quest = Struct.new(:name, :color, :completed)
    Pager = Struct.new(:opacity) do
      def disposed?; false; end
    end
    Boss = Struct.new(:index, :level)
    Named = Struct.new(:name)
    SelectorBitmap = Struct.new(:width)
    Selector = Struct.new(:bitmap)

    # A note of the rhythm game, moving left by its step each frame, in reach of the selector within its range of 30.
    class SongNote
      attr_accessor :note, :step_distance, :x, :range, :hit

      def initialize(note, x, hit = false)
        @note = note
        @step_distance = 3.5
        @x = x
        @range = 30
        @hit = hit
      end

      def doStep; self.x -= step_distance; end
    end

    # The rhythm game: pbUpdate is its modal loop, here over the frames a probe gives it.
    class Idol
      attr_accessor :frames

      def initialize(notes)
        @notes = notes
        @frames = 0
      end

      def pbStartScene; @sprites = { "selector" => Selector.new(SelectorBitmap.new(64)) }; end

      def pbUpdate
        @frames.times do
          @notes.each { |n| n.doStep }
          PokeAccess::Frame.run_pollers
        end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # A shore two steps from the player, two tiles of water, and (7, 1) beyond them, reached by water alone.
    STRAIT = ["#########",
              "#@..~~..#",
              "#########"]

    # Runs the block with a bag holding just these items.
    def with_bag(items)
      was = $PokemonBag
      $PokemonBag = Object.new
      $PokemonBag.define_singleton_method(:pbQuantity) { |it| items.include?(it) ? 1 : 0 }
      yield
    ensure
      $PokemonBag = was
    end

    # Runs the block with the party knowing these moves.
    def with_moves(moves)
      was = $party_moves
      $party_moves = moves
      yield
    ensure
      $party_moves = was
    end

    # Whether the party can use a move, for each list of what it knows.
    def can_cut(moves)
      moves.map { |m| with_moves([m]) { PokeAccess::FieldMoves.can?(:CUT) } }
    end

    # Runs the block on STRAIT, on the player's last floor tile facing the water, with this bag and this much company.
    def on_strait(bag, map_id = 900, company = false)
      was = [$game_map, $game_player]
      $game_map = TileWorld.new(STRAIT, map_id)
      $game_player = TileWorldPlayer.new(3, 1)
      $game_player.direction = 6
      $game_player.define_singleton_method(:pbHasDependentEvents?) { company }
      PokeAccess::Pathfinder.invalidate_cache(true)
      PokeAccess::World::Epoch.touch(:tiles)
      with_bag(bag) { yield }
    ensure
      $game_map, $game_player = was
      PokeAccess::Pathfinder.invalidate_cache(true)
      PokeAccess::World::Epoch.touch(:tiles)
    end

    # What the surface notices say facing the water.
    def water_cue
      PokeAccess::Config.surface_cues = true
      PokeAccess::Surfaces.reset_map_state
      said { PokeAccess::Surfaces.surfaces }
    end

    def field_moves_play
      probe(:cut_moves) { can_cut([:CUT, :SLASH, :LEAFBLADE, :NIGHTSLASH, :CUCHILLADAASTRAL, :TACKLE]) }
      probe(:other_move) do
        [with_moves([:STRENGTH]) { PokeAccess::FieldMoves.can?(:STRENGTH) }, with_moves([:SLASH]) { PokeAccess::FieldMoves.can?(:STRENGTH) }]
      end
      probe(:rocks) do
        rock = TestGameEvent.new(:id => 40, :name => "EV040", :x => 2, :y => 1,
                                 :pages => [TestPage.new(:sprite => "Golpe Roca", :trigger => 0,
                                                         :list => [TestCmd.new(101, ["Esta roca parece poder romperse."])])])
        PokeAccess::Data.define_singleton_method(:item_id) { |id| id == :BRAZO ? [690, "Brazo bionico"] : [nil, nil] }
        [false, true].map do |on|
          $game_switches[74] = on
          facet = PokeAccess::Routes::Effects.gate_facet(Struct.new(:ev, :x, :y, :trigger).new(rock, 2, 1, 0))
          gate = { :kind => :field, :label => facet[0], :move => facet[1], :item => facet[2], :ev => rock, :x => 2, :y => 1 }
          [facet[0], PokeAccess::Routes::Text.gate_route(gate), PokeAccess::Routes::Text.hold(gate, 1, 1)]
        end
      end
      probe(:cut_unreadable) do
        finder = Object.instance_method(:pbCheckMove)
        Object.send(:remove_method, :pbCheckMove)
        begin
          PokeAccess::FieldMoves.can?(:CUT)
        ensure
          Object.send(:define_method, :pbCheckMove, finder)
          Object.send(:public, :pbCheckMove)
        end
      end
      probe(:surf_rules) do
        fm = PokeAccess::FieldMoves
        [with_bag([:BICYCLE]) { fm.can?(:SURF) }, with_bag([]) { fm.can?(:SURF) },
         with_bag([]) { with_moves([:SURF]) { fm.can?(:SURF) } }]
      end
      probe(:surf_no_surf_map) do
        fm = PokeAccess::FieldMoves
        on_strait([:BICYCLE], 7) do
          [fm.can?(:SURF), with_moves([:SURF]) { fm.can?(:SURF) }, fm.item_ready?(:CUT)]
        end
      end
      probe(:surf_no_list) do
        was = Object.send(:remove_const, :NO_SURF_MAPS)
        begin
          on_strait([:BICYCLE], 7) { PokeAccess::FieldMoves.can?(:SURF) }
        ensure
          Object.const_set(:NO_SURF_MAPS, was)
        end
      end
      probe(:water_cues) do
        [on_strait([:BICYCLE]) { water_cue }, on_strait([]) { water_cue }, on_strait([:BICYCLE], 7) { water_cue },
         on_strait([:BICYCLE], 900, true) { water_cue }]
      end
      probe(:water_floating) do
        $PokemonGlobal.bicycle = true
        begin
          on_strait([:BICYCLE]) { water_cue }
        ensure
          $PokemonGlobal.bicycle = false
        end
      end
      probe(:water_plans) do
        [[[:BICYCLE], 900, false], [[], 900, false], [[:BICYCLE], 7, false], [[:BICYCLE], 900, true]].map do |bag, map, company|
          on_strait(bag, map, company) { PokeAccess::Routes::Planner.plan(7, 1).kind }
        end
      end
      probe(:vampire) do
        [said { $PokemonGlobal.bicycle = true; PokeAccess::Frame.run_pollers }, said { PokeAccess::Frame.run_pollers },
         said { $PokemonGlobal.bicycle = false; PokeAccess::Frame.run_pollers }, said { PokeAccess::Frame.run_pollers }]
      end
      probe(:orb_night) do
        $game_switches[100] = true
        night = PokeAccess::Battle.time_of_day
        $game_switches[100] = false
        [night, PokeAccess::Battle.time_of_day]
      end
      probe(:float_no_surf_map) do
        on_strait([:BICYCLE]) do
          was = $game_map.map_id
          $game_map.map_id = NO_SURF_MAPS[0]
          line = PokeAccess::I18n.t(:surf_ahead)
          $game_map.map_id = was
          line
        end
      end
      probe(:float_words) do
        i18n = PokeAccess::I18n
        lines = lambda { [i18n.t(:surf_ahead), i18n.t(:loc_surf_here), i18n.t(:loc_surf_toward, :dir => "x"), i18n.t(:loc_surf_company)] }
        [on_strait([:BICYCLE]) { lines.call }, on_strait([]) { lines.call }]
      end
      probe(:other_words) do
        i18n = PokeAccess::I18n
        [i18n.t(:loc_dismount_here, :dir => "x"), i18n.t(:loc_dismount_route), i18n.t(:loc_dismount_spot), i18n.t(:fs_lens_on),
         i18n.t(:fs_lens_off), i18n.t(:qu_detail, :name => "Misión", :status => "En progreso", :desc => "Lleva el paquete", :npc => "Jefe Paco"),
         i18n.t(:water_ahead)]
      end
    end

    def world_play
      probe(:profile_name) { PokeAccess::Game.profile_name }
      probe(:key_letters) { PokeAccess::KeyHints.table }
      probe(:plain_passability) { PokeAccess::World::Probe.plain? }
      probe(:remap) { [PokeAccess::Config.rebind_labels[:l], PokeAccess::Remap.extras.select { |row| row[1] == 0x45 || row[1] == 0x46 }] }
      probe(:lens) do
        ["EOT HIDE", "#EOT SHOW/noShadow", "Puerta EOT", "Puerta", nil].map { |n| PokeAccess::Locator.lens_tile?(Named.new(n)) }
      end
      probe(:lens_declared) do
        lens = PokeAccess::World::Lens
        usable = [false, true].map { |on| $game_switches[231] = on; lens.usable? }
        $game_switches[231] = false
        [lens.item_name, usable, lens.comments?, lens.ends_on_events?]
      end
      probe(:picture_names) { PokeAccess::PictureCues::TEXTS.keys.map { |n| [n, PokeAccess::PictureCues.text_for(n)] } }
      probe(:picture_shown) { said { PokeAccess::PictureCues.on_picture("aende", []) } }
    end

    # A load screen with these rows, its cursor on one.
    def load_scene(rows, index)
      scene = PokemonLoadScene.new
      scene.instance_variable_set(:@commands, rows)
      scene.instance_variable_set(:@sprites, { "cmdwindow" => LoadWindow.new(index) })
      scene
    end

    def load_play
      rows = ["", "Nueva partida", "Opciones"]
      probe(:load_opening) do
        scene = load_scene(rows, 0)
        [said { scene.pbUpdate }, said { scene.pbUpdate }]
      end
      probe(:load_away_and_back) do
        scene = load_scene(rows, 0)
        scene.pbUpdate
        win = PokeAccess.sprite(scene, "cmdwindow")
        win.index = 1
        away = said { scene.pbUpdate }
        win.index = 0
        [away, said { scene.pbUpdate }]
      end
      probe(:load_elsewhere) { said { load_scene(rows, 2).pbUpdate } }
      probe(:load_titled) { said { load_scene(["Continuar", "Opciones"], 0).pbUpdate } }
      probe(:load_past_the_end) { said { load_scene(rows, 5).pbUpdate } }
      probe(:load_inactive) do
        scene = load_scene(rows, 0)
        PokeAccess.sprite(scene, "cmdwindow").active = false
        said { scene.pbUpdate }
      end
      probe(:load_no_rows) { said { load_scene(nil, 0).pbUpdate } }
      probe(:load_nested_hooks) do
        PokeAccess::Hooks.after_hook("LoadWindow", :update) { |_w, _r, _a| PokeAccess.speak("una fila", false) }
        said { load_scene(rows, 2).pbUpdate }
      end
    end

    # The trainer line with this debt, this money and these switches.
    def debt_line(debt, money, on68, on137)
      $PokemonGlobal.deuda = debt
      was = PokeAccess::Info.player_object.money
      PokeAccess::Info.player_object.money = money
      $game_switches[68] = on68
      $game_switches[137] = on137
      PokeAccess::Info.trainer_info
    ensure
      PokeAccess::Info.player_object.money = was
      $game_switches[68] = false
      $game_switches[137] = false
    end

    def pause_play
      probe(:pause_words) do
        %w[bag pokeball save options misiones reloj].map { |icon| PokeAccess::Menu2Pause.label([icon, "copia", "f"]) }
      end
      probe(:pause_others) { [PokeAccess::Menu2Pause.label(["otro", "Algo", "f"]), PokeAccess::Menu2Pause.label(["exit", "copia", "f"])] }
      probe(:pause_focus) { said { Menu2.new([["bag", "x", "f"], ["misiones", "x", "g"]], 1).redrawSelector } }
      probe(:pause_clock) do
        said do
          Menu2.new([["bag", "x", "f"], ["reloj", "x", "reloj"]], 1).pbUpdate do
            ItemsM.new([["", "Joya Verde", "openNoJoya"]], 0).pbUpdate do
              PokeAccess.speak("No hay gema.", true)
              Kernel.pbMessage("No hay gema.")
            end
          end
        end
      end
      probe(:debt_due) { [debt_line(1500, 500, true, false), debt_line(501, 500, true, false)] }
      probe(:debt_paid) { [debt_line(500, 500, true, false), debt_line(400, 500, true, false)] }
      probe(:debt_cleared) { debt_line(1500, 500, true, true) }
      probe(:debt_not_yet) { debt_line(1500, 500, false, false) }
    end

    def quests_play
      probe(:quest_marks) do
        [[18, 235, 170], [255, 115, 115], [197, 252, 70], [255, 255, 255], [18, 235, 171]].map do |r, g, b|
          PokeAccess::EdasQuests.mark(Quest.new("Misión", Shade.new(r, g, b)))
        end
      end
      probe(:quest_row) { PokeAccess::Quests.quest_row(Quest.new("Misión", Shade.new(255, 115, 115), false)) }
      probe(:quest_plain) { PokeAccess::Quests.color_mark(Quest.new("Misión", nil)) }
      probe(:quest_page) do
        log = Object.new
        log.instance_variable_set(:@sprites, { "pager" => Pager.new(255) })
        log.instance_variable_set(:@page, 0)
        [PokeAccess::Quests.page_mark(log), PokeAccess::Quests.with_page(log, "Detalle")]
      end
    end

    def battle_and_pc_play
      probe(:stars) { TestPoke.build(:iv => [31, 30, 29, 3, 1, 0]).then { |pk| PokeAccess::Party.pc_details(pk).last } }
      probe(:boss_level) do
        $game_switches[99] = true
        [PokeAccess::Battle.shown_level(Boss.new(1, 70)), PokeAccess::Battle.shown_level(Boss.new(0, 40)),
         PokeAccess::Battle.shown_level(Boss.new(3, 50))]
      end
      probe(:boss_off) do
        $game_switches[99] = false
        PokeAccess::Battle.shown_level(Boss.new(1, 70))
      end
    end

    # The rhythm game with these notes, opened, and what the next frames of its loop sound, batch by batch.
    def song(notes, batches)
      scene = Idol.new(notes)
      scene.pbStartScene
      batches.map do |frames|
        scene.frames = frames
        cues { scene.pbUpdate }
      end
    end

    def idol_play
      probe(:idol_open) { said { Idol.new([]).pbStartScene } }
      probe(:idol_chimes) { song([SongNote.new("up", 300), SongNote.new("left", 400)], [5, 1, 27, 1, 10]) }
      probe(:idol_together) { song([SongNote.new("right", 240), SongNote.new("down", 245)], [1, 1]) }
      probe(:idol_hit) { song([SongNote.new("up", 240, true), SongNote.new("left", 245)], [1]) }
      probe(:idol_past_reach) { song([SongNote.new("up", 197), SongNote.new("left", 240)], [1]) }
      probe(:idol_behind) do
        behind = SongNote.new("up", 400)
        song([behind, SongNote.new("left", 245)], [1, 42])
      end
      probe(:idol_unknown) { song([SongNote.new(nil, 240), SongNote.new("left", 245)], [1]) }
      probe(:idol_word) do
        PokeAccess::Config.sound_minigame = false
        scene = Idol.new([SongNote.new("up", 240)])
        scene.pbStartScene
        scene.frames = 1
        sounds = nil
        lines = said { sounds = cues { scene.pbUpdate } }
        PokeAccess::Config.sound_minigame = true
        [lines, sounds]
      end
      probe(:idol_after_loop) do
        note = SongNote.new("up", 300)
        scene = Idol.new([note])
        scene.pbStartScene
        scene.frames = 1
        scene.pbUpdate
        note.x = 240
        cues { PokeAccess::Frame.run_pollers }
      end
    end

    # An event of map 900 (or another) with these pages, [sheet, lines] each, its first one live.
    def person(name, pages, opts = {})
      built = pages.map do |sheet, lines|
        list = (lines || []).map { |line| line.is_a?(TestCmd) ? line : TestCmd.new(101, [line]) }
        TestPage.new(:sprite => sheet, :trigger => 0, :list => list)
      end
      $game_map.map_id = opts.fetch(:map, 900)
      TestGameEvent.new(:id => opts.fetch(:id, 1), :name => name, :pages => built, :active_page => built[0], :x => 5, :y => 5)
    end

    # The locator's name and category of such an event.
    def locate(*args)
      ev = person(*args)
      loc = PokeAccess::Locator
      [loc.target_name(ev), [:people, :objects].find { |c| loc.in_category?(ev, c) }]
    ensure
      $game_map.map_id = 900
    end

    def naming_play
      script = lambda { |line| TestCmd.new(355, [line]) }
      probe(:name_copied) do
        [locate("Carl", [["NPC_Calvo", ["\\tg[Kent]Soy el unico hombre del pueblo."]]]),
         locate("Azul", [["Alien 2", []]]), locate("Enfermera", [["Monja", []], ["Monja", ["\\tg[Posadera]Hola."]]])]
      end
      probe(:name_own) do
        [locate("Toby", [["Medium", ["\\tg[Hina]Toby, vamos."]]]), locate("Zesar", [["Cesar", ["\\tg[Z\u00E9sar]Hola."]]]),
         locate("Bryan", [["Ryan_mostacho", ["\\tg[\u00C1mbar]Hola."]]])]
      end
      probe(:name_hidden) { [locate("Albina de Kyu", [["Albina_de_Kyu", ["\\tg[???]Vaya."]]]), locate("Carl", [["NPC_Calvo", []]])] }
      probe(:name_things) do
        [locate("EV017", [["Golpe Roca", ["Esta roca parece poder romperse."]]]), locate("Horno", [["Rotom2", ["Rotom reacciona."]]]),
         locate("CaveMon", [["CaveMon", []]]), locate("PC", [["Capillas Dioses", ["\\tg[???]Viajera."]]])]
      end
      probe(:name_species) { locate("Deco", [["163", []]])[0] == PokeAccess::Data.species_name(163).to_s }
      probe(:name_trap) { locate("Item", [["Itemset3", ["Se acerca al objeto..."]]]) }
      sells = script.call("pbPokemonMart([:POTION])")
      probe(:name_shop) do
        [locate("Mart", [["Turbante", [sells]]]), locate("EV006", [["Camarera", ["\\tg[Wilny]Bienvenida.", sells]]])]
      end
      # The delivery man of map 6, who sells on his third page only: talked to on each of them.
      probe(:name_carl) do
        lines = [["\\tg[Carl]Ah, \\PN."], ["\\tg[Carl]Estamos algo alejados."], ["\\tg[Carl]Bienvenida, clienta.", sells]]
        pages = lines.map do |list|
          TestPage.new(:sprite => "Repartidor", :trigger => 0,
                       :list => list.map { |line| line.is_a?(TestCmd) ? line : TestCmd.new(101, [line]) })
        end
        pages.map do |live|
          PokeAccess::Locator.clear_verdicts
          PokeAccess::Locator.target_name(TestGameEvent.new(:id => 5, :name => "Carl", :pages => pages, :active_page => live))
        end
      end
      # A rock of map 4 that runs nothing, as EV29 does: its name, its category and the obstacle the routes see in it.
      probe(:dead_rock) do
        rock = person("EV029", [["Golpe Roca", []]], :map => 4, :id => 29)
        $game_switches[74] = true
        facet = PokeAccess::Routes::Effects.gate_facet(Struct.new(:ev, :x, :y, :trigger).new(rock, 5, 5, 0))
        [PokeAccess::Locator.target_name(rock), PokeAccess::Locator.in_category?(rock, :objects), facet]
      end
      probe(:name_biker) do
        ev = [["NPC_Motorista", ["\\tg[\\v[81]]Hola."]]]
        first = locate("Motorista Acosador", [["NPC_Motorista", []]])[0]
        before = locate("Desgraciado", ev)[0]
        $game_variables[81] = "Paquito"
        after = locate("Desgraciado", ev)[0]
        $game_variables[81] = 0
        [first, before, after]
      end
      probe(:name_places) do
        [locate("EV014", [["", ["\\PN rebusca.", script.call("Kernel.pbReceiveItem(PBItems::SAL)")]]], :map => 25, :id => 14)[0],
         locate("1", [["", ["Hola."]]], :map => 8, :id => 68)[0], locate("noShadow", [["", ["El cristal no reacciona."]]])[0]]
      end
      probe(:name_unseen) do
        ["Hay un libro llamado: Vampirismo", "El caldero rezumante te da malas vibraciones.", "La extra\u00F1a estatua se impone.",
         "<ac>\"Aqu\u00ED descansa Pralin\u00E9", "\\PN investiga el cuadro.", "Hacia Capit\u00F3polis."].map do |text|
          locate("EV026", [["", [text]]])[0]
        end
      end
      # The fairies of maps 98 and 136, the seal's unseen sides, a species' sheet at no opacity, and the satellite.
      probe(:name_fairies) do
        fairy = lambda { |lines| locate("Hada", [["Hadas del Caos", lines]]) }
        [fairy.call(["\\tg[Magni]Gracias."]), fairy.call(["\\tg[\u00C1mbar]Eres...", "\\tg[Hada]Oh."]), fairy.call([])]
      end
      probe(:name_transparent) do
        ev = person("Deco", [["163", ["El caldero burbujea."]]])
        drawn = PokeAccess::Locator.target_name(ev)
        PokeAccess::Locator.clear_verdicts
        ev.define_singleton_method(:opacity) { 0 }
        [drawn == PokeAccess::Data.species_name(163).to_s, PokeAccess::Locator.target_name(ev)]
      end
      probe(:name_satellite) { locate("Stelite", [["Satelite", []]]) }
      probe(:name_room) do
        ["Todos los papeles est\u00E1n en blanco...", "Un ruido de est\u00E1tica se desprende de la radio.", "Solo es un caj\u00F3n."].map do |text|
          locate("EV011", [["", [text]]])[0]
        end
      end
      probe(:name_dark_copy) { PokeAccess::Locator.hidden?(person("EV002", [["", ["El paquete."]]], :map => 85, :id => 2)) }
      probe(:name_scenery) do
        loc = PokeAccess::Locator
        [person("Luz", [["light1", []]]), person("EV002", [["Antorcha", []]]), person("EV002", [["Antorcha", ["Quema."]]]),
         person("EV023", [["", ["La alfombra."]]], :map => 46, :id => 23)].map { |ev| loc.hidden?(ev) }
      end
      probe(:name_lens) do
        was = [$scene, $game_player]
        $scene = Scene_Map.new
        ev = person("#EOTSHOW", [["Esqueleto Elegante", ["\\tg[Monospace]Hola."]]])
        $game_player = TileWorldPlayer.new(5, 6)
        down = PokeAccess::Locator.hidden?(ev)
        $scene.eye_of_truth = true
        up = [PokeAccess::Locator.hidden?(ev), PokeAccess::Locator.target_name(ev)]
        $game_player = TileWorldPlayer.new(5, 12)
        away = PokeAccess::Locator.hidden?(ev)
        $scene, $game_player = was
        [down, up, away]
      end
    end

    # A member of the party with these fields, caught in the ball of this number.
    def member(opts = {})
      pk = TestPoke.build({ :name => "Tester", :hp => 20, :totalhp => 40, :shiny => true }.merge(opts))
      pk.define_singleton_method(:ballused) { 1 }
      pk
    end

    def party_play
      def Kernel.pbBallTypeToBall(_n); :GREATBALL; end
      def pbBallTypeToBall(_n); :GREATBALL; end
      PokeAccess::Data.define_singleton_method(:item_name) { |id| id == :GREATBALL ? "Super Ball" : nil }
      def pbPokemonIconFile(pk); "Graphics/Icons/icon#{pk.species}"; end
      probe(:party_row) { PokeAccess::Verbosity.whole { PokeAccess::Party.party_line([member], 0) } }
      probe(:summary_sheet) do
        pk = member
        pk.define_singleton_method(:ot) { "Laura" }
        pk.define_singleton_method(:publicID) { 12345 }
        pk.define_singleton_method(:exp) { 777 }
        PokeAccess::Info.summary_text(pk)
      end
    end

    field_moves_play
    world_play
    naming_play
    party_play
    load_play
    pause_play
    quests_play
    battle_and_pc_play
    idol_play
  RUBY

  profile "edas", WORLD, PLAY

  # The guide's flat chime toward d at the minigames' volume.
  def chime(d)
    file, pitch = PokeAccess::Sound::Catalog::GUIDE_FLAT[d]
    [file, PokeAccess::Sound::Mixer.volume(:minigame), (pitch * PokeAccess::Sound::Mixer.flat_factor(:guide)).round]
  end

  test "loads whole, what it imports and every plugin, and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal [], played(:absent_functions) & %w[drawFormattedTextEx2]
  end

  test "goes by its own name, not its common's" do
    assert_equal "edas", played(:profile_name)
  end

  test "its key hints are RPG Maker XP's letters, and its passability reads nothing an event sets" do
    assert_equal PokeAccess::KeyHints::RGSS_LETTERS, played(:key_letters)
    assert_equal true, played(:plain_passability)
  end

  test "the remap screen tells what L does on the map, and takes the game's E and F keys" do
    assert_equal [:edas_btn_l, [[:gem_flight, 0x45, :edas_key_e], [:text_log, 0x46, :rem_ext_key_f]]], played(:remap)
  end

  test "any of its five moves cuts, and a move that does not cut does not" do
    assert_equal [true, true, true, true, true, false], played(:cut_moves)
  end

  test "the other field moves are asked as ever, and Cut with no finder is not a no" do
    assert_equal [true, false], played(:other_move)
    assert_nil played(:cut_unreadable)
  end

  test "a breakable rock is an obstacle the bionic arm clears with the action button, and asks for the arm before it" do
    before, after = played(:rocks)
    assert_equal [:loc_rock_smash, t(:loc_gate_route_need, :what => t(:loc_rock_smash), :move => "Brazo bionico"),
                  t(:loc_gate_need, :what => t(:loc_rock_smash), :dir => PokeAccess::Routes::Text.side(6), :move => "Brazo bionico")], before
    assert_equal [:loc_rock_smash, "#{t(:loc_gate_route_bare, :what => t(:loc_rock_smash))}, #{t(:loc_act_route)}",
                  "#{t(:loc_gate_bare, :what => t(:loc_rock_smash), :dir => PokeAccess::Routes::Text.side(6))}, #{t(:loc_act_route)}"], after
  end

  test "water can be taken with the Blood Medallion or a Pokemon that knows Surf" do
    assert_equal [true, false, true], played(:surf_rules)
  end

  test "on a map where the medallion does nothing only a Pokemon that knows Surf can, and the other moves' items are untouched" do
    assert_equal [false, true, false], played(:surf_no_surf_map)
  end

  test "with no list of such maps the medallion works everywhere" do
    assert_equal true, played(:surf_no_list)
  end

  test "water ahead is said floatable with the medallion, and plain without it, on a map it does nothing on and with company" do
    surf = [[t(:edas_float_ahead), false]]
    water = [[t(:water_ahead), false]]
    assert_equal [surf, water, water, water], played(:water_cues)
  end

  test "floating already, the water ahead is no longer anything to start on" do
    assert_equal [], played(:water_floating)
  end

  test "a way by water is planned only where the medallion works, and said to be barred by company along" do
    assert_equal [:surf, :none, :none, :company], played(:water_plans)
  end

  test "the form is said queued only when it changes, also when the game drops the bike's mode with no function of its own" do
    assert_equal [[[t(:edas_vampire_on), false]], [], [[t(:edas_vampire_off), false]], []], played(:vampire)
  end

  test "the time of day is night under the Time Orb, whatever the clock says" do
    assert_equal [:tod_night, nil], played(:orb_night)
  end

  test "on a map the action key does nothing on, the water goes by Surf even with the medallion" do
    assert_equal t(:surf_ahead), played(:float_no_surf_map)
  end

  test "taking to the water is said as floating with the medallion, and as Surf with only a Pokemon that knows it" do
    float = [t(:edas_float_ahead), t(:edas_float_here), t(:edas_float_toward, :dir => "x"), t(:edas_float_company)]
    surf = [t(:surf_ahead), t(:loc_surf_here), t(:loc_surf_toward, :dir => "x"), t(:loc_surf_company)]
    assert_equal [float, surf], played(:float_words)
  end

  test "the bike is the vampire, the lens the Dark Gem's, the quest detail names no giver, and any other line stands" do
    assert_equal [t(:edas_unfloat_here, :dir => "x"), t(:edas_unfloat_route), t(:edas_unfloat_spot), t(:edas_lens_on), t(:edas_lens_off),
                  "Misión, En progreso. Lleva el paquete", t(:water_ahead)], played(:other_words)
  end

  test "the Eye of Truth marks an event with EOT and HIDE or SHOW in its name, with or without the hash" do
    assert_equal [true, true, false, false, false], played(:lens)
  end

  test "the Eye of Truth is the Dark Gem's power, usable once switch 231 gives the gem, read by name alone" do
    assert_equal [t(:edas_lens_name), [false, true], false, false], played(:lens_declared)
  end

  test "every picture has its text, literal or in the mod's words" do
    names = played(:picture_names).to_h
    %w[intro1 BadEndingCiencia GoodEndingCiencia NormalEnding FinalCorrida haremending aend aende Edas].each do |name|
      refute_nil names[name], name
    end
    assert_equal "Pokémon Edas: Código Ámbar", names["Código Ámbar"]
    assert_equal "¿Fin?", names["aende"]
    { "campos" => :edas_pic_fields, "Camión Base" => :edas_pic_truck, "Centefico1" => :edas_pic_scientists,
      "Draculaura1" => :edas_pic_night, "Dibujo Ecchi" => :edas_pic_drawing, "Escena1_Capa2" => :edas_pic_satellite }.each do |name, key|
      assert_equal t(key), names[name], name
    end
  end

  test "a picture is said as it is shown, cutting in" do
    assert_equal [["¿Fin?", true]], played(:picture_shown)
  end

  test "people copied under one label go by their name box, their sheet's cast or another page's box" do
    assert_equal [["Kent", :people], ["Violeta", :people], ["Posadera", :people]], played(:name_copied)
  end

  test "a name of the editor's own stands whoever speaks first, spelled as the box writes it" do
    assert_equal [["Toby", :people], ["Zésar", :people], ["Bryan", :people]], played(:name_own)
  end

  test "someone whose box hides the name is unknown, and one under a copied label with no box just a person" do
    assert_equal [[t(:msg_speaker_unknown), :people]] * 2, played(:name_hidden)
  end

  test "things are named by what their sheet draws and filed as objects" do
    assert_equal [:loc_rock_smash, :rea_ev_fridge, :rea_ev_dust, :edas_ev_shrine].map { |k| [t(k), :objects] }, played(:name_things)
    assert_equal true, played(:name_species)
  end

  test "a ball that is no item is an object like any other, and a shop's keeper a shopkeeper" do
    assert_equal [t(:loc_object), :objects], played(:name_trap)
    assert_equal [["tendero", :people]] * 2, played(:name_shop)
  end

  test "a shopkeeper whose box writes the name the editor gives him goes by it, selling or not" do
    assert_equal %w[Carl Carl Carl], played(:name_carl)
  end

  test "a rock that never breaks is just a rock, and no way for the routes" do
    assert_equal ["Roca", true, nil], played(:dead_rock)
  end

  test "the biker goes by the name the player gives him" do
    assert_equal [t(:msg_speaker_unknown), "Desgraciado", "Paquito"], played(:name_biker)
  end

  test "an altar with a hidden button is an altar, a talking tree a tree with a face, and the Tower's dead crystal a crystal" do
    assert_equal [t(:ss2_pz_altar), t(:edas_ev_face_tree), t(:rea_ev_crystal)], played(:name_places)
  end

  test "what the map's tiles draw goes by how its text opens, and a sign stays a sign" do
    assert_equal [:rea_ev_book, :edas_ev_cauldron, :arm_n_statue, :anil_tomb, :rea_painting, :loc_sign].map { |k| t(k) },
                 played(:name_unseen)
  end

  test "a fairy goes by the name in her box, and is a fairy while no box names her" do
    assert_equal [["Magni", :people], ["Hada", :people], ["Hada", :people]], played(:name_fairies)
  end

  test "a sheet drawn at no opacity names nobody: the event goes by its text" do
    assert_equal [true, t(:edas_ev_cauldron)], played(:name_transparent)
  end

  test "the satellite is a satellite, and the last room's papers, radio and drawer go by their text" do
    assert_equal [t(:edas_ev_satellite), :objects], played(:name_satellite)
    assert_equal [t(:rbn_papers), t(:edas_ev_radio), t(:edas_mansion_drawer)], played(:name_room)
  end

  test "glows, torches that do nothing, the rug over the club's key and the parcel table's copy out of the room stay out of the lists" do
    assert_equal [true, true, false, true], played(:name_scenery)
    assert_equal true, played(:name_dark_copy)
  end

  test "who only the Eye of Truth shows is listed and named only while it shows them" do
    assert_equal [true, [false, "Monospace"], true], played(:name_lens)
  end

  test "the party panel says its bar with no figures, the ball and no star, as it draws them" do
    row = played(:party_row)
    assert_includes row, t(:bt_hp_pct, :n => 50)
    assert_includes row, t(:sum_ball, :b => "Super Ball")
    refute_includes row, "20"
    refute_includes row, t(:pk_shiny)
  end

  test "the summary's sheet leaves out the original trainer and the ID, which no page paints" do
    sheet = played(:summary_sheet)
    assert_includes sheet, "777"
    refute_includes sheet, "Laura"
    refute_includes sheet, "12345"
  end

  test "the load screen names its Continue row as it opens, queued, and only once" do
    assert_equal [[[t(:msv_continue), false]], []], played(:load_opening)
  end

  test "back on the Continue row it is named again, cutting in, and the other rows are the generic reader's" do
    assert_equal [[], [[t(:msv_continue), true]]], played(:load_away_and_back)
    assert_equal [], played(:load_elsewhere)
  end

  test "a row with a title, no row, an idle window and no rows at all say nothing" do
    assert_equal [[], [], [], []], [played(:load_titled), played(:load_past_the_end), played(:load_inactive), played(:load_no_rows)]
  end

  test "what a frame of the load screen updates can still say its own" do
    assert_equal [["una fila", false]], played(:load_nested_hooks)
  end

  test "the pause menu's icons are said by the word each carries" do
    assert_equal ["Bolsa", "Equipo", "Guardar", "Opciones", "Misiones", "Reloj Arcano"], played(:pause_words)
    assert_equal [["Misiones", true]], played(:pause_focus)
  end

  test "a message on the clock opened from the pause menu gives the clock's slot again, not the menu's entry" do
    slot = [PokeAccess::Verbosity.list_entry(t(:clara_gem_empty), 1, 1), false]
    assert_equal [["Reloj Arcano", true], slot, ["No hay gema.", true], slot], played(:pause_clock)
  end

  test "an icon it does not paint falls to the shared reader" do
    assert_equal ["Algo", t(:m2_exit)], played(:pause_others)
  end

  test "the trainer line says what is still owed, as the menu paints it" do
    assert_includes played(:debt_due)[0], "Deuda: 1000$"
    assert_includes played(:debt_due)[1], "Deuda: 1$"
  end

  test "no debt is said once paid, once cleared or before it starts" do
    (played(:debt_paid) + [played(:debt_cleared), played(:debt_not_yet)]).each { |line| refute_includes line, "Deuda" }
  end

  test "a quest's mark goes by the exact colour its name is painted in" do
    assert_equal [t(:edas_quest_blue), t(:edas_quest_red), t(:edas_quest_green), nil, nil], played(:quest_marks)
    assert_nil played(:quest_plain)
  end

  test "a quest's row says its mark" do
    assert_includes played(:quest_row), t(:edas_quest_red)
  end

  test "a quest's detail says no page: the sprite named pager is a separator" do
    assert_equal [nil, "Detalle"], played(:quest_page)
  end

  test "the PC says each stat's star among the full details, in the panel's order" do
    list = ["#{t(:st_hp)} #{t(:iv_star_perfect)}", "#{t(:st_atk)} #{t(:iv_star_high)}", "#{t(:st_def)} #{t(:iv_star_low)}",
            "#{t(:st_spatk)} #{t(:iv_star_low)}", "#{t(:st_spdef)} #{t(:iv_star_empty)}", "#{t(:st_speed)} #{t(:iv_star_low)}"]
    assert_equal [t(:iv_stars, :list => list.join(", ")), :full], played(:stars)
  end

  test "a boss's box draws no level, the player's and a partner's do, and off a boss battle all do" do
    assert_equal [nil, 40, 50], played(:boss_level)
    assert_equal 70, played(:boss_off)
  end

  test "the rhythm game opens with what it is and how it goes, queued" do
    assert_equal [["#{t(:edas_idol_title)}. #{t(:edas_idol_hint)}", false]], played(:idol_open)
  end

  test "each arrow sounds toward its direction a fifth of a second before coming within reach, once" do
    assert_equal [[], [chime(8)], [], [chime(4)], []], played(:idol_chimes)
  end

  test "arrows due together sound in the song's order, each once" do
    assert_equal [[chime(6), chime(2)], []], played(:idol_together)
  end

  test "a note already struck, one past its reach and one the song names no arrow for are skipped" do
    assert_equal [[chime(4)]], played(:idol_hit)
    assert_equal [[chime(4)]], played(:idol_past_reach)
    assert_equal [[chime(4)]], played(:idol_unknown)
  end

  test "a note behind the last one sounded stays quiet" do
    assert_equal [[chime(4)], []], played(:idol_behind)
  end

  test "with the minigames' sounds off the arrow is the word, cutting in" do
    assert_equal [[[t(:dir_up), true]], []], played(:idol_word)
  end

  test "no arrow sounds outside the game's loop" do
    assert_equal [], played(:idol_after_loop)
  end
end
