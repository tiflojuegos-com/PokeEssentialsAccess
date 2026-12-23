# Royal's profile loaded whole, with the common it imports, over doubles with the shape of its scripts: the locator's
# names, the rides of its lift and carts, the name box of La Base de Sky, and its selectors after a «No». In a process
# of its own, since its naming rules would reach every other test here.
class RoyalProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    $game_self_switches = {}

    # Its battle scene (031_Scene/002_Battle_Scene), as far as its messages go.
    require File.join(Harness::ROOT, "test", "support", "sky_messages")
    module Battle
      class Scene
        [:pbDisplayMessage, :pbDisplayPausedMessage].each { |meth| remove_method(meth) }
        include SkyMessages
      end
    end

    # The species its sheets draw, under the names the game's data gives them.
    module GameData
      class Species
        NAMES = { :WOOLOO => "Wooloo", :HERACROSS => "Heracross", :ARCHALUDON => "Archaludon", :GROOKEY => "Grookey" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end
    end

    # The farm's upgrades (005_Base_PC y mejoras): each the menu opens builds its own money window and throws it away.
    def menu_mejoras_granja_casa(moneys)
      moneys.each do |before, after|
        window = Window_UnformattedTextPokemon.new("Dinero:\n$#{before}")
        window.resizeToFit(window.text)
        window.text = "Dinero:\n$#{after}"
        window.dispose
      end
    end

    # The Ekans snake (Ekans - Data, Snake and Interface - Game) cut down: a board that wraps round, the snake's step and
    # the game's loop, which here takes the turns it is given.
    module Ekans_Game; BOARD_WIDTH = 13; BOARD_HEIGHT = 16; end
    RoySnake = Struct.new(:head, :body, :direction)
    class Ekans_Game_Data
      attr_accessor :board, :snake, :decision, :score
      def initialize(board, snake); @board = board; @snake = snake; @score = 0; end
      def space_occupied?(x, y, danger = true)
        return false unless @board[[x, y]]
        !danger || !([:oran, :sitrus].include?(@board[[x, y]]))
      end
      def tile_after_direction(d = nil, h = nil)
        x, y = h || @snake.head
        step = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }[d || @snake.direction]
        [(x + step[0]) % Ekans_Game::BOARD_WIDTH, (y + step[1]) % Ekans_Game::BOARD_HEIGHT]
      end
      def make_move
        @snake.direction = @decision if @decision
        @decision = nil
        tile = tile_after_direction
        return false if space_occupied?(tile[0], tile[1])
        @board.delete(@snake.body.pop)
        @snake.body.unshift(@snake.head)
        @snake.head = tile
        true
      end
    end
    class Ekans_Interface_Game
      def initialize(data, turns)
        @adapter = data
        @turns = turns
        update_score_display
        main_loop
      end
      def update_score_display; pbDrawTextPositions(nil, [["Puntuación: #{@adapter.score}", 256, 6]]); end
      def main_loop
        @turns.each do |turn|
          @adapter.decision = turn
          break unless @adapter.make_move
        end
      end
    end

    # 000_Logros.rb cut down: the achievements, which all begin at LOGRO_OCULTO under their own name, one earned with its
    # reward to claim, and the screen's loop, which paints the focused one on entry and on each move.
    class Logros
      LOGRO_OCULTO = 1; LOGRO_ACTIVO = 2; LOGRO_COMPLETADO = 3
      NOMBREOCULTO = "????"
    end
    module KeybindingReader; def self.key_name(_button); "C"; end; end
    RoyLogro = Struct.new(:name, :desc, :status)
    class Logros_Scene
      def initialize(logros)
        @logros = logros
        @indexSel = 0
        @descOffset = 0
        pbUpdate
      end
      def pbUpdate
        showTexts(0)
        @logros.each_index { |i| @indexSel = i; showTexts(i); Graphics.update }
      end
      def showTexts(index); index; end
    end

    # Its gachapon asks by the message in the black skin (005_Mensajes), here answered No.
    def pbMessageBlack(message, _commands = nil, *_rest)
      PokeAccess.speak(message, true)
      1
    end
    class GachaScene
      def initialize; @sel = 1; @banner_sel = 0; @banners = []; end
      def refresh; end
      def dispose; end
      def update
        refresh
        Input.update
        pbMessageBlack("¿Quieres hacer una tirada?", ["Sí", "No"])
        2.times { Input.update }
      end
    end

    # Arcky's places list (050_RegionMap_MessageDisplay) cut down: Z types a word to search, D sorts, and each repaints
    # the rows, the search counting what it left in a window of its own.
    class Window_TextEntry; attr_accessor :text; def text=(value); @text = value; end; end
    class PokemonRegionMap_Scene
      RoyTextWindow = Struct.new(:text)
      NAMES = ["Ruta 1", "Pueblo Hoyuelo", "Ruta 2"]
      def showCommandsMap(msgwindow, keys)
        keys.each do |key, term|
          rows = NAMES
          if key == :search
            word = freeTextMap(term)
            rows = NAMES.select { |n| n.include?(word) }
            $resultWindow = RoyTextWindow.new("#{rows.length} resultados")
            msgwindow.text = "Elige una localización (pulsa D dos veces para salir de la Búsqueda Rápida.)"
          elsif key == :sort
            $resultWindow = nil
            msgwindow.text = "Elige una localización (pulsa D para desordenar la lista.)"
          end
          updateCmdWindowMap(RoyTextWindow.new(rows), msgwindow) unless key == :frame
          2.times { Graphics.update }
        end
      end
      def freeTextMap(term)
        field = Window_TextEntry.new
        field.text = ""
        field.text = term
        term
      end
      def updateCmdWindowMap(cmdwindow, _msgwindow); cmdwindow; end
    end

    # The Mystery Gift's end (026_UI_MysteryGift): the gift comes down the screen, then the message.
    def pbReceiveGiftAnimation(gift, trainer, mg_viewport = nil); pbMessageDisplay(nil, "¡Se ha recibido el regalo!"); end

    # Bezier's NameBox cut down to what the reader reads: the name in a window of its own until dispose.
    RoyNameWindow = Struct.new(:text) { def disposed?; false; end }
    module NameBox
      def self.load(name); @namebox = RoyNameWindow.new(name); end
      def self.dispose; @namebox = nil; end
    end

    # 012_Selector tono piel.rb cut down: a portrait lit, and the confirmation whose Yes ends the screen.
    class TonoPielSelectorScene
      attr_writer :finished, :inside
      (1..4).each { |n| define_method("selectTono#{n}") { n } }
      def selection; @inside.call if @inside; end
    end
  RUBY

  PLAY = <<-'RUBY'
    # The mod's frame runs with the engine's.
    def Graphics.update; PokeAccess::Frame.run_pollers; end

    # An event as the locator meets it: its map, id, editor name, sheet, commands and the row and frame it is drawn with.
    def roy_event(map, id, name, sheet, list = [], drawn = [2, 0])
      page = TestPage.new(:sprite => sheet, :direction => drawn[0], :pattern => drawn[1],
                          :list => list + [TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => id, :name => name, :pages => [page])
      ev.instance_variable_set(:@map_id, map)
      ev
    end

    def roy_name(*args); PokeAccess::Locator.target_name(roy_event(*args)); end

    # What a sheetless event says in a script call, its lines split as the editor splits them.
    def roy_says(text)
      a, b = text.split("|")
      [TestCmd.new(355, ["pbMessageBlack(_INTL(\"\\\\l[2]" + a])] +
        [TestCmd.new(b ? 655 : 0, [b ? b + "\"))" : ""])]
    end
    def roy_talk; [TestCmd.new(101, ["¡Hola!"])]; end

    probe(:bag_and_back) { [:bt_cmd_bag, :pc_cancel].map { |key| PokeAccess::BattleScene.command_word(key) } }
    probe(:people) do
      [["Paul post restaurante", "NPC_Paul"], ["6", "NPC_Paul_1"], ["Madre Paul Escena", "NPC_Madre_de_Pol"],
       ["Yell 7", "NPC_Team_Yell_F"], ["Nessa foto", "NPC_Lider_Cathy"], ["Random 2", "NPC_Hombre_2"],
       ["ç", "NPC_Hombre_3"], ["Guarda puerta.", "NPC_Staff_Gym_M"], ["EV025", "NPC_Ninio_1"],
       ["EV045", "ENTREN_CHICA"]].map { |n, sheet| roy_name(144, 60, n, sheet, roy_talk) }
    end
    probe(:messages) do
      scene = Battle::Scene.new
      SkyMessages.clocked do
        said do
          scene.pbDisplayMessage("¡Wooloo usó Placaje!", true)
          scene.pbDisplayMessage("¡Pero falló!")
          scene.pbShowCommands("¿Cambiar de Pokémon?", ["Sí", "No"], 1)
        end
      end
    end
    probe(:women) do
      [["EV091", "NPC_Entrenador_gym2"], ["EV090", "NPC_Entrenador_gym1"], ["EV040", "NPC_Tendera_2"], ["EV041", "NPC_Tendero_2"]].
        map { |n, sheet| roy_name(144, 60, n, sheet, roy_talk) }
    end
    probe(:people_en) do
      PokeAccess::Config.language = :en
      [["EV089", "NPC_Abuelo_1"], ["NPC", "NPC_NinioRico"], ["EV064", "NPC_Granjero_anim"], ["Nurse", "NPC_Enfermera"],
       ["Random 1", "NPC_Chica_2"]].map { |n, sheet| roy_name(124, 60, n, sheet) }
    ensure
      PokeAccess::Config.language = :es
    end
    probe(:upgrades) { said { menu_mejoras_granja_casa([[50000, 30000], [30000, 5000]]) } }
    probe(:ekans) do
      # Row 5: the head at 1 going right, the berry up at 4, 2, a wall at 8, 5 with another over its left.
      board = { [4, 2] => :oran, [8, 5] => :metal, [5, 4] => :metal }
      lines = said do
        Ekans_Interface_Game.new(Ekans_Game_Data.new(board, RoySnake.new([1, 5], [[0, 5], [12, 5]], 6)), [nil, nil, nil, nil, 2])
      end
      [lines, PokeAccess::Info.info_text]
    end
    probe(:ekans_tail) do
      # The snake coiled over itself, the tile two steps ahead of its head being its tail's; then with a berry just eaten,
      # which keeps the tail there; then with one tile more behind it.
      board = { [1, 6] => :body, [2, 6] => :body, [3, 6] => :body, [3, 5] => :body, [3, 4] => :body }
      coiled = Ekans_Game_Data.new(board, RoySnake.new([1, 5], [[1, 6], [2, 6], [3, 6], [3, 5]], 6))
      fed = Ekans_Game_Data.new(board, coiled.snake)
      fed.instance_variable_set(:@ate_oran_berry, true)
      longer = Ekans_Game_Data.new(board, RoySnake.new([1, 5], [[1, 6], [2, 6], [3, 6], [3, 5], [3, 4]], 6))
      [coiled, fed, longer].map { |data| (PokeAccess::EkansSnake.crash(data) || []).first }
    end
    probe(:panel_nature) do
      natured = Struct.new(:nature_for_stats).new(Struct.new(:stat_changes).new([[:ATTACK, 10], [:SPEED, -10]]))
      [PokeAccess::Summary.nature_effect_line(natured), PokeAccess::DBKBattlerInfo.nature_line(Struct.new(:pokemon).new(natured))]
    end
    probe(:gacha) do
      PokeAccess::MagicGachapon.define_singleton_method(:buttons) { |_scn| %w[info pull] }
      PokeAccess::MagicGachapon.define_singleton_method(:button_label) { |b| b.to_s }
      PokeAccess::MagicGachapon.define_singleton_method(:counters) { |*_a| [] }
      said { GachaScene.new.update }
    end
    probe(:logros) do
      said do
        Logros_Scene.new([RoyLogro.new("Primera medalla", "Consigue una.", 1), RoyLogro.new("Granjero", "Riega.", 2),
                          RoyLogro.new("Álbum", "Haz fotos.", 3)])
      end
    end
    probe(:places) do
      ask = PokemonRegionMap_Scene::RoyTextWindow.new("Elige una localización (pulsa D para ordenar la lista.)")
      said { PokemonRegionMap_Scene.new.showCommandsMap(ask, [[:frame], [:search, "Ruta"], [:frame], [:sort], [:sort]]) }
    end
    probe(:gift) do
      wooloo = Poke.build(:species => :WOOLOO, :shiny => true)
      [[1, 0, wooloo, "Regalo de Navidad"], [2, 3, :LEFTOVERS, "Regalo de verano"]].
        map { |gift| said { pbReceiveGiftAnimation(gift, nil) } }
    end
    probe(:strangers) do
      first = roy_name(139, 17, "Landa", "NPC_Lider_Landa", roy_talk)
      $game_self_switches[[139, 17, "A"]] = true
      met = roy_name(139, 17, "Landa", "NPC_Lider_Landa", roy_talk)
      photo = roy_name(124, 13, "Fotos", "NPC_Fotos", roy_talk)
      $game_switches[109] = true
      [first, met, photo, roy_name(124, 13, "Fotos", "NPC_Fotos", roy_talk)]
    end
    probe(:plots) do
      [["", "pbBerryPlant"], ["berrytreeORANBERRY", "pbPickBerry(:ORANBERRY)"]].
        map { |sheet, call| roy_name(116, 61, "Planta Bayas", sheet, [TestCmd.new(355, [call])]) }
    end
    probe(:species) do
      [["Pokémon", "POKE_WOOLOO"], ["Wooloo Paul", "POKE_WOOLOO_RODAR"], ["Pokemon miel", "POKE_HERACROSSfs"],
       ["Duraludon", "POKE_ARCHALUDON"], ["Poke1 GROOKEY", "POKE_GROOKEY"], ["Wooloo perdido", "POKE_WOOLOO"]].
        map { |n, sheet| roy_name(116, 60, n, sheet, roy_talk) }
    end
    probe(:balls) do
      [["Papelera obj.shadowless", [2, 3]], ["Objeto.noshadow", [4, 2]], ["Objeto.noshadow", [4, 3]],
       ["Poke1 GROOKEY", [2, 0]]].map { |n, drawn| roy_name(106, 60, n, "OBJ_Pokeball", roy_talk, drawn) }
    end
    probe(:things) do
      [["EV009.shadowless", "OBJ_Rueda"], ["Elevador 1", "OBJ_AscensorPiston"], ["varios", "OBJ_varios_2"],
       ["Humo Alto", "OBJ_HumoAlto"], ["Golpe roca", "OBJ_roca"]].map do |n, sheet|
        ev = roy_event(144, 60, n, sheet)
        [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
      end
    end
    probe(:rails) { [roy_name(104, 2, "GIRO 2.shadowless", "OBJ_AscensorPiston"), roy_name(92, 2, "x", "OBJ_AscensorPiston")] }
    probe(:furniture) do
      ["La papelera está vacía.", "Una cama que fuisteis a comprar en familia. Es tan|cómoda",
       "Cuando no se está usando la chimenea, los Pokémon|entran", "Es una verja antigua."].map do |text|
        ev = roy_event(48, 60, "EV060", "", roy_says(text))
        [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.in_category?(ev, :signs)]
      end
    end
    probe(:roles) { ["Tocón lateral", "CURRY", "Treparocas size(2,1)"].map { |n| roy_name(133, 60, n, "", roy_says("Debes")) } }
    probe(:hidden) do
      [roy_event(96, 2, "Flash 1.shadowless", "OBJ_varios_2", [], [2, 1]), roy_event(144, 55, "EV055", "OBJ_varios_2"),
       roy_event(133, 91, "Elegir pared y suelo", "NPC 08", roy_talk), roy_event(144, 40, "Taxi", "OBJ_Taxi_corvi")].
        map { |ev| PokeAccess::Locator.hidden?(ev) }
    end

    # The lift of map 92 cut to the way it goes: taken facing left, it sets the switch that keeps the follower aside,
    # sends the player up three tiles with Through on and tells where it stands; the player below it on the right.
    probe(:lift) do
      held = [$game_map, $game_player]
      $game_map = TileWorld.new(["#####", "#..##", "#####", "#####", "#.@##", "#####"])
      $game_player = TileWorldPlayer.new(2, 4)
      up = [TestMoveCmd.new(37)] + [TestMoveCmd.new(4)] * 3 + [TestMoveCmd.new(38), TestMoveCmd.new(0)]
      list = [TestCmd.new(111, [6, -1, 4], 0), TestCmd.new(121, [110, 110, 0], 1),
              TestCmd.new(209, [-1, TestMoveRoute.new(up)], 1), TestCmd.new(121, [70, 70, 0], 1),
              TestCmd.new(0, [], 1), TestCmd.new(412, [], 0), TestCmd.new(0, [], 0)]
      ev = TestGameEvent.new(:id => 25, :name => "EV025", :x => 1, :y => 4, :pages => [TestPage.new(:list => list)])
      $game_map.events[25] = ev
      was = PokeAccess::Config.puzzle_assist
      ride = lambda do |map, assist, x, dir|
        $game_map.map_id = map
        PokeAccess::Config.puzzle_assist = assist
        PokeAccess::World.reset!
        s = PokeAccess::Routes::Moves.assisted(x, 4, dir, 0)
        s && [s.x, s.y, s.gate[:kind]]
      end
      got = [ride.call(92, false, 2, [-1, 0, 4]), ride.call(104, false, 2, [-1, 0, 4]),
             ride.call(104, true, 2, [-1, 0, 4]), ride.call(5, true, 2, [-1, 0, 4])]
      PokeAccess::Config.puzzle_assist = was
      $game_map, $game_player = held
      got
    end

    probe(:sand) do
      wild = lambda do |here|
        $PokemonEncounters = Struct.new(:arena) { def has_arena_encounters?; arena; end }.new(here)
        [18, 2].map { |tag| PokeAccess::RoyalTerrain.wild?(tag) }
      end
      [wild.call(true), wild.call(false)]
    end

    probe(:pictures) do
      [:brief, :full].map do |level|
        PokeAccess::Config.verbosity = level
        said { ["Leyenda Galar 1", "Leyenda Galar 2", "Titulo", "impact"].each { |n| PokeAccess::PictureCues.on_picture(n, []) } }
      end
    end

    probe(:name_box) do
      said do
        NameBox.load("Sonia")
        pbMessageDisplay(nil, "¡Hola!")
        NameBox.dispose
        pbMessageDisplay(nil, "Se ha ido.")
      end
    end
    probe(:selector) do
      scene = TonoPielSelectorScene.new
      scene.selectTono2
      refused = said { scene.selection }
      scene.finished = true
      taken = said { scene.selection }
      scene.inside = lambda { scene.selectTono3 }
      [refused, taken, said { scene.selection }]
    end
  RUBY

  profile "royal", WORLD, PLAY, "gamedata"

  test "a No to the gachapon's question, asked in the black skin, says its button again" do
    assert_equal [["pull", true], ["¿Quieres hacer una tirada?", true], ["pull", false]], played(:gacha)
  end

  test "the battle's bag and the way back to the first order are said by the words their picture paints" do
    assert_equal [t(:bt_cmd_bag), t(:bb_back)], played(:bag_and_back)
  end

  test "a sheet named whole goes before the one it shares its words with, and a woman who sells is said as one" do
    assert_equal [t(:royal_w_gym_f), t(:royal_w_gym_m), t(:royal_w_shopkeeper_f), t(:loc_shopkeeper)], played(:women)
  end

  test "its battle scene's messages, which it hands to pbMessageDisplay, are said once each" do
    assert_equal [["¡Wooloo usó Placaje!", false], ["¡Pero falló!", false], ["¿Cambiar de Pokémon?", false]], played(:messages)
  end

  test "loads whole" do
    assert_equal [], played(:load_errors)
  end

  test "names the characters by their sheet and drops the mapper's notes" do
    assert_equal ["Paul", "Paul", "Madre de Paul", "Team Yell", "Cathy", "Hombre", "Hombre", t(:royal_n_staff), "Niño",
                  "Chica"], played(:people)
  end

  test "in another language the people are named in it, not in the Spanish of their sheets" do
    assert_equal ["Grandpa", "Rich boy", "Farmer", "Nurse", "Girl"], played(:people_en)
  end

  test "each farm upgrade says its own money window, and again as paying changes it" do
    assert_equal %w[50000 30000 5000], played(:upgrades).map { |line, _cut| line[/\d+/] }
  end

  test "the panel, whose copy colours no stat by the nature, tells none" do
    summary, panel = played(:panel_nature)
    refute_nil summary, "the summary tells it"
    assert_nil panel
  end

  test "a tile the snake's own tail will have left is no crash, one it will not is" do
    assert_equal [nil, 2, 2], played(:ekans_tail)
  end

  test "ground to plant in is said as such, and a plant by the berry it is drawn with" do
    berry = PokeAccess::Data.item_name(:ORANBERRY)
    assert_equal [t(:loc_berry_patch), "#{t(:loc_berry_plant)}, #{berry}"], played(:plots)
  end

  test "the snake game says where the berry is, when the snake draws level with it and a crash ahead with the ways open" do
    lines, after = played(:ekans)
    up = t(:moved_up, :n => 3)
    berry = lambda { |where| t(:ekans_berry, :name => PokeAccess::Data.item_name(:ORANBERRY), :where => where) }
    crash = "#{t(:ekans_crash, :n => 3)}. #{t(:ekans_open, :list => t(:dir_down))}"
    assert_equal [["Puntuación: 0", true], [berry.call("#{t(:moved_right, :n => 3)}, #{up}"), false],
                  [berry.call(up), true], [crash, true]], lines
    assert_nil after, "nothing of the game stays on the info key"
  end

  test "an achievement not earned yet is pending, one earned says its reward and one claimed is done" do
    pending, earned, done = played(:logros).map { |line, _cut| line }
    assert_equal "Primera medalla, #{t(:ach_pending)}. Consigue una.", pending
    assert_match(/\AGranjero, #{Regexp.escape(t(:ach_earned))}\. Riega\. .*Obtener recompensa/, earned)
    assert_equal "Álbum, #{t(:ach_done)}. Haz fotos.", done
  end

  test "the map's places list says a word brought back, how many a search leaves and how it is sorted, each once" do
    assert_equal [["Ruta", true], ["2 resultados. Elige una localización (pulsa D dos veces para salir de la Búsqueda Rápida.)", false],
                  ["Elige una localización (pulsa D para desordenar la lista.)", false]], played(:places)
  end

  test "a Mystery Gift is said by what its picture shows before the message, which names nothing" do
    pokemon, item = played(:gift)
    assert_equal [["Wooloo, #{t(:pk_shiny)}", false], ["¡Se ha recibido el regalo!", false]], pokemon
    assert_equal [PokeAccess::Data.item_name(:LEFTOVERS), false], item[0]
  end

  test "a leader met on the road and the photographer have no name until they give it" do
    assert_equal [t(:msg_speaker_unknown), "Landa", t(:royal_n_photographer), "Casimiro"], played(:strangers)
  end

  test "a Pokemon is its sheet's species, but one someone looks for keeps its name" do
    assert_equal ["Wooloo", "Wooloo", "Heracross", "Archaludon", "Grookey", "Wooloo perdido"], played(:species)
  end

  test "the ball sheet tells a bin, a ball half buried, one with specks around it and a starter's closed ball" do
    bin, buried, dots, starter = played(:balls)
    assert_equal [t(:loc_sign_bin), t(:royal_n_buried_ball), t(:royal_n_buried_dots)], [bin, buried, dots]
    refute_match(/grookey/i, starter, "the Pokemon inside is not told")
  end

  test "things are named by their sheet and filed with the objects" do
    assert_equal [:royal_n_wheel, :royal_n_lift, :royal_n_cone, :royal_n_smoke, :royal_n_rock].map { |k| [t(k), :objects] },
                 played(:things)
  end

  test "the lift's sheet is a rail switch in the mine alone" do
    assert_equal [t(:royal_mine_switch2), t(:royal_n_lift)], played(:rails)
  end

  test "furniture is named by what its script call says and filed with the signs, the landscape is not" do
    assert_equal [[t(:loc_sign_bin), true], [t(:royal_n_bed), true], [t(:royal_n_fireplace), true],
                  [t(:royal_n_gate), false]], played(:furniture)
  end

  test "what only its editor name tells is said in the mod's words" do
    assert_equal [t(:royal_n_stump), t(:royal_n_curry), t(:royal_n_rock_wall)], played(:roles)
  end

  test "blank flashes, the closed room's helpers and the taxi's drawing are left out, a cone is not" do
    assert_equal [true, false, true, true], played(:hidden)
  end

  test "an assisted route takes the lift, and the mine's carts with the puzzle assist alone" do
    assert_equal [[2, 1, :act], nil, [2, 1, :act], nil], played(:lift)
  end

  test "a step on the beach sand is wild where the map has sand encounters, and on no other tag" do
    assert_equal [[true, false], [false, false]], played(:sand)
  end

  test "a scene picture is described while descriptions are said, the legend's three drawings once, and the title always" do
    title = ["Pokémon Royal", false]
    assert_equal [[title], [[t(:royal_pic_legend), false], title]], played(:pictures)
  end

  test "the name the box shows leads each message until it is disposed" do
    assert_equal [["Sonia: ¡Hola!", false], ["Se ha ido.", false]], played(:name_box)
  end

  test "a «No» to the confirmation says the lit portrait again, a yes nothing, and what it asks is not muted" do
    refused, taken, asked = played(:selector)
    portrait = lambda { |n| [t(:list_entry, :name => t("rsel_skin_#{n}".to_sym), :n => n, :tot => 4)] }
    assert_equal portrait.call(2), refused.map { |line, _i| line }
    assert_equal [], taken
    assert_equal portrait.call(3), asked.map { |line, _i| line }
  end
end
