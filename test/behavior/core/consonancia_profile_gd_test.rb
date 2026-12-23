# The Pokemon Consonancia profile loaded whole, over doubles with the shape of its scripts: the speaker's name its
# NameBox shows beside each message, the difficulty choice whose pictures paint each mode's description and the
# credit pictures and the video before the title, the EV/IV Redirector, the town map's regions, the keys its box storage
# paints, the locator's names for its events, the obstacles its companions clear and the table of its roulette. In a
# process of its own, since its message speaker would lead every other test's dialogue.
class ConsonanciaProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # Fancy Badges' names (_PluginScripts/Fancy Badges/Config.rb), the badges as the game calls them.
    module FancyBadges
      NAMES = ["Medalla Calma", "Medalla Libertad", "Medalla Temple", "Medalla Unión"]
    end

    # The name's window NameBox.load builds (a Window_AdvancedTextPokemon in the game).
    class ConsNameWindow
      attr_accessor :text
      def initialize(text); @text = text; @disposed = false; end
      def dispose; @disposed = true; end
      def disposed?; @disposed; end
    end

    # 0426_Mostrar nombres NPCs.rb cut down to what the reader reads: load puts the name, its \PN already the
    # player's, in a window of its own, kept until dispose.
    module NameBox
      def self.load(name)
        @namebox.dispose if @namebox
        @namebox = ConsNameWindow.new(name.gsub(/\\[Pp][Nn]/, "Rojo"))
      end
      def self.dispose
        @namebox.dispose if @namebox
        @namebox = nil
      end
    end

    # 0439_Modos de Juego.rb's scene, its blocking loop left out: creating it lights the first mode, move stands for an
    # arrow press and dispose_sprites for the choice made.
    class Scene_DifficultyMode
      def initialize
        @mode_index = 0
        @sprites = {}
        @modes = ["Modo Normal", "Modo Radical"]
        create_sprites
      end
      def create_sprites; update_mode_sprites; end
      def update_mode_sprites; @sprites = { @modes[@mode_index] => :picture }; end
      def move(step); @mode_index = (@mode_index + step) % 2; update_mode_sprites; end
      def dispose_sprites; @sprites.clear; end
      # The press that chooses, its question answered; a Yes closes the screen.
      def update_main_selection(yes = nil)
        return if yes.nil?
        PokeAccess.note_dialogue_seen
        PokeAccess.speak("¿Seleccionar #{@modes[@mode_index]}?", false)
        @menu_terminated = true if yes
      end
    end

    # The title's scene, @screen its title once built, and the stock intro's list of credit pictures, which the
    # title plugin's cyclePics fades in first.
    class Scene_Intro
      def title!; @screen = :title; end
    end
    class IntroEventScene
      SPLASH_IMAGES = ["splash1", "splash2"]
    end

    # mkxp-z's movie player, which Cinematic OP calls with the video, its volume and whether it can be skipped.
    module Graphics
      def self.play_movie(_file, _volume = 100, _skippable = false); :played; end
    end

    # The EV/IV Redirector's scene: drawPokeData paints the panel once, drawScreen the six stat rows (name, value, EV,
    # IV) with the recommended picture beside PS and Vel., the totals of the mode edited, the cost and Confirm, as the
    # plugin's does; a spec moves @selected_stat, @mode and the figures.
    class EVReorganizeScene
      NAMES = ["PS", "Ataque", "Defensa", "Vel.", "At. Esp.", "Def Esp."]
      attr_accessor :selected_stat, :mode, :evs, :cost
      def initialize
        @selected_stat = 0
        @mode = :EV
        @evs = [252, 0, 0, 252, 0, 0]
        @cost = 0
      end
      def drawPokeData
        pbDrawTextPositions(nil, [["EV Redirector", 26, 22, :left, nil, nil], ["Pikachu", 46, 68, :left, nil, nil],
                                  ["Objeto", 66, 324, :left, nil, nil], ["[D] Cambiar modo (IV)", 282, 22, :left, nil, nil],
                                  ["Bayas Aranja", 16, 358, :left, nil, nil], ["50", 46, 98, :left, nil, nil],
                                  ["♂", 178, 68, :left, nil, nil]])
        pbDrawImagePositions(nil, [["Graphics/UI/Summary/icon_ball_POKEBALL", 14, 60]])
      end
      def drawScreen
        textpos = []
        images = []
        NAMES.each_with_index do |name, i|
          y = 88 + i * 32
          textpos.push([name, 234, y + 4, 0, nil, nil], [(100 + i).to_s, 366, y + 4, 2, nil, nil],
                       [@evs[i].to_s, 424, y + 4, 2, nil, nil], ["31", 476, y + 4, 2, nil, nil])
          images.push(["Graphics/UI/EVRedirector/recomended", 330, y + 8, 0, 0, -1, -1]) if [0, 3].include?(i)
          images.push(["Graphics/UI/EVRedirector/selector", 224, y - 3, 0, 0, -1, -1]) if i == @selected_stat
        end
        total = @evs.inject(0) { |a, b| a + b }
        textpos.push(["EVs Totales: #{total}/510", 234, 288, false, nil, nil],
                     ["EVs Restantes: #{510 - total}", 234, 320, false, nil, nil])
        textpos.push(["Coste: #{@cost}$", 234, 352, false, nil, nil], ["Confirmar", 400, 352, false, nil, nil])
        pbDrawTextPositions(nil, textpos)
        pbDrawImagePositions(nil, images)
        :drawn
      end
      def pbEndScene; nil; end
    end

    # The town map (0301_UI_RegionMap.rb) with Switch Map's switch and legend, over two regions of a few places each ([x, y,
    # name, detail, map its healing spot leads to]); the player is in the first, at (3, 4). The head is drawn after the
    # square is asked for on opening, before it on a switch.
    class MapBottomSprite
      attr_writer :mapname, :maplocation, :mapdetails
    end
    class PokemonRegionMap_Scene
      Region = Struct.new(:name, :point)
      REGIONS = [Region.new("Passio Oeste", [[3, 4, "Pueblo Brote", "Casa de Erika", 1], [5, 4, "Ruta 1", "", 2]]),
                 Region.new("Passio Este", [[3, 4, "Isla Rubí", "Un faro", 3], [9, 4, "Isla Zafiro", "", 4]])]
      attr_accessor :alone
      def pbStartScene(_as_editor = false, _fly_map = false)
        @map = REGIONS[0]
        @map_x, @map_y = 3, 4
        @sprites = { "mapbottom" => MapBottomSprite.new }
        show_bar
        @sprites["player"] = :head
        draw_switch_legend unless @alone
      end
      def show_bar
        @sprites["mapbottom"].mapname = @map.name
        @sprites["mapbottom"].maplocation = pbGetMapLocation(@map_x, @map_y)
      end
      def place(x, y); @map.point.find { |p| p[0] == x && p[1] == y }; end
      def pbGetMapLocation(x, y); (place(x, y) || [])[2].to_s; end
      def pbGetMapDetails(x, y); (place(x, y) || [])[3].to_s; end
      def pbGetHealingSpot(x, y); place(x, y) && [place(x, y)[4], 8, 8]; end
      def draw_switch_legend
        pbDrawTextPositions(nil, [["Z: Cambiar Mapa", 340, 7, 0, nil, nil]])
      end
      def __switch_to_next_region
        @map = REGIONS[(REGIONS.index(@map) + 1) % 2]
        @sprites.delete("player")
        @sprites["player"] = :head if @map == REGIONS[0]
        show_bar
      end
      def pbEndScene; end
    end
    def $PokemonGlobal.visitedMaps; { 1 => true, 2 => true, 3 => true, 4 => true }; end

    # The box storage's overlay ([MUI] Enhanced Pokemon UI/[004] Storage UI.rb): the two buttons and the row of keys.
    class PokemonStorageScene
      def pbUpdateOverlay(_selection, _party = nil)
        pbDrawTextPositions(nil, [["Equipo: 1", 274, 350, :center, nil, nil], ["Salir", 450, 350, :center, nil, nil]])
        pbDrawTextPositions(nil, [["W: Buscar |  Z: Ordenar (Pulsar en el nombre de la caja)", 198, 6, :left, nil, nil]])
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    def cons_talk
      NameBox.load('Erika')
      pbMessageDisplay(nil, "¡A combatir!")
      pbMessageDisplay(nil, "Toma esta medalla.")
      NameBox.load('\PN')
      pbMessageDisplay(nil, "¡Gracias!")
      NameBox.dispose
      pbMessageDisplay(nil, "Has obtenido la Medalla Calma.")
    end

    def cons_modes
      scene = Scene_DifficultyMode.new
      scene.move(1)
      scene.move(-1)
      kept = PokeAccess::Info.info_text
      scene.dispose_sprites
      [kept, PokeAccess::Info.info_text]
    end

    probe(:bag_and_back) { [:bt_cmd_bag, :pc_cancel].map { |key| PokeAccess::BattleScene.command_word(key) } }
    probe(:detail_types) do
      pk = TestPoke.build(:name => "Tester")
      def pk.types; [:FIRE]; end
      [PokeAccess::Data.pokemon_types(pk).length, PokeAccess::Summary.detail_types(pk)]
    end
    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:plain) { PokeAccess::World::Probe.plain? }
    probe(:roulette) do
      species = [:WYNAUT, :AZURILL, :SKITTY, :MAKUHITA].map { |id| PokeAccess::Data.species_name(id) }
      [species, PokeAccess::FLRouletteBridge.cell(3, 2), PokeAccess::FLRouletteBridge.cell(1, 4)]
    end
    probe(:talk) { said { cons_talk } }
    probe(:disposed_window) do
      said do
        NameBox.load('Erika')
        NameBox.instance_variable_get(:@namebox).dispose
        pbMessageDisplay(nil, "Adiós.")
      end
    end
    probe(:modes) { said { cons_modes } }
    probe(:modes_info) { cons_modes }
    probe(:modes_asked) do
      scene = Scene_DifficultyMode.new
      [nil, false, true].map { |yes| said { scene.update_main_selection(yes) } }
    end
    probe(:ev_icons) do
      pk = TestPoke.build(:name => "Pikachu", :shiny => true, :status => :POISON, :hp => 5)
      [PokeAccess::ConsonanciaEvRedirector.icons(pk), PokeAccess::ConsonanciaEvRedirector.icons(nil)]
    end
    probe(:ev_redirector) do
      scene = EVReorganizeScene.new
      said do
        scene.drawPokeData
        scene.drawScreen
        scene.drawScreen
        scene.selected_stat = 1
        scene.drawScreen
        scene.evs[1] = 4
        scene.cost = 200
        scene.drawScreen
        scene.selected_stat = 6
        scene.drawScreen
        scene.mode = :IV
        scene.drawScreen
      end
    end
    # The town map opened, then what the block does on it, each step's lines apart.
    def cons_map(alone = false)
      scene = PokemonRegionMap_Scene.new
      scene.alone = alone
      out = [said { scene.pbStartScene; PokeAccess::Frame.run_pollers }]
      out.concat(yield(scene)) if block_given?
      out
    ensure
      scene.pbEndScene
    end

    def cons_switch(scene)
      said { scene.__switch_to_next_region; PokeAccess::Frame.run_pollers }
    end

    probe(:map_switch) { cons_map { |scene| [cons_switch(scene), cons_switch(scene)] } }
    probe(:map_info) { cons_map { |scene| [cons_switch(scene), PokeAccess::Info.info_text] }.last }
    probe(:map_jump) do
      cons_map do |scene|
        jump = lambda { PokeAccess::TownMap.jump(scene, :right); PokeAccess::TownMap.cursor(scene) }
        first = jump.call
        cons_switch(scene)
        [first, jump.call]
      end.last(2)
    end
    probe(:map_alone) { cons_map(true) }
    probe(:map_keys) do
      PokeAccess::Config.rebinds = { :a => 0x4B }
      moved = cons_map.last.last
      PokeAccess::Config.verbosity = :brief
      [moved, cons_map.last.last]
    ensure
      PokeAccess::Config.verbosity = :full
      PokeAccess::Config.rebinds = {}
    end
    probe(:pc_box) do
      box = Struct.new(:name).new("Caja 1")
      storage = Object.new
      storage.define_singleton_method(:currentBox) { 0 }
      storage.define_singleton_method(:[]) { |_box, slot = nil| slot ? nil : box }
      rows = lambda do
        scene = PokemonStorageScene.new(storage)
        [-1, -2].map { |at| said { scene.pbUpdateOverlay(at) } }
      end
      PokeAccess::Config.rebinds = { :r => 0x4B }
      moved = rows.call
      PokeAccess::Config.verbosity = :brief
      [moved, rows.call]
    ensure
      PokeAccess::Config.verbosity = :full
      PokeAccess::Config.rebinds = {}
    end
    probe(:pc_search) do
      found = TestPoke.build(:name => "Pikachu")
      storage = Object.new
      storage.define_singleton_method(:currentBox) { 0 }
      storage.define_singleton_method(:maxPokemon) { |_box| 1 }
      storage.define_singleton_method(:[]) { |_box, slot = nil| slot ? found : Struct.new(:name).new("Caja 1") }
      icon = Struct.new(:opacity).new(255)
      box = Object.new
      box.define_singleton_method(:getPokemon) { |_slot| icon }
      scene = PokemonStorageScene.new(storage)
      scene.instance_variable_set(:@sprites, { "box" => box })
      scene.on_search_frame = lambda { PokeAccess::Frame.run_pollers }
      said { scene.pbSearch(0) }
    end
    probe(:ev_return) { EVReorganizeScene.new.drawScreen }
    probe(:ev_panel_brief) do
      PokeAccess::Config.verbosity = :brief
      said { EVReorganizeScene.new.drawPokeData }
    ensure
      PokeAccess::Config.verbosity = :full
    end
    probe(:ev_info) do
      scene = EVReorganizeScene.new
      scene.drawPokeData
      scene.drawScreen
      kept = PokeAccess::Info.info_text
      scene.pbEndScene
      [kept, PokeAccess::Info.info_text]
    end
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    def cons_event(id, name, sheet, cmds)
      page = TestPage.new(:trigger => 0, :sprite => sheet, :list => cmds + [TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => id, :name => name, :pages => [page])
      $game_map.events[id] = ev
      World.next_frame
      ev
    end

    def cons_name(id, name, sheet, *cmds)
      PokeAccess::Locator.target_name(cons_event(id, name, sheet, cmds))
    end

    # A bin that hides an item: its first page, live, hands it over unseen; the second says the bin is empty.
    def cons_bin(id)
      full = TestPage.new(:list => [TestCmd.new(111, [12, "pbReceiveItem(:ANTIDOTE)"]), TestCmd.new(0, [])])
      empty = TestPage.new(:list => [TestCmd.new(101, ["La papelera está vacía."]), TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => id, :name => "Objeto", :pages => [full, empty], :active_page => full)
      $game_map.events[id] = ev
      World.next_frame
      PokeAccess::Locator.target_name(ev)
    end

    def cons_script(s); TestCmd.new(355, [s]); end
    def cons_text(s); TestCmd.new(101, [s]); end

    # A bush's page: it tells what blocks the way, and with switch 4 on (Erika's Vileplume) it erases itself.
    def cons_bush
      [cons_text("Un pequeño arbusto bloquea el camino."), TestCmd.new(111, [0, 4, 0]), cons_script("pbEraseThisEvent")]
    end

    # What the routes read and say with the leaders' switches as given: whether Cut and Strength can be used, the
    # bush's obstacle (label, move, item), the move pushing the boulder needs, then the route blocked by the bush and
    # what to do in front of the bush and of the boulder, both to the right.
    def cons_field(on)
      $game_switches[4] = on
      $game_switches[6] = on
      bush = cons_event(251, "ArbolCorte", "Object tree 1", cons_bush)
      rock = cons_event(252, "EV052", "Object boulder", [TestCmd.new(111, [0, 6, 0]), cons_script("pbSetSelfSwitch(52, 'A', true)")])
      record = Struct.new(:ev, :x, :y, :trigger).new(bush, 0, 0, 0)
      push = PokeAccess::Routes::Effects.push_move(rock)
      cut = { :kind => :field, :label => :loc_cut_tree, :move => :CUT, :ev => bush, :x => 2, :y => 1 }
      shove = { :kind => :field, :label => :loc_strength_boulder, :move => push[0], :ev => rock, :x => 2, :y => 1,
                :act => true }
      text = PokeAccess::Routes::Text
      [PokeAccess::FieldMoves.can?(:CUT), PokeAccess::FieldMoves.can?(:STRENGTH),
       PokeAccess::Routes::Effects.gate_facet(record), push, text.gate_route(cut), text.hold(cut, 1, 1),
       text.hold(shove, 1, 1)]
    ensure
      $game_switches[4] = false
      $game_switches[6] = false
    end

    probe(:field_off) { cons_field(false) }
    probe(:field_on) { cons_field(true) }
    probe(:video) do
      skippable = said { Graphics.play_movie("Movies/VideoOut.ogv", 80, true) }
      fixed = said { Graphics.play_movie("Movies/VideoOut.ogv", 80, false) }
      PokeAccess::Config.verbosity = :brief
      [skippable, fixed, said { Graphics.play_movie("Movies/VideoOut.ogv", 80, true) }]
    ensure
      PokeAccess::Config.verbosity = :full
    end

    probe(:loc_items) do
      [cons_name(201, "EV001", "Object ball", cons_script("$player.outfit=2"), cons_script("pbReceiveItem(:REPEL)")),
       cons_name(202, "Objeto", "", TestCmd.new(111, [12, "pbReceiveItem(:ORANBERRY)"])), cons_bin(205),
       cons_name(203, "Objeto", "", cons_text("La papelera está vacía.")),
       cons_name(204, "Objeto", "", cons_text("¡Has obtenido una ficha de gacha!"))]
    end
    probe(:loc_speakers) do
      [cons_name(211, "EV027", "NPC_Artista", cons_script("NameBox.load('Fan de Francine')"), cons_text("¡Hola!")),
       cons_name(212, "Margarita2", "Lario", cons_script("NameBox.load('Lario')"), cons_text("¡Hola!")),
       cons_name(213, "Margarita", "Margarita", cons_script("NameBox.load('Prof. Margarita')"), cons_text("¡Hola!")),
       cons_name(214, "Erika", "Erika", cons_script("NameBox.load('Misty')"), cons_text("¡Hola!")),
       cons_name(215, "EV015", "NPC_Chica", cons_text("¡Hola!"), cons_script("NameBox.load('Alik')")),
       cons_name(216, "EV016", "NPC_Chica", cons_script("NameBox.load('\\PN')"), cons_text("¡Hola!"))]
    end
    probe(:loc_words) do
      [cons_name(221, "Nestor", "Nestor", cons_text("...")), cons_name(222, "EV022", "NPC_Ninio2", cons_text("...")),
       cons_name(223, "EV023", "NPC_ChicaMechonAzul", cons_text("...")),
       cons_name(224, "EV024", "NPC_GuayF3", cons_text("...")), cons_name(225, "EV025", "NPC_Gimnasio", cons_text("...")),
       cons_name(226, "EV026", "palancas", cons_script("pbSEPlay('Headbutt')")),
       cons_name(227, "SinHuellas", "NPC_Chica", cons_text("...")),
       cons_name(228, "EV028", "Object boulder", cons_text("Es una roca muy pesada.")),
       cons_name(229, "ArbolCorte", "Object tree 1", *cons_bush),
       cons_name(230, "Monotype Challenge", "Hinata", cons_text("¡Me llamo Hinata!")),
       cons_name(231, "EV031", "NPC_HombreNegro", cons_text("Trabajo como guarda de seguridad.")),
       cons_name(232, '"noshadow"', "Brillitos", cons_text("Esta pared tiene un brillo especial.")),
       cons_name(233, "EV033", "Trofeos"), cons_name(234, "EV034", "Santuarios Funestos"),
       cons_name(235, "EV035", "aro_hoopa")]
    end
    probe(:loc_filed) do
      [PokeAccess::Locator.event_category(cons_event(241, '"noshadow"', "Brillitos", [cons_text("...")])),
       PokeAccess::Locator.event_category(cons_event(242, "EV042", "Trofeos", [])),
       PokeAccess::Locator.event_category(cons_event(243, "EV043", "NPC_Chica", [cons_text("...")])),
       PokeAccess::Locator.hidden?(cons_event(244, '"noshadow"', "defaultShadow", [])),
       PokeAccess::Locator.hidden?(cons_event(245, '"noshadow"', "defaultShadow", [cons_text("...")]))]
    end
    probe(:controls) { said { Game_Picture.new(1).show("Controles", 0, 0, 0, 100, 100, 255, 0) } }
    probe(:tera) do
      Settings.const_set(:SUMMARY_TERA_TYPES, true)
      Settings.const_set(:STORAGE_TERA_TYPES, false)
      pk = Struct.new(:tera_type).new(:FIRE)
      [PokeAccess::Summary.header_icons(pk), PokeAccess::Party.pc_details(pk).map { |t, _l| t }]
    end
    probe(:splashes) do
      $scene = Scene_Intro.new
      first = said { PokeAccess::Frame.run_pollers }
      again = said { PokeAccess::Frame.run_pollers }
      $scene = Scene_Intro.new
      $scene.title!
      [first, again, said { PokeAccess::Frame.run_pollers }]
    end
  RUBY

  profile "consonancia", WORLD, PLAY, "gamedata"

  test "the battle's bag and the way back to the first order are said by the words their picture paints" do
    assert_equal [t(:rem_menu_bag), t(:bb_back)], played(:bag_and_back)
  end

  test "an event's end keeps the passability answers, which read nothing else it changes" do
    assert_equal true, played(:plain)
  end

  test "the summary's move cursor says no types of the Pokemon's own, which its page leaves out" do
    assert_equal [1, []], played(:detail_types)
  end

  test "its roulette's cells go by the Pokemon and the colours of the plugin's own table" do
    species, azurill, makuhita = played(:roulette)
    colour = lambda { |key| PokeAccess::I18n.t(key) }
    assert_equal ["#{species[1]}, #{colour.call(:flr_purple)}", "#{species[3]}, #{colour.call(:flr_yellow)}"], [azurill, makuhita]
  end

  test "the Tera Type [DBK] Terastallization paints on the summary's first page is said there, and not in the PC" do
    mark = PokeAccess::I18n.t(:ss2_adv_tera, :t => PokeAccess::Data.type_name(:FIRE))
    icons, pc = played(:tera)
    assert_includes icons, mark
    refute_includes pc, mark
  end

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "consonancia", played(:profile_name)
  end

  test "each message is led by the name its box shows, the player's for \\PN, and by none once it is disposed" do
    assert_equal [["Erika: ¡A combatir!", false], ["Erika: Toma esta medalla.", false], ["Rojo: ¡Gracias!", false],
                  ["Has obtenido la Medalla Calma.", false]], played(:talk)
  end

  test "a name window already disposed leads no message" do
    assert_equal [["Adiós.", false]], played(:disposed_window)
  end

  test "the lit mode is said with its picture's description and its place, the first queued and moves cutting in" do
    normal = mode("Modo Normal", "Ideal para aquellos que juegan por primera vez.", 1)
    radical = mode("Modo Radical", "Ideal para expertos o aquellos que juegan por segunda vez.", 2)
    assert_equal [[normal, false], [radical, true], [normal, true]], played(:modes)
  end

  test "a mode whose question is answered No is said again, queued, and one chosen or a frame that asks nothing is not" do
    idle, refused, chosen = played(:modes_asked)
    normal = mode("Modo Normal", "Ideal para aquellos que juegan por primera vez.", 1)
    asked = "¿Seleccionar Modo Normal?"
    assert_equal [[], asked, [normal, false]], [idle, refused[0][0], refused[1]]
    assert_equal [asked], chosen.map(&:first)
  end

  test "the redirector's panel says the icons it draws of the Pokemon" do
    icons, none = played(:ev_icons)
    assert_nil none
    assert_includes icons, t(:pk_shiny)
    assert_operator icons.split(", ").length, :>=, 2
  end

  test "the info key holds the lit mode until the choice closes the screen" do
    kept, after = played(:modes_info)
    assert_equal mode("Modo Normal", "Ideal para aquellos que juegan por primera vez.", 1), kept
    assert_empty after.to_s
  end

  test "the two credit pictures are said as painted, queued, once, and not once the title is up" do
    first, again, titled = played(:splashes)
    assert_equal [["Pokémon Essentials. 2011-2023 Maruno. 2007-2010 Peter O. Based on work by Flameguru", false],
                  ["LA BASE DE SKY. Creada por Skyflyer y DPertierra. mkxp-z. Roza. Based on mkxp by Ancurio et al.",
                   false]], first
    assert_equal [[], []], [again, titled]
  end

  test "the town map switched to another region says the square under the cursor there, then the region" do
    opened, away, back = played(:map_switch)
    assert_equal [["Passio Oeste", false], ["Pueblo Brote, Casa de Erika", false], [t(:rmap_you), false],
                  ["Z: Cambiar Mapa", false]], opened
    assert_equal [["Isla Rubí, Un faro", true], ["Passio Este", false]], away
    assert_equal [["Pueblo Brote, Casa de Erika, #{t(:rmap_you)}", true], ["Passio Oeste", false]], back
  end

  test "the info key holds the description of the square of the region switched to" do
    assert_equal "Un faro", played(:map_info)
  end

  test "the town map's jump goes to the places of the region on show" do
    assert_equal [[5, 4], [9, 4]], played(:map_jump)
  end

  test "the key that switches regions is said last on opening, as the player has it, where the map paints it and hints are said" do
    assert_equal [["K: Cambiar Mapa", false], [t(:rmap_you), false]], played(:map_keys)
    refute played(:map_alone).flatten(1).any? { |line, _cut| line.include?("Cambiar Mapa") }
  end

  test "the box row says the keys the PC paints over the boxes, as the player has them, and no other row nor without hints" do
    moved, brief = played(:pc_box)
    assert_equal [[["Caja 1. #{t(:pc_box_hint)}. K: Buscar. Z: Ordenar (Pulsar en el nombre de la caja)", true]],
                  [["Equipo: 1", true]]], moved
    assert_equal [[["Caja 1", true]], [["Equipo: 1", true]]], brief
  end

  test "the PC's search says the box it jumped to and where the matches sit" do
    hit = "Pikachu#{t(:pc_pos, :row => 1, :col => 1)}"
    assert_equal [["Caja 1. #{t(:pc_search_hits, :list => hit)}", false]], played(:pc_search)
  end

  test "the redirector says the lit row as painted when it or its figures change, led by the column edited" do
    left = "EVs Restantes: 6"
    assert_equal [[PANEL, false],
                  [place("#{t(:cons_evr_edit_ev)}. #{evr('PS', 100, 252, true)}. #{left}. Coste: 0$", 1), false],
                  [place("#{evr('Ataque', 101, 0)}. #{left}. Coste: 0$", 2), true],
                  [place("#{evr('Ataque', 101, 4)}. EVs Restantes: 2. Coste: 200$", 2), true],
                  [place("Confirmar. Coste: 200$", 7), true],
                  ["#{t(:cons_evr_edit_iv)}. #{place('Confirmar. Coste: 200$', 7)}", true]], played(:ev_redirector)
  end

  test "the redirector's info key holds the lit row with the totals and the panel until the screen closes" do
    kept, after = played(:ev_info)
    assert_equal "#{evr('PS', 100, 252, true)}. EVs Totales: 504/510. EVs Restantes: 6. Coste: 0$. #{PANEL}", kept
    assert_empty after.to_s
  end

  test "the redirector's panel is said as painted, its level named and its key hint left out at brief verbosity" do
    assert_equal [["EV Redirector. Pikachu ♂. #{t(:cons_evr_level, :n => '50')}. Objeto. Bayas Aranja", false]],
                 played(:ev_panel_brief)
  end

  test "the redirector's repaint keeps the game's own return" do
    assert_equal :drawn, played(:ev_return)
  end

  test "item balls are said by the item they show, hidden spots never by the one they hide: a bin as a bin, else by name" do
    assert_equal [t(:loc_object_named, :name => "ItemREPEL"), "Objeto", t(:loc_sign_bin), t(:loc_sign_bin), "Objeto"],
                 played(:loc_items)
  end

  test "the NameBox of a page's first message names someone unnamed or whose sheet bears the name, no one else" do
    assert_equal ["Fan de Francine", "Lario", "Prof. Margarita", "Erika", "Chica", "Chica"], played(:loc_speakers)
  end

  test "editor and sheet names are said as the game spells them, its obstacles, levers and guides by their words" do
    assert_equal ["Néstor", "Niño", "Chica Mechón Azul", "Entrenadora Guay", t(:cons_gym_guide), t(:loc_lever),
                  "Chica", t(:loc_big_rock), t(:loc_bush), "Hinata", t(:cons_suited_man), t(:cons_sparkle),
                  t(:cons_trophy), t(:cons_ruin_shrine), t(:cons_hoopa_ring)], played(:loc_words)
  end

  test "with Erika's and Norman's switches off, the bushes and boulders bar the routes, which ask for their badges" do
    right = PokeAccess::Routes::Text.side(6)
    assert_equal [false, false, [:loc_cut_tree, :CUT, nil], [:STRENGTH],
                  t(:loc_gate_route_need, :what => t(:loc_bush), :move => "Medalla Calma"),
                  t(:loc_gate_need, :what => t(:loc_bush), :dir => right, :move => "Medalla Calma"),
                  t(:loc_gate_need, :what => t(:loc_big_rock), :dir => right, :move => "Medalla Temple")],
                 played(:field_off)
  end

  test "with Erika's and Norman's switches on, the bushes go by the action button and the boulders are pushed by it" do
    right = PokeAccess::Routes::Text.side(6)
    assert_equal [true, true, [:loc_cut_tree, :CUT, nil], [nil],
                  "#{t(:loc_gate_route_bare, :what => t(:loc_bush))}, #{t(:loc_act_route)}",
                  "#{t(:loc_gate_bare, :what => t(:loc_bush), :dir => right)}, #{t(:loc_act_route)}",
                  t(:loc_gate_push_act, :what => t(:loc_big_rock), :dir => right,
                                        :toward => PokeAccess::Routes::Text.toward(6))],
                 played(:field_on)
  end

  test "the intro video is announced queued as it starts, with its skip keys while it can be skipped and hints are said" do
    video = t(:cons_intro_video)
    skip = "#{video}. #{t(:cons_intro_video_skip, :ok => 'C', :back => 'X')}"
    assert_equal [[[skip, false]], [[video, false]], [[video, false]]], played(:video)
  end

  test "noshadow scenery and things' sheets are objects, a shadow that does nothing is left out" do
    assert_equal [:objects, :objects, :people, true, false], played(:loc_filed)
  end

  test "the intro's controls picture is said from its transcription as it is shown" do
    said = played(:controls)
    assert_equal 1, said.length
    assert_match(/\A↑ ↓ ← →: Usadas para mover al personaje.*D: Permite usar uno o varios objetos claves.*Alt: Habilita el turbo a x2/, said[0][0])
  end

  private

  # The redirector's panel as said on opening, its key hint last with the key the player has (D by default).
  PANEL = "EV Redirector. Pikachu ♂. Nivel 50. Objeto. Bayas Aranja. [D] Cambiar modo (IV)".freeze

  # A stat row of the redirector, its IV 31 as the stand-in paints it, with the mark of a recommended stat.
  def evr(name, value, ev, recommended = false)
    row = t(:cons_evr_row, :name => name, :value => value, :ev => ev, :iv => 31)
    recommended ? "#{row}, #{t(:cons_evr_recommended)}" : row
  end

  # A line at its place among the redirector's seven rows.
  def place(text, n); t(:list_entry, :name => text, :n => n, :tot => 7); end

  def t(key, args = {}); PokeAccess::I18n.t(key, args); end

  # A mode's line: its name, the description its picture paints and its place among the two.
  def mode(name, painted, n)
    t(:list_entry, :name => "#{name}. #{painted}", :n => n, :tot => 2)
  end
end
