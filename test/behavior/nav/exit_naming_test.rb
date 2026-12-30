# How exits and shop attendants are named (entrances, buildings, passages, unnamed maps, empty "Exit" placeholders,
# unnamed shopkeepers), and map-edge exits aimed at a stretch of the edge the player can get to.
class ExitNamingTest < PokeAccessTest
  Loc = PokeAccess::Locator
  # The gen-6 games' pbGetMetadata fields, numbered as their scripts number them (MetadataOutdoor, MetadataHealingSpot).
  METADATA_OUTDOOR = 1
  METADATA_HEALING_SPOT = 5
  METADATA_SHOW_AREA = 2

  test "map names come from MapInfos.rxdata itself where no engine loader answers, a failed load tried on the next map" do
    info = Struct.new(:name).new("Ruta Probada")
    table = nil
    saved = Loc.instance_variable_get(:@mapinfos)
    Object.send(:alias_method, :exit_naming_test_rx, :pbLoadRxData)
    Object.send(:define_method, :pbLoadRxData) { |_path| nil }
    Object.send(:define_method, :load_data) { |path| path == "Data/MapInfos.rxdata" ? table : nil }
    begin
      Loc.instance_variable_set(:@mapinfos, nil)
      assert_nil Loc.map_name(901), "no file to read"
      table = { 901 => info }
      assert_nil Loc.map_name(901), "the failure kept on the same map"
      Loc.clear_targets
      assert_equal "Ruta Probada", Loc.map_name(901), "read again once the map changes"
    ensure
      Object.send(:alias_method, :pbLoadRxData, :exit_naming_test_rx)
      Object.send(:remove_method, :exit_naming_test_rx)
      Object.send(:remove_method, :load_data)
      Loc.instance_variable_set(:@mapinfos, saved)
    end
  end

  test "names a door from outdoors into an interior an entrance, and any other an exit" do
    { [[1, 40], 35] => [:loc_entrance_to, 35], [[1, 40], 40] => [:loc_exit_to, 40], [[40], 35] => [:loc_exit_to, 35],
      [[40], 40] => [:loc_exit_to, 40] }.each do |(outdoor, dest), (key, map)|
      with_metadata(outdoor) do
        Loc.clear_verdicts
        assert_equal t(key, :map => "Mapa #{map}"), Loc.target_name(door(90, dest)),
                     "outdoors #{outdoor.inspect}, to #{dest}"
      end
    end
  end

  test "names a door an exit on an engine with no map metadata" do
    assert_equal t(:loc_exit_to, :map => "Mapa 35"), Loc.target_name(door(92, 35))
  end

  test "a door that sets its map and takes its landing row from the player names that map before stepping on it" do
    # Pewter City in Fire Ash: variable 1 can still point at the intro when the western door is inspected.
    $game_variables[1] = 1
    $game_variables[2] = 9
    $game_variables[3] = 12
    list = [TestCmd.new(122, [1, 1, 0, 0, 499]), TestCmd.new(122, [2, 2, 0, 0, 42]),
            TestCmd.new(122, [3, 3, 0, 6, -1, 1]), TestCmd.new(122, [3, 3, 1, 0, 6]),
            TestCmd.new(201, [1, 1, 2, 3, 4, 1])]
    ev = World.touch(:id => 26, :x => 8, :y => 16, :name => "back door, size(1,4)", :list => list)
    with_metadata([1]) do
      with_map_names(1 => "Intro", 499 => "Battle Pyramid") do
        assert_equal t(:loc_entrance_to, :map => "Battle Pyramid"), Loc.target_name(ev)
        assert_equal 499, Loc.transfer_command_dest(ev)
        assert_nil Loc.transfer_command_dest_xy(ev), "no landing row until the player steps on the door"
        assert_equal [499, 42, 22], PokeAccess::EventPages.outcome(ev, 4, [8, 16]).transfer
        assert_equal [1, 9, 12], [1, 2, 3].map { |id| $game_variables[id] }, "the inspection does not run the event"
      end
    end
  end

  test "a door that rolls its destination never uses the map left in the variable before the roll" do
    $game_variables[31] = 40
    $game_variables[32] = 3
    $game_variables[33] = 5
    ev = World.touch(:id => 91, :list => [TestCmd.new(122, [31, 31, 0, 2, 35, 40]),
                                          TestCmd.new(201, [1, 31, 32, 33])])
    assert_nil Loc.transfer_command_dest(ev)
    assert_nil Loc.transfer_command_dest_xy(ev)
    assert Loc.transfer_event?(ev), "an exit all the same"
  end

  test "adjacent doors with the same sprite and unknown landing rows are grouped by their known maps" do
    doors = [35, 40, 40].each_with_index.map do |map, i|
      list = [TestCmd.new(122, [1, 1, 0, 0, map]), TestCmd.new(122, [2, 2, 0, 0, 4]),
              TestCmd.new(122, [3, 3, 0, 6, -1, 1]), TestCmd.new(201, [1, 1, 2, 3])]
      World.touch(:id => 92 + i, :x => 3 + i, :y => 3, :list => list)
    end
    assert_equal [[:map, 35], [:map, 40], [:map, 40]], doors.map { |ev| Loc.exit_descriptor(ev) }
    targets = Loc.cluster_exits(doors, 3, 3)
    assert_equal [35, 40], targets.map { |ev| Loc.transfer_command_dest(ev) }.sort
  end

  test "names a door to a place named like this one by what it leads to" do
    with_metadata([1, 40], 36 => [1, 5, 5]) do
      with_map_names(35 => "Mapa 1", 36 => "Mapa 1", 40 => "Mapa 1") do
        { 35 => t(:loc_building), 36 => t(:loc_pokecenter),
          40 => t(:loc_area_other, :map => "Mapa 1") }.each do |dest, name|
          assert_equal name, Loc.target_name(door(93 + dest, dest)), "to map #{dest}"
        end
      end
    end
  end

  test "doors to two or more other parts of a place named like this one say the side of the map each stands on" do
    with_metadata([1, 40, 41, 42, 43]) do
      with_map_names(35 => "Mapa 1", 40 => "Mapa 1", 41 => "Mapa 1", 42 => "Mapa 1", 43 => "Mapa 1") do
        Loc.clear_verdicts
        alone = Loc.target_name(side_door(150, 40, 10, 18))
        doors = [[151, 41, 18, 10], [152, 42, 2, 10], [153, 43, 10, 10], [154, 35, 10, 2]].map do |id, dest, x, y|
          side_door(id, dest, x, y)
        end
        Loc.clear_verdicts
        said = ([$game_map.events[150]] + doors).map { |ev| Loc.target_name(ev) }
        sides = [:dir_s, :dir_e, :dir_o].map { |d| t(:loc_area_other_dir, :map => "Mapa 1", :dir => t(d)) }
        assert_equal t(:loc_area_other, :map => "Mapa 1"), alone, "the only other part"
        assert_equal sides + [t(:loc_area_other, :map => "Mapa 1"), t(:loc_building)], said,
                     "each by its side, the one in the middle as before, the building as before"
      end
    end
  ensure
    Loc.clear_verdicts
  end

  test "names a door into a gatehouse named like this map by the one place outdoors its far side leads to" do
    with_metadata([1, 40, 41, 43]) do
      with_map_names(35 => "Mapa 1", 40 => "Ruta 2", 41 => "Ruta 3", 42 => "Mapa 1") do
        said = [[1, 1, 40, 40], [1, 40, 41], [1], [1, 42]].each_with_index.map do |far, i|
          with_transfers(35 => far) { Loc.target_name(door(130 + i, 35)) }
        end
        assert_equal [t(:loc_gate_to, :map => "Ruta 2"), t(:loc_building), t(:loc_building), t(:loc_building)], said
        taken = with_transfers(35 => [1, 40]) { Loc.target_name(guide(140, 35)) }
        assert_equal "#{t(:loc_person)}, #{t(:loc_takes_to, :map => "Ruta 2")}", taken
        ruled = ["Barquero", "Barquero, #{t(:loc_takes_to, :map => "Ruta 2")}"].map do |name|
          with_ruled_name(name) { with_transfers(35 => [1, 40]) { Loc.target_name(guide(140, 35)) } }
        end
        assert_equal ["Barquero, #{t(:loc_takes_to, :map => "Ruta 2")}"] * 2, ruled, "by a profile's name, once"
        with_infos(1 => "Mapa 1", 43 => "Escena") do
          staged = with_transfers(35 => [1, 40, 43]) { Loc.target_name(door(142, 35)) }
          assert_equal t(:loc_gate_to, :map => "Ruta 2"), staged, "a scene's map is no other side"
        end
      end
    end
    with_metadata([1, 40], 35 => [1, 5, 5]) do
      with_map_names(35 => "Mapa 1", 40 => "Ruta 2") do
        assert_equal t(:loc_pokecenter), with_transfers(35 => [1, 40]) { Loc.target_name(door(141, 35)) }, "a centre"
      end
    end
  end

  test "counts toward a gatehouse's far side only its doors: a touch page on no condition, the transfer at its top" do
    page = Struct.new(:trigger, :condition, :list)
    cond = Struct.new(:switch1_valid, :switch2_valid, :variable_valid, :self_switch_valid)
    free = cond.new(false, false, false, false)
    holder = Struct.new(:pages)
    door = lambda { |trig, c, indent, dest| holder.new([page.new(trig, c, [TestCmd.new(201, [0, dest, 1, 1], indent)])]) }
    data = Struct.new(:events).new({ 1 => door.call(1, free, 0, 40), 2 => door.call(0, free, 0, 41),
                                     3 => door.call(2, cond.new(true, false, false, false), 0, 42),
                                     4 => door.call(1, free, 1, 43), 5 => door.call(3, free, 0, 44),
                                     6 => door.call(2, free, 0, 45) })
    Loc.define_singleton_method(:load_data) { |_path| data }
    begin
      assert_equal [40, 45], Loc.map_transfers(35).sort
    ensure
      Loc.singleton_class.send(:remove_method, :load_data)
    end
  end

  test "says where someone takes the player to a place named like this one by what it leads to, as a door does" do
    with_metadata([1, 40], 36 => [1, 5, 5]) do
      with_map_names(35 => "Mapa 1", 36 => "Mapa 1", 40 => "Mapa 1") do
        { 35 => t(:loc_takes_to_building), 36 => t(:loc_takes_to_pokecenter),
          40 => t(:loc_takes_to_area_other, :map => "Mapa 1") }.each do |dest, takes|
          assert_equal "#{t(:loc_person)}, #{takes}", Loc.target_name(guide(80 + dest, dest)), "to map #{dest}"
        end
      end
    end
  end

  test "names a door to an unnamed map by its own name, or as an exit when it has none" do
    { "Cueva Oscura" => "Cueva Oscura", "Puerta" => t(:loc_exit), "EV012" => t(:loc_exit),
      "" => t(:loc_exit) }.each_with_index do |(name, said), i|
      ev = World.touch(:id => 60 + i, :name => name, :x => 3, :y => 3, :list => [TestCmd.new(201, [0, 77, 1, 1])])
      assert_equal said, Loc.target_name(ev), "named #{name.inspect}"
    end
  end

  test "names a door to a scene's or a test's map an exit alone, whatever its event is called" do
    names = { 60 => "Escena Crisanto", 61 => "Route 1  (SCENE)", 62 => "cutscene_1", 63 => "TEST MAP", 64 => "MAP574",
              65 => "Cinemática2", 66 => "Escenario Unktena", 67 => "Scenic Trail", 68 => "Map of Kanto" }
    with_infos(names) do
      names.each_with_index do |(dest, name), i|
        ev = World.touch(:id => 60 + i, :name => "tileo", :x => 3, :y => 3, :list => [TestCmd.new(201, [0, dest, 1, 1])])
        assert_equal dest < 66 ? t(:loc_exit) : t(:loc_exit_to, :map => name), Loc.target_name(ev), name
      end
      assert_equal t(:loc_exit), Loc.edge_name(60), "a map edge"
      assert_equal t(:loc_person), Loc.target_name(guide(80, 60)), "someone who takes the player there"
    end
  end

  test "names a scene's map the game shows the sign of, and one the player named" do
    with_infos(60 => "Escena", 61 => "Escena") do
      with_metadata([], {}, [60]) do
        assert_equal t(:loc_exit_to, :map => "Escena"), Loc.target_name(door(60, 60)), "its sign shown"
        with_map_names(61 => "El puente") do
          assert_equal t(:loc_exit_to, :map => "El puente"), Loc.target_name(door(61, 61)), "renamed"
        end
      end
    end
  end

  test "names a warp within the map a passage toward where it lands" do
    { [18, 10] => t(:loc_passage_dir, :dir => t(:dir_e)), [10, 1] => t(:loc_passage_dir, :dir => t(:dir_n)),
      [10, 10] => t(:loc_passage) }.each_with_index do |((x, y), said), i|
      ev = World.touch(:id => 70 + i, :x => 3, :y => 3, :list => [TestCmd.new(201, [0, 1, x, y])])
      assert_equal said, Loc.target_name(ev), "landing on (#{x}, #{y})"
    end
  end

  test "names a map-edge exit by its destination's name now and in the language chosen now, though built before" do
    with_south_connection([6]) do
      with_map_names(3 => "Ruta 3") do
        PokeAccess::Config.language = :es
        es = [Loc.target_name(Loc.connection_targets[0]), t(:loc_exit_to, :map => "Ruta 3")]
        PokeAccess::Config.set(:language, :en)
        PokeAccess::MapNames.set(3, "Bosque")
        en = [Loc.target_name(Loc.connection_targets[0]), t(:loc_exit_to, :map => "Bosque")]
        assert_equal [es[1], en[1]], [es[0], en[0]]
      end
    end
  end

  test "takes an empty event named Salida for no exit" do
    empty = World.touch(:id => 93, :name => "Salida", :x => 2, :y => 2, :list => [])
    assert_equal false, Loc.transfer_event?(empty)
  end

  test "takes an event named Salida that runs something for an exit by its name" do
    busy = World.touch(:id => 94, :name => "Salida", :x => 4, :y => 2, :list => [TestCmd.new(355, ["pbCaveExit"])])
    assert_equal true, Loc.transfer_event?(busy)
  end

  test "takes an event named Salida whose only command cannot be read for no exit" do
    broken = World.touch(:id => 95, :name => "Salida", :x => 4, :y => 2, :list => [Object.new])
    assert_equal false, Loc.transfer_event?(broken)
  end

  test "names an unnamed attendant of any shop a shopkeeper" do
    ["pbPokemonMart([:POTION, :REPEL])", "pbSecretBaseMart(1)", "pbBattlePointShop([:PPUP])",
     "tm_mart(2)"].each_with_index do |script, i|
      assert_equal t(:loc_shopkeeper), Loc.target_name(clerk(95 + i, "EV0#{95 + i}", script)), script
    end
  end

  test "names an item on a counter after the item, no shop" do
    potion = PokeAccess::Data.item_id(:POTION)[1]
    assert_equal t(:loc_object_named, :name => potion), Loc.target_name(clerk(96, "EV096", "pbStoreItem(:POTION)"))
  end

  test "names an item on a counter after the person its sprite draws with item names turned off" do
    PokeAccess::Config.name_items = false
    assert_equal t(:loc_person), Loc.target_name(clerk(96, "EV096", "pbStoreItem(:POTION)"))
  end

  test "names an unnamed attendant who says who they are by it and as a shopkeeper" do
    page = TestPage.new(:trigger => 0, :sprite => "HGSS_008",
                        :list => [TestCmd.new(101, ["\\xn[La mujer]Mira."]), TestCmd.new(355, ["pbPokemonMart([:POTION])"])])
    ev = TestGameEvent.new(:id => 98, :x => 3, :y => 3, :name => "EV098", :pages => [page])
    assert_equal "La mujer, #{t(:loc_shopkeeper)}", Loc.target_name(ev)
  end

  test "keeps a named shop attendant's own name" do
    assert_equal "Dependienta", Loc.target_name(clerk(97, "Dependienta", "pbPokemonMart([:POTION])"))
  end

  test "aims a map-edge exit at the stretch of the edge the player can get to, under the same name" do
    with_edges([[2, 0], [6, 0]]) do
      edge_map(["##.###.##",
                "#@..#...#",
                "#...#...#",
                "#########"])
      aimed = Loc.aim_connection(edge(6, 0))
      assert_equal [2, 0, "salida a Ruta 3", 3], [aimed.x, aimed.y, aimed.name, aimed.ref]
    end
  end

  test "chooses a map-edge stretch past a field gate when no stretch is reachable on foot" do
    with_edges([[2, 0], [6, 0]]) do
      edge_map(["##.###.##",
                "##.###.##",
                "##@######",
                "#########"])
      rock = World.touch(:id => 70, :name => "EV070", :x => 2, :y => 1,
                         :trigger => 0, :sprite => "obstacle",
                         :list => [TestCmd.new(111, [12, "Kernel.pbRockSmash"])])
      rock.blocking = true
      PokeAccess::Pathfinder.invalidate_cache(true)

      aimed = Loc.aim_connection(edge(6, 0))
      assert_equal [2, 0], [aimed.x, aimed.y]
      plan = Loc.route_plan(aimed)
      assert_equal :assisted, plan.kind
      assert_equal :ROCKSMASH, plan.gate[:move]
    end
  end

  test "aims a map-edge exit at the stretch of the edge the fewest steps away, not the nearest in a straight line" do
    [[[1, 0], [7, 0]], [[7, 0], [1, 0]]].each do |stretches|
      with_edges(stretches) do
        edge_map(["#.#####.#",
                  "#.#@....#",
                  "#.#####.#",
                  "#.......#",
                  "#########"])
        aimed = Loc.aim_connection(edge(1, 0))
        assert_equal [7, 0], [aimed.x, aimed.y], "stretches listed as #{stretches.inspect}"
      end
    end
  end

  test "leaves a map-edge exit already aimed where the player can get to as it is" do
    with_edges([[2, 0], [6, 0]]) do
      edge_map(["##.###.##",
                "#@..#...#",
                "#...#...#",
                "#########"])
      kept = edge(2, 0)
      assert_same kept, Loc.aim_connection(kept)
    end
  end

  test "leaves a map-edge exit as it is when no stretch of its edge can be got to, or it has but one" do
    { "none reachable" => [["##.###.##", "##.#@#.##", "##.###.##", "#########"], [[2, 0], [6, 0]]],
      "a single stretch" => [["##.###.##", "#@..#...#", "#...#...#", "#########"],
                             [[6, 0]]] }.each do |what, (rows, stretches)|
      with_edges(stretches) do
        edge_map(rows)
        far = edge(6, 0)
        assert_same far, Loc.aim_connection(far), what
      end
    end
  end

  test "takes an event the engine left with no page for no exit, whatever its pages transfer to" do
    ev = World.touch(:id => 46, :x => 3, :y => 3, :list => [TestCmd.new(201, [0, 35, 1, 1])])
    ev.instance_variable_set(:@active, nil)
    ev.instance_variable_set(:@list, nil)
    ev.instance_variable_set(:@trigger, nil)
    assert_equal [false, false, false], [Loc.transfer_event?(ev), Loc.in_category?(ev, :exits), Loc.in_category?(ev, :all)]
    PokeAccess::Config.transfer_active_page_only = false
    Loc.clear_verdicts
    assert_equal false, Loc.transfer_event?(ev), "every page scanned"
  end

  test "names a door by the branch its page runs, not the first transfer it holds" do
    list = [TestCmd.new(111, [1, 10, 0, 5, 0]), TestCmd.new(201, [0, 40, 1, 1], 1), TestCmd.new(0, [], 1),
            TestCmd.new(411, []), TestCmd.new(201, [0, 35, 1, 1], 1), TestCmd.new(0, [], 1), TestCmd.new(412, [])]
    ev = World.touch(:id => 47, :x => 3, :y => 3, :list => list)
    { 1 => 35, 5 => 40 }.each do |floor, dest|
      $game_variables[10] = floor
      Loc.clear_verdicts
      assert_equal t(:loc_exit_to, :map => "Mapa #{dest}"), Loc.target_name(ev), "variable 10 at #{floor}"
    end
  end

  test "aims a map-edge exit only where the engine lets the player step off the map" do
    with_south_connection([6]) do
      exits = Loc.connection_targets.map { |e| Loc.aim_connection(e) }
      assert_equal [[6, 3]], exits.map { |e| [e.x, e.y] }
    end
  end

  test "the route key on a map-edge exit's own tile says the player has arrived, not that it lies beside them" do
    edge_map(["#.###", "#@..#", "#####"])
    Loc.instance_variable_set(:@target, Loc::SurfaceTarget.new(1, 1, "salida a Ruta 3", nil, 3))
    SpeakCapture.clear
    Loc.announce_route
    assert_equal [[t(:loc_arrived), true]], SpeakCapture.log
  end

  test "at brief a step-off route starts with its directions, \"Route:\" first from medium, the arrival unchanged" do
    edge_map(["#.###", "#@..#", "#####"])
    with_edges([[1, 1, 4]]) do
      target = edge(1, 1)
      Loc.instance_variable_set(:@target, target)
      direction = t(:loc_exit_out, :out => t(:loc_out_left))
      PokeAccess::Config.verbosity = :brief
      SpeakCapture.clear
      Loc.announce_route
      assert_equal [direction], SpeakCapture.lines
      assert_equal t(:loc_arrived_exit, :exit => direction), Loc.arrived_line(target)
      PokeAccess::Config.verbosity = :medium
      SpeakCapture.clear
      Loc.announce_route
      assert_equal [t(:loc_route, :steps => direction)], SpeakCapture.lines
    end
  end

  test "on a corner leading off two ways, each map-edge exit's route key says its own way off the map" do
    edge_map(["#.###", "#@..#", "#####"])
    Loc.instance_variable_set(:@conn_edges, 3 => [[1, 1, 8]], 4 => [[1, 1, 4]])
    said = [edge(1, 1), Loc::SurfaceTarget.new(1, 1, "salida a Ruta 4", nil, 4)].map do |e|
      Loc.instance_variable_set(:@target, e)
      SpeakCapture.clear
      Loc.announce_route
      SpeakCapture.lines
    end
    ways = [:loc_out_up, :loc_out_left].map { |k| [t(:loc_route, :steps => t(:loc_exit_out, :out => t(k)))] }
    assert_equal ways, said
  ensure
    Loc.instance_variable_set(:@conn_edges, nil)
  end

  test "on a map-edge exit's own tile its line says which way to step off the map, not that it is right here" do
    edge_map(["#.###", "#@..#", "#####"])
    with_edges([[1, 1, 4]]) do
      with_map_names(3 => "Ruta 3") do
        Loc.instance_variable_set(:@target, edge(1, 1))
        SpeakCapture.clear
        Loc.announce_selected(true)
        line = SpeakCapture.lines[0].to_s
        assert_equal [true, true, false], [line.start_with?("#{t(:loc_exit_to, :map => 'Ruta 3')}, "),
                                           line.end_with?(", #{t(:loc_out_left)}"), line.include?(t(:loc_here))]
      end
    end
  end

  test "lists no map-edge exit to a map no tile of the edge crosses into" do
    with_south_connection([]) do
      assert_equal [], Loc.candidates(:exits).select { |e| Loc.edge?(e) }
    end
  end

  private

  # A text of the mod's.
  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # Runs the block on a 9x4 room under the player, connected along its bottom edge to map 3 (as wide), the engine
  # letting the player step off the map down there only from the columns in open_cols.
  def with_south_connection(open_cols)
    $game_map.load_grid(["#########", "#@......#", "#.......#", "#.......#"])
    here = $game_map.map_id
    h = $game_map.height
    w = $game_map.width
    helper = Module.new
    helper.define_singleton_method(:getMapConnections) { [[here, 0, h, 3, 0, 0]] }
    helper.define_singleton_method(:getMapDims) { |id| id == 3 ? [w, 10] : [0, 0] }
    Object.const_set(:MapFactoryHelper, helper)
    real = $game_map.method(:passable?)
    $game_map.define_singleton_method(:passable?) do |x, y, d, *rest|
      d == 2 && y + 1 >= h ? open_cols.include?(x) : real.call(x, y, d, *rest)
    end
    Loc.instance_variable_set(:@conn_targets, nil)
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    $game_map.singleton_class.send(:remove_method, :passable?) rescue nil
    Object.send(:remove_const, :MapFactoryHelper) if Object.const_defined?(:MapFactoryHelper)
    Loc.instance_variable_set(:@conn_targets, nil)
    Loc.instance_variable_set(:@conn_edges, nil)
    $game_map.clear_grid
  end

  # A player-touch door on (3, 3), event id, transferring to map dest.
  def door(id, dest)
    World.touch(:id => id, :x => 3, :y => 3, :list => [TestCmd.new(201, [0, dest, 1, 1])])
  end

  # A player-touch door on (x, y), event id, transferring to map dest.
  def side_door(id, dest, x, y)
    World.touch(:id => id, :x => x, :y => y, :list => [TestCmd.new(201, [0, dest, 1, 1])])
  end

  # Runs the block with the maps each map's doors lead to as given (map id => map ids), its kept gatehouses forgotten
  # before and after.
  def with_transfers(maps)
    loc = PokeAccess::Locator
    saved = loc.method(:map_transfers)
    loc.define_singleton_method(:map_transfers) { |mid| maps.fetch(mid, []) }
    loc.instance_variable_set(:@gates, nil)
    yield
  ensure
    loc.define_singleton_method(:map_transfers, saved)
    loc.instance_variable_set(:@gates, nil)
  end

  # Someone the engine starts by sight, event id, drawn as NPC 07, who talks and takes the player to map dest.
  def guide(id, dest)
    World.touch(:id => id, :x => 3, :y => 3, :trigger => 2, :sprite => "NPC 07",
                :list => [TestCmd.new(101, ["In?"]), TestCmd.new(201, [0, dest, 1, 1])])
  end

  # An action-button attendant drawn as one, event id, with that name and script line.
  def clerk(id, name, script)
    page = TestPage.new(:trigger => 0, :sprite => "HGSS_008", :list => [TestCmd.new(355, [script])])
    TestGameEvent.new(:id => id, :x => 3, :y => 3, :name => name, :pages => [page])
  end

  # The map-edge exit to Ruta 3 (map 3) on (x, y).
  def edge(x, y)
    Loc::SurfaceTarget.new(x, y, "salida a Ruta 3", nil, 3)
  end

  # Lays rows out, the player on '@', and drops the routes kept.
  def edge_map(rows)
    $game_map.load_grid(rows)
    PokeAccess::Pathfinder.invalidate_cache(true)
  end

  # Runs the block with the edge tiles leading to map 3 given, as the exit targets' build leaves them.
  def with_edges(tiles)
    Loc.instance_variable_set(:@conn_edges, 3 => tiles)
    yield
  ensure
    Loc.instance_variable_set(:@conn_edges, nil)
  end

  # Runs the block with MapInfos naming the maps given (map id => name), and no other.
  def with_infos(names)
    had = Loc.instance_variable_get(:@mapinfos)
    info = Struct.new(:name)
    Loc.instance_variable_set(:@mapinfos, Hash[names.map { |id, name| [id, info.new(name)] }])
    Loc.clear_verdicts
    yield
  ensure
    Loc.instance_variable_set(:@mapinfos, had)
    Loc.clear_verdicts
  end

  # Runs the block with the gen-6 map metadata giving the outdoor maps, the healing spots (map id => [map, x, y]) and
  # the maps whose sign the game shows.
  def with_metadata(outdoor, spots = {}, signed = [])
    meta = lambda do |mid, idx|
      case idx
      when METADATA_OUTDOOR then outdoor.include?(mid) ? true : nil
      when METADATA_SHOW_AREA then signed.include?(mid)
      when METADATA_HEALING_SPOT then spots[mid]
      end
    end
    GameFunctions.with(:pbGetMetadata => meta) { yield }
  end

  # Runs the block with name as what a profile calls every event.
  def with_ruled_name(name)
    own = Loc.method(:ruled_name)
    Loc.define_singleton_method(:ruled_name) { |_ev| name }
    yield
  ensure
    Loc.define_singleton_method(:ruled_name, own)
  end

  # Runs the block with the player's names for maps given (map id => name), their own put back after and the names
  # of maps that had none deleted.
  def with_map_names(names)
    was = names.keys.map { |m| [m, PokeAccess::MapNames.get(m)] }
    names.each { |m, n| PokeAccess::MapNames.set(m, n) }
    yield
  ensure
    was.each { |m, n| n ? PokeAccess::MapNames.set(m, n) : PokeAccess::MapNames.delete(m) }
  end
end
