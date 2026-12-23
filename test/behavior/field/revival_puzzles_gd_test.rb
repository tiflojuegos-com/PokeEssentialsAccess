# Pokemon Revival's puzzles on the shipped profile: the obstacles each character clears, Castillo Avalon's torches and
# disguises, Base Ranger 01's type tests, Tunia's hacking levels, the Palacio del Gran Sol's fountains and the Black
# Rose Tower's poster, the elders' bookshelf and the Tauros circuit, each as heard with the puzzle assist and without it.

revival_obstacles_path = File.join(Harness::ROOT, "games", "revival", "character_obstacles.rb")
eval(Harness.source(revival_obstacles_path)[/^module PokeAccess\r?\n.*?^end\r?\n/m], TOPLEVEL_BINDING,
     revival_obstacles_path)

class RevivalPuzzlesGdTest < PokeAccessTest
  # The game's character constants the obstacles read, as the profile's constants set them.
  CHARACTERS = { :CHARACTER_NAMES => %w[Cira Vezo Milenka Rufio Tunia Gawain],
                 :CHARACTER_SWITCHES => [104, 109, 106, 108, 105, 107] }

  def setup
    super
    @consts = {}
    CHARACTERS.each do |c, value|
      @consts[c] = Object.send(:remove_const, c) if Object.const_defined?(c)
      Object.const_set(c, value)
    end
    @self_switches = $game_self_switches
    $game_self_switches = {}
  end

  def teardown
    CHARACTERS.each_key do |c|
      Object.send(:remove_const, c) if Object.const_defined?(c)
      Object.const_set(c, @consts[c]) if @consts.key?(c)
    end
    $game_self_switches = @self_switches
    super
  end

  test "names a character's obstacle by what it is and who clears it, until it is cleared" do
    $game_map.map_id = 54
    pages = obstacle_pages(106, "Object rock")
    rock = TestGameEvent.new(:id => 4, :x => 14, :y => 17, :pages => pages, :active_page => pages[0])
    assert_equal t(:rv_obstacle_rock, :who => "Milenka"), PokeAccess::RevivalObstacles.name_uncached(rock)
    cleared = TestGameEvent.new(:id => 4, :x => 14, :y => 17, :pages => pages, :active_page => pages[2])
    assert_nil PokeAccess::RevivalObstacles.name_uncached(cleared)
    person = TestGameEvent.new(:id => 5, :pages => [TestPage.new(:sprite => "npc")])
    assert_nil PokeAccess::RevivalObstacles.name_uncached(person)
  end

  test "lists Avalon's lit torches and counts those put out as each goes out" do
    on_map(203)
    { 24 => [68, 14], 55 => [30, 16], 23 => [10, 47] }.each { |id, (x, y)| place(id, x, y, "antorcha") }
    tick
    assert_equal [t(:rv_avalon_torch_lit)] * 3, names
    $game_switches[277] = true
    assert_equal [[t(:puzzle_progress, :label => t(:rv_avalon_torches_out), :n => 1, :of => 3), false]], tick
    assert_equal [t(:rv_avalon_torch_lit)] * 2, names
  end

  test "names Avalon's statues, carpets and the ways each disguise opens, a crack only until Zubat's is on" do
    on_map(203)
    { 2 => [18, 38], 3 => [30, 40], 4 => [19, 24], 11 => [35, 23], 15 => [33, 29] }.each { |id, (x, y)| place(id, x, y, "") }
    statue = t(:rv_disguise_pedestal, :pokemon => species(:ZUBAT))
    seen = [t(:rv_avalon_carpet), t(:rv_avalon_crack), t(:rv_avalon_gate), t(:rv_avalon_hole)]
    assert_equal [statue].concat(seen).sort, (names & [statue].concat(seen)).sort
    $game_switches[247] = true
    World.next_frame
    refute_includes names, t(:rv_avalon_crack)
    assert_includes names, t(:rv_avalon_gate)
  end

  test "says the disguise Avalon's statues put on and when a carpet takes it off" do
    on_map(203)
    tick
    $game_switches[247] = true
    assert_equal [[t(:rv_disguise, :pokemon => species(:ZUBAT)), false]], tick
    $game_switches[247] = false
    $game_switches[249] = true
    assert_equal [[t(:rv_disguise, :pokemon => species(:GASTLY)), false]], tick
    $game_switches[249] = false
    assert_equal [[t(:rv_disguise_none), false]], tick
  end

  # Each step of the way through the castle from its entrance, as played over the game's own maps: the tile stood on, the
  # disguise worn, the torches out and the event to go to next.
  AVALON_WAY = {
    203 => [[12, 23, nil, 0, 5], [20, 16, 247, 0, 6], [19, 33, 248, 0, 18], [33, 30, 248, 0, 10], [36, 32, 249, 0, 55],
            [31, 16, 249, 1, 21], [57, 24, 249, 1, 24], [67, 14, 249, 2, 19], [43, 27, 249, 2, 37], [39, 49, 247, 2, 43],
            [23, 44, 249, 2, 23], [10, 46, 249, 3, 38], [28, 46, 247, 3, 14], [36, 44, 249, 3, 41]],
    204 => [[69, 48, nil, 0, 13], [69, 36, 247, 0, 9], [51, 37, 249, 0, 57], [72, 22, nil, 1, 37], [8, 26, 248, 1, 35],
            [7, 53, 248, 1, 55], [13, 55, 248, 2, 36], [6, 26, 248, 2, 39], [14, 16, 247, 2, 56], [13, 10, 247, 3, 58]]
  }
  # The torches in the order that way puts them out.
  AVALON_TORCHES = { 203 => [278, 277, 279], 204 => [282, 280, 281] }

  test "tells the next step from each point of the way through Avalon, up to the way up" do
    AVALON_WAY.each do |map, way|
      on_map(map)
      told = way.map do |x, y, worn, out, _id|
        at_avalon(map, x, y, worn, out)
        PokeAccess::RevivalAvalonSteps.event_id
      end
      assert_equal way.map(&:last), told, "Map#{map}"
    end
  end

  test "a carpet between two of Avalon's rooms tells the nearest step of the two, and none once the castle is done" do
    on_map(203)
    place(9, 34, 32, "")
    at_avalon(203, 34, 32, nil, 0)
    assert_equal 10, PokeAccess::RevivalAvalonSteps.event_id
    on_map(204)
    place(21, 61, 37, "")
    at_avalon(204, 61, 37, nil, 0)
    assert_equal 9, PokeAccess::RevivalAvalonSteps.event_id, "though the great hall's box holds this carpet too"
    visited([217]) { assert_nil PokeAccess::RevivalAvalonSteps.event_id }
  end

  test "with the assist alone Avalon lists its next step and says it on the info key, until the castle is done" do
    on_map(203)
    place(5, 21, 16, "")
    at_avalon(203, 12, 23, nil, 0)
    step = t(:rv_avalon_next, :what => t(:rv_disguise_pedestal, :pokemon => species(:ZUBAT)))
    refute_includes names, step
    refute_includes info_key, step
    PokeAccess::Config.puzzle_assist = true
    assert_includes names, step
    assert_includes info_key, step
    assert_operator info_key.index(step), :<, info_key.index(t(:rv_avalon_torches_hint)), "the step before the rules"
    $game_variables[123] = 6
    visited([217]) do
      World.next_frame
      assert_nil PokeAccess::Puzzles.info_line
      $game_switches[249] = true
      assert_includes PokeAccess::Puzzles.info_line, t(:rv_disguise, :pokemon => species(:GASTLY))
    end
  end

  test "names Base Ranger's icon and tiles by type, and with the assist lists only the right tile and its answer" do
    on_map(47)
    place(2, 14, 14, "botontipo1")
    place(11, 11, 15, "")
    place(10, 11, 19, "")
    tick
    icon = t(:rv_ranger_icon, :type => type(:NORMAL))
    right = t(:rv_ranger_tile, :type => type(:FIGHTING))
    assert_equal [icon, right, t(:rv_ranger_tile, :type => type(:DRAGON))], names
    PokeAccess::Config.puzzle_assist = true
    assert_equal [icon, right], names
    assert_includes info_key, t(:rv_ranger_answer, :type => type(:NORMAL), :right => type(:FIGHTING))
    $game_switches[155] = true
    assert_equal [], names
  end

  test "Base Ranger's hint ends with the test its door asks for, the others passed or not" do
    on_map(47)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:rv_ranger_answer, :type => type(:NORMAL), :right => type(:FIGHTING)), PokeAccess::Puzzles.info_line
    $game_switches[158] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "lists the breach of a hacking level and tells its rule on the first arrival only" do
    on_map(158)
    place(1, 14, 8, "")
    assert_equal [t(:rv_hack_breach)], names
    spec = PokeAccess::World::Mechanics.instance.spec
    assert_equal :rv_hack_rule, spec[:arrival_hint]
    assert spec[:arrival_once]
  end

  test "counts the hacked terminals of the Viejo Roble with the assist alone" do
    on_map(140)
    $game_variables[114] = 2
    refute_includes info_key.to_s, t(:rv_hack_terminals)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:puzzle_progress, :label => t(:rv_hack_terminals), :n => 2, :of => 5)
  end

  test "lists the palace's fountains until the player has looked into each" do
    on_map(134)
    { 35 => [29, 34], 36 => [17, 14], 37 => [41, 14] }.each { |id, (x, y)| place(id, x, y, "") }
    assert_equal [t(:rv_palace_fountain)] * 3, names
    $game_self_switches[[134, 36, "A"]] = true
    assert_equal [t(:rv_palace_fountain)] * 2, names
  end

  test "the palace's hints tell the fountains, then the chest they bring, and end with the door it opens" do
    on_map(134)
    assert_nil PokeAccess::Puzzles.info_line
    PokeAccess::Config.puzzle_assist = true
    $game_variables[116] = 3
    told = [0, 2, 3].map { |looks| $game_variables[117] = looks; PokeAccess::Puzzles.info_line }
    assert_equal [t(:rv_palace_hint_ground), t(:rv_palace_hint_ground), t(:rv_palace_hint_chest)], told
    $game_variables[116] = 4
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the palace's first floor tells its chest until it is open" do
    on_map(149)
    PokeAccess::Config.puzzle_assist = true
    told = [4, 6].map { |doors| $game_variables[116] = doors; PokeAccess::Puzzles.info_line }
    assert_equal [t(:rv_palace_hint_first), nil], told
  end

  test "the palace's upper hint tells the two fountains, then the chest to walk up to, until its scene" do
    on_map(155)
    PokeAccess::Config.puzzle_assist = true
    told = [3, 4, 5, 6].map { |looks| $game_variables[117] = looks; PokeAccess::Puzzles.info_line }
    assert_equal [t(:rv_palace_hint_top), t(:rv_palace_hint_top), t(:rv_palace_hint_near), nil], told
  end

  test "lists the dungeon's poster until it is off the wall, and then the hole it hid" do
    on_map(242)
    { 17 => [21, 6], 18 => [22, 6], 19 => [22, 5], 20 => [21, 5], 21 => [22, 7], 22 => [21, 7] }.each do |id, (x, y)|
      place(id, x, y, "")
    end
    assert_equal [t(:rv_dungeon_poster)], names
    $game_switches[295] = true
    assert_equal [t(:rv_dungeon_hole)], names
  end

  test "names the elders' bookshelf and loose sheets, counts these and with the assist says what they are for" do
    on_map(225)
    { 1 => [37, 17], 5 => [36, 17], 6 => [38, 17], 41 => [18, 8], 44 => [7, 8] }.each { |id, (x, y)| place(id, x, y, "x") }
    assert_equal [t(:loc_sign_shelf), t(:rv_thing_paper), t(:rv_thing_paper)], names.sort
    $game_variables[127] = 1
    assert_includes info_key, t(:puzzle_progress, :label => t(:rv_library_sheets), :n => 1, :of => 4)
    refute_includes info_key, t(:rv_library_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:rv_library_hint)
    $game_variables[127] = 4
    assert_includes info_key, t(:rv_library_hint_back)
    $game_switches[265] = true
    refute_includes names, t(:loc_sign_shelf)
  end

  test "a Tauros's touch says why the player is back at the ranch, and leaving with the TM does not" do
    on_map(69)
    back = lambda { PokeAccess::Puzzles.sent_back_line([21, 21, 70], [30, 26, 69], :map) }
    assert_equal t(:rv_tauros_caught), back.call
    $game_switches[134] = true
    assert_nil back.call
  end

  test "lists the circuit's waiting spots with the assist alone, and tells its rule once" do
    on_map(70)
    assert_equal [], names
    assert_equal :rv_tauros_rule, PokeAccess::World::Mechanics.instance.spec[:arrival_hint]
    PokeAccess::Config.puzzle_assist = true
    World.next_frame
    assert_equal t(:rv_hack_wait_spot, :n => 1), names.sort.first
    assert_equal 8, names.length
  end

  test "the circuit's cue hint leaves the info key once the TM is taken" do
    on_map(70)
    PokeAccess::Config.puzzle_assist = true
    assert_includes PokeAccess::Puzzles.info_line, t(:rv_tauros_walk)
    $game_switches[134] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  private

  # The spoken text of an i18n key.
  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end

  # A species' and a type's name as the data provider gives them.
  def species(id); PokeAccess::Data.species_name(id); end
  def type(id); PokeAccess::Data.type_name(id); end

  # An obstacle's three pages: what it says to anyone, the choice for the character of switch sw, cleared.
  def obstacle_pages(sw, sprite)
    [TestPage.new(:sprite => sprite, :list => [TestCmd.new(101, ["..."])]),
     TestPage.new(:sprite => sprite, :condition => { :switch1_valid => true, :switch1_id => sw },
                  :list => [TestCmd.new(102, [["Sí", "No"], 2])]),
     TestPage.new(:sprite => sprite, :through => true, :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
  end

  # Puts the player on a tile of Avalon with a disguise on and the first out torches of AVALON_TORCHES put out.
  def at_avalon(map, x, y, worn, out)
    $game_player.x = x
    $game_player.y = y
    [247, 248, 249].each { |sw| $game_switches[sw] = sw == worn }
    AVALON_TORCHES[map].each_with_index { |sw, i| $game_switches[sw] = i < out }
    $game_variables[123] = out + (map == 204 ? 3 : 0)
    World.next_frame
  end

  # Runs the block with these maps alone visited.
  def visited(maps)
    was = $PokemonGlobal
    $PokemonGlobal = Struct.new(:visitedMaps).new(Hash[maps.map { |m| [m, true] }])
    yield
  ensure
    $PokemonGlobal = was
  end

  # Declares the shipped puzzles and puts the player on map with every flag off.
  def on_map(map)
    Harness.load_puzzles("revival")
    PokeAccess::Config.puzzle_assist = false
    $game_map.map_id = map
    [114, 116, 117, 123, 124, 127].each { |v| $game_variables[v] = 0 }
    (154..158).to_a.concat((247..249).to_a).concat((277..282).to_a).push(134, 265, 295).each { |s| $game_switches[s] = false }
    World.next_frame
  end

  # An action event at (x, y) drawn with sprite, placed on the map.
  def place(id, x, y, sprite)
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(122, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
    World.next_frame
  end

  # The names the puzzles category lists now.
  def names
    PokeAccess::Puzzles.category_targets.map(&:name)
  end

  # One frame of the puzzle: what it said.
  def tick
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.log.dup
  end

  # What the info key says on the map now.
  def info_key
    PokeAccess::Info.map_text
  end
end
