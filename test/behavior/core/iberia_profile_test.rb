# The Pokemon Iberia profile loaded whole, with the Lostie common it imports, over doubles with the shape of its
# scripts: its key hints and passability, the IV stars of its stats page at its own thresholds, its event pictures
# (transcribed, described or left to their message), the speed key in any scene, the load screen's font installer and
# the locator's names. In a process of its own, since the thresholds it sets would reach Pokemon Z's tests here.
class IberiaProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # 0135_PokemonSystem: Alt, read inside Input.update, turns the frame rate from 40 to 130 and back.
    module Graphics
      class << self
        attr_accessor :frame_rate
      end
    end

    module Input
      @alt = false
      class << self
        attr_accessor :alt
      end

      def self.update
        pbTurbo if @alt
        :updated
      end
    end

    def pbTurbo
      Graphics.frame_rate = Graphics.frame_rate == 40 ? 130 : 40
    end
    Graphics.frame_rate = 40

    # 0105_PokemonLoad: the font installer its load screen calls on every game.
    module FontInstaller
      def self.install
        :installed
      end
    end

    # MapInfos: two of its gatehouses ("Transición") under Murcia and Zaragoza, and a third under another gatehouse.
    MapInfoDouble = Struct.new(:name, :parent_id)
    def pbLoadMapInfos
      { 8 => MapInfoDouble.new("Murcia", 0), 25 => MapInfoDouble.new("Transición", 8),
        96 => MapInfoDouble.new("Transición", 94), 94 => MapInfoDouble.new("Zaragoza", 0),
        300 => MapInfoDouble.new("Transición", 25) }
    end

    # 0060_Scene_Intro: 0167_Main opens it as Scene_Intro.new(['intro1'], 'splash'); 0155_Título's main hands the
    # splash images to cyclePics.
    class Scene_Intro
      def initialize(pics, splash = nil)
        @pics = pics
        @splash = splash
      end

      def main
        cyclePics(@pics)
      end

      def cyclePics(_pics); end
    end
  RUBY

  PLAY = <<-'RUBY'
    # One Input.update with Alt down or up, and what was said in it.
    def press_alt(down = true)
      Input.alt = down
      said { @updated = Input.update }
    ensure
      Input.alt = false
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:key_letters) { PokeAccess::KeyHints.table }
    probe(:plain_passability) { PokeAccess::World::Probe.plain? }

    # The game's type table, in the engine's English.
    def PBTypes.getName(id); ["Normal", "Fighting", "Poison", "???", "FAIRY"][id]; end
    probe(:types) { (0..4).map { |id| PokeAccess::Data.type_name(id) } }

    # The words of the sheets that are not the mod's own.
    probe(:sheet_strings) { PokeAccess::Locator::SHEET_WORDS.values.grep(String).uniq }

    probe(:stars) { [31, 30, 21, 20, 6, 5, 0].map { |iv| PokeAccess::IVStars.star(iv) } }
    probe(:stats_extras) { PokeAccess::SummaryGen6.stats_extras(TestPoke.build(:iv => [31, 21, 20, 30, 6, 5])) }

    probe(:splash) { said { Scene_Intro.new(["intro1"], "splash").main } }
    probe(:intro_pictures) do
      said do
        PokeAccess::PictureCues.on_picture("helpbg", [])
        PokeAccess::PictureCues.on_picture("aviso", [])
        PokeAccess::PictureCues.on_picture("introbg", [])
      end
    end
    probe(:event_pictures) do
      said do
        %w[ialhambra prof2 logiopng3 e1 e2 k1 k2 cred6 medalla1 cuadro2 ibai torchlight].each do |n|
          PokeAccess::PictureCues.on_picture(n, [])
        end
      end
    end
    probe(:font_installer) { FontInstaller.install }

    # 0109_PScreen_Storage: a stored Pokemon's panel and a shiny egg's, marked with a heart.
    stored = TestPoke.build(:iv => [31, 21, 20, 30, 6, 5])
    egg = TestPoke.build(:iv => [31, 21, 20, 30, 6, 5], :shiny => true)
    def egg.isEgg?; true; end
    def egg.markings; [0, 0, 0, 1, 0, 0]; end
    probe(:pc_stars) { PokeAccess::Party.pc_details(stored).last }
    probe(:pc_egg) { [PokeAccess::Party.pc_line(egg, ", fila 1"), PokeAccess::Data.pokemon_types(egg)] }

    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The locator's name and category for an event of the given editor name, sheet, commands and through flag.
    def locate(name, sheet, commands = [], through = false)
      list = commands.map { |code, text| TestCmd.new(code, [text]) }
      page = TestPage.new(:sprite => sheet, :list => list, :through => through)
      ev = TestGameEvent.new(:name => name, :pages => [page])
      ev.through = through
      cat = [:people, :objects, :signs].find { |c| PokeAccess::Locator.in_category?(ev, c) }
      [PokeAccess::Locator.target_name(ev), cat]
    end

    talk = [[101, "Hola."]]
    probe(:names) do
      [locate("b3", "sanfermin", talk), locate("gg10", "refugee", talk), locate("EV012", "ja2", talk),
       locate("EV004", "a", talk), locate("Trader - Basic", "cani", talk), locate("Lottery", "cropa", talk),
       locate("Move Deleter", "cienta", talk), locate("Day Care Lady", "aa", talk),
       locate("Horno", "microondas", talk), locate("EV007", "felix", talk), locate("l1", "caelisow", talk),
       locate("EV020", "magaow", talk), locate("sofía2", "sofia", talk), locate("rajoy", "rajoy", talk)]
    end
    probe(:objects) do
      [locate("EV013", "noShadow//Luz2"), locate("EV005", "noShadow//vela"), locate("EV004", "cono"),
       locate("EV006", "noShadow//Humo", [], false), locate("q2", "quagsirestatua", talk)]
    end
    probe(:smoke_hidden) do
      [true, false].map do |through|
        page = TestPage.new(:sprite => "noShadow//Humo", :through => through)
        ev = TestGameEvent.new(:name => "EV007", :pages => [page])
        ev.through = through
        PokeAccess::Locator.hidden?(ev)
      end
    end
    # The three pages of every wall as Map004's event 34 ships them, the badge's with the gear's name over two lines.
    probe(:climb_wall) do
      wall = [[101, "Parece que esta pared rocosa podría escalarse "], [401, "con alguna herramienta especial."]]
      badge = [[101, "Necesitas la medalla de gimnasio de "], [401, "<b>Barcelona</b> para usar el Equipo de "],
               [401, "Escalada."]]
      [locate("EV034", "", wall), locate("EV034", "", badge),
       locate("EV034", "", [[101, "¿Usar el Equipo de Escalada?"]]), locate("EV048", "", [[101, "Es un cuadro."]])]
    end
    probe(:gatehouses) { [25, 96, 300, 8].map { |id| PokeAccess::Locator.map_name(id) } }

    # A rock wall of map 212 as the game builds it: the hint, the badge on switch 176 (the gear given) and the climb on
    # 176 and 155 (the fourth badge), three jumps down with Through on; the player above it, facing down.
    def wall_page(list, cond = {})
      TestPage.new(:trigger => 0, :condition => cond, :list => list.map { |c, *a| TestCmd.new(c, *a) } + [TestCmd.new(0, [])])
    end

    probe(:climbing) do
      $game_map.load_grid(["#####", "#...#", "#.#.#", "#.#.#", "#...#", "#####"])
      $game_map.map_id = 212
      down = [TestMoveCmd.new(37)] + [TestMoveCmd.new(14, [0, 1])] * 3 + [TestMoveCmd.new(38), TestMoveCmd.new(0)]
      pages = [wall_page([[101, ["Parece que esta pared rocosa podría escalarse "]],
                          [401, ["con alguna herramienta especial."]]]),
               wall_page([[101, ["Necesitas la medalla de gimnasio de "]],
                          [401, ["<b>Barcelona</b> para usar el Equipo de "]], [401, ["Escalada."]]],
                         :switch1_valid => true, :switch1_id => 176),
               wall_page([[101, ["¿Usar el Equipo de Escalada?"]], [102, [["Sí", "No"], 2]], [402, [0, "Sí"]],
                          [209, [-1, TestMoveRoute.new(down)], 1], [402, [1, "No"]], [404, []]],
                         :switch1_valid => true, :switch1_id => 176, :switch2_valid => true, :switch2_id => 155)]
      wall = TestGameEvent.new(:id => 46, :name => "EV046", :x => 2, :y => 2, :pages => pages)
      $game_map.events.clear
      $game_map.events[46] = wall
      fm = PokeAccess::FieldMoves
      seen = [[false, false], [false, true], [true, false], [true, true]].map do |gear, badge|
        $game_switches[176] = gear
        $game_switches[155] = badge
        live = gear && badge ? pages[2] : (gear ? pages[1] : pages[0])
        wall.instance_variable_set(:@active, live)
        wall.instance_variable_set(:@list, live.list)
        PokeAccess::World.reset!
        s = PokeAccess::Routes::Moves.assisted(2, 1, [0, 1, 2], 0)
        g = s.gate
        [s.x, s.y, g[:kind]] + (g[:kind] == :field ? [fm.clear?(g), fm.clearer(g), PokeAccess::Routes::Text.gate_route(g)] : [])
      end
      $game_switches[176] = $game_switches[155] = false
      wall.instance_variable_set(:@active, pages[0])
      wall.instance_variable_set(:@list, pages[0].list)
      PokeAccess::World.reset!
      sideways = PokeAccess::Routes::Moves.assisted(1, 2, [1, 0, 6], 0)
      $game_map.map_id = 5
      PokeAccess::World.reset!
      elsewhere = PokeAccess::Routes::Moves.assisted(2, 1, [0, 1, 2], 0)
      [seen, fm.item_name(:Escalada), sideways, elsewhere]
    end

    $game_player = Object.new
    $scene = Object.new
    probe(:turbo_off_map) { [press_alt, press_alt, press_alt(false), @updated] }
    probe(:turbo_free_map) do
      press_alt
      $scene = Scene_Map.new
      [said { PokeAccess::Turbo.tick }, press_alt, said { PokeAccess::Turbo.tick }]
    end
  RUBY

  profile "iberia", WORLD, PLAY

  test "loads whole, with its common and its plugins, and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
  end

  test "goes by its own name, not its common's" do
    assert_equal "iberia", played(:profile_name)
  end

  test "its key hints are the letters its Input reads, and its passability reads nothing an event sets" do
    assert_equal({ "Z" => :a, "X" => :b, "C" => :c, "A" => :x, "S" => :y, "D" => :z }, played(:key_letters))
    assert_equal true, played(:plain_passability)
  end

  test "the types are said as their icons write them, in Spanish" do
    assert_equal ["Normal", "Lucha", "Veneno", "???", "Hada"], played(:types)
  end

  test "the sheets hold no word of the mod's in the code: only names and classes the game writes" do
    classes = ["científico", "científica", "guiri playero", "torero", "miembro Logia", "recluta Gaviota",
               "recluta Talante", "recluta Imparapla"]
    assert_empty played(:sheet_strings).select { |word| word =~ /\A[[:lower:]]/ } - classes
  end

  test "a stat earns its star past 30, 20 and 5, as its stats page draws them" do
    assert_equal [:iv_star_perfect, :iv_star_high, :iv_star_high, :iv_star_low, :iv_star_low, :iv_star_empty,
                  :iv_star_empty], played(:stars)
  end

  test "the stats page says each stat's star in the page's order, speed last" do
    rows = [[:st_hp, :iv_star_perfect], [:st_atk, :iv_star_high], [:st_def, :iv_star_low],
            [:st_spatk, :iv_star_low], [:st_spdef, :iv_star_empty], [:st_speed, :iv_star_high]]
    line = t(:iv_stars, :list => rows.map { |stat, star| "#{t(stat)} #{t(star)}" }.join(", "))
    assert_equal [line], played(:stats_extras)
  end

  test "the title's splash image is read as painted" do
    assert_equal [["Pokémon Iberia by Eric Lostie. Pokémon Essentials: 2011-2014 Maruno, 2007-2010 Peter O. " \
                   "Based on work by Flameguru. Title Screen by Luka S.J.", false]], played(:splash)
  end

  test "the intro's controls and warning are read as painted, and a picture with no text says nothing" do
    lines = played(:intro_pictures).map(&:first)
    assert_equal ["Controles: X: Interactuar, Menú. C: Interactuar, Correr. Z: Atrás. Alt: Acelerar el juego.",
                  "AVISO: El humor de Pokemon Iberia puede herir sensibilidades."], lines
  end

  test "the PC says the stars of the stats page among the full details, and an egg what its panel draws" do
    rows = [[:st_hp, :iv_star_perfect], [:st_atk, :iv_star_high], [:st_def, :iv_star_low],
            [:st_spatk, :iv_star_low], [:st_spdef, :iv_star_empty], [:st_speed, :iv_star_high]]
    stars = t(:iv_stars, :list => rows.map { |stat, star| "#{t(stat)} #{t(star)}" }.join(", "))
    assert_equal [stars, :full], played(:pc_stars)
    line, types = played(:pc_egg)
    parts = ["#{t(:pty_egg)}, fila 1", t(:pk_shiny)]
    parts.push(t(:pc_types, :t => types.join(" "))) unless types.empty?
    parts.push(stars, t(:mk_list, :list => t(:mk_heart)))
    assert_equal parts.join(", "), line
  end

  test "the event pictures with no text say their description, credits their painted text, both queued" do
    assert_equal [[t(:ib_pic_alhambra), false], [t(:ib_pic_prof2), false], [t(:ib_pic_anima), false],
                  [t(:ib_pic_entei), false], [t(:ib_pic_kyogre), false],
                  ["¡Gracias por jugar! Las aventuras por Iberia continuarán.", false]], played(:event_pictures)
  end

  test "the load screen's font installer does nothing, as mkxp-z draws with the game's Fonts folder" do
    assert_nil played(:font_installer)
  end

  test "editor codes and stock labels give way to the speaker or the sheet, said in the game's words" do
    assert_equal [[t(:ib_san_fermin), :people], [t(:zn_man), :people], [t(:loc_look_girl), :people],
                  [t(:zn_old_man), :people], ["cani", :people], [t(:ib_shop_clerk), :people], [t(:ib_move_deleter), :people],
                  [t(:ib_daycare_lady), :people], [t(:deso_rotom_microwave), :objects], ["Profesor Félix", :people],
                  ["Mens", :people], ["Magan", :people], ["sofía", :people], ["rajoy", :people]], played(:names)
  end

  test "lights, candles, cones and statues are objects, and smoke walked through is left out" do
    assert_equal [["Luz", :objects], ["vela", :objects], ["cono", :objects], ["Humo", :objects],
                  [t(:ib_barcelona_statue), :objects]], played(:objects)
    assert_equal [true, false], played(:smoke_hidden)
  end

  test "a wall the climbing gear scales is named so on each of its pages, any other plain event as before" do
    names = played(:climb_wall).map(&:first)
    assert_equal [t(:lo_climb_wall)] * 3, names[0, 3]
    refute_equal t(:lo_climb_wall), names[3]
  end

  test "a gatehouse is said by the place it hangs from, unless that is one too" do
    assert_equal [t(:lo_gatehouse, :place => "Murcia"), t(:lo_gatehouse, :place => "Zaragoza"), "Transición", "Murcia"],
                 played(:gatehouses)
  end

  test "a rock wall routes across as a gate that asks for the gear and the badge the game asks, until both are there" do
    seen, gear, sideways, elsewhere = played(:climbing)
    wall = t(:lo_climb_wall)
    need = lambda { |what| t(:loc_gate_route_need, :what => wall, :move => what) }
    both = t(:list_and, :rest => gear, :last => "Medalla Seny")
    assert_equal [[2, 4, :field, false, both, need.call(both)], [2, 4, :field, false, gear, need.call(gear)],
                  [2, 4, :field, false, "Medalla Seny", need.call("Medalla Seny")], [2, 4, :act]], seen
    assert_nil sideways, "only the way its jumps go"
    assert_nil elsewhere, "only on the maps with walls"
  end

  test "the speed key off the map says fast, then normal, and an update without it nothing" do
    assert_equal [[[t(:turbo_on), true]], [[t(:turbo_off), true]], [], :updated], played(:turbo_off_map)
  end

  test "the speed key on the map, pressed fast since the title, says normal once and the core stays quiet" do
    assert_equal [[], [[t(:turbo_off), true]], []], played(:turbo_free_map)
  end
end
