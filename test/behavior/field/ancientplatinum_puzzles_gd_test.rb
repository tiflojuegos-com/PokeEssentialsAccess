# Ancient Platinum's puzzles (games/ancientplatinum/puzzles/) on the shipped profile, over events shaped like the game's:
# the gyms of stairs, doors, platforms and ice, Team Galactic's headquarters, the Distortion World, the Pokemon Mansion
# and the Old Chateau. Without the puzzle assist the room, its rule and what appears in sight are heard; with it, the
# counts, the hints and the way on. Gamedata pass.
class AncientplatinumPuzzlesGdTest < PokeAccessTest
  MAPS = [123, 157, 163, 183, 210, 211, 212, 245, 248, 249, 256, 257, 258, 259, 260, 261, 262, 263]
  SWITCHES = [5, 6, 8, 9, 10, 91, 92, 121, 135, 159, 160, 161, 162, 167]
  VARS = [101, 102, 105]

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "Veilstone Gym names its statue and tells its rule; the assist lists the stair that leads on from each room" do
    on_map(245, 23, 26)
    put(19, 18, 22, :tile_id => 4987)
    { 2 => [35, 17], 8 => [15, 17], 3 => [3, 17], 4 => [47, 17], 11 => [10, 5], 5 => [40, 4] }.each do |id, (x, y)|
      pad(id, x, y, 245, [x, y + 1])
    end
    assert_equal [t(:ap_veilstone_rule)], frame
    assert_equal [[18, 22, t(:ap_veilstone_statue)]], listed
    refute_includes info_key.to_s, t(:puzzle_right_way_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[35, 17]], right_way
    assert_includes info_key, t(:puzzle_right_way_hint)
    $game_switches[92] = true
    assert_equal [[15, 17]], right_way, "the stair past the statue once it is gone"
    { [5, 24] => [3, 17], [45, 24] => [47, 17], [5, 8] => [10, 5], [45, 8] => [40, 4], [25, 8] => [] }.each do |at, way|
      walk_to(*at)
      assert_equal [way].reject(&:empty?), right_way, "from #{at.inspect}"
    end
    $game_switches[91] = true
    walk_to(5, 8)
    assert_includes info_key, t(:ap_veilstone_twice_hint), "after climbing, the stairs down take two steps"
    $game_switches[91] = false
    walk_to(10, 5)
    assert_includes info_key, t(:puzzle_right_way_again), "left standing on them"
    $game_switches[8] = true
    walk_to(5, 24)
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Canalave Gym lists the door that leads on from each room with the assist, and door 11 sends back to the entrance" do
    on_map(248, 8, 54)
    { 2 => [4, 35, 4, 24], 3 => [17, 35, 17, 23], 4 => [4, 24, 4, 35], 7 => [25, 23, 25, 34], 8 => [47, 23, 47, 34],
      11 => [9, 7, 8, 54], 13 => [24, 48, 39, 34], 15 => [33, 34, 92, 30], 16 => [64, 45, 4, 7] }.each do |id, (x, y, tx, ty)|
      pad(id, x, y, 248, [tx, ty])
    end
    assert_equal [t(:ap_canalave_rule)], frame
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    { [8, 54] => [[17, 35]], [17, 22] => [[25, 23], [47, 23]], [3, 20] => [[4, 24]], [30, 35] => [[33, 34]],
      [20, 50] => [[24, 48]], [70, 45] => [[64, 45]], [7, 5] => [] }.each do |at, way|
      walk_to(*at)
      assert_equal way, right_way, "from #{at.inspect}"
    end
    fire(@events[11])
    assert_equal t(:loc_teleport_back), PokeAccess::Puzzles.sent_back_line([9, 7, 248], [8, 54, 248])
    $game_switches[9] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Pastoria Gym says a platform appearing in sight, and with the assist counts the trainers and leads on" do
    on_map(163, 15, 25)
    assert_equal [t(:ap_pastoria_rule)], frame
    assert_equal [], frame { $game_variables[102] = 1 }
    assert_equal [t(:ap_pastoria_platform_up)], frame { $game_variables[102] = 2 }, "the entrance room's platform"
    walk_to(40, 15)
    frame { $game_variables[102] = 4 }
    assert_equal [], frame { $game_variables[102] = 5 }, "the last platform appears far from Samson"
    walk_to(15, 10)
    frame { $game_variables[102] = 4 }
    assert_equal [t(:ap_pastoria_platform_up)], frame { $game_variables[102] = 5 }, "and in sight of Erick"
    { [23, 17] => [], [23, 16] => [t(:ap_pastoria_platform_up)] }.each do |at, said|
      walk_to(*at)
      frame { $game_variables[102] = 4 }
      assert_equal said, frame { $game_variables[102] = 5 }, "below the platform, from #{at.inspect}"
    end
    refute_includes info_key.to_s, t(:ap_pastoria_hint_wake)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ap_pastoria_hint_wake)
    frame { $game_variables[102] = 2 }
    assert_includes info_key, t(:ap_pastoria_hint_rest)
    assert_includes frame { $game_variables[102] = 3 }, progress(:ap_trainers_beaten, 3, 5)
    assert_includes info_key, t(:ap_pastoria_hint_rest)
    $game_variables[102] = 1
    assert_includes info_key, t(:ap_pastoria_hint_first)
    $game_switches[6] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the Galactic HQ names its doors, tells its panels once, and with the assist leads to the key, Cyrus and Saturn" do
    on_map(258, 10, 22)
    $game_switches[159] = true
    put(1, 23, 18, :tile_id => 990, :list => [TestCmd.new(111, [0, 160, 0]), TestCmd.new(101, ["The Galactic Key opened the door!"], 1),
                                                TestCmd.new(123, ["A", 0], 1), TestCmd.new(412, []), TestCmd.new(0, [])])
    { 3 => [53, 21, 258], 4 => [40, 4, 258], 5 => [37, 8, 258], 6 => [33, 4, 258], 7 => [2, 9, 258], 8 => [19, 14, 259],
      10 => [6, 4, 259], 11 => [11, 4, 257], 12 => [46, 4, 257], 13 => [10, 23, 183], 14 => [30, 23, 183],
      15 => [43, 23, 183] }.each do |id, (x, y, map)|
      pad(id, x, y, map, [5, 5])
    end
    assert_includes frame, t(:ap_hq_rule)
    assert_includes listed, [23, 18, t(:ap_closed_door)]
    assert_empty leave_and_return(258), "the panels are told once"
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_includes listed, [23, 18, t(:ap_hq_locked_door)], "the key's doors told apart with the assist alone"
    assert_equal [[10, 23], [30, 23]], right_way, "to the key, out to the front door"
    assert_includes info_key, t(:ap_hq_key_hint)
    assert_ways({ [20, 5] => [[11, 4]], [3, 6] => [[6, 4]], [35, 6] => [[33, 4]], [48, 6] => [[40, 4]],
                  [45, 20] => [[43, 23]], [51, 16] => [[53, 21]] }, "to the key")
    $game_switches[160] = true
    assert_ways({ [20, 5] => [[11, 4]], [3, 6] => [[2, 9]], [35, 6] => [[37, 8]], [48, 6] => [[46, 4]],
                  [22, 14] => [[19, 14]], [45, 20] => [[43, 23]], [51, 16] => [[53, 21]],
                  [10, 22] => [[19, 14], [23, 18]], [23, 17] => [[19, 14]] }, "to Cyrus, the open door's tiles with the room past it")
    assert_includes info_key, t(:ap_hq_way_hint)
    $game_switches[161] = true
    assert_ways({ [20, 5] => [[11, 4]], [3, 6] => [[2, 9]], [35, 6] => [[37, 8]], [48, 6] => [[46, 4]],
                  [22, 14] => [[19, 14]], [45, 20] => [[43, 23]], [51, 16] => [[53, 21]],
                  [10, 22] => [[19, 14], [23, 18]] }, "to Saturn")
    assert_includes info_key, t(:ap_hq_saturn_hint)
    $game_switches[162] = true
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the Galactic HQ's other floors list, with the assist, the way out of the player's own room alone" do
    on_map(256, 9, 12)
    $game_switches[159] = true
    PokeAccess::Config.puzzle_assist = true
    { 2 => [15, 2, 257], 3 => [9, 13, 183] }.each { |id, (x, y, map)| pad(id, x, y, map, [5, 5]) }
    put(1, 9, 7, :tile_id => 990, :list => [TestCmd.new(0, [])])
    refute_includes frame, t(:ap_hq_rule), "no panels on the front floor"
    assert_includes listed, [9, 7, t(:ap_closed_door)], "the front door is no key's"
    assert_equal [[15, 2]], right_way, "256 to the key"
    $game_switches[160] = true
    assert_equal [[9, 13]], right_way, "256 to Cyrus"
    $game_switches[161] = true
    assert_equal [[9, 13]], right_way, "256 to Saturn"
    on_map(257, 5, 18)
    $game_switches[159] = true
    PokeAccess::Config.puzzle_assist = true
    { 3 => [83, 4, 258], 4 => [3, 17, 256] }.each { |id, (x, y, map)| pad(id, x, y, map, [5, 5]) }
    put(14, 16, 11, :sprite => "Object ball")
    put(1, 15, 9, :tile_id => 990)
    assert_includes listed, [15, 9, t(:ap_hq_locked_door)]
    assert_ways({ [5, 18] => [[83, 4]], [30, 6] => [[16, 11]] }, "257 to the key")
    $game_switches[160] = true
    assert_ways({ [30, 6] => [[3, 17], [15, 9]], [5, 18] => [[3, 17]] }, "257 to Cyrus")
    $game_switches[161] = true
    assert_ways({ [30, 6] => [[3, 17], [15, 9]], [5, 18] => [[3, 17]] }, "257 to Saturn")
    on_map(259, 11, 11)
    $game_switches[159] = true
    PokeAccess::Config.puzzle_assist = true
    { 2 => [53, 11, 259], 4 => [2, 14, 259], 6 => [2, 2, 259], 8 => [2, 22, 259], 9 => [30, 12, 259],
      12 => [51, 2, 260], 13 => [7, 2, 258], 14 => [26, 2, 258], 15 => [12, 11, 258] }.each do |id, (x, y, map)|
      pad(id, x, y, map, [5, 5])
    end
    assert_includes frame, t(:ap_hq_rule)
    assert_ways({ [5, 4] => [[2, 2]], [20, 4] => [[26, 2]], [11, 11] => [] }, "259 to the key")
    $game_switches[160] = true
    assert_ways({ [11, 11] => [[30, 12]], [45, 4] => [[51, 2]], [5, 4] => [[7, 2]], [20, 4] => [[26, 2]],
                  [3, 13] => [[2, 14]], [51, 15] => [[53, 11]], [10, 21] => [[2, 22]] }, "259 to Cyrus")
    $game_switches[161] = true
    assert_ways({ [11, 11] => [[30, 12]], [45, 4] => [[51, 2]], [5, 4] => [[7, 2]], [20, 4] => [[26, 2]],
                  [3, 13] => [[2, 14]], [51, 15] => [[53, 11]], [10, 21] => [[2, 22]] }, "259 to Saturn")
    on_map(260, 49, 3)
    $game_switches[159] = $game_switches[160] = true
    PokeAccess::Config.puzzle_assist = true
    { 2 => [16, 11, 260], 5 => [33, 22, 260], 7 => [53, 10, 260], 8 => [12, 9, 261],
      10 => [15, 2, 259] }.each { |id, (x, y, map)| pad(id, x, y, map, [5, 5]) }
    put(1, 28, 19, :tile_id => 990)
    assert_includes frame, t(:ap_hq_rule)
    assert_includes listed, [28, 19, t(:ap_hq_locked_door)]
    rooms ={ [49, 3] => [[16, 11]], [10, 12] => [[12, 9]], [3, 10] => [[15, 2]], [45, 15] => [[53, 10]],
              [30, 12] => [[15, 2], [28, 19]], [36, 21] => [[33, 22]], [28, 18] => [[15, 2]] }
    assert_ways(rooms, "260 to Cyrus")
    $game_switches[161] = true
    assert_ways(rooms, "260 to Saturn")
    $game_switches[160] = $game_switches[161] = false
    assert_ways({ [3, 10] => [[15, 2]], [49, 3] => [] }, "260 to the key")
    on_map(261, 4, 15)
    $game_switches[159] = $game_switches[160] = true
    PokeAccess::Config.puzzle_assist = true
    { 2 => [23, 4, 262], 3 => [3, 14, 260] }.each { |id, (x, y, map)| pad(id, x, y, map, [5, 5]) }
    put(4, 9, 13, :tile_id => 990)
    put(8, 19, 13, :tile_id => 990, :list => [TestCmd.new(0, [])])
    assert_includes frame, t(:ap_hq_rule)
    assert_includes listed, [9, 13, t(:ap_hq_locked_door)]
    assert_includes listed, [19, 13, t(:ap_closed_door)], "the way back opens after Saturn, not with the key"
    assert_ways({ [4, 15] => [[9, 13]], [15, 6] => [] }, "261 to Cyrus")
    $game_switches[161] = true
    assert_ways({ [4, 15] => [[9, 13], [23, 4]], [15, 6] => [[23, 4]], [9, 12] => [[23, 4]], [0, 0] => [] }, "261 to Saturn")
    assert_includes info_key, t(:ap_hq_saturn_hint), "out of every room, the goal's hint alone"
    on_map(262, 3, 9)
    $game_switches[159] = $game_switches[160] = true
    PokeAccess::Config.puzzle_assist = true
    { 1 => [2, 9, 261], 2 => [38, 1, 263] }.each { |id, (x, y, map)| pad(id, x, y, map, [5, 5]) }
    assert_equal [[2, 9]], right_way, "262 back to Cyrus"
    $game_switches[161] = true
    assert_equal [[38, 1]], right_way, "262 to Saturn"
  end

  test "Veilstone City points at the HQ's front door, then at the warehouse, with the assist alone" do
    on_map(183, 30, 20)
    { 7 => [29, 19, 256], 8 => [41, 12, 258], 9 => [44, 12, 258], 10 => [47, 12, 258] }.each do |id, (x, y, map)|
      pad(id, x, y, map, [9, 12])
    end
    $game_switches[159] = true
    assert_nil PokeAccess::Puzzles.info_line
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[29, 19]], right_way
    $game_switches[160] = true
    assert_equal [[41, 12], [44, 12]], right_way
    $game_switches[161] = true
    assert_equal [[41, 12], [44, 12]], right_way, "and to Saturn"
    $game_switches[159] = $game_switches[160] = $game_switches[161] = false
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line, "nothing before the front door opens"
  end

  test "the Distortion World names its jumps, a pair of touching ones as one, and leads to Cyrus with the assist" do
    on_map(211, 38, 19)
    [[10, 21, 4], [5, 23, 3], [6, 24, 3]].each { |id, x, n| jump(id, x, 20, n) }
    pad(2, 33, 6, 212, [7, 24])
    pad(3, 8, 22, 211, [8, 8])
    assert_equal [t(:ap_dw_rule)], frame
    assert_equal 2, listed.count { |_x, _y, n| n == t(:ap_dw_jump) }
    assert_empty leave_and_return(211)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[8, 22]], right_way, "from the south, the panel that lands in the north"
    walk_to(8, 22)
    assert_includes info_key, t(:puzzle_right_way_again), "come back through it, the player stands on it"
    refute_includes info_key, t(:puzzle_right_way_hint)
    walk_to(8, 8)
    assert_equal [[33, 6]], right_way
    assert_includes info_key, t(:puzzle_right_way_hint)
    on_map(212, 7, 24)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ap_dw_cyrus_hint)
    $game_switches[167] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Snowpoint Gym tells its ice and, with the assist, to pick Candice until her badge" do
    on_map(249, 4, 26)
    assert_equal [t(:ap_ice_rule)], frame
    refute_includes info_key.to_s, t(:ap_snowpoint_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ap_snowpoint_hint)
    $game_switches[10] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the Pokemon Mansion names its shut door as one, and with the assist counts the grunts toward Saturn" do
    on_map(157, 30, 15)
    [[1, 48, 13], [2, 48, 12], [3, 49, 12], [4, 50, 12], [5, 50, 13], [6, 49, 13]].each do |id, x, y|
      put(id, x, y, :tile_id => 3760 + id, :list => [TestCmd.new(0, [])])
    end
    assert_equal [t(:ap_closed_door)], listed.map { |_x, _y, n| n }
    assert_equal [], frame { $game_variables[105] = 1 }, "no count without the assist"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [progress(:ap_mansion_grunts, 2, 3)], frame { $game_variables[105] = 2 }
    assert_includes info_key, t(:ap_mansion_hint)
    frame { $game_variables[105] = 3 }
    assert_equal [[49, 13, t(:ap_open_door)]], listed.map { |x, y, n| [x, y, n] }, "open, by the tile walked through"
    assert_includes info_key, t(:ap_mansion_saturn_hint)
    $game_switches[135] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the Old Chateau says nothing of its own without the assist, and with it counts the trainers and shows Cheryl's tile" do
    on_map(123, 18, 34)
    assert_equal [], frame
    assert_equal [], frame { $game_variables[101] = 1 }
    assert_empty listed
    assert_nil PokeAccess::Puzzles.info_line
    $game_variables[101] = 0
    frame
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ap_chateau_hint_trainers)
    assert_equal [progress(:ap_trainers_beaten, 1, 2)], frame { $game_variables[101] = 1 }
    $game_variables[101] = 2
    assert_includes listed, [18, 26, t(:ap_chateau_spot)]
    assert_includes info_key, t(:ap_chateau_hint_cheryl)
    $game_switches[121] = true
    refute_includes listed, [18, 26, t(:ap_chateau_spot)]
    assert_nil PokeAccess::Puzzles.info_line
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # A count's line as said when it grows.
  def progress(label, n, of); t(:puzzle_progress, :label => t(label), :n => n, :of => of); end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("ancientplatinum")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on map at (x, y) with nothing placed, every flag of these puzzles off and the assist off.
  def on_map(map, x, y)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    SWITCHES.each { |i| $game_switches[i] = false }
    VARS.each { |i| $game_variables[i] = 0 }
    $game_self_switches = {}
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    @events = {}
    PokeAccess::Puzzles.instance_variable_set(:@told, {})
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Moves the player to (x, y).
  def walk_to(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  # An event on the map with the trigger, tile and commands of opts.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => opts.fetch(:tile_id, 0), :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A touch event that only transfers to the tile to of a map, as the stairs, doors and panels.
  def pad(id, x, y, map, to)
    put(id, x, y, :trigger => 1, :list => [TestCmd.new(201, [0, map, to[0], to[1], 0, 0]), TestCmd.new(0, [])])
  end

  # A jump of the Distortion World: facing left or right, the player jumps n tiles that way.
  def jump(id, x, y, n)
    hop = lambda { |dx| TestCmd.new(209, [-1, TestMoveRoute.new([TestMoveCmd.new(14, [dx, 0])])], 1) }
    list = [TestCmd.new(111, [6, -1, 4]), hop.call(-n), TestCmd.new(412, []),
            TestCmd.new(111, [6, -1, 6]), hop.call(n), TestCmd.new(412, []), TestCmd.new(0, [])]
    put(id, x, y, :trigger => 1, :list => list)
  end

  # What the player's use of an event does, as the interpreter's setup tells it.
  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # Leaves for another map and comes back to map: what was said on arriving again.
  def leave_and_return(map)
    $game_map.map_id = 1
    PokeAccess::Caches.reset_all
    frame
    $game_map.map_id = map
    PokeAccess::Caches.reset_all
    frame
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    frame
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end

  # Walks the player to each tile of ways and checks the right way listed from there.
  def assert_ways(ways, what)
    ways.each do |at, want|
      walk_to(*at)
      assert_equal want, right_way, "#{what}, from #{at.inspect}"
    end
  end

  # The tiles the puzzles category lists as the right way, sorted.
  def right_way
    listed.select { |_x, _y, n| n == t(:puzzle_right_way) }.map { |x, y, _n| [x, y] }
  end
end
