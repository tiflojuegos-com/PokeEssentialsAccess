# The hints of Africanvs' puzzles followed to the letter: each step the assist gives is done over the map as it is drawn, with
# what the events do, from every state a player can be in, mistakes and coming back by the door included, and it has to
# end at the goal.
class AfricanvsHintsTest < PokeAccessTest
  include TileWorldHelpers

  STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

  # Tarraco (map 112) with every pier away: each tile by the lever of its island, 6 the entrance's.
  ISLES = ["",
           "",
           "",
           "............3333333..33333333...444444..111111",
           "...22..22...3333333..33333333...444444..1111111",
           "...222222...33.............33......44....11..11",
           "...222222...33.......33333333......44.....1..11",
           "....22222...33........333.333......44.....11111",
           ".....222....33.....333..33333......44.....11111",
           ".....22.....33....33333....33......44",
           ".....22.....33333333..3333333......44",
           ".....22.....33333333..3333333......44",
           ".....22.....33....333333..........444",
           ".....22.....33.....33333...........444",
           ".....22.....33......33...........444444",
           ".....22.....33......33333333...4444..44",
           ".....22.....33......33333333...4444..44",
           ".....22.....33...................444444",
           ".....22.....33...................4444",
           ".....222...333333333333333",
           ".....222...333333333333333",
           ".....22............................66",
           ".....22............................66",
           ".....22............................66",
           ".....22..............55555.........66",
           ".....22.............555555...6666..666666666666",
           ".....22.........555555..55...6666..666666666666",
           ".....22.........555555..55...66..............66",
           ".....22.........55..555555...66..............66",
           ".....22.........55....555....66..............66",
           ".....22.........55....55.....66..............66",
           "................55....5555...6666666666......66",
           "......................5555...6666666666......66",
           ".....................................66......66",
           ".....6666666666666...................66......66",
           ".....6666666666666...................666.....66",
           ".....66.........66.................666666....66",
           ".....66.666.666.66.......666666666666..66....66",
           ".....66.6666666.66.......666666666666..66....66",
           ".....66..666666.66.......66........666666....66",
           ".....66...66.66.66.......66.66666666666......66",
           ".....66...66666.66666666666.6666666..66......66",
           ".....66...66666.66666666666.66666666.66......66",
           "...66666..666666...........666666.66.66......66",
           "...666666.6666.666666666666666666666.66......66",
           "...666666.6666666666.666666666666666.6666666666",
           ".....66.6..66666666666666666.6666666.6666666666",
           ".....66"]
  ISLE_TILES = (1..6).inject({}) do |h, n|
    h[n] = ISLES.each_with_index.map { |r, y| (0...r.length).select { |x| r[x, 1] == n.to_s }.map { |x| [x, y] } }.flatten(1)
    h
  end

  # What each lever leaves on and the islands its piers join.
  PIERS = { 6 => [[205], [[6, 5]]], 5 => [[204], [[6, 5, 4], [3, 2]]], 4 => [[206], [[4, 3]]], 3 => [[207], [[5, 4, 3, 1]]],
            1 => [[206, 208], [[6, 2, 1], [4, 3]]], 2 => [[204, 205, 206, 207, 208], [[6, 5, 4, 3, 2, 1]]] }

  # Cirta (map 307): the ground, and each ledge the rides join by its letter.
  CIRTA = ["",
           "",
           "",
           "",
           "",
           "",
           "#################............",
           "#################............",
           "############eee##ddd#######jj",
           "############eee##ddd#######jj",
           "#cc######g##########.......",
           "##ccc###gg##########.......",
           "#cc##...####...............",
           "#####...##...................",
           "#####...##...................",
           "#............................",
           "#............................",
           "#............................",
           "#............................",
           "#........w#w.......xx........",
           "#........www.......xx........",
           "#........www.......xx........",
           "#........###.......##........",
           "#bb#.....###.......##........",
           "##b.......##.......##........",
           "#bb#.......................#l###....#.....#....",
           "###........................ll###...............",
           "###........................ll###...............",
           "#................ffff......ll###...............",
           "#................ffff......ll###...............",
           "#................ff#f#..########...............",
           "#########...##########################...",
           "#########...##########################...",
           "#########...##########################...",
           "#########...##########################...",
           "##########..##########################...",
           "#########...##########.#..#.##########..",
           "#########...##########......##########...",
           "#########...########..........########...",
           "#########...#............................",
           "#########................................",
           "#########............................#...",
           "################..................",
           "##################..##......##..",
           "##################..##.#..#.##.",
           "########################.."]
  # Each stop as its event has it: its tile, then per page [switch or nil, the way to face, the Mudsdale, the player's jump,
  # the ride, the jump off].
  RIDES = {
    1 => [[13, 9], [381, 2, 18, [0, 3], ">vvvvvvvvvvvvvvvvvv<<^", [-1, 0]]],
    2 => [[18, 9], [379, 2, 18, [0, 3], ">vv<vvvvvv", [1, 0]]],
    3 => [[19, 9], [nil, 6, 33, [1, 1], ">>>>>>v", [1, -2]]],
    4 => [[27, 9], [nil, 4, 33, [-1, 2], "v<<<<<<^^", [-1, -2]], [380, 4, 33, [-1, 2], "vvvvvvvvvvvvvvvvv", [1, 0]]],
    5 => [[8, 11], [379, 4, 11, [-1, 2], "vvvvvvvvvvvvvvv>v", [1, 0]]],
    6 => [[2, 12], [nil, 2, 17, [0, 3], ">vvvv>>>>>v", [1, 0]]],
    7 => [[9, 20], [nil, 4, 17, [-1, 0], "v<<<<<v<", [0, 1]], [378, 4, 17, [-1, 0], "v<<<<<<<^^^^^^>", [0, -3]]],
    8 => [[11, 20], [nil, 6, 18, [1, 0], "^>>>>>>v", [1, 0]], [379, 6, 18, [1, 0], "^>>>>^^^^^^^>>", [0, -3]], [381, 6, 18, [1, 0], "^^^^^^^^>", [0, -3]]],
    9 => [[19, 20], [nil, 4, 18, [-1, 0], "v<<<<<<^", [-1, 0]], [377, 4, 18, [-1, 0], "vvvvv>vv<", [0, 1]]],
    10 => [[2, 23], [nil, 8, 17, [0, -1], "<^^^>>>>>>>v", [1, 0]]],
    11 => [[2, 25], [nil, 2, 11, [0, 3], ">>>>>>v", [1, 0]]],
    12 => [[18, 28], [377, 8, 18, [0, -1], "<<^^^^^^^>>", [1, 0]]],
    13 => [[27, 28], [380, 4, 33, [-1, 0], "v<<^^^^^^^^^^^^^^^^^<<<<^^", [-1, -1]]],
    14 => [[9, 29], [nil, 4, 11, [-1, 0], "v<<<<<<<^^>", [0, -3]], [379, 4, 11, [-1, 0], "v<<<^^^^^^^^^^^^^^^^^^>>v", [1, -2]]]
  }
  PLATES = { 377 => [20, 21], 378 => [20, 30], 379 => [1, 10], 380 => [28, 8], 381 => [28, 29] }
  HOME = { 11 => [8, 29], 17 => [2, 22], 18 => [12, 20], 33 => [20, 10] }

  # The harbour of Carthage where its box can go, from (4, 18), and the store of the five boxes.
  HARBOUR = ["..........#####",
             ".#......#######",
             "##..#..########",
             "##..#.#########",
             "##.######.#####",
             "##...#.#..#####",
             "##.#.....######",
             "##..#.....#####",
             "###...#.#######",
             "##......#######",
             "##..#.#.#######",
             "###.#...#.#####",
             "##..##....#####",
             "##....#...#####",
             "###.....#..####",
             "####.#.########",
             "##......#######",
             "##..##..#######",
             "###...#.#######",
             "##......#######",
             "##.#....#######",
             "##..#.#########",
             "####.......#.##",
             "###...#..#....#",
             "#####..#....#.#",
             "######...#....#",
             "###############"]
  STORE = ["####################",
           "####################",
           "####################",
           "####################",
           "####################",
           "###..#..#..#..#..###",
           "##................##",
           "##...............###",
           "##................##",
           "##................##",
           "###.#..##..#..#.####",
           "##......#..#......##",
           "###.....#..#.....###",
           "#########..#########",
           "####################"]

  test "Tarraco: from any tile and any piers, lever after lever is within reach and the last word is the leader's" do
    on_map(112)
    { 110 => [40, 35], 112 => [20, 24], 113 => [38, 13], 115 => [18, 8], 117 => [46, 3], 120 => [8, 8] }.each { |id, (x, y)| place(id, x, y) }
    ends = Hash.new { |h, k| h[k] = tarraco_step(k[0], k[1], ISLE_TILES[k[0]][0]) }
    states = PIERS.values.map { |on, _j| on }.push([])
    ISLE_TILES.each do |isle, tiles|
      states.each do |on|
        tiles.each_with_index do |tile, i|
          next unless on.empty? || i % 9 == 0
          now = tarraco_step(isle, on, tile)
          8.times { now = ends[now] unless now == :leader }
          assert_equal :leader, now, "from #{tile.inspect} with #{on.inspect}"
        end
      end
    end
  end

  test "Gades: the number the hint gives is the one the entry takes, and once taken it is said no more" do
    on_map(270)
    place(24, 23, 13, [TestCmd.new(103, [22, 4]), TestCmd.new(111, [1, 22, 0, 1509, 0])])
    assert_includes info_key, t(:af_gades_code_hint)
    assert_equal $game_map.events[24].instance_variable_get(:@list)[1].parameters[3], t(:af_gades_code_hint)[/\d+/].to_i
    $game_self_switches[[270, 24, "A"]] = true
    refute_includes info_key, t(:af_gades_code_hint)
  end

  test "Siga: whatever was poured before, the hint leads to both patches of thorns, by a palm said to have sap" do
    on_map(7)
    (2..18).each { |id| place(id, id, id < 7 || [14, 16, 17, 18].include?(id) ? 20 : 33) }
    start = { :vats => [], :sap => 0, :potion => 0, :gone => 0, :used => [] }
    states = reachable(start) { |s| siga_moves(s).map { |m| siga_do(s, m) }.compact }
    assert_operator states.length, :>, 40
    states.each do |state|
      s = state
      12.times { s = siga_follow(s) if s[:gone] < 2 }
      assert_equal 2, s[:gone], "from #{state.inspect}"
    end
  end

  test "Siracusa: with any ingots, on either side of the east door, the hint opens both doors and spoils no key" do
    on_map(214)
    states = [[:south, 0], [:south, 1], [:north, 1]].map do |side, open|
      [0, 1, 2, 3].map { |g| [0, 1, 2].map { |s| [0, 1, 2].map { |c| [side, open, g, s, c] } } }.flatten(2)
    end.flatten(1)
    states.each do |state|
      s = state
      12.times { s = forge_follow(s) if s[1] < 2 }
      assert_equal 2, s[1], "from #{state.inspect}"
    end
  end

  test "the tavern: with any berries or drink in hand and whoever is served, the hint serves all three" do
    on_map(59)
    $game_switches[294] = true
    served = [[], [36], [38], [39], [36, 38], [36, 39], [38, 39]]
    [0, 1, 2].product([0, 1, 2, 4, 5], [0, 1, 3, 4], [nil, 295, 296], served).each do |tamate, aranja, peragu, drink, done|
      next if drink && tamate + aranja + peragu == 0
      s = { :berries => { 101 => tamate, 102 => aranja, 103 => peragu }, :drink => drink, :done => done }
      16.times { s = tavern_follow(s) if s[:done].length < 3 }
      assert_equal [36, 38, 39], s[:done].sort, "from #{[tamate, aranja, peragu, drink, done].inspect}"
    end
  end

  test "Cirta: from the door with any plates on and from wherever its rides lead, the steps said reach the sword, each on a Mudsdale that is there" do
    on_map(307)
    cirta_events
    doors = (0..31).map { |m| [PLATES.keys.each_with_index.select { |_s, b| m[b] == 1 }.map { |s, _b| s }, HOME, [24, 44]] }
    states = reachable(doors) { |s| cirta_moves(s) }
    assert_operator states.length, :>, 800
    after = {}
    states.each { |s| after[cirta_key(s)] ||= cirta_follow(s) }
    after.each_key do |key|
      now = key
      40.times { now = after[now] == :sword ? :sword : cirta_key(after[now]) unless now == :sword }
      assert_equal :sword, now, "from #{key.inspect}"
    end
  end

  test "Cirta: a ride another Mudsdale cuts is not among the steps, and both it and one with no Mudsdale are warned of on the stop, with the assist alone" do
    on_map(307)
    cirta_events
    cirta_set([[377, 378, 379, 380], HOME.dup.merge!(17 => [26, 14], 18 => [18, 12], 33 => [26, 11]), [28, 9]])
    off = t(:af_cirta_plate_off, :plate => t(:af_plate_cyan))
    assert_includes info_key, t(:af_cirta_steps, :steps => off)
    assert_includes names, t(:af_stop_cut, :n => 4)
    stepping(28, 9)
    assert_equal [t(:af_cirta_risky)], stepping(27, 9)
    assert_empty stepping(28, 9)
    cirta_set([[379], HOME.dup.merge!(18 => [18, 20]), [10, 20]])
    stepping(10, 20)
    assert_equal [t(:af_cirta_risky)], stepping(11, 20)
    assert_empty stepping(9, 29), "its Mudsdale is there"
    cirta_set([[], HOME.dup.merge!(18 => [13, 12]), [13, 8]])
    stepping(13, 8)
    assert_empty stepping(13, 9), "with the plate off the stop does nothing"
    PokeAccess::Config.puzzle_assist = false
    cirta_set([[379], HOME.dup.merge!(18 => [18, 20]), [10, 20]])
    stepping(10, 20)
    assert_empty stepping(11, 20)
  end

  test "Cirta: with no safe ride left and no way to the door, the hint is a save from before" do
    on_map(307)
    cirta_events
    cirta_set([[377, 378, 379], HOME.dup.merge!(18 => [18, 19], 33 => [26, 11]), [27, 9]])
    assert_includes info_key, t(:af_cirta_stuck)
    cirta_set([[379], HOME.dup.merge!(18 => [18, 19]), [24, 44]])
    refute_includes info_key, t(:af_cirta_stuck)
  end

  test "Cirta: a stop with no Mudsdale says so, one astray is sent home by the door, and with the sword the hint is the way back" do
    on_map(307)
    cirta_events
    cirta_set([[], HOME, [24, 44]])
    assert_includes names, t(:af_stop, :n => 14)
    assert_includes names, t(:af_stop_empty, :n => 11)
    cirta_set([[379, 381], HOME.dup.merge!(18 => [12, 29]), [24, 44]])
    assert_includes info_key, t(:af_cirta_steps, :steps => t(:af_cirta_leave))
    cirta_set([[379, 381], HOME.dup.merge!(18 => [13, 12]), [13, 9]])
    assert_includes info_key, t(:af_cirta_steps, :steps => t(:af_cirta_sword))
    $game_switches[383] = true
    assert_includes info_key, t(:af_cirta_steps, :steps => t(:af_cirta_ride, :n => 1, :dir => t(:dir_s)))
    $game_player.x, $game_player.y = 24, 44
    refute_includes info_key, t(:af_cirta_steps, :steps => "")
  end

  test "the harbour's box: the route to the goal listed takes it to its door, and once spoilt there is no route" do
    on_map(59)
    drawn(("#" * 40 + "\n") * 18 + HARBOUR.map { |r| "#####{r}\n" }.join, 13, 22) do
      crate(1, 16, 41)
      assert_includes info_key, t(:af_box_hint, :goal => t(:af_box_next))
      assert_equal [13, 29], carried(1, 60) { [$game_map.events[1].x, $game_map.events[1].y] == [13, 29] }
      { [9, 38] => [13, 22], [12, 42] => [10, 41], [7, 35] => [13, 22] }.each do |box, man|
        crate(1, *box)
        $game_player.x, $game_player.y = man
        assert_equal [13, 29], carried(1, 60) { [$game_map.events[1].x, $game_map.events[1].y] == [13, 29] }, "from #{box.inspect}"
      end
      [[17, 41], [9, 42], [11, 32]].each do |box|
        crate(1, *box)
        assert_equal :none, PokeAccess::Puzzles.carry_plan(box_goal).kind, "at #{box.inspect}"
      end
    end
  end

  test "the five boxes: the routes to the goals listed, one after another, put them in order, and one spoilt has no route" do
    on_map(259)
    drawn(STORE.join("\n"), 9, 12) do
      { 2 => [3, 10], 3 => [12, 10], 4 => [6, 10], 5 => [9, 10], 6 => [15, 10] }.each { |id, (x, y)| crate(id, x, y) }
      goals = { 5 => 3, 2 => 6, 6 => 9, 4 => 12, 3 => 15 }
      assert_includes info_key, t(:af_boxes_hint, :goal => t(:af_box_next))
      goals.each { |id, x| assert_equal [x, 5], carried(id, 30) { [$game_map.events[id].x, $game_map.events[id].y] == [x, 5] } }
      crate(5, 7, 5)
      assert_equal :none, PokeAccess::Puzzles.carry_plan(box_goal).kind
    end
  end

  private

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
  def info_key; PokeAccess::Info.map_text.to_s; end
  def names; PokeAccess::Puzzles.category_targets.map { |tg| PokeAccess::Locator.target_name(tg) }; end

  def on_map(map)
    Harness.load_puzzles("africanus")
    PokeAccess::Config.puzzle_assist = true
    World.clear_events
    $game_self_switches = {}
    ((204..208).to_a + (211..212).to_a + (233..238).to_a + (292..298).to_a + (377..383).to_a + [118, 187]).each { |s| $game_switches[s] = false }
    ((56..58).to_a + [64, 65] + (98..104).to_a).each { |v| $game_variables[v] = 0 }
    $game_map.map_id = map
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  def place(id, x, y, list = [TestCmd.new(101, ["something"])], sprite = "000")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => list)
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
    World.next_frame
  end

  # Every state that can be reached from one or several, each once, by the block's states after one.
  def reachable(starts)
    seen = {}
    queue = starts.is_a?(Array) ? starts.dup : [starts]
    queue.each { |s| seen[state_key(s)] = s }
    until queue.empty?
      yield(queue.shift).each do |n|
        next if seen.key?(state_key(n))
        seen[state_key(n)] = n
        queue.push(n)
      end
    end
    seen.values
  end

  def state_key(s); s.is_a?(Array) ? cirta_key(s) : s; end

  # The isle and the switches after the lever the hint names is pulled, or :leader.
  def tarraco_step(isle, on, tile)
    (204..208).each { |s| $game_switches[s] = on.include?(s) }
    $game_player.x, $game_player.y = tile
    said = info_key
    joined = PIERS.values.find { |switches, _j| switches == on }
    near = joined && joined[1].find { |group| group.include?(isle) } || [isle]
    if said.include?(t(:af_tarraco_leader))
      assert_includes near, 2, "the leader is out of reach from #{tile.inspect} with #{on.inspect}"
      return :leader
    end
    n = (1..6).find { |k| said.include?(t(:af_tarraco_next, :n => k)) }
    assert_includes near, n, "lever out of reach from #{tile.inspect} with #{on.inspect}"
    own = { 6 => 205, 5 => 204, 4 => 206, 3 => 207, 2 => 204, 1 => 208 }[n]
    [n, on.include?(own) ? [] : PIERS[n][0]]
  end

  # What can be done in Siga's gym: a palm with sap, a vat or the thorns in the way.
  def siga_moves(s)
    near = s[:gone] == 0
    [2, 8, 11, 14].reject { |p| s[:used].include?(p) || (near && [2, 14].include?(p)) }.map { |p| [:palm, p] } +
      (near ? [233, 234] : [233, 234, 235, 236]).map { |v| [:vat, v] } + (s[:gone] < 2 ? [[:thorns]] : [])
  end

  # The state after a move, by the events' pages, or nil when they do nothing.
  def siga_do(s, move)
    after = s.dup
    case move[0]
    when :palm
      return nil if s[:sap] == 1 || s[:potion] == 1
      after.merge!(:sap => 1, :used => (s[:used] + [move[1]]).sort)
    when :vat
      return nil if s[:sap] == 0 || s[:potion] == 1 || s[:vats].include?(move[1])
      after.merge!(:potion => 1, :vats => (s[:vats] + [move[1]]).sort)
    else
      return nil if s[:potion] == 0
      after.merge!(:sap => 0, :potion => 0, :gone => s[:gone] + (s[:vats].include?(s[:gone] == 0 ? 234 : 235) ? 1 : 0))
    end
  end

  def siga_follow(s)
    (233..236).each { |v| $game_switches[v] = s[:vats].include?(v) }
    $game_variables[64], $game_variables[65] = s[:sap], s[:potion]
    $game_switches[237] = s[:gone] > 0
    s[:used].each { |p| $game_self_switches[[7, p, "A"]] = true }
    said = info_key
    vat = { :af_siga_first_hint => 234, :af_siga_second_hint => 235 }.find { |k, _v| said.include?(t(k)) }
    unless vat
      assert(said.include?(t(:af_siga_use_hint)) || said.include?(t(:af_siga_wrong_hint)), "no hint for #{s.inspect}")
      return siga_do(s, [:thorns])
    end
    if s[:sap] == 0
      full = (2..18).select { |id| PokeAccess::Puzzles.piece_name($game_map.events[id]) == t(:af_sap_palm_full) }
      palm = siga_moves(s).find { |m| m[0] == :palm && full.include?(m[1]) }
      refute_nil palm, "no palm with sap within reach for #{s.inspect}"
      s = siga_do(s, palm)
    end
    s = siga_do(s, [:vat, vat[1]])
    refute_nil s, "the vat gives nothing"
    siga_do(s, [:thorns])
  ensure
    $game_self_switches = {}
  end

  # A state of the forge: the side of the east door's last tile, the doors open, gold, silver and copper.
  def forge_follow(s)
    side, open, *metals = s
    $game_switches[211] = open > 0
    [56, 57, 58].each_with_index { |v, i| $game_variables[v] = metals[i] }
    $game_player.x, $game_player.y = side == :south ? [16, 25] : [30, 12]
    said = info_key
    return [side, open, 0, 0, 0] if said.include?(t(:af_forge_over_hint))
    recipe = open == 0 ? [0, 1, 1] : [2, 0, 1]
    assert_includes said, t(open == 0 ? :af_forge_east_hint : :af_forge_west_hint)
    return [:north, 1, 0, 0, 0] if open == 1 && side == :south
    assert metals.each_with_index.all? { |n, i| n <= recipe[i] }, "a spoilt key from #{s.inspect}"
    [side, open + 1] + recipe
  end

  # One hint of the tavern done: the berries gathered up to its order, the drink made or the customer served.
  def tavern_follow(s)
    s[:berries].each { |v, n| $game_variables[v] = n }
    [295, 296].each { |d| $game_switches[d] = s[:drink] == d }
    [36, 38, 39].each { |c| $game_self_switches[[59, c, "A"]] = s[:done].include?(c) }
    $game_variables[100] = s[:done].length
    orders = { 1 => [36, 296, { 103 => 1, 102 => 2 }], 2 => [38, 295, { 101 => 1, 103 => 3 }], 3 => [39, 296, { 102 => 4 }] }
    said = info_key
    orders.each do |n, (customer, drink, wants)|
      if said.include?(t("af_tavern_order#{n}".to_sym, :n => n))
        assert_nil s[:drink]
        assert wants.all? { |v, k| s[:berries][v] <= k }, "too many berries for #{n}: #{s.inspect}"
        return s.dup.merge!(:berries => s[:berries].dup.merge!(wants))
      elsif said.include?(t("af_tavern_brew#{n}".to_sym, :n => n))
        return s.dup.merge!(:drink => drink)
      elsif said.include?(t(:af_tavern_serve, :n => n))
        right = s[:drink] == drink && wants.all? { |v, k| s[:berries][v] == k }
        assert right && !s[:done].include?(customer), "the wrong drink for #{n}: #{s.inspect}"
        return { :berries => { 101 => 0, 102 => 0, 103 => 0 }, :drink => nil, :done => s[:done] + [customer] }
      end
    end
    return { :berries => { 101 => 0, 102 => 0, 103 => 0 }, :drink => nil, :done => s[:done] } if said.include?(t(:af_tavern_wrong_drink))
    assert_includes said, t(:af_tavern_wrong), "no hint for #{s.inspect}"
    s.dup.merge!(:drink => 295)
  end

  def cirta_events
    { 1 => 39, 2 => 38, 3 => 34, 4 => 35, 5 => 40, 6 => 32, 7 => 23, 8 => 19, 9 => 22, 10 => 16, 11 => 24, 12 => 26, 13 => 20,
      14 => 12 }.each { |n, id| place(id, RIDES[n][0][0], RIDES[n][0][1]) }
    HOME.each { |id, (x, y)| place(id, x, y, [TestCmd.new(0, [])], "750") }
  end

  # What is said as the player steps onto a tile of the gym.
  def stepping(x, y)
    $game_player.x, $game_player.y = x, y
    World.next_frame
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # Puts the game in a state: the plates on, where the Mudsdale are and where the player is.
  def cirta_set(state)
    plates, horses, pos = state
    PLATES.each_key { |s| $game_switches[s] = plates.include?(s) }
    horses.each { |id, (x, y)| $game_map.events[id].x = x; $game_map.events[id].y = y }
    $game_player.x, $game_player.y = pos
    World.next_frame
  end

  def cirta_at(x, y); y >= 0 && x >= 0 && CIRTA[y] && CIRTA[y][x, 1].to_s != "" ? CIRTA[y][x, 1] : "#"; end

  # The page of a stop that runs with some plates on, or nil.
  def page_of(stop, plates); RIDES[stop][1..-1].select { |p| p[0].nil? || plates.include?(p[0]) }.last; end

  # The tiles walked to from one, stopping on the plates; a ledge is entered only by a stop whose event is there, over
  # the tile where its Mudsdale waits.
  def cirta_walk(state)
    plates, horses, pos = state
    @walks ||= {}
    @walks[[plates, horses, pos]] ||= begin
      gates = RIDES.keys.select { |n| page_of(n, plates) }.map do |n|
        x, y = RIDES[n][0]
        jump = RIDES[n][1][3]
        jump.map { |v| v.abs }.inject { |a, b| a + b } == 1 ? [[x, y], [x + jump[0], y + jump[1]]] : nil
      end.compact
      seen = { pos => true }
      queue = [pos]
      until queue.empty?
        x, y = queue.shift
        next if PLATES.values.include?([x, y]) && [x, y] != pos
        STEP.each_value do |dx, dy|
          n = [x + dx, y + dy]
          next if seen[n] || cirta_at(*n) == "#" || horses.values.include?(n)
          next unless cirta_at(x, y) == cirta_at(*n) || gates.include?([[x, y], n]) || gates.include?([n, [x, y]])
          seen[n] = true
          queue.push(n)
        end
      end
      seen
    end
  end

  def cirta_key(state); [state[0], state[1].sort, cirta_walk(state).keys.min, PLATES.values.include?(state[2]) ? state[2] : nil]; end

  # The state a ride leads to, as its event has it; nil when its Mudsdale is not there. One that runs into a wall fails.
  def cirta_ride(state, stop)
    plates, horses, _pos = state
    x, y = RIDES[stop][0]
    _switch, _face, horse, on, way, off = page_of(stop, plates)
    return nil unless horses[horse] == [x + on[0], y + on[1]] || RIDES[stop][1][3].map { |v| v.abs }.max > 1 && at_stop?(stop, horses[horse])
    px, py = x + on[0], y + on[1]
    hx, hy = horses[horse]
    way.each_char do |c|
      dx, dy = STEP[{ "v" => 2, "<" => 4, ">" => 6, "^" => 8 }[c]]
      px += dx
      py += dy
      hx += dx
      hy += dy
      taken = horses.any? { |id, tile| id != horse && tile == [hx, hy] }
      assert(cirta_at(hx, hy) != "#" && !taken, "the Mudsdale of stop #{stop} hangs at #{[hx, hy].inspect}")
    end
    [plates, horses.dup.merge!(horse => [hx, hy]), [px + off[0], py + off[1]]]
  end

  # Whether a Mudsdale stands where the ride of a stop jumps onto it.
  def at_stop?(stop, tile)
    x, y = RIDES[stop][0]
    on = RIDES[stop][1][3]
    tile == [x + on[0], y + on[1]]
  end

  # The states one plate, one ride or the lever away.
  def cirta_moves(state)
    plates, horses, _pos = state
    near = cirta_walk(state)
    out = PLATES.select { |_s, tile| near[tile] && tile != state[2] }.map { |s, tile| [(plates.include?(s) ? plates - [s] : plates + [s]).sort, horses, tile] }
    RIDES.each_key { |n| out.push(cirta_ride(state, n)) if near[RIDES[n][0]] && page_of(n, plates) }
    out.push([[], horses, [12, 40]]) if near[[12, 40]]
    out.compact
  end

  # The state after the steps the hint says, done one by one, or :sword when it ends beside it.
  def cirta_follow(state)
    cirta_set(state)
    said = info_key
    line = said.split(t(:af_cirta_steps, :steps => ""), 2)[1]
    refute_nil line, "no steps for #{state.inspect}: #{said}"
    line.split(". ")[0].chomp(".").split("; ").each do |step|
      near = cirta_walk(state)
      return near.key?([13, 8]) ? :sword : flunk("no sword from #{state.inspect}") if step == t(:af_cirta_sword)
      state = cirta_step(state, step, near)
    end
    state
  end

  def cirta_step(state, step, near)
    plates, horses, _pos = state
    ride = RIDES.keys.find { |n| step == t(:af_cirta_ride, :n => n, :dir => t({ 2 => :dir_s, 4 => :dir_o, 6 => :dir_e, 8 => :dir_n }[RIDES[n][1][1]])) }
    if ride
      assert near[RIDES[ride][0]], "stop #{ride} out of reach from #{state.inspect}"
      after = cirta_ride(state, ride)
      refute_nil after, "no Mudsdale at stop #{ride} in #{state.inspect}"
      return after
    end
    words = { 377 => :af_plate_blue, 378 => :af_plate_green, 379 => :af_plate_yellow, 380 => :af_plate_cyan, 381 => :af_plate_pink }
    plate = words.keys.find { |s| step == t(plates.include?(s) ? :af_cirta_plate_off : :af_cirta_plate_on, :plate => t(words[s])) }
    if plate
      assert near[PLATES[plate]], "plate #{plate} out of reach from #{state.inspect}"
      return [(plates.include?(plate) ? plates - [plate] : plates + [plate]).sort, horses, PLATES[plate]]
    end
    assert near[[24, 44]], "the ground is out of reach from #{state.inspect}"
    assert_includes [t(:af_cirta_lever), t(:af_cirta_leave)], step
    step == t(:af_cirta_lever) ? [[], horses, [12, 40]] : [plates, HOME, [24, 44]]
  end

  # Runs a block on the map drawn, the player at (x, y).
  def drawn(rows, x, y)
    id = $game_map.map_id
    $game_map.load_grid(rows.split("\n"))
    $game_map.map_id = id
    $game_player.x, $game_player.y = x, y
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    World.clear_events
    $game_map.clear_grid
    PokeAccess::Pathfinder.invalidate_cache(true)
  end

  # A box of the harbour at (x, y): it moves a tile the way the player faces.
  def crate(id, x, y)
    list = STEP.keys.map do |d|
      [World.if_facing(d), TestCmd.new(209, [0, TestMoveRoute.new([TestMoveCmd.new(d / 2), TestMoveCmd.new(0)])], 1), TestCmd.new(0, [], 1),
       World.end_]
    end.flatten
    place(id, x, y, list, "Cajas")
    box = $game_map.events[id]
    box.blocking = true
    def box.passableStrict?(x, y, d)
      $game_map.passable?(x, y, d)
    end
    moved
  end

  def moved
    PokeAccess::World::Events.sync(true)
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::Routes::Planner.forget
  end

  # The goal of the box in turn, as it is listed.
  def box_goal
    PokeAccess::Puzzles.category_targets.find { |tg| tg.is_a?(PokeAccess::Locator::SurfaceTarget) && tg.key == :puzzle_goal }
  end

  # Walks the route to the goal listed and pushes, again and again until the block holds; where the box ends.
  def carried(id, most)
    most.times do
      break if yield
      plan = PokeAccess::Puzzles.carry_plan(box_goal)
      assert_equal :assisted, plan.kind, "no way on with the box at #{[$game_map.events[id].x, $game_map.events[id].y].inspect}"
      plan.route.each do |d|
        dx, dy = STEP[d]
        assert $game_player.passable?($game_player.x, $game_player.y, d), "a wall on the way"
        $game_player.x += dx
        $game_player.y += dy
      end
      box = $game_map.events[id]
      dx, dy = STEP.values.find { |a, b| [$game_player.x + a, $game_player.y + b] == [box.x, box.y] }
      refute_nil dx, "the route does not end beside the box"
      assert $game_map.passable?(box.x, box.y, STEP.keys.find { |d| STEP[d] == [dx, dy] }), "the box has no way on"
      box.x += dx
      box.y += dy
      moved
    end
    [$game_map.events[id].x, $game_map.events[id].y]
  end
end
