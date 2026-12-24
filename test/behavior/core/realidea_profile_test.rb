# Realidea loaded with its whole profile over doubles shaped as its scripts: what its battle floats over a hit and the
# panels M opens, the load screen's Continue row, the summary's painted key, the trees a favour turns into a message and
# the names of its events. In a process of its own, since its overrides would reach every other test here.
class RealideaProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    MenuWindow = Struct.new(:index, :visible, :active, :battler)
    PanelMove = Struct.new(:id, :name, :category)

    # The battle scene as far as the panels and the floating figures go (0087_PokeBattle_Scene).
    class PokeBattle_Scene
      attr_accessor :infostatvisible, :infovisible, :sprites

      def initialize
        @sprites = { "commandwindow" => MenuWindow.new(0, true), "fightwindow" => MenuWindow.new(0, false) }
      end

      def pbDamageAnimation(_pkmn, _effectiveness); end
      def pbHPChanged(_pkmn, _oldhp, _anim = false); end
      def pbFrameUpdate(cw = nil); cw.update if cw; end

      # A frame of the command menu's loop, which paints the stages shown or not.
      def command_frame
        pbFrameUpdate
        drawTextEx(nil, 220, 142, 285, 7, "Ataque: 1\nAtaq.Esp: 0\nDefensa: -2\n")
      end

      # A frame of the fight menu's, which paints the description first.
      def fight_frame
        pbFrameUpdate
        drawTextEx(nil, 15, 110, 285, 4, "Golpea al rival #{@sprites['fightwindow'].index}.")
        drawTextEx(nil, 115, 80, 285, 3, "Prec:100")
        drawTextEx(nil, 15, 80, 285, 3, "Poder:40")
      end
    end

    # The command window of the load screen.
    class LoadWindow < Struct.new(:index, :active)
    end
  RUBY

  PLAY = <<-'RUBY'
    Battler = Struct.new(:name, :hp, :totalhp, :index, :battle, :moves)

    # What a hit from oldhp down to hp says, its effectiveness as the animation takes it.
    def hit(effect, oldhp, hp)
      scene = PokeBattle_Scene.new
      foe = Battler.new("Pidgey", hp, 80, 1, nil, [])
      scene.pbDamageAnimation(foe, effect)
      [said { scene.pbHPChanged(foe, oldhp) }, said { scene.pbHPChanged(foe, hp + 5) }]
    end

    # A battle scene in one of its menus, its key hints told already.
    def menu_scene(fight)
      scene = PokeBattle_Scene.new
      scene.sprites["commandwindow"].visible = !fight
      scene.sprites["fightwindow"].visible = fight
      moves = [PanelMove.new(1, "Placaje", 0), PanelMove.new(2, "Ascuas", 1)]
      scene.sprites["fightwindow"].battler = Battler.new("Pidgey", 1, 1, 0, nil, moves)
      scene.instance_variable_set(:@access_rea_key_stats, true)
      scene.instance_variable_set(:@access_rea_key_move, true)
      scene
    end

    def battle_play
      probe(:strong) { hit(2, 60, 40) }
      probe(:weak) { hit(1, 60, 40) }
      probe(:plain) { hit(0, 60, 40) }
      probe(:immune) { hit(2, 60, 60)[0].map { |l| l[0] } }
      probe(:keys) do
        scene = PokeBattle_Scene.new
        a = said { 2.times { scene.command_frame } }
        scene.sprites["commandwindow"].visible = false
        scene.sprites["fightwindow"].visible = true
        [a, said { 2.times { scene.fight_frame } }]
      end
      probe(:confirm) do
        scene = menu_scene(false)
        window = Window_DrawableCommand.new(["Sí", "No"])
        window.active = true
        said { [0, 1, 1].each { |i| window.index = i; scene.pbFrameUpdate(window) } }.map { |l| l[0] }
      end
      probe(:stages) do
        scene = menu_scene(false)
        shut = said { 3.times { scene.command_frame } }
        scene.infostatvisible = true
        open = said { 4.times { scene.command_frame } }
        scene.infostatvisible = false
        [shut, open, said { 3.times { scene.command_frame } }]
      end
      probe(:move_data) do
        scene = menu_scene(true)
        scene.infovisible = true
        first = said { 4.times { scene.fight_frame } }
        scene.sprites["fightwindow"].index = 1
        [first, said { 4.times { scene.fight_frame } }]
      end
    end

    # A load screen with an untitled Continue row, its cursor on one of its rows.
    def load_scene(index)
      scene = PokemonLoadScene.new
      scene.instance_variable_set(:@commands, ["", "Nueva partida"])
      scene.instance_variable_set(:@sprites, { "cmdwindow" => LoadWindow.new(index, true) })
      scene
    end

    def screens_play
      probe(:continue) do
        scene = load_scene(0)
        [said { scene.pbUpdate }, said { scene.pbUpdate }]
      end
      probe(:other_row) { said { load_scene(1).pbUpdate } }
      probe(:summary) do
        pk = Poke.build(:name => "Pikachu", :level => 5)
        scene = PokemonSummaryScene.new
        said { scene.pbStartScene([pk], 0) }.map { |l| l[0] }
      end
    end

    # An event of the map with one page: its sheet, its editor's name and what it runs.
    def event(sheet, name, list = [])
      $game_map.events.clear
      ev = TestGameEvent.new(:id => 7, :name => name, :pages => [TestPage.new(:sprite => sheet, :list => list)])
      $game_map.events[7] = ev
      World.next_frame
      ev
    end

    def named(sheet, name, list = [])
      PokeAccess::Locator.target_name(event(sheet, name, list))
    end

    def line(text)
      [TestCmd.new(101, [text])]
    end

    def names_play
      loc = PokeAccess::Locator
      probe(:cast) { [named("Tetis3", "lili"), named("Elliot", "Trainer"), named("owen", "owen2", line("\\tg[Owen]Hola")),
                      named("Desmayaos", "simontumbado")] }
      probe(:kept_back) { named("MespritWAIFU", "hisia", line("\\tg[???]Vete.")) }
      probe(:clerk) { named("BW070", "EV002", [TestCmd.new(117, [39])]) }
      probe(:owen) { $game_variables[89] = "Dante"; named("owen", "Fatimaaaaaaaaa") }
      probe(:silent_page) do
        pages = [TestPage.new(:sprite => "ciara", :list => line("\\tg[???]Cuidad bien de mi Puchito.")),
                 TestPage.new(:sprite => "ciara", :list => [TestCmd.new(355, ["activar(22)"])])]
        ev = TestGameEvent.new(:id => 7, :name => "ciara", :pages => pages, :active_page => pages[1])
        $game_map.events.clear
        $game_map.events[7] = ev
        World.next_frame
        loc.target_name(ev)
      end
      probe(:shorthand) { [named("BW008", "est2"), named("BW066", "100tifico"), named("BW015", "JJJJ", line("Hola."))] }
      probe(:things) { %w[niebla arenita metro Puertita].map { |s| [named(s, "EV007"), loc.ruled_category(event(s, "EV007"))] } }
      probe(:glint) do
        [named("lucecita", "EV007"), named("lucecita", "EV007", [TestCmd.new(355, ["BookScene.new.pbBook(1)"])])]
      end
      probe(:odd_sheets) do
        [named("besito", "EV002"), named("BW036", "chacha"), named("nadadora", "chicaOwen"), named("BW065", "sEÑOR"),
         named("Yurint", "señorcodiguito"), named("MetisTio", "Trainer(4)"), named("abracho", "lilli")]
      end
      probe(:by_tiles) do
        $game_map.map_id = 281
        gift = [TestCmd.new(355, ["Kernel.pbReceiveItem(:BOL1)"])]
        [named("", "Coso con agua", gift), named("", "MAQUINA REFRESCO", line("Parece apagada."))]
      end
      probe(:late_box) { named("BW099", "handsome", line("...").concat(line("\\tg[???]¿Cómo?"))) }
      probe(:centre_balls) { loc.hidden?(event("pokeballscentropokemon", "EV005")) }
      probe(:panel_lever) { named("BotoncitosConPalanquita", "Botón 1 Activar", line("Es una palanca.")) }
      probe(:chest) { [named("Cofre", "actualizar"), loc.ruled_category(event("Cofre", "actualizar"))] }
      probe(:lights) { [event("candel", "luz"), event("candel", "luz", line("Una vela."))].map { |e| loc.hidden?(e) } }
      probe(:pictures) { %w[Cuadro20 dibujorandom].map { |n| said { PokeAccess::PictureCues.on_picture(n, []) }.map { |l| l[0] } } }
      probe(:canvas) do
        $game_map.map_id = 136
        [1, 2].map do |id|
          $game_map.events[id] = ev = TestGameEvent.new(:id => id, :name => "EV00#{id}", :pages => [TestPage.new(:list => line("Meadew"))])
          World.next_frame
          loc.target_name(ev)
        end
      end
      probe(:tree) do
        cut = [TestCmd.new(117, [21])]
        [event("Object tree 5", "Tree(2)", line("Aquí hay algo.").concat(cut)), event("Object tree 5", "Tree(2)", line("Un árbol.")),
         event("Object tree 5", "Flor", cut)].map { |e| loc.fieldmove_label(e) }
      end
    end

    battle_play
    screens_play
    names_play
  RUBY

  profile "realidea", WORLD, PLAY

  test "loads with no error" do
    assert_equal [], played(:load_errors)
  end

  test "a hit says the words the game floats over it, after its hp line, once" do
    { :strong => "¡Muy eficaz!", :weak => "Poco eficaz..." }.each do |name, word|
      first, later = played(name)
      assert_equal [word, false], first.last, name
      assert_equal 2, first.length, name
      refute_includes later.map { |l| l[0] }, word, "poison after the hit"
    end
  end

  test "a hit of plain effect or one that takes no hp floats no words" do
    assert_equal 1, played(:plain)[0].length
    refute_includes played(:immune), "¡Muy eficaz!"
  end

  test "a foe's hp change is said by the points the game floats" do
    assert_match(/20/, played(:plain)[0][0][0])
  end

  test "each menu says the key of its painted box once a battle" do
    stats, move = played(:keys)
    assert_equal [1, 1], [stats.length, move.length]
    assert_match(/#{t(:rea_key_stats)}\z/, stats[0][0])
    assert_match(/#{t(:rea_key_move)}\z/, move[0][0])
  end

  test "the answers to a question in battle are said as the cursor moves over them" do
    assert_equal ["Sí", "No"], played(:confirm)
  end

  test "M's stat stages are said as painted when they open, once" do
    assert_equal [[], [["Ataque: 1, Ataq.Esp: 0, Defensa: -2", true]], []], played(:stages)
  end

  test "M's move data is said top to bottom with its category, and again as the cursor moves" do
    first, second = played(:move_data)
    assert_equal [["Poder:40. Prec:100. #{t(:cat_physical)}. Golpea al rival 0.", false]], first
    assert_equal [["Poder:40. Prec:100. #{t(:cat_special)}. Golpea al rival 1.", false]], second
  end

  test "the load screen names its untitled Continue row once, queued, and no other" do
    assert_equal [[[t(:msv_continue), false]], []], played(:continue)
    assert_equal [], played(:other_row)
  end

  test "the info page says the key its picture paints for the evolution" do
    assert_match(/#{Regexp.escape(t(:rea_summary_evo))}/, played(:summary).join(" "))
  end

  test "the cast goes by the name box of its lines, or by its sheet" do
    assert_equal %w[Lilliana Elliot Owen Simon], played(:cast)
  end

  test "someone whose name box hides them is a stranger" do
    assert_equal t(:msg_speaker_unknown), played(:kept_back)
  end

  test "who opens the shop by its common event is a shopkeeper" do
    assert_equal t(:loc_shopkeeper), played(:clerk)
  end

  test "Owen goes by his own name in the events the editor named after the characters to choose" do
    assert_equal "Owen", played(:owen)
  end

  test "someone the game still calls «???» stays a stranger on a page where they say nothing" do
    assert_equal t(:msg_speaker_unknown), played(:silent_page)
  end

  test "the editor's shorthand gives way to the word it stands for" do
    assert_equal [t(:rea_ev_student), t(:rea_ev_scientist), t(:loc_person)], played(:shorthand)
  end

  test "scenery goes by its word among the objects" do
    words = [:rea_ev_fog, :rea_ev_dust, :rea_ev_train, :rea_ev_door].map { |k| [t(k), :objects] }
    assert_equal words, played(:things)
  end

  test "what an odd sheet or the editor's joke stands for is said, and who keeps their name back is a stranger" do
    kiss, guide, swimmer, police, codes, metis, lilliana = played(:odd_sheets)
    assert_match(/370/, kiss, "two Luvdisc")
    assert_equal [t(:rea_ev_gym_guide), t(:rea_ev_swimmer), t(:rea_ev_police), t(:msg_speaker_unknown), t(:rea_ev_metis), "Lilliana"],
                 [guide, swimmer, police, codes, metis, lilliana]
  end

  test "what the map's own tiles draw goes by what it gives or is" do
    gift, machine = played(:by_tiles)
    refute_includes gift, "Coso"
    assert_equal t(:rea_ev_vending), machine
  end

  test "a name box that hides who speaks keeps them a stranger, though a line without one comes first" do
    assert_equal t(:msg_speaker_unknown), played(:late_box)
  end

  test "the Poke Balls on a Pokemon Center's machine stay out of the lists" do
    assert_equal true, played(:centre_balls)
  end

  test "a lever on a panel is a lever, whatever the editor called it" do
    assert_match(/\A#{t(:loc_lever)}/, played(:panel_lever))
  end

  test "the Talisman's chest is a chest among the objects once its voice is gone" do
    assert_equal [t(:loc_chest), :objects], played(:chest)
  end

  test "a glint that opens a book is a book" do
    assert_equal [t(:rea_ev_glint), t(:rea_ev_book)], played(:glint)
  end

  test "a light with nothing to it stays out of the lists" do
    assert_equal [true, false], played(:lights)
  end

  test "the pictures with nothing but the drawing are described" do
    assert_equal [[t(:rea_pic_meadew)], [t(:rea_pic_drawing)]], played(:pictures)
  end

  test "a canvas of the Art Gallery is a painting, and its card is not" do
    canvas, card = played(:canvas)
    assert_equal t(:rea_painting), canvas
    refute_equal t(:rea_painting), card
  end

  test "a tree whose page shows a message before its common event cuts it is a cuttable tree" do
    assert_equal [:loc_cut_tree, nil, nil], played(:tree)
  end
end
