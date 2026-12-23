# The Pokemon Opalo profile loaded whole, with the Lostie common it imports: the locator's names by sheet, its climbing
# walls as gates that ask for the gear, the Spanish names of the types, the button of the last battle and the runaway
# Machamp. In a process of its own, since its names and its walls would reach Pokemon Z's tests here.
class OpaloProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # 190_OpaloCard: the trainer card, whose two pages block in their own loops.
    class OpaloCard
      def pbStartScene; end
      def badgeScene; end
    end
  RUBY

  PLAY = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The game's type table, in the engine's English.
    def PBTypes.getName(id)
      ["Normal", "Fighting", "Flying", "Poison", "Ground", "Rock", "Bug", "Ghost", "Steel", "???", "Fire", "Water",
       "Grass", "Electric", "Psychic", "Ice", "Dragon", "Dark", "FAIRY"][id]
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:types) { (0..18).map { |id| PokeAccess::Data.type_name(id) } }
    probe(:pokemon_types) { PokeAccess::Data.pokemon_types(Struct.new(:type1, :type2).new(10, 17)) }

    probe(:controls) { said { PokeAccess::PictureCues.on_picture("helpbg", []) } }

    # An event of the given editor name and sheet, drawn on the frame of its direction and pattern, whose live page says
    # the given lines.
    def person(name, sheet, lines = [], frame = [2, 0])
      page = TestPage.new(:sprite => sheet, :direction => frame[0], :pattern => frame[1],
                          :list => lines.map { |line| TestCmd.new(101, [line]) })
      ev = TestGameEvent.new(:name => name, :pages => [page])
      ev.instance_variable_set(:@original_direction, frame[0])
      ev.instance_variable_set(:@original_pattern, frame[1])
      ev
    end

    # The locator's name and category for such an event.
    def locate(*args)
      ev = person(*args)
      [PokeAccess::Locator.target_name(ev), [:people, :objects].find { |c| PokeAccess::Locator.in_category?(ev, c) }]
    end

    probe(:names) do
      [locate("m1", "militar2"), locate("EV012", "ranger"), locate("sarya", "galaow"), locate("ebanoFinal", "ebanow"),
       locate("gala/noShadow/", "galaow", ["\\c[6]<b>Profesor Ébano:</b>\\c[0] ¡Hola!"]),
       locate("Move Deleter", "asistenta"), locate("EV045", "minera", ["<b>Obrera:</b> Oye, ¿podrías hacerme un favor?"])]
    end
    probe(:unnamed) do
      [locate("ixia", "ixia", ["<b>???:</b> Perdona... creo que estás herida."]),
       locate("ixia", "ixia", ["<b>Ixía:</b> ¡Os pido disculpas, de verdad!"])]
    end
    probe(:frames) do
      [locate("apolo", "gestos", [], [2, 0]), locate("mund", "gestos", [], [4, 0]), locate("EV018", "caidos", [], [2, 1])]
    end
    probe(:shades) { [locate("zalea", "zaleaSilueta"), locate("EV006", "galaRef")] }
    probe(:things) do
      [locate("EV027/noShadow/", "corrientes"), locate("EV023/noShadow/", "nubehumo"), locate("Horno", "microondas"),
       locate("EV010/noShadow/", "rocagujero2"), locate("p1", "espora")]
    end
    probe(:sheriffs) do
      at = lambda do |map, id|
        ev = TestGameEvent.new(:id => id, :name => "cliff", :pages => [TestPage.new(:sprite => "sheriff", :list => [])])
        $game_map.map_id = map
        PokeAccess::Locator.target_name(ev)
      end
      cliff = { 114 => [19, 34, 61], 115 => [23, 33, 60], 118 => [60] }.map { |map, ids| ids.map { |id| at.call(map, id) } }
      [cliff.flatten.uniq, at.call(114, 65)]
    end

    # Every label of the naming tables: the strings, and the others as said in each language.
    probe(:labels) do
      naming = PokeAccess::OpaloNaming
      tables = [naming::CHARACTERS, naming::SHADES, naming::THINGS, naming::PEOPLE].concat(naming::FRAMES.values)
      labels = tables.map(&:values).flatten(1).concat(naming::PLACES.map(&:last))
      keyed = labels.reject { |label| label.is_a?(String) }.uniq
      said_in = lambda do |code|
        PokeAccess::Config.language = code
        keyed.map { |label| PokeAccess::Puzzles.label_of(label) }
      end
      [labels.grep(String).uniq, said_in.call(:en), said_in.call(:es)]
    end
    # The poster of map 114 over a way down, both halves, and what the Base Gatling's unseen events stand for, on map 164.
    probe(:poster) do
      list = [[101, ["Es un póster de un Lopunny demasiado sugerente."]], [102, [["Sí", "No"], 2]], [402, [0, "Sí"]],
              [201, [0, 233, 6, 13, 2, 0], 1], [402, [1, "No"]], [404, []], [0, []]].map { |c, *a| TestCmd.new(c, *a) }
      halves = [82, 83].map do |id|
        page = TestPage.new(:trigger => 0, :list => list)
        TestGameEvent.new(:id => id, :name => "EV0#{id}/noShadow/", :x => id - 78, :y => 42, :tile_id => 4510 + id,
                          :pages => [page], :active_page => page)
      end
      $game_map.map_id = 114
      loc = PokeAccess::Locator
      seen = lambda { [loc.target_name(halves[0]), halves.map { |ev| loc.in_category?(ev, :exits) }, halves.map { |ev| loc.hidden?(ev) }] }
      without = seen.call
      PokeAccess::Config.puzzle_assist = true
      with = seen.call
      PokeAccess::Config.puzzle_assist = false
      [without, with]
    end
    probe(:base_gatling) do
      name = lambda do |id, text|
        page = TestPage.new(:trigger => 0, :list => [TestCmd.new(101, [text]), TestCmd.new(0, [])])
        $game_map.map_id = 164
        PokeAccess::Locator.target_name(TestGameEvent.new(:id => id, :name => "EV0#{id}", :pages => [page], :active_page => page))
      end
      names = [name.call(23, "Es la caja fuerte"), name.call(22, "<b>Mundánez:</b> Verás"), name.call(25, "El ascensor está bloqueado.")]
      $game_variables[116] = 2
      names.push(name.call(25, "¿Quieres subir?"))
      $game_variables[116] = 0
      cell = [21, 22].map do |id|
        page = TestPage.new(:trigger => 0, :sprite => id == 21 ? "mundanez" : "",
                            :list => id == 21 ? [TestCmd.new(0, [])] : [TestCmd.new(101, ["Verás"]), TestCmd.new(0, [])])
        ev = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => "EV0#{id}", :pages => [page], :active_page => page)
        PokeAccess::Locator.hidden?(ev)
      end
      names.push(cell)
    end
    probe(:counters) do
      [[10, "Kernel.pbSetPokemonCenter"], [10, "pbPokeCenterPC"], [18, "Kernel.pbSetPokemonCenter"]].map do |map, script|
        page = TestPage.new(:trigger => 0, :list => [TestCmd.new(355, [script]), TestCmd.new(101, ["Bienvenido"]), TestCmd.new(0, [])])
        $game_map.map_id = map
        PokeAccess::Locator.target_name(TestGameEvent.new(:id => 2, :name => "EV002", :pages => [page], :active_page => page))
      end
    end
    probe(:machine) { PokeAccess::Locator.target_name(person("Slot Machine 4", "", ["¿Quieres jugar?"])) }

    # A wall of map 21 as the game builds it, one page on the gear's switch (351) or on none: a question, and four steps up
    # with Through on; the player below it, facing up.
    def wall(id, cond, ways)
      moves = [TestMoveCmd.new(37)] + ways.map { |c| TestMoveCmd.new(c) } + [TestMoveCmd.new(38), TestMoveCmd.new(0)]
      cmds = [[101, ["¿Quieres usar el Equipo de Escalada?"]], [102, [["Sí", "No"], 2]], [402, [0, "Sí"]],
              [209, [-1, TestMoveRoute.new(moves)], 1], [402, [1, "No"]], [404, []], [0, []]]
      page = TestPage.new(:trigger => 0, :condition => cond, :list => cmds.map { |c, *a| TestCmd.new(c, *a) })
      TestGameEvent.new(:id => id, :name => "EV0#{id}", :x => 2, :y => 4, :pages => [page])
    end

    # Puts the wall on map 21 with its page live or none, as the switch leaves it, and answers it.
    def set_wall(wall, live)
      $game_map.events.clear
      $game_map.events[wall.id] = wall
      page = live ? wall.instance_variable_get(:@event).pages[0] : nil
      wall.instance_variable_set(:@active, page)
      wall.instance_variable_set(:@page, page)
      wall.instance_variable_set(:@list, page && page.list)
      PokeAccess::World.reset!
      wall
    end

    # The assisted step up from (2, 5) as [x, y, gate kind, cleared, what clears it, the route's words].
    def step_up
      s = PokeAccess::Routes::Moves.assisted(2, 5, [0, -1, 8], 0)
      return nil if s.nil?
      g = s.gate
      fm = PokeAccess::FieldMoves
      [s.x, s.y, g[:kind]] + (g[:kind] == :field ? [fm.clear?(g), fm.clearer(g), PokeAccess::Routes::Text.gate_route(g)] : [])
    end

    probe(:climbing) do
      $game_map.load_grid(["#####", "#...#", "#.#.#", "#.#.#", "#.#.#", "#...#", "#####"])
      $game_map.map_id = 21
      up = wall(62, { :switch1_valid => true, :switch1_id => 351 }, [4, 4, 4, 4])
      set_wall(up, false)
      without = step_up
      sideways = PokeAccess::Routes::Moves.assisted(1, 4, [1, 0, 6], 0)
      $game_switches[351] = true
      set_wall(up, true)
      with = step_up
      name = PokeAccess::Locator.target_name(up)
      $game_switches[351] = false
      free = wall(66, {}, [4, 4, 4, 4])
      set_wall(free, true)
      [without, with, step_up, sideways, name, PokeAccess::FieldMoves.item_name(:Escalada)]
    end

    # What the map's frames say after the block changes something, on a map with no events but the ones given.
    def on_map(id, events)
      $game_map.map_id = id
      $game_map.load_grid(["." * 20] * 40)
      $game_map.events.clear
      events.each { |ev| $game_map.events[ev.id] = ev }
      PokeAccess::World.reset!
      frame
      yield
    ensure
      $game_map.events.clear
    end

    def frame
      World.next_frame
      PokeAccess::Puzzles.tick
    end

    probe(:catch_button) do
      on_map(444, []) do
        shown = said { $game_switches[861] = true; frame; frame }
        pressed = said { $game_switches[860] = true; frame }
        $game_switches[861] = $game_switches[860] = false
        [shown, pressed]
      end
    end

    probe(:machamp) do
      page = TestPage.new(:sprite => "068", :trigger => 2)
      machamp = TestGameEvent.new(:id => 24, :name => "Trainer(5)", :x => 4, :y => 29, :pages => [page])
      $game_player.x = 10
      $game_player.y = 29
      machamp.direction = 6
      on_map(345, [machamp]) do
        before = said { machamp.direction = 4; frame }
        front = said { machamp.direction = 6; $game_switches[613] = true; frame }
        back = said { machamp.direction = 4; frame }
        PokeAccess::Config.puzzle_assist = true
        turns = said { [6, 4, 6].each { |way| machamp.direction = way; frame } }
        how = PokeAccess::Puzzles.info_line
        up = said { $game_switches[614] = true; frame }
        PokeAccess::Config.puzzle_assist = false
        far = said { $game_player.x = 25; $game_switches[614] = false; frame }
        [before, front, back, up, far, turns, how]
      end
    end
  RUBY

  profile "opalo", WORLD, PLAY

  test "loads whole, with its common and its plugins" do
    assert_equal ["opalo", []], [played(:profile_name), played(:load_errors)]
  end

  test "the types are said as their icons write them, in Spanish, and one with no word as the table has it" do
    assert_equal ["Normal", "Lucha", "Volador", "Veneno", "Tierra", "Roca", "Bicho", "Fantasma", "Acero", "???", "Fuego",
                  "Agua", "Planta", "Eléctrico", "Psíquico", "Hielo", "Dragón", "Siniestro", "Hada"], played(:types)
    assert_equal %w[Fuego Siniestro], played(:pokemon_types)
  end

  test "the controls a new game opens with are said as painted" do
    assert_equal [["Controles: X: Interactuar, Menú. C: Interactuar, Correr. Z: Atrás. Alt: Acelerar el juego.", false]],
                 played(:controls)
  end

  test "who stands there is said by the sheet, whatever the editor called the event or whoever its page has speak" do
    assert_equal [["militar", :people], ["vaquero", :people], ["Gala", :people], ["Ébano", :people], ["Gala", :people],
                  ["asistenta", :people], ["Obrera", :people]], played(:names)
  end

  test "someone the game still calls ??? is unknown, and is named once their page is" do
    assert_equal [[t(:msg_speaker_unknown), :people], ["Ixía", :people]], played(:unnamed)
  end

  test "a sheet that draws several characters is said by its frame, a silhouette or a reflection as one" do
    assert_equal ["Apolo", "Mundánez", t(:op_down, :name => "Vera")], played(:frames).map(&:first)
    assert_equal [t(:if_ka_silhouette), t(:op_reflection)], played(:shades).map(&:first)
  end

  test "ripples, dust, light and appliances are objects, by what they are" do
    words = [:op_ripples, :zn_dust, :deso_rotom_microwave, :sevii_altering_hole_filled, :op_purple_glint]
    assert_equal words.map { |key| [t(key), :objects] }, played(:things)
    assert_equal t(:anil_slot_machine), played(:machine)
  end

  test "the poster over the secret tunnel is a poster, once, and a way out only with the assist" do
    without, with = played(:poster)
    assert_equal [t(:royal_n_poster), [false, false], [false, true]], without
    refute_equal t(:royal_n_poster), with[0]
    assert_equal [[true, true], [false, false]], with[1, 2]
  end

  test "the counter a Pokemon Centre's nurse heals across is said as hers, and no other unseen event of it or elsewhere" do
    counter, terminal, street = played(:counters)
    assert_equal t(:loc_healing_attendant), counter
    refute_includes [terminal, street], counter
  end

  test "the Base Gatling's safe, its stopped lift and Mundánez behind the bars are said as what they are" do
    safe, caged, stopped, working, cell = played(:base_gatling)
    assert_equal [true, false], cell, "his figure is no one, and who answers stays in the lists"
    assert_equal [t(:op_safe), "Mundánez", t(:arm_n_lift)], [safe, caged, stopped]
    refute_equal t(:arm_n_lift), working
  end

  test "the sheriff the game names Cliff goes by it, and any other on his sheet by what they are" do
    assert_equal [["Cliff"], "sheriff"], played(:sheriffs)
  end

  # The words in lower case the naming tables may hold: the trainer classes and the speakers the game writes.
  GAME_WORDS = ["alguacil", "alma en pena", "artificiero Gatling", "buscafortuna", "capitán", "chamán", "científica",
                "científico", "enfermera", "esclava mental", "esclavo mental", "forajido", "fotógrafa", "hombre de negro",
                "leñador", "madre de Mundánez", "militar", "nativa", "niña escalofriante", "niño escalofriante",
                "padre de Apolo", "pescadora", "policía", "preso", "recluta Gatling", "recluta Volcanic",
                "sacerdote siseante", "sacerdotisa siseante", "tahúr", "vaquera", "vaquero"].freeze

  test "the names hold no word of the mod's: only names and classes the game writes, the rest in the player's language" do
    strings, english, spanish = played(:labels)
    assert_empty strings.select { |word| word =~ /\A[[:lower:]]/ } - GAME_WORDS
    refute_empty english
    assert_empty english.grep(/\A[a-z]+(?:_[a-z0-9]+)+\z/), "a key with no text"
    same = english.zip(spanish).select { |en, es| en == es }.map(&:first)
    assert_equal %w[portal tomahawk], same.uniq.sort
  end

  test "a rock wall routes across as a gate that asks for the gear until it is given, one open from the start as a press" do
    without, with, free, sideways, name, gear = played(:climbing)
    wall = t(:lo_climb_wall)
    assert_equal [2, 1, :field, false, gear, t(:loc_gate_route_need, :what => wall, :move => gear)], without
    assert_equal [[2, 1, :act], [2, 1, :act]], [with, free]
    assert_nil sideways, "only the way its climb goes"
    assert_equal wall, name
  end

  test "the button the last battle waits on is said as it appears, and nothing once it is pressed" do
    assert_equal [[[t(:op_catch_button, :key => "C"), false]], []], played(:catch_button)
  end

  test "where the runaway Machamp looks is said in its corridor once it is wanted, with the way to catch it to the assist" do
    before, front, back, up, far, turns, how = played(:machamp)
    assert_equal [], before
    assert_equal [[t(:op_machamp_front), false]], front
    assert_equal [[t(:op_machamp_back), false]], back
    assert_equal [:op_machamp_front, :op_machamp_back, :op_machamp_front].map { |key| [t(key), false] }, turns, "a turn alone, in few words"
    assert_includes how, t(:op_machamp_hint)
    assert_equal [["#{t(:op_machamp_up)}. #{t(:op_machamp_up_hint)}", false]], up
    assert_equal [], far
  end
end
