# Beyond DX's maze gyms and rocket base followed over the maps' real tiles, read from the game's data, as the puzzle
# assist leads: the right way listed, or the tile a hint names, gone to by the mod's own route, its event played as the
# game plays it, again until the goal. Jiwe Gym (map 266), Motobonde Gym (map 123), Lei Gym (map 270) and the Rocket Base
# of Lamdalt (maps 347 to 349).
class BeyonddxMazesTest < PokeAccessTest
  DELTA = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
  # Each map's tiles from (0,0), '#' shut.
  JIWE = ["####################",
          "####################",
          "####################",
          "#....#.#....########",
          "#...........########",
          "#...##.##...########",
          "#...........########",
          "#..#.#.#.#..########",
          "##.........#########",
          "#...........########",
          "##.###.#############",
          "##.#.......#########",
          "##.#.#..##.#########",
          "##.#.......#########",
          "##.####.#..#########",
          "##.........#########",
          "##.####.#..#########",
          "##.#.......#########",
          "##.##...#..#########",
          "##.##......#########",
          "##.##......#########",
          "##.##..###.#########",
          "#...........########",
          "#...........########",
          "#...#...#...########",
          "#...........########",
          "#...........########",
          "####################",
          "####################"]
  # Jiwe's arrows by event id: [x, y, the way they carry, how many tiles].
  ARROWS = { 13 => [2, 16, 2, 5], 15 => [2, 14, 8, 2], 16 => [2, 10, 2, 2], 17 => [6, 15, 4, 4], 18 => [6, 21, 8, 3],
             19 => [5, 18, 2, 3], 20 => [5, 20, 2, 1], 21 => [10, 20, 2, 1], 22 => [7, 18, 2, 2], 23 => [10, 19, 8, 2],
             24 => [7, 16, 8, 1], 25 => [7, 12, 2, 3], 26 => [7, 14, 2, 1], 27 => [10, 12, 2, 5], 28 => [6, 13, 4, 2],
             29 => [6, 19, 8, 1], 30 => [8, 17, 6, 2], 31 => [9, 16, 2, 4], 32 => [9, 18, 2, 2] }
  MOTOBONDE = ["###############################",
               "###############################",
               "#.........###.................#",
               "#.........###.................#",
               "#.........###.................#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#####..##########..########..##",
               "#####..##########..########..##",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#####...#",
               "#.........###.........#####...#",
               "#####..##########..####.......#",
               "#####..##########..####.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.......#",
               "#.........###.........#.#...#.#",
               "#.........###.........#.......#",
               "#.....................#.......#",
               "#.....................#.......#",
               "###############################",
               "###############################"]
  # Motobonde's floor switches by event id: [x, y, the door switch each turns on], and each door's tiles.
  PLATES = { 6 => [23, 10, 62], 5 => [22, 2, 63], 15 => [13, 10, 64], 16 => [21, 29, 65], 21 => [1, 21, 66],
             22 => [5, 14, 67] }
  DOORS = { 62 => [[27, 8], [28, 8], [27, 9], [28, 9]], 63 => [[17, 8], [18, 8], [17, 9], [18, 9]],
            64 => [[17, 19], [18, 19], [17, 20], [18, 20]], 65 => [[11, 28], [11, 29]],
            66 => [[5, 19], [6, 19], [5, 20], [6, 20]], 67 => [[5, 8], [6, 8], [5, 9], [6, 9]] }
  LEI = ["####################",
         "####################",
         "####################",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#######...##########",
         "#...............####",
         "#...............####",
         "#...............####",
         "############..######",
         "#...............####",
         "#...............####",
         "#...............####",
         "##.#################",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#######...##########",
         "#.....#.........####",
         "#.....#.........####",
         "#.....#.........####",
         "#.....#####.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#.....#...#.....####",
         "#...............####",
         "#...............####",
         "#...............####",
         "#.....#...#.....####",
         "#...............####",
         "####################",
         "####################"]
  # Lei's loops, by row: where a lane is entered again from each tile of the row.
  LOOPS = { 48 => [1, 2, 3, 4, 5, 7, 8, 9], 28 => [7, 8, 9, 11, 12, 13, 14, 15] }
  BASE = { 347 => ["##########################################",
                   "###.######################################",
                   "###.....#####....###...####............###",
                   "###.....####.........######..............#",
                   "#........##..........####.....######.....#",
                   "#....................####.....######.....#",
                   "#......................##................#",
                   "#......................##................#",
                   "###......##...##.......##................#",
                   "###########...##.......##.....######.....#",
                   "###########..###.......####...######.....#",
                   "#.#......#....##.......####.............##",
                   "#.............##.......####............###",
                   "#...####......##.......###################",
                   "#...####......##.......###################",
                   "#...####......##.......###################",
                   "#.............##.......###################",
                   "##........##.####.....####################",
                   "##########################################",
                   "##########################################"],
           348 => ["##########################################",
                   "###.######################################",
                   "###.....######......#####................#",
                   "###......##...........###....#.#..#.#....#",
                   "#........##............##....#.#..#.#...##",
                   "#.......................................##",
                   "#........................................#",
                   "#..............................####.....##",
                   "###......##...####...####......####.....##",
                   "###########...####...####................#",
                   "###########...###.....#####..............#",
                   "##......###...##.......####..............#",
                   "#........##...##..###..####............###",
                   "#........##...##..###..###################",
                   "#.............##..###..###################",
                   "###...........##.......###################",
                   "###...........##.......###################",
                   "###......##...##......####################",
                   "##########################################",
                   "##########################################"],
           349 => ["##########################################",
                   "##########################################",
                   "##......###............#####....##.......#",
                   "#........##...##..##...##................#",
                   "#..####..##............##......####.....##",
                   "#..####........................####.....##",
                   "#........................................#",
                   "#........................................#",
                   "#........##............##................#",
                   "###########...##..##...###############...#",
                   "###########............###############...#",
                   "###########............####..............#",
                   "#####....##...##..##...####..............#",
                   "#........##............####..............#",
                   "#......................###################",
                   "###....................###################",
                   "###....................###################",
                   "###......###.........#####################",
                   "##########################################",
                   "##########################################"] }
  # The base's barriers standing with switch 173 off and on, as boxes [x0, x1, y0, y1]; map 348's side room, with 174 off.
  BARRIERS = { 347 => [[[9, 10, 4, 7]], []], 348 => [[[9, 10, 13, 16]], [[9, 10, 4, 7]]],
               349 => [[[23, 24, 4, 7]], [[9, 10, 13, 16]]] }
  SIDE_ROOM = [23, 24, 4, 7]
  # The base's secret switches and stairs by map and event id: [x, y], the stairs with where they lead.
  SECRET = { 347 => { 6 => [9, 11], 7 => [2, 11] }, 348 => { 1 => [22, 10], 4 => [16, 10], 5 => [8, 2], 8 => [1, 11] },
             349 => { 4 => [1, 2], 5 => [8, 2] } }
  STAIRS = { 347 => { 27 => [2, 2, 348, 3, 2], 28 => [26, 11, 348, 27, 11] },
             348 => { 34 => [2, 2, 347, 3, 2], 35 => [26, 11, 347, 27, 11], 36 => [2, 16, 349, 3, 16] },
             349 => { 34 => [2, 16, 348, 3, 16], 22 => [26, 12, 350, 27, 11] } }

  test "Jiwe's arrows are ridden, not walked over: from every part of the gym the right way, and the route, reach Jengo" do
    [[6, 25], [2, 20], [6, 18], [9, 19], [6, 20], [9, 15], [7, 13], [7, 15], [3, 15], [2, 18], [2, 13]].each do |x, y|
      jiwe(x, y)
      assert_operator follow_right_way { false }, :<=, 5
      assert_empty right_way
      go($game_map.events[14])
      assert_equal 1, off(6, 5), "Jengo by the right way from #{x},#{y}"
      jiwe(x, y)
      PokeAccess::Config.puzzle_assist = false
      go($game_map.events[14])
      assert_equal 1, off(6, 5), "the route alone from #{x},#{y}"
    end
  end

  test "Motobonde's right way opens every door from the entrance, and from there again after a button sends back" do
    (0..5).each do |open|
      motobonde(open)
      follow_right_way { door_check }
      go($game_map.events[39])
      assert_equal 1, off(5, 4), "Mwenye with #{open} doors open from the entrance"
      refute PokeAccess::Puzzles.active?, "the info key is free once every door is open"
    end
  end

  test "Lei's hints name the lanes that go on, from the shore and from inside each lane that never ends" do
    [[8, 58], [3, 49], [8, 50], [8, 56], [13, 30], [8, 29], [8, 39]].each do |x, y|
      lei(x, y)
      6.times do
        text = PokeAccess::Info.map_text
        break unless PokeAccess::Puzzles.active?
        tiles = text.scan(/(\d+), (\d+)/).map { |a| a.map { |n| n.to_i } }
        walk_clear(tiles)
        stand($game_player.x, 40) if tiles.length == 1 && walk_clear([[$game_player.x, 40]])
      end
      assert_equal [2, 21], [$game_player.x, $game_player.y], "past both sets of lanes from #{x},#{y}"
    end
  end

  test "Lamdalt's right way leads down to the last floor from the entrance, from each stairs and with either state" do
    starts = [[347, 19, 17], [347, 3, 2], [348, 3, 2], [348, 3, 16], [349, 3, 16], [349, 27, 6], [347, 27, 11], [348, 27, 11]]
    starts.product([false, true]).each do |(map, x, y), on|
      $game_switches[173] = on
      $game_switches[174] = map != 349 && x == 27
      base(map, x, y)
      assert_operator follow_right_way { base_check }, :<=, 8
      assert_equal 350, $game_map.map_id, "from #{map}: #{x},#{y} with 173 #{on}"
    end
  end

  private

  def setup
    super
    @was = [$game_map, $game_player]
    was = $VERBOSE
    $VERBOSE = nil
    Harness.load_puzzles("beyonddx")
    $Trainer.define_singleton_method(:gender) { 0 }
    $game_self_switches = {}
    PokeAccess::Config.puzzle_assist = true
  ensure
    $VERBOSE = was
  end

  def teardown
    $Trainer.singleton_class.send(:remove_method, :gender)
    $game_map, $game_player = @was
    super
  end

  # Puts the player at (x, y) of a map drawn as rows; touch holds what each tile does when stepped on or walked into.
  def world(map, rows, x, y)
    $game_map = TileWorld.new(rows, map)
    $game_player = TileWorldPlayer.new(x, y)
    @touch = {}
    PokeAccess::Caches.reset_all
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
  end

  # An event of the map: one page, standing in the way when drawn or blocking.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => opts.fetch(:name, "EV#{id}"), :pages => [page])
    ev.blocking = true if opts[:blocking] || !opts[:sprite].to_s.empty?
    $game_map.events[id] = ev
  end

  def jiwe(x, y)
    world(266, JIWE, x, y)
    ARROWS.each do |id, (ax, ay, d, n)|
      dx, dy = DELTA[d]
      walk = [TestMoveCmd.new(29, [5])] + Array.new(n) { TestMoveCmd.new({ 2 => 1, 4 => 2, 6 => 3, 8 => 4 }[d]) }
      put(id, ax, ay, :trigger => 1, :name => "Arrow", :list => spin + [route_cmd(walk), TestCmd.new(210, []), TestCmd.new(0, [])])
      @touch[[ax, ay]] = lambda { stand(ax + dx * n, ay + dy * n) }
    end
    put(10, 2, 12, :trigger => 2, :list => [TestCmd.new(201, [0, 266, 6, 24, 0, 0]), TestCmd.new(0, [])])
    @touch[[2, 12]] = lambda { stand(6, 24) }
    { 8 => [4, 17], 9 => [7, 24], 11 => [8, 11], 12 => [8, 15], 14 => [6, 5] }.each { |id, (px, py)| put(id, px, py, :sprite => "trchar026") }
    World.next_frame
  end

  # An arrow's first commands: the sheet the player spins with, by their gender.
  def spin
    sheet = lambda { |name| TestCmd.new(209, [-1, TestMoveRoute.new([TestMoveCmd.new(41, [name, 0, 6, 0]), TestMoveCmd.new(0)])], 1) }
    [TestCmd.new(111, [12, "$Trainer.gender==0"]), sheet.call("boy_spin"), TestCmd.new(0, [], 1), TestCmd.new(411, []),
     sheet.call("girl_spin"), TestCmd.new(0, [], 1), TestCmd.new(412, [])]
  end

  def route_cmd(moves)
    TestCmd.new(209, [-1, TestMoveRoute.new(moves + [TestMoveCmd.new(0)])])
  end

  # Motobonde from the entrance with its first doors open.
  def motobonde(open)
    world(123, MOTOBONDE, 26, 29)
    PLATES.values.each_with_index { |(_x, _y, door), i| $game_switches[door] = i < open }
    PLATES.each do |id, (x, y, door)|
      put(id, x, y, :trigger => 2, :list => [TestCmd.new(121, [door, door, 0]), TestCmd.new(0, [])])
      @touch[[x, y]] = lambda { $game_switches[door] = true }
    end
    put(39, 5, 4, :sprite => "trchar075")
    DOORS.each { |door, tiles| tiles.each_with_index { |(x, y), i| put(door * 10 + i, x, y, :blocking => true) } }
    door_check
  end

  # The doors whose switch is on, gone.
  def door_check
    DOORS.each { |door, tiles| tiles.each_index { |i| $game_map.events.delete(door * 10 + i) if $game_switches[door] } }
    moved
  end

  def lei(x, y)
    world(270, LEI, x, y)
    ids = (300..320).to_a
    LOOPS.each { |row, xs| xs.each { |lx| put(ids.shift, lx, row, :trigger => 1, :list => [TestCmd.new(0, [])]) } }
    World.next_frame
  end

  # A floor of the base, its barriers as the switches have them.
  def base(map, x, y)
    return $game_map.map_id = 350 if map == 350
    world(map, BASE[map], x, y)
    boxes = BARRIERS[map][$game_switches[173] ? 1 : 0].dup
    boxes.push(SIDE_ROOM) if map == 348 && !$game_switches[174]
    n = 100
    boxes.each { |x0, x1, y0, y1| (x0..x1).each { |bx| (y0..y1).each { |by| put(n += 1, bx, by, :blocking => true) } } }
    SECRET[map].each { |id, (sx, sy)| put(id, sx, sy, :name => "Switch") }
    STAIRS[map].each do |id, (sx, sy, to, tx, ty)|
      put(id, sx, sy, :trigger => 1, :list => [TestCmd.new(201, [0, to, tx, ty, 0, 0]), TestCmd.new(0, [])])
      @touch[[sx, sy]] = lambda { base(to, tx, ty) }
    end
    World.next_frame
  end

  # A secret switch pressed from beside it.
  def base_check
    near = SECRET[$game_map.map_id] && SECRET[$game_map.map_id].values.find { |x, y| off(x, y) == 1 && @at == [x, y] }
    return unless near
    $game_switches[173] = !$game_switches[173]
    base($game_map.map_id, $game_player.x, $game_player.y)
  end

  # Goes to the right way listed until none is, the block run after each: how many.
  def follow_right_way
    n = 0
    while (t = right_way[0])
      n += 1
      assert_equal 1, right_way.length, "one way at a time"
      assert_operator n, :<, 12, "going round"
      @at = [t.x, t.y]
      go(t)
      yield
    end
    n
  end

  def right_way
    World.next_frame
    name = PokeAccess::I18n.t(:puzzle_right_way)
    PokeAccess::Puzzles.category_targets.select { |t| t.respond_to?(:name) && t.name == name }
  end

  # Walks the mod's route to a target, and into it when it stops beside a tile that does something.
  def go(t)
    map = $game_map
    plan = PokeAccess::Locator.route_plan(t)
    assert_equal :walk, plan.kind, "a way to #{t.x},#{t.y} from #{$game_player.x},#{$game_player.y} of map #{map.map_id}"
    fired = false
    plan.route.to_a.each { |d| fired = press(d) && $game_map.equal?(map) ? true : fired }
    return unless $game_map.equal?(map) && !fired && off(t.x, t.y) == 1 && @touch[[t.x, t.y]]
    press(DELTA.keys.find { |d| $game_player.x + DELTA[d][0] == t.x && $game_player.y + DELTA[d][1] == t.y })
  end

  # One arrow key: a step, or a bump into what is there; what the tile does then. True when it did something.
  def press(d)
    dx, dy = DELTA[d]
    x = $game_player.x + dx
    y = $game_player.y + dy
    open = $game_player.passable?($game_player.x, $game_player.y, d)
    stand(x, y) if open
    act = @touch[[x, y]]
    act.call if act
    act ? true : false
  end

  # Goes by hand through tiles, each by the shortest way clear of the loops: true once there.
  def walk_clear(tiles)
    tiles.all? do |to|
      seen = { [$game_player.x, $game_player.y] => true }
      queue = seen.keys
      until queue.empty? || seen[to]
        x, y = queue.shift
        DELTA.each do |d, (dx, dy)|
          n = [x + dx, y + dy]
          next if seen[n] || (LOOPS[n[1]] || []).include?(n[0]) || !$game_player.passable?(x, y, d)
          seen[n] = true
          queue.push(n)
        end
      end
      assert seen[to], "no way to #{to.inspect} from #{$game_player.x},#{$game_player.y}"
      stand(*to)
      true
    end
  end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
    moved
  end

  def moved
    PokeAccess::World::Epoch.touch(:tiles)
    World.next_frame
  end

  def off(x, y); ($game_player.x - x).abs + ($game_player.y - y).abs; end
end
