# Awakening loaded with its whole profile over doubles shaped as its scripts: the names of its events, the pictures its
# story draws words, bars and scenes with, an achievement as it is earned, and the keys its menus only paint. In a
# process of its own, since its overrides would reach every other test here.
class AwakeningProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The frames the engine has drawn, which a loaded save sets anew.
    module Graphics
      class << self
        attr_accessor :frame_count
      end
    end
    Graphics.frame_count = 0

    # The achievements as 0244 keeps them.
    LOGRO_ACTIVO = 2 unless defined?(LOGRO_ACTIVO)
    LOGRO_COMPLETADO = 3 unless defined?(LOGRO_COMPLETADO)
    LOGROS = [["El comienzo", "Recibe tu inicial."], ["Viajero I", "Realiza al menos 10 encargos."]] unless defined?(LOGROS)
    def setLogro(_index, _status); true; end
    # The portrait beside a message (0254).
    def showMug(_file); end
    def quitMug; end

    # The characters list as 0260 runs it, painting its background before the panels and its loop.
    class FatesCartas
      class << self
        attr_accessor :list

        def main
          ["Personajes Conocidos", "X : Salir", "Z : Info", "C : Revisar Afinidad", "A : Habs"].each do |t|
            drawFormattedTextEx(nil, 0, 0, 400, t, nil, nil)
          end
          @paneles = {}
          list.each_with_index do |pj, i|
            drawFormattedTextEx(nil, 47, 8, 400, pj.nombre, nil, nil)
            @paneles[i.to_s] = Struct.new(:pj).new(pj)
          end
          @posi = 0
          2.times { PokeAccess::Frame.run_pollers }
          :closed
        end

        def pbLUSperfil(_lugar); end
        def j_Masinfo(_lugar); end
        def j_mostrarResumenNivel(_pj); end
      end
    end

    # The talisman screen as far as its opening reads it (0309).
    class EquipScreen
      def initialize; @talismans = []; end
      def main_loop; :looped; end
      def update_description; end
      def open_lore_window; end
      def update_lore_window; end
      def pbEndScreen; end
      def unlocked?(_symbol); true; end
    end

    # The battle scene's command menu, whose window holds the ball picker's button (0098, 0305).
    MenuWindow = Struct.new(:index, :visible) do
      def ball=(bitmap); @iconBall = Struct.new(:bitmap).new(bitmap); end
    end
    class PokeBattle_Scene
      attr_accessor :battle, :sprites

      def initialize(battle, ball)
        @battle = battle
        @sprites = { "commandwindow" => MenuWindow.new(0, true) }
        @sprites["commandwindow"].ball = ball
      end

      def pbCommandMenuEx(_index, _texts, _mode = 0); 0; end
    end
  RUBY

  PLAY = <<-'RUBY'
    Fight = Struct.new(:opponent, :doublebattle)
    Character = Struct.new(:nombre, :rango_visible, :citas_completadas, :index)

    def line(text)
      TestCmd.new(101, [text])
    end

    def script(text)
      TestCmd.new(355, [text])
    end

    # An event of the map with one page: its sheet, its editor's name, what it runs and the way it faces.
    def event(sheet, name, list = [], direction = 2)
      $game_map.events.clear
      ev = TestGameEvent.new(:id => 3, :name => name, :pages => [TestPage.new(:sprite => sheet, :list => list)])
      ev.direction = direction
      $game_map.events[3] = ev
      World.next_frame
      ev
    end

    def named(*args)
      PokeAccess::Locator.target_name(event(*args))
    end

    def listed(*args)
      PokeAccess::Locator.ruled_category(event(*args))
    end

    def names_play
      loc = PokeAccess::Locator
      hello = [line("Hola.")]
      probe(:cast) { [named("Holly", "Rimere", hello), named("Aidan_desmayaoh", "EV003"), named("Corus_a", "EV003")] }
      probe(:boss) { named("Dimitri", "Claude", [line("\\js[Edelgard]Adelante."), script("pbBossFight(:LYCANROC,50)")]) }
      probe(:stranger) { [named("Noah", "Noah", [line("\\js[???]Detente.")]), named("Gea Intro", "x", [line("\\js[]Soy Gea.")])] }
      probe(:unnamed) do
        $game_map.map_id = 308
        a = named("Bayonetta", "Bayonetta", hello)
        $game_map.map_id = 312
        [a, named("Bayonetta", "Bayonetta", hello)]
      end
      probe(:crowd) { [named("NPC Cleriga", "NPC Cleriga", hello), named("NPC 45", "NPC 45", hello)] }
      probe(:frozen) { named("Cariel congelado", "EV012", [line("\\js[\\PN]¿Abro el libro?"), line("\\js[¿?]Ngh...")]) }
      probe(:chests) { [["Cofre", 2], ["Cofre", 4], ["Chest01", 2], ["Chest01", 8]].map { |s, d| named(s, "zoroark", [], d) } }
      probe(:glints) { [2, 4, 6, 8].map { |d| named("Brilli brilli", "Yuuma", hello, d) } }
      probe(:pedestals) { [2, 8].map { |d| named("Santuario Fuego", "EV003", [], d) } }
      probe(:idols) { [named("idolos apagados", "idolo agua"), named("idolos encendidos", "EV003")] }
      probe(:strong) { [named("025", "Jefe", [script("pbWildBattle(25,50)")]), named("025", "Pikachu", hello)] }
      probe(:wild) { [named("025", "vanishingEncounter"), named("025s", "vanishingEncounter")] }
      probe(:board) do
        ev = event("carteles", "EV033", [script("carteles(200,8,'Norte: Lotus')")])
        [loc.sign_event?(ev), loc.ruled_category(ev), loc.target_name(ev)]
      end
      probe(:machine) { named("", "EV003", [script("pbVoltorbFlip")]) }
      probe(:read_there) do
        ["Es una estatua de la diosa, ¿quieres rezar?", "\\js[\\PN]La estatua se siente fría.", "Habitación reservada.",
         "Las inscripciones de la tumba son ilegibles.", "Un libro de cuentos."].map { |l| named("", "EV003", [line(l)]) }
      end
      probe(:drawn_there) do
        shut = TestPage.new(:list => [line("Está atorada.")])
        way = TestPage.new(:trigger => 1, :list => [TestCmd.new(201, [0, 5, 1, 1, 2, 0])])
        [[302, 16], [56, 21], [436, 15]].map do |map, id|
          $game_map.map_id = map
          loc.target_name(TestGameEvent.new(:id => id, :name => "EV0", :pages => [shut, way], :active_page => shut))
        end
      end
      probe(:objects) { [["Brilli brilli", "x"], ["Cofre", "x"], ["Holly", "x"]].map { |a| listed(*a) } }
      probe(:hidden) do
        lit = TestPage.new(:sprite => "Brilli brilli", :list => [line("Has recogido una rama.")])
        dark = TestPage.new(:list => [line("Has recogido una rama.")])
        shelf = TestPage.new(:list => [line("Libros viejos.")])
        [dark, shelf].map do |page|
          loc.hidden?(TestGameEvent.new(:id => 3, :name => "EV003", :pages => [page, lit], :active_page => page))
        end
      end
      # Runs the block with the lens in use.
      lens = lambda do |play|
        Object.const_set(:LensOfTruth, Module.new)
        before = $scene
        $scene = Scene_Map.allocate
        def $scene.eye_of_truth_time; 40; end
        play.call.tap do
          $scene = before
          Object.send(:remove_const, :LensOfTruth)
        end
      end
      seen = lambda do |opacity, sheet, list|
        ev = event(sheet, "#EOT SHOW 255", list)
        ev.define_singleton_method(:opacity) { opacity }
        loc.target_name(ev)
      end
      probe(:lens) { lens.call(lambda { [0, 255].map { |opacity| %w[Flechas 025 Holly].map { |sheet| seen.call(opacity, sheet, []) } } }) }
      probe(:lens_ways) do
        real = loc.method(:map_name)
        $game_map.map_id = 68
        loc.define_singleton_method(:map_name) { |id| { 68 => "Desierto de Lotus", 396 => "Desierto de Lotus", 397 => "Cueva Regia" }[id] }
        ways = [396, 397].map { |to| [TestCmd.new(201, [0, to, 9, 14, 8, 0])] }
        [lens.call(lambda { ways.map { |list| seen.call(255, "puertas santuario", list) } }), loc.same_place_name(396, "Desierto de Lotus")].tap do
          loc.define_singleton_method(:map_name, real)
        end
      end
      probe(:test_event) do
        $game_map.map_id = 560
        [22, 23].map { |id| loc.hidden?(TestGameEvent.new(:id => id, :name => "EV", :pages => [TestPage.new(:list => hello)])) }
      end
      probe(:idle_event) do
        $game_map.map_id = 97
        [10, 11].map { |id| loc.hidden?(TestGameEvent.new(:id => id, :name => "EV", :pages => [TestPage.new(:list => hello)])) }
      end
    end

    # What a picture says as it is shown, some frames after the last.
    def shown(name, frames = 30)
      Graphics.frame_count += frames
      said { PokeAccess::PictureCues.on_picture(name, [name]) }
    end

    def pictures_play
      pics = PokeAccess::AwakeningPictures
      probe(:words) { ["Cap 7 orden", "Backs/Conversacion_12", "Caos7a", "Mugshots/Pixi_sad"].map { |n| shown(n) } }
      probe(:epilogue) { shown("Final orden/6a").map { |l| l[0][0, 30] } }
      probe(:goals) { [shown("16"), shown("ORDEN5"), shown("OCAOS1"), shown("46"), shown("0")] }
      probe(:held) { [shown("3"), shown("3", 1), shown("3", 1), shown("3", 30)] }
      probe(:scene) { shown("Final cap 3") }
      probe(:quiet_scene) do
        PokeAccess::Config.set(:verbosity, :brief)
        begin
          shown("Nina caida")
        ensure
          PokeAccess::Config.set(:verbosity, :full)
        end
      end
      probe(:waiting) do
        Graphics.frame_count = 1000
        a = [shown("Conversación disponible"), shown("Conversación disponible", 1)]
        pics.reset
        a.push(shown("Conversación disponible", 1))
        Graphics.frame_count += 500
        pics.reset
        a.push(shown("Conversación disponible", 1))
      end
      probe(:bars) do
        [shown("VidaAidan4"), shown("VidaAidan4"), shown("VidaHolly4"), shown("VidaAidan3"), shown("Especial 2"),
         shown("Tempobackorder"), shown("Tempobackoff")]
      end
      probe(:bars_kept) do
        pics.reset
        near = shown("Especial 2", 1)
        Graphics.frame_count = 5
        pics.reset
        [near, shown("Especial 2", 1)]
      end
      probe(:achievement) do
        [[1, LOGRO_COMPLETADO], [1, LOGRO_ACTIVO], [0, LOGRO_COMPLETADO]].map { |a| said { setLogro(*a) } }.push(shown("Logro0"))
      end
    end

    def screens_play
      probe(:cards) do
        FatesCartas.list = [Character.new("Holly", 3, {}, 1), Character.new("Khara", 0, {}, 2)]
        said { FatesCartas.main }
      end
      probe(:no_cards) do
        FatesCartas.list = []
        said { FatesCartas.main }
      end
      probe(:talisman_keys) { said { EquipScreen.new.main_loop } }
      probe(:companion) do
        [328, 330].each { |s| $game_switches[s] = true }
        two = PokeAccess::AwakeningPause.companion
        [328, 330].each { |s| $game_switches[s] = false }
        [two, PokeAccess::AwakeningPause.companion]
      end
      probe(:battle_keys) do
        trainer = PokeBattle_Scene.new(Fight.new(:foe, false), :button)
        wild = PokeBattle_Scene.new(Fight.new(nil, false), :button)
        [trainer, wild, wild].map { |s| said { s.pbCommandMenuEx(0, []) } }
      end
    end

    # The name that leads a message shown with a portrait up.
    def head_of(face, *lines)
      showMug(face)
      heads = lines.map do |l|
        PokeAccess.lead_with_message_speaker(l)
        PokeAccess.take_head
      end
      quitMug
      heads
    end

    def speakers_play
      probe(:faces) do
        [head_of("Liamc_smile", "¡Yo me encargo!", "Vamos."), head_of("Liamc_smile", "\\js[\\PN]Hola."),
         head_of("Pixi_sad", "Ay."), head_of("Lanac_sad"), head_of(nil, "Un cartel.")]
      end
    end

    names_play
    speakers_play
    pictures_play
    screens_play
  RUBY

  profile "awakening", WORLD, PLAY

  test "loads with no error" do
    assert_equal [], played(:load_errors)
  end

  test "the cast goes by the character drawn, whoever the editor's name says" do
    assert_equal ["Holly", t(:awk_n_down, :name => "Aidan"), t(:awk_n_stone, :name => "Corus")], played(:cast)
  end

  test "a boss of the cast goes by the character fought, not by who speaks first" do
    assert_equal "Dimitri", played(:boss)
  end

  test "someone whose name box hides them is a stranger until a line tells the name" do
    assert_equal [t(:msg_speaker_unknown), "Gea"], played(:stranger)
    assert_equal [t(:msg_speaker_unknown), "Bayonetta"], played(:unnamed)
  end

  test "the crowd goes by its clothes or its age" do
    assert_equal [t(:awk_n_cleric), t(:awk_n_old_man)], played(:crowd)
  end

  test "whoever is frozen has no name before telling it" do
    assert_equal t(:awk_n_frozen), played(:frozen)
  end

  test "a chest says whether it is open and never what hides in it" do
    closed, open = [:loc_container_closed, :loc_container_open].map { |k| "#{t(:loc_chest)}, #{t(k)}" }
    assert_equal [closed, open, closed, open], played(:chests)
  end

  test "a sparkle says its colour and never whom it holds" do
    assert_equal [:awk_n_glint_gold, :awk_n_glint_violet, :awk_n_glint_blue, :awk_n_glint_pale].map { |k| t(k) }, played(:glints)
  end

  test "the shrines' pedestals and idols say whether they are lit" do
    assert_equal [t(:awk_n_pedestal_off), t(:awk_n_pedestal_on)], played(:pedestals)
    assert_equal [t(:awk_n_idol_off, :name => t(:awk_idol_water)), t(:awk_n_idol_on, :name => t(:awk_n_idol))], played(:idols)
  end

  test "a strong Pokemon goes by its species and one that walks the map is a wild one" do
    strong, own = played(:strong)
    refute_match(/jefe/i, strong)
    assert_equal "Pikachu", own
    plain, shiny = played(:wild)
    refute_match(/vanishing/, plain)
    assert_equal "#{plain}, #{t(:pk_shiny)}", shiny
  end

  test "a board read by a script is a sign" do
    assert_equal [true, :signs, t(:loc_sign)], played(:board)
  end

  test "an unseen machine goes by what it runs" do
    assert_equal t(:awk_n_voltorb_flip), played(:machine)
  end

  test "sparkles and chests are objects and the cast are not" do
    assert_equal [:objects, :objects, nil], played(:objects)
  end

  test "an item whose sparkle is not lit and the author's test events stay out of the lists" do
    assert_equal [true, false], played(:hidden)
    assert_equal [true, false], played(:test_event)
    assert_equal [true, false], played(:idle_event)
  end

  test "what the map draws under an unseen event is told by its words: a statue, a shut door, a tomb" do
    assert_equal [t(:awk_n_statue_goddess), t(:awk_n_statue), t(:loc_sign_locked), t(:awk_n_grave), t(:loc_sign)],
                 played(:read_there)
  end

  test "a way that opens later is a shut door, but for one with no door drawn, and a hexagram is one" do
    assert_equal [t(:loc_sign_locked), t(:loc_sign), t(:awk_n_hexagram)], played(:drawn_there)
  end

  test "what the lens shows is named once it is drawn, and is a hidden spot until then" do
    unseen, shown = played(:lens)
    assert_equal 1, unseen.uniq.length
    assert_match(/25/, shown[1])
    assert_equal "Holly", shown[2]
  end

  test "a way out the lens shows is said by where it leads, one within the same place as another part of it" do
    (here, away), other_part = played(:lens_ways)
    assert_equal [other_part, t(:loc_exit_to, :map => "Cueva Regia")], [here, away]
    refute_equal t(:loc_exit_to, :map => "Desierto de Lotus"), here
  end

  test "a line with no name box is led by whom its portrait shows, the first under it alone" do
    assert_equal [["Liam", nil], [nil], [nil], [], [nil]], played(:faces)
  end

  test "a picture's words are said as drawn, a line of the last battle with who says it" do
    card, talk, battle, mug = played(:words)
    assert_equal [["Cap VII. A la luz del Alba", false]], card
    assert_equal [["La mentora de Cariel", false]], talk
    assert_equal [["Daren: Quien diría que nos volveríamos a reunir los 3 aquí.", false]], battle
    assert_equal [], mug
    assert_equal ["Bart y Zart, Hermanos Aventure"], played(:epilogue)
  end

  test "each route's objectives are said at once, and a number with no objective is not" do
    assert_equal [[["Visita el Santuario del Viento", true]], [["Dirígete a Pueblo Tiquilia", true]],
                  [["Vuelve a la cueva de la cascada con Noah", true]], [], []], played(:goals)
  end

  test "an objective held on screen is said once and again when it is asked for again" do
    assert_equal [1, 0, 0, 1], played(:held).map { |l| l.length }
  end

  test "a scene with no words is described while descriptions are said" do
    assert_equal [[t(:awk_pic_feast), false]], played(:scene)
    assert_equal [], played(:quiet_scene)
  end

  test "the scenes tell what they draw: an embrace, a metal arm with its blades and a bow" do
    assert_match(/abrazan/, t(:awk_pic_noah_lana))
    assert_match(/abrazan/, t(:awk_pic_noah_liam))
    assert_match(/brazo de metal/, t(:awk_pic_arya_blade))
    assert_match(/arco/, t(:awk_pic_archer))
  end

  test "a waiting conversation is said once a map, with its key" do
    first, again, same_map, next_map = played(:waiting)
    assert_equal [[t(:awk_pic_talk, :key => "Q"), false]], first
    assert_equal [[], []], [again, same_map]
    assert_equal first, next_map
  end

  test "each ally's bar, the ring and the butterfly are said as they change" do
    life = lambda { |who, n| [[t(:awk_pic_life, :name => who, :n => n, :max => 5), false]] }
    assert_equal [life.call("Aidan", 4), [], life.call("Holly", 4), life.call("Aidan", 3),
                  [[t(:awk_pic_sync, :n => 2, :max => 5), false]], [[t(:awk_pic_time_on), false]],
                  [[t(:awk_pic_time_off), false]]], played(:bars)
  end

  test "a loaded save says its bars anew and a map change not those it has just said" do
    assert_equal [0, 1], played(:bars_kept).map { |l| l.length }
  end

  test "an achievement is said by its name as its notice shows, and one given with no notice is not" do
    slid, active, silent, picture = played(:achievement)
    assert_equal [[t(:awk_ach_unlocked, :name => "Viajero I"), false]], slid
    assert_equal [[], []], [active, silent]
    assert_equal [[t(:awk_ach_unlocked, :name => "El comienzo"), false]], picture
  end

  test "the characters list opens with its title, the first card and its keys" do
    title, card, keys = played(:cards)
    assert_equal ["Personajes Conocidos", true], title
    assert_match(/\AHolly, /, card[0])
    assert_equal ["X : Salir. Z : Info. C : Revisar Afinidad. A : Habs", false], keys
    assert_equal 3, played(:cards).length
  end

  test "an empty characters list says it is empty" do
    assert_equal [["Personajes Conocidos", true], [t(:list_empty), false]], played(:no_cards)
  end

  test "the talisman screen says the keys its background paints" do
    assert_match(/#{Regexp.escape(t(:awk_talisman_keys))}\z/, played(:talisman_keys)[0][0])
  end

  test "the pause menu says who walks along" do
    assert_equal [t(:awk_companion, :name => "Silene"), nil], played(:companion)
  end

  test "the command menu says the keys on its buttons once, the ball picker's only where it opens" do
    trainer, wild, again = played(:battle_keys)
    assert_equal [[t(:awk_stats_key, :key => "alt G"), false]], trainer
    assert_equal [[t(:awk_ball_key), false]], wild
    assert_equal [], again
  end
end
