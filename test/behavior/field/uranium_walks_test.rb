require File.join(Harness::ROOT, "test", "support", "rock_words")
require File.join(Harness::ROOT, "test", "support", "slow_answers")

# Pokemon Uranium's assist hints obeyed step by step over the maps as the game draws them (games/uranium/puzzles): what the
# info key says is all the player knows, and it has to end at the goal from the start and from after each mistake.
class UraniumWalksTest < PokeAccessTest
  include RockWords
  include SlowAnswers

  STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

  # Amatree's gym from (5, 5) on with its torches out; '.' can be walked.
  AMATREE = [
    "###########..#.###########", "##########......##########", "##########......##########", "....#.....#....#.....#....",
    "#.........................", "..........................", "..........................", "....#.....#....#.....#....",
    "..........................", "..........................", ".....#....................", "..........................",
    "....#.....#....#.....#....", "..........................", "..........................", "..........................",
    ".........................#", "....#.....#....#.....#....", "..........................", "..........................",
    "..........................", ".........#................", "....#.....#....#.....#....", ".........##....##.........",
    ".........##....##.........", "###########....###########", "###########..#.###########", "###########....###########",
    "###########....###########"
  ]
  # The rows of torches, corner to corner, by when they burn: always, while a switch is off, while it is on.
  TORCHES = [
    [nil, true, [[5, 12, 8, 12], [5, 17, 8, 17], [5, 27, 8, 27], [9, 13, 9, 16], [10, 12, 14, 12], [15, 13, 15, 16],
                 [16, 22, 19, 22], [20, 9, 20, 11], [20, 13, 20, 16], [21, 22, 25, 22], [21, 27, 25, 27], [26, 9, 26, 11],
                 [27, 12, 30, 12], [27, 17, 30, 17], [27, 27, 30, 27]]],
    [87, false, [[16, 27, 19, 27]]],
    [88, false, [[9, 23, 9, 26], [10, 22, 14, 22]]],
    [88, true, [[9, 18, 9, 21], [10, 27, 14, 27], [15, 23, 15, 26]]],
    [89, false, [[10, 17, 14, 17]]],
    [89, true, [[15, 18, 15, 21]]],
    [90, false, [[20, 18, 20, 21], [26, 18, 26, 21]]],
    [91, false, [[26, 23, 26, 26]]],
    [91, true, [[20, 23, 20, 26]]],
    [92, false, [[15, 9, 15, 11], [16, 17, 19, 17]]],
    [92, true, [[26, 13, 26, 16]]],
    [93, false, [[16, 8, 19, 8]]],
    [93, true, [[16, 12, 19, 12]]]
  ]
  # Vinoville's floor tiles drawn once both switches are on, each event with its tile; the two tiles whose watchers drop
  # the player; and the plain rooms, corner to corner, from the entrance to the leader.
  VINOVILLE = {
    1 => [27, 53], 2 => [27, 52], 3 => [27, 51], 4 => [27, 50], 5 => [27, 49], 8 => [27, 44], 9 => [27, 43], 10 => [28, 43],
    11 => [29, 43], 12 => [29, 42], 13 => [29, 41], 15 => [29, 40], 16 => [28, 40], 17 => [27, 40], 18 => [26, 40],
    19 => [25, 40], 20 => [24, 40], 21 => [24, 39], 22 => [24, 38], 23 => [24, 37], 24 => [25, 37], 25 => [26, 37],
    26 => [27, 37], 27 => [27, 36], 60 => [27, 42], 62 => [27, 30], 63 => [27, 29], 64 => [27, 28], 65 => [27, 26],
    66 => [27, 25], 67 => [27, 24], 68 => [27, 23], 69 => [27, 22], 70 => [27, 20], 71 => [27, 18], 72 => [27, 17],
    73 => [27, 16], 74 => [27, 15], 75 => [27, 19], 76 => [27, 21], 77 => [27, 27], 83 => [27, 41], 91 => [27, 39],
    92 => [27, 38]
  }
  VINOVILLE_DROPS = [[27, 42], [27, 38]]
  VINOVILLE_ROOMS = [[25, 45, 29, 47], [27, 48, 27, 48], [19, 31, 33, 34], [27, 35, 27, 35], [25, 11, 29, 14]]

  # The Shattered Seas by the two groups of tides, '.' for the water that can be reached: the tides on the shore of each
  # side with the way they push at first, their group and where they lead once it has turned.
  SEAS = {
    [66, 38] => ["######...........", "######...........", "######...#....#..", "######...........", "#######.....##.#.",
                 "#######..########", "#################"],
    [80, 74] => [".#.##############", ".......##########", ".......##########", "........#########", "........#########",
                 "..........#######", "..........#######", "..........#######", "..........#######"]
  }
  SEA_TIDES = {
    [72, 42] => [74, [89, 79]], [72, 43] => [74, [89, 79]], [90, 79] => [93, [73, 42]], [90, 80] => [93, [73, 42]]
  }

  # The Palace of Dreams' room of the boulder from (35, 8) on, without it.
  PALACE = [
    "#.#.#.#", ".......", ".......", ".......", ".......", ".......", "#.....#", "###.###", "###.###", "##...##"
  ]
  # Larkspur's lab: the console room, the cell with the corridor its bars open to, and the room of the bundles.
  LAB = {
    [22, 3] => ["###################", "###################", "###################", ".........#........#",
                "..................#", "..................#"],
    [2, 20] => ["###############################", "#######################.#.##..#", ".....##....############.......#",
                "...........############......##", "...........#############.....##", "########...############.......#",
                "########...############.......#", "########...#..................#", "########......................#",
                "########......................#"],
    [12, 39] => ["####.########", "###...#######", "#.#........##", "#..........##", "#..........##", "##..####..###",
                 "#...####...##", "#..........##", "##........###", "#..........##"]
  }
  # Ripley's route from (8, 6) on: '.' a tile no sentinel ever looks at or walks, 'w' one some do, '5' one sentinel 5 alone
  # does, who sends the player on to (18, 31), 'm' one sentinel 4 sees once sentinel 5 no longer walks its box.
  RIPLEY = [
    ".......#..w...........#...............", "########..w...........#...............",
    "########..w...........#...............", "..........w...........#...............",
    "..........w...........#...............", "..........w...........#...............",
    "..........w...........#...............", "########.ww...........#...............",
    "########.ww...........#...............", "########.ww.....#######...............",
    "########.wwwwwww#.....................", "########.wwwwwww#.....................",
    "########.ww..ww.#.....................", "######w..ww..ww.#.....................",
    "######wwwwwwwww.#.....................", "######wwwwwwwww.#.....................",
    "######w......ww.#.....................", "######w......ww.#.....................",
    "######w...##.ww.#.....................", "######w...##.w..#.....................",
    "######w5555wwwww#.....................", "######w..55ww####.....................",
    "######w..55ww#........................", "######w..55ww#........................",
    "######w..55ww#........................", "######wmm55ww#........................",
    "######w..5..w#########################", "######w..5wwwwwwwwwwwwwwwwwwwww......#",
    "######w..5..w.w#..#ww#...#w..........#", "######w..5..w.w#..#ww#...#w..........#",
    "######w.......w####ww#####w..........#", "######w.......wwwwwwwwwwwww..........#",
    "#################################....#", "######........................###..###",
    "######........................#....###"
  ]
  # Abyssal Venesi's Masters by their stage and the part they are in, and what each way out does: the stage it leads from,
  # the branches it is good for, the tile and the way of the step, and the stage and the tile it leads to.
  ABYSS_FLOWERS = [[27, 18, 72], [38, 5, 73], [66, 27, 48], [77, 20, 26], [44, 55, 73], [57, 51, 48]]
  ABYSS_WAYS = [
    [0, [0], [12, 73, 4], 1, [7, 73]], [0, [1], [23, 71, 8], 1, [23, 68]], [0, [2], [25, 74, 6], 2, [28, 74]],
    [1, [0], [3, 72, 4], 2, [63, 75]], [1, [1], [4, 76, 2], 2, [63, 75]], [1, [2], [7, 73, 6], 2, [63, 75]],
    [1, [0], [25, 50, 2], 2, [25, 50]], [2, [0], [17, 26, 4], 3, [61, 49]], [2, [1], [25, 28, 8], 3, [61, 49]],
    [2, [2], [25, 30, 2], 3, [61, 49]], [2, [0], [49, 73, 4], 3, [61, 49]], [2, [1], [54, 71, 8], 3, [54, 70]],
    [2, [2], [62, 70, 8], 3, [61, 49]], [3, [0], [45, 48, 4], 4, [44, 48]], [3, [1], [50, 48, 8], 4, [50, 47]],
    [3, [2], [55, 48, 8], 4, [45, 48]], [2, [0, 1, 2, 4], [25, 32, 8], 2, [25, 31]]
  ]
  # Mt. Tamaranch's passages: what variable 31 has to be for each to move it on.
  TAMARANCH = { :ura_po_tam_hint_west => [1, 2, 7], :ura_po_tam_hint_east => [4, 5], :ura_po_tam_hint_north => [3, 6] }
  # Where the Xenomite runs to from each spot by the way the player faces, nil for nowhere.
  XENOMITE = {
    0 => { 8 => 1, 2 => 3, 6 => 3, 4 => 7 }, 1 => { 8 => 2, 2 => 2, 6 => 2, 4 => 2 }, 2 => { 8 => 0, 2 => 0, 6 => 0, 4 => 0 },
    3 => { 8 => 5, 2 => 5, 6 => 5, 4 => 4 }, 4 => { 8 => 0, 2 => 0, 6 => 3, 4 => 0 }, 5 => { 8 => 3, 2 => 3, 6 => 6, 4 => 3 },
    6 => { 8 => 99, 2 => 99, 6 => 99, 4 => 99 }, 7 => { 8 => 0, 2 => nil, 6 => 4, 4 => 0 }
  }
  XENOMITE_SIDES = {
    :ura_r2_xeno_above_or_left => [2, 6], :ura_r2_xeno_any => [2, 4, 6, 8], :ura_r2_xeno_not_right => [2, 6, 8],
    :ura_r2_xeno_left => [6], :ura_r2_xeno_cornered => [2, 4, 6, 8], :ura_r2_xeno_not_above => [4, 6, 8]
  }

  AMATREE_HOMES = [[9, 17, 30], [1, 12, 24], [26, 7, 29], [69, 11, 14], [2, 23, 24], [111, 24, 10], [123, 7, 8]]
  # Each boulder's switch and the tile that turns it on.
  AMATREE_TILES = { 9 => [87, [17, 29]], 1 => [88, [11, 24]], 26 => [89, [6, 29]], 69 => [90, [12, 14]], 2 => [91, [24, 24]],
                    111 => [92, [24, 9]], 123 => [93, [6, 8]] }
  AMATREE_ORDER = [9, 26, 1, 69, 1, 2, 111, 123]

  def setup
    super
    Harness.load_puzzles("uranium")
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $Simon = nil
    super
  end

  test "Amatree's hint, obeyed from the entrance, leads to the leader" do
    amatree
    assert_equal :leader, obey_amatree
  end

  test "Amatree's hint leads to the leader or out by the door after a boulder is pushed the wrong way, once or twice" do
    ends = []
    AMATREE_ORDER.each_index do |turn|
      [[2], [4], [6], [8], [2, 2], [4, 4], [6, 6], [8, 8], [4, 2], [6, 8]].each do |ways|
        amatree
        turn.times { amatree_step }
        rock = PokeAccess::UraniumAmatree.next_step(on_tile)[0]
        next unless ways.all? { |way| push(rock, way) }
        ends.push([rock, ways, obey_amatree])
      end
    end
    assert_operator ends.length, :>, 40
    assert_equal [:leader, :out], ends.map { |e| e[2] }.uniq.sort_by { |e| e.to_s }
  end

  test "Amatree goes on to the leader wherever the torches of a later boulder open the way, by either of its two orders" do
    [[[23, 24], { 9 => [17, 29], 1 => [11, 25], 2 => [25, 24], 26 => [6, 29] }], [[24, 25], { 9 => [17, 29], 26 => [6, 29], 2 => [24, 23] }],
     [[12, 24], { 9 => [17, 29], 26 => [6, 29], 1 => [14, 24], 2 => [23, 23] }]].each do |at, moved|
      amatree_so(at, moved)
      assert_equal :leader, obey_amatree, moved.inspect
    end
  end

  test "Amatree's hint leads to the leader or out by the door from boulders pushed at random" do
    rng = Random.new(69)
    ends = (0...20).map do
      amatree
      (1 + rng.rand(4)).times { push(AMATREE_HOMES[rng.rand(7)][0], [2, 4, 6, 8][rng.rand(4)]) }
      obey_amatree
    end
    assert_empty ends - [:leader, :out]
    assert_operator ends.count(:leader), :>=, 5
  end

  test "Amatree says to free the way out before leaving when a placed boulder shuts it, and only to leave once it is free" do
    amatree
    6.times { amatree_step }
    2.times { push(111, 8) }
    refute amatree_reach[[17, 33]]
    assert_includes info_key, t(:ins_rocks_away)
    assert_equal ["24", "24"], match(:ins_rocks_push_out, info_key).values_at(:x, :y)
    assert_equal :pushed, amatree_step
    assert amatree_reach[[17, 33]]
    assert_equal :out, amatree_step
  end

  test "Amatree gives push after push a boulder left more than one away from its tile" do
    amatree
    2.times { push(9, 2) }
    push(9, 6)
    told = []
    while told.length < 9 && !$game_switches[87]
      told.push(match(:ins_rocks_push, info_key))
      assert_equal :pushed, amatree_step
    end
    assert $game_switches[87], told.inspect
    assert_operator told.length, :>, 1
  end

  test "Amatree and the Palace ask for Strength before the push until it is in use" do
    was = $PokemonMap
    [lambda { amatree }, lambda { palace(36, 12, TestCmd.new(111, [12, "pbPushThisBoulder"], 0)) }].each do |coming_in|
      $PokemonMap = Struct.new(:strengthUsed).new(false)
      coming_in.call
      assert_includes info_key, t(:ins_rocks_strength)
      $PokemonMap.strengthUsed = true
      refute_includes info_key, t(:ins_rocks_strength)
    end
  ensure
    $PokemonMap = was
  end

  test "Amatree keeps the boulder to push listed with its tile while the answer to a push takes some frames to come" do
    slowly do
      amatree
      goals = lambda { PokeAccess::Puzzles.category_targets.select { |target| target.name == t(:ura_pz_boulder_goal) }.length }
      40.times { frame }
      3.times do
        assert_equal :pushed, amatree_step
        assert_equal 1, goals.call
      end
    end
  end

  test "Vinoville's tiles listed after both switches join the entrance to the leader, none of them one that drops the player" do
    on_map(148, 27, 53)
    $game_switches[80] = true
    VINOVILLE.each { |id, tile| place(id, tile[0], tile[1], 389) }
    frame
    spots = PokeAccess::Puzzles.category_targets.select { |t| t.is_a?(PokeAccess::Locator::SurfaceTarget) }
    listed = spots.map { |t| [t.x, t.y] }
    assert_empty listed & VINOVILLE_DROPS
    open = {}
    listed.each { |tile| open[tile] = true }
    VINOVILLE_ROOMS.each { |x0, y0, x1, y1| (x0..x1).each { |x| (y0..y1).each { |y| open[[x, y]] = true } } }
    assert walk(open)[[27, 13]]
  end

  test "each tide the Shattered Seas hint names is reached from where the last one leaves the player, and crosses the sea" do
    [[73, 42], [89, 79]].each do |from|
      others = SEA_TIDES.values.map { |t| t[1] }.uniq - [from]
      on_map(218, from[0], from[1])
      $game_switches[159] = true
      SEA_TIDES.each_with_index { |(tile, _tide), i| place(93 + i, tile[0], tile[1]) }
      named = info_key.split(".")[0].scan(/(\d+), (\d+)/).map { |x, y| [x.to_i, y.to_i] }
      assert_operator named.length, :>=, 2
      named.each do |tile|
        assert SEA_TIDES[tile], "no tide on #{tile.inspect}"
        $game_player.x, $game_player.y = from
        assert STEP.values.any? { |dx, dy| walk(sea)[[tile[0] - dx, tile[1] - dy]] }, "#{tile.inspect} cannot be reached"
        assert_equal others, [SEA_TIDES[tile][1]]
        assert_includes info_key, others[0].join(", ")
      end
    end
  end

  test "the Shattered Seas give the info key back once both groups of tides have turned" do
    on_map(218, 73, 42)
    $game_switches[159] = true
    plain = lambda { PokeAccess::Config.puzzle_assist = false; line = info_key; PokeAccess::Config.puzzle_assist = true; line }
    refute_equal plain.call, info_key
    $game_self_switches[[218, 74, "A"]] = true
    refute_equal plain.call, info_key
    $game_self_switches[[218, 93, "A"]] = true
    assert_equal plain.call, info_key
  end

  test "the two tides of the Sacred Lighthouse are told apart, and only while on the screen" do
    on_map(238, 18, 10)
    [[25, 16, 10], [27, 16, 11]].each { |id, x, y| place(id, x, y) }
    $game_self_switches[[238, 27, "A"]] = true
    frame
    line = info_key
    assert_includes line, "#{t(:ura_r3_tide, :x => 16, :y => 10)}: #{t(:ura_r3_left)}"
    assert_includes line, "#{t(:ura_r3_tide, :x => 16, :y => 11)}: #{t(:ura_r3_right)}"
    $game_self_switches[[238, 27, "A"]] = false
    frame
    said = info_key.split(". ")
    assert_equal said.uniq, said
    $game_player.x, $game_player.y = 30, 46
    refute_includes info_key, t(:ura_r3_left)
  end

  test "the Palace's hint takes the boulder to its door from every tile it can still leave, and says when it cannot" do
    (36..40).each do |x|
      (9..13).each do |y|
        palace(x, y)
        7.times { push_told(:ura_pp_palace_boulder, [[8, x, y]], room([35, 8], PALACE)) }
        assert_includes info_key, t(:ura_pp_palace_boulder_in), "from #{x},#{y}"
      end
    end
    [[35, 11], [41, 9], [38, 14], [36, 8]].each do |x, y|
      palace(x, y)
      assert_includes info_key, t(:ura_pp_palace_boulder_stuck)
    end
  end

  test "Larkspur's cell: from the open cage, the tiles the hint names lead back through the hole and to the bundles" do
    on_map(75, 25, 6)
    $game_switches[120] = true
    $game_variables[117] = 2
    [12, 20].each { |id| $game_self_switches[[75, id, "A"]] = true }
    frame
    rooms = {}
    LAB.each { |corner, rows| rooms.merge!(room(corner, rows)) }
    hole = tiles_told[0]
    assert_equal [39, 5], hole
    assert walk(rooms)[[hole[0], hole[1] + 1]]
    $game_self_switches[[75, 17, "A"]] = true
    $game_player.x, $game_player.y = 31, 22
    frame
    door, *bundles = tiles_told
    assert walk(rooms)[[door[0], door[1] - 1]], door.inspect
    $game_player.x, $game_player.y = 16, 41
    assert_equal [[16, 44], [17, 44]], bundles
    bundles.each { |x, y| assert walk(rooms)[[x, y - 1]] }
  end

  test "Ripley's hint goes a stretch at a time from one tile nobody sees to the next, and only its watched ones are seen" do
    [[9, 11, 18, 31, [0, 2, 0, 0, 13, 0, 0]], [9, 11, 22, 19, [0, 2, 0, 1, 0, 0, 13, 0, 0]],
     [18, 31, 22, 19, [0, 0, 0, 13, 0, 0]]].each do |x, y, fx, fy, seen|
      on_map(163, x, y)
      place(5, fx, fy)
      frame
      assert_equal seen, ripley_stretches(fx == 18 ? "w" : "wm"), "from #{x},#{y}, sentinel 5 at #{fx},#{fy}"
    end
  end

  test "Abyssal Venesi's hint goes through the four stages for every draw, and sends back to the first flower after a mistake" do
    [0, 1, 2].product([0, 1, 2], [0, 1, 2]).each do |draws|
      abyss([18, 73], 0, 4)
      assert_equal 4, obey_abyss(draws.dup), draws.inspect
    end
    [1, 2, 3].product([0, 1, 2, 4]).each do |stage, drawn|
      abyss([18, 73], stage, drawn)
      assert_includes info_key, t(:ura_po_abyss_touch, :x => 18, :y => 72)
    end
  end

  test "Mt. Tamaranch's hint leads out from every value of its sequence, and says nothing at the summit" do
    on_map(217, 12, 16)
    (0..12).each do |value|
      $game_variables[31] = value
      steps = 0
      until info_key.include?(t(:ura_po_tam_hint_exit)) || steps > 9
        asked = TAMARANCH.keys.find { |key| info_key.include?(t(key)) }
        $game_variables[31] = TAMARANCH[asked].include?($game_variables[31]) ? $game_variables[31] + 1 : 1
        steps += 1
      end
      assert_equal 8, $game_variables[31], "from #{value}"
    end
    $game_player.x, $game_player.y = 39, 33
    refute_includes info_key, t(:ura_po_tam_hint_exit)
  end

  test "a puzzle that is over gives the info key back, its room's rule with it" do
    plates = (34..39).map { |id| [184, id, "A"] }
    [[71, 48, 49, :ura_po_abyss_rule, { 30 => 4 }, [], []], [84, 18, 73, :ura_po_dm_rule, {}, [139], []],
     [84, 30, 30, :ura_po_dm_rule, { 30 => 21 }, [], [[84, 51, "A"], [84, 58, "C"]]],
     [184, 90, 10, :ura_po_vr_rule, {}, [], plates], [190, 24, 35, :ura_po_zeta_patio_rule, { 126 => 9 }, [], []],
     [192, 33, 4, :ura_po_zeta_west_rule, { 126 => 9 }, [], [[192, 13, "A"]]], [212, 12, 50, :ura_pp_palace_rule, {}, [139], []],
     [137, 11, 64, :ura_pz_snow_rocks_title, {}, [113], []], [141, 60, 18, :ura_pz_snow_ice_rule, {}, [113], []],
     [217, 39, 33, :ura_po_tam_rule, {}, [], []]].each do |map, x, y, rule, variables, switches, selfs|
      on_map(map, x, y)
      [113, 139].each { |id| $game_switches[id] = switches.include?(id) }
      variables.each { |id, value| $game_variables[id] = value }
      selfs.each { |key| $game_self_switches[key] = true }
      frame
      assert_equal PokeAccess::Info.trainer_info.to_s, info_key, "map #{map}, #{rule}"
    end
  end

  test "where nothing ends, the map's usual line follows the rule and the hint" do
    first = [:ura_po_s51_free, { :line => t(:ura_po_s51_column, :n => 16), :x => 16, :y => 19 }]
    { 80 => [10, 54, :ura_po_lab_hint, :ura_po_lab_rule], 163 => [9, 11, first, :ura_po_s51_rule] }.each do |map, (x, y, *keys)|
      on_map(map, x, y)
      frame
      said = keys.map { |key| t(*key) }.push(PokeAccess::Info.trainer_info.to_s).map { |line| info_key.index(line) }
      assert_equal said.compact.sort, said, "map #{map}"
    end
  end

  test "the rules said without the assist keep to what the game shows, the answers left to the hints" do
    on_map(212, 12, 50)
    $game_variables[30], $game_variables[35], $game_variables[91] = 21, 0, 1
    place(8, 39, 12)
    frame
    assert_includes info_key, t(:ura_pp_palace_antarki)
    PokeAccess::Config.puzzle_assist = false
    refute_includes info_key, t(:ura_pp_palace_antarki)
    assert_includes info_key, t(:ura_pp_palace_rule)
    $game_variables[30] = 22
    refute_includes info_key, t(:ura_pp_palace_rule)
  end

  test "the Xenomite is cornered from every spot by any of the sides the hint gives" do
    on_map(32, 37, 41)
    $game_variables[133] = 7
    place(26, 38, 41)
    (0..7).each do |start|
      spots = [start]
      8.times do
        spots = spots.map do |spot|
          next spot if spot == 99
          $game_variables[134] = spot
          ways = XENOMITE_SIDES[XENOMITE_SIDES.keys.find { |key| info_key.include?(t(key)) }]
          ways.map { |way| XENOMITE[spot][way] || flunk("nothing happens at #{spot} facing #{way}") }
        end.flatten.uniq
      end
      assert_equal [99], spots, "from #{start}"
    end
  end

  test "a walk to the next tile of the memory game keeps off the others, and the one under the player is told apart" do
    [[62, [[3, 7, 39], [4, 9, 39], [5, 11, 39], [6, 13, 39]]],
     [224, [[3, 62, 18], [4, 62, 16], [5, 64, 16], [6, 64, 18]]]].each do |map, tiles|
      on_map(map, tiles[0][1], tiles[0][2])
      tiles.each { |id, x, y| place(id, x, y) }
      simon([0, 0, 3], [0])
      assert_includes info_key, t(:ura_po_simon_again)
      simon([0, 0, 3], [0, 0])
      assert_includes info_key, t(:ura_po_simon_hint, :x => tiles[3][1], :y => tiles[3][2])
      kept = PokeAccess::World::Mechanics.instances.map { |inst| inst.spec[:avoids] || [] }.flatten
      tiles.each { |id, _x, _y| assert kept.any? { |rule| rule.call($game_map.events[id]) }, "map #{map}, tile #{id}" }
      simon(nil, nil)
      refute kept.any? { |rule| rule.call($game_map.events[4]) }
      refute_includes info_key, t(:ura_po_simon_again)
    end
  end

  # What the game's $Simon handler holds while a sequence waits for the player, or nothing with none.
  def simon(answer, played)
    $Simon = Object.new
    held = { :@simonRunning => !answer.nil?, :@simonAnswer => answer, :@simonPlayer => played }
    held.each { |name, value| $Simon.instance_variable_set(name, value) }
    frame
  end

  # Goes on as the hint says through the maze, drawing the branches given, and answers the stage it ends at.
  def obey_abyss(draws)
    30.times do
      stage, drawn = $game_variables[30], $game_variables[35]
      return stage unless (0..3).include?(stage)
      line = info_key
      flower = ABYSS_FLOWERS.find do |id, x, y|
        line.include?(t(id == 44 ? :ura_po_abyss_speak : :ura_po_abyss_touch, :x => x, :y => y))
      end
      if flower
        $game_player.x, $game_player.y = flower[1], flower[2]
        $game_variables[30] = 0 if flower[0] == 27
        $game_variables[35] = flower[0] == 66 ? 0 : (draws.shift || 1)
      else
        out = ABYSS_WAYS.find do |from, good, (x, y, way), _to, _at|
          from == stage && good.include?(drawn) &&
            line.include?(t(:ura_po_abyss_hint, :x => x, :y => y, :way => PokeAccess::Routes::Text.toward(way)))
        end
        return "sent back from stage #{stage}, #{drawn}: #{line}" unless out
        $game_variables[30] = out[3]
        $game_player.x, $game_player.y = out[4]
      end
      frame
    end
    :endless
  end

  def abyss(at, stage, drawn)
    on_map(71, at[0], at[1])
    ABYSS_FLOWERS.each { |id, x, y| place(id, x, y) }
    $game_variables[30], $game_variables[35] = stage, drawn
    frame
  end

  def palace(x, y, does = TestCmd.new(101, ["push"]))
    on_map(212, 38, 16)
    $game_switches[139] = false
    $game_variables[30], $game_variables[35] = 22, 9
    place(8, x, y, 0, does)
    frame
  end

  # Does the push the info key gives under a key: true when there is one, its side can be walked to and nothing stops the
  # rock.
  def push_told(key, rocks, floor)
    line = info_key
    rocks.each do |id, _x, _y|
      ev = $game_map.events[id]
      way = STEP.keys.find { |d| line.include?(t(key, :x => ev.x, :y => ev.y, :way => PokeAccess::Routes::Text.toward(d))) }
      next unless way
      dx, dy = STEP[way]
      open = free(floor, rocks)
      assert walk(open)[[ev.x - dx, ev.y - dy]], line
      assert open[[ev.x + dx, ev.y + dy]], line
      $game_player.x, $game_player.y = ev.x, ev.y
      ev.x, ev.y = ev.x + dx, ev.y + dy
      frame
      return true
    end
    false
  end

  # A floor without the tiles the rocks stand on.
  def free(floor, rocks)
    open = floor.dup
    rocks.each { |id, _x, _y| open.delete([$game_map.events[id].x, $game_map.events[id].y]) }
    open
  end

  # The tiles of a drawing that are not wall, from its corner on.
  def room(corner, rows)
    open = {}
    rows.each_with_index do |row, y|
      row.split("").each_with_index { |c, x| open[[corner[0] + x, corner[1] + y]] = true unless c == "#" }
    end
    open
  end

  # The tiles the info key names, in order.
  def tiles_told; info_key.scan(/(\d+), (\d+)/).map { |x, y| [x.to_i, y.to_i] }; end

  # Walks Ripley's way by the info key alone until the leader: how many tiles of each stretch hold one of the marks. A
  # stretch goes onto the column or the row it names and along it, over floor, and ends where nobody looks.
  def ripley_stretches(marks)
    seen = []
    while seen.length < 12 && (at = [$game_player.x, $game_player.y]) != [41, 40]
      to = tiles_told[0]
      bend = info_key.include?(t(:ura_po_s51_row, :n => to[1])) ? [at[0], to[1]] : [to[0], at[1]]
      way = straight(at, bend) + straight(bend, to)
      way.each { |tile| refute_equal "#", ripley(tile), "#{tile.inspect} is no floor" }
      assert_equal ".", ripley(to), to.inspect
      count = way.count { |tile| marks.include?(ripley(tile)) }
      assert_equal count > 0, !info_key.include?(ripley_free(to, bend)) && !info_key.include?("18, 31"), info_key
      seen << count
      $game_player.x, $game_player.y = to
    end
    seen
  end

  # The hint of a stretch nobody watches, onto a bend and along to its end.
  def ripley_free(to, bend)
    line = bend[1] == to[1] && bend[0] != to[0] ? t(:ura_po_s51_row, :n => to[1]) : t(:ura_po_s51_column, :n => to[0])
    t(:ura_po_s51_free, :line => line, :x => to[0], :y => to[1])
  end

  # The tiles from one to another on the same row or column, the first left out.
  def straight(from, to)
    dx, dy = to[0] <=> from[0], to[1] <=> from[1]
    (1..[(to[0] - from[0]).abs, (to[1] - from[1]).abs].max).map { |n| [from[0] + dx * n, from[1] + dy * n] }
  end

  def ripley(tile); RIPLEY[tile[1] - 6][tile[0] - 8, 1]; end

  # The water by both groups of tides.
  def sea
    SEAS.map { |corner, rows| room(corner, rows) }.inject { |a, b| a.merge(b) }
  end

  # Does what the info key says until the leader or the door is reached: the line itself is matched, not what made it.
  def obey_amatree
    40.times do
      reach = amatree_reach
      return :leader if STEP.values.any? { |dx, dy| reach[[18 + dx, 5 + dy]] }
      step = amatree_step
      return step if step == :out || step == :lost
    end
    :endless
  end

  # Does what the hint asks for next: a push, however many tiles, or leaving.
  def amatree_step
    line = info_key
    said = [:ins_rocks_push_out, :ura_pz_boulder_off, :ins_rocks_push].map { |key| match(key, line) }.compact[0]
    return line.include?(t(:ura_pz_boulder_leave)) && amatree_reach[[17, 33]] ? :out : :lost unless said
    id = boulders.find { |_id, ev| [ev.x, ev.y] == [said[:x].to_i, said[:y].to_i] }[0]
    n, way = way_of(said[:way])
    (0...n).all? { push(id, way) } ? :pushed : :lost
  end

  # Pushes a boulder one tile if the player can get to its other side, and sets its switch as the game does.
  def push(id, way)
    ev = $game_map.events[id]
    dx, dy = STEP[way]
    from, to = [ev.x - dx, ev.y - dy], [ev.x + dx, ev.y + dy]
    return false unless amatree_reach[from] && amatree_open[to] && !@torches.any? { |_id, tile, _switch, _on| tile == to }
    ev.x, ev.y = to
    $game_player.x, $game_player.y = from
    settle
    true
  end

  # Turns each boulder's switch on or off by where it stands, and the torches with them.
  def settle
    AMATREE_TILES.each { |id, (switch, tile)| $game_switches[switch] = [$game_map.events[id].x, $game_map.events[id].y] == tile }
    light
    frame
  end

  def on_tile; AMATREE_TILES.select { |_id, (switch, _tile)| $game_switches[switch] }.map { |id, _home| [id, true] }.to_h; end

  # The gym with some boulders on other tiles than where they start.
  def amatree_so(at, moved)
    amatree
    moved.each { |id, tile| $game_map.events[id].x, $game_map.events[id].y = tile }
    $game_player.x, $game_player.y = at
    settle
  end

  def amatree_reach; walk(amatree_open); end

  # Every tile the player can walk to from where they stand over the open ones.
  def walk(open)
    from = [$game_player.x, $game_player.y]
    seen = { from => true }
    queue = [from]
    until queue.empty?
      x, y = queue.shift
      STEP.each_value do |dx, dy|
        spot = [x + dx, y + dy]
        next if seen[spot] || !open[spot]
        seen[spot] = true
        queue.push(spot)
      end
    end
    seen
  end

  # The gym's tiles with neither wall, burning torch nor boulder.
  def amatree_open
    lit = TORCHES.select { |switch, on, _rows| switch.nil? || $game_switches[switch] == on }
    @open ||= {}
    @open[lit.map { |l| l[0, 2] }] ||= begin
      burning = lit.map { |l| l[2] }.flatten(1).map { |x0, y0, x1, y1| (x0..x1).to_a.product((y0..y1).to_a) }.flatten(1)
      AMATREE.each_with_index.map { |row, y| (0...row.length).select { |x| row[x, 1] == "." }.map { |x| [x + 5, y + 5] } }
             .flatten(1).reject { |tile| burning.include?(tile) }
    end
    open = {}
    @open[lit.map { |l| l[0, 2] }].each { |tile| open[tile] = true }
    boulders.each { |_id, ev| open.delete([ev.x, ev.y]) }
    open
  end

  def boulders; AMATREE_HOMES.map { |id, _x, _y| [id, $game_map.events[id]] }; end

  # The gym as the game loads it: its floor, its torches, each with the pages its switch turns, and the boulders where they
  # start.
  def amatree
    on_map(69, 17, 32)
    $game_map.load_grid(["#" * 31] * 5 + AMATREE.map { |row| "#" * 5 + row })
    tiles = TORCHES.map do |switch, on, rows|
      rows.map { |x0, y0, x1, y1| (x0..x1).to_a.product((y0..y1).to_a) }.flatten(1).map { |tile| [tile, switch, on] }
    end
    @torches = tiles.flatten(1).each_with_index.map { |(tile, switch, on), i| [1000 + i, tile, switch, on] }
    @torches.each { |id, (x, y), switch, on| $game_map.events[id] = torch(id, x, y, switch, on) }
    AMATREE_HOMES.each { |id, x, y| place(id, x, y, 0, TestCmd.new(111, [12, "pbPushThisBoulder"], 0)) }
    light
    frame
  end

  # A torch that burns while a switch is as on says, always with none.
  def torch(id, x, y, switch, on)
    pages = [TestPage.new(:sprite => switch && on ? "" : "PU-fire gym5")]
    turned = { :switch1_valid => true, :switch1_id => switch }
    pages.push(TestPage.new(:sprite => on ? "PU-fire gym5" : "", :condition => turned)) if switch
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "Fire", :pages => pages)
    ev.through = false
    ev
  end

  # Lights the torches the switches ask for and puts the rest out, which still stop a boulder.
  def light
    @torches.each do |id, _tile, switch, on|
      $game_map.events[id].character_name = switch.nil? || $game_switches[switch] == on ? "PU-fire gym5" : ""
    end
  end

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
  def info_key; PokeAccess::Info.map_text.to_s; end

  def on_map(map, x, y)
    World.clear_events
    $game_self_switches = {}
    (79..94).each { |switch| $game_switches[switch] = false }
    [30, 31, 35, 91, 117, 126, 133, 134].each { |variable| $game_variables[variable] = 0 }
    $game_map.map_id = map
    $game_player.x, $game_player.y = x, y
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  # An event on the map: a boulder's sprite, or a tile of the floor's by its id.
  def place(id, x, y, tile_id = 0, does = TestCmd.new(101, ["push"]))
    page = TestPage.new(:trigger => 0, :sprite => tile_id == 0 ? "HGSS_267" : "", :list => [does])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => tile_id, :pages => [page], :active_page => page)
    ev.through = false
    $game_map.events[id] = ev
    World.next_frame
  end

  def frame
    World.next_frame
    PokeAccess::Puzzles.tick
    SpeakCapture.clear
  end
end
