# Beyond DX's boulder plans over the maps' real tiles, read from the game's data: each push of Al-'Aqrab Gym (map 330),
# Mkubwa Mountain (map 265) and Victory Road (maps 204 and 507) is made from a tile the player walks to, onto a free tile,
# and the last leaves each boulder on its switch or in the hole.
class BeyonddxPushesTest < PokeAccessTest
  DELTA = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
  # Each map's tiles from (0,0), '#' shut; ledges as [x, y, the way they are hopped]; sides shut as [x, y, side]; the
  # boulders and what else stands, as [event, x, y].
  AQRAB = ["####################",
           "#...################",
           "#...#.#.........#.##",
           "#...#.#.........#.##",
           "#...#.#...........##",
           "#...#.####.######.##",
           "##.##.####.######.##",
           "##.##.............##",
           "......###...########",
           "......###.#.########",
           "..........###.....##",
           ".#........###.....##",
           ".##...............##",
           ".##...............##",
           ".............#...###",
           "##########........##",
           "##########........##",
           "####################",
           "####################"]
  AQRAB_LEDGES = []
  AQRAB_SHUT = []
  AQRAB_BOULDERS = [[2, 10, 6], [3, 10, 8], [4, 11, 7], [5, 9, 7]]
  AQRAB_PEOPLE = [[12, 14, 14], [16, 2, 7], [17, 2, 6], [19, 7, 10], [20, 13, 2], [21, 0, 8], [22, 2, 2]]
  MKUBWA = ["##############################################",
            "##############################################",
            "##########################################..##",
            "#################################...........##",
            "#################################...#######.##",
            "#################################...#######.##",
            "####################.......######...#######.##",
            "####################.......######.#.#######.##",
            "####################.......######...#######.##",
            "########################...#####.....######.##",
            "########################...#####.....######.##",
            "#####.........##########...#####.....######.##",
            "#####.........##########...#####.....######.##",
            "#####.........##########...#####.....######.##",
            "##.......#...............................##.##",
            "##.......................................##.##",
            "##.....#...#.....#######.................##.##",
            "##...............#######..#############..##.##",
            "##.......#.......#######..#################.##",
            "##...............#######..#############..##.##",
            "##.......#.......#######..#############..##.##",
            "##...............#######..#############..##.##",
            "##.......#.......#######..#############..##.##",
            "##........................#############..##.##",
            "##.......#................#############..##.##",
            "##...............#######.................##.##",
            "##...............#######.................##.##",
            "##############################################",
            "##############################################"]
  MKUBWA_LEDGES = [[20, 14, 6], [20, 15, 6]]
  MKUBWA_SHUT = [[28, 14, 8], [29, 14, 8], [30, 14, 8]]
  MKUBWA_BOULDERS = [[5, 32, 9], [6, 33, 9], [7, 33, 10], [8, 34, 10], [9, 35, 10], [10, 35, 9], [11, 36, 9]]
  MKUBWA_PEOPLE = [[1, 9, 11], [14, 20, 23], [15, 20, 24], [17, 39, 19], [18, 9, 16], [19, 2, 26], [20, 40, 14], [23, 8, 11], [24, 10, 11]]
  ROAD = ["##########################################",
          "##########################################",
          "########.............##########.##......##",
          "########.#.........#.##########.##..###.##",
          "####....##.........#.##########.##..###.##",
          "####.....##.#####.##.##########.##..###.##",
          "####..........#......##.......#.##......##",
          "####..........#.................##..######",
          "####.........###................##..######",
          "####.###############.#########..##......##",
          "####.###############.#########..##......##",
          "####.###...###...###.#########..###.....##",
          "####.###.............####.......###.....##",
          "########.##..##.########................##",
          "########.######.########................##",
          "########.######.########........###.....##",
          "########.##..##.########........###.....##",
          "##..............#########......###########",
          "##########################################",
          "##########################################"]
  ROAD_LEDGES = []
  ROAD_SHUT = [[10, 3, 8], [11, 3, 8], [12, 3, 8], [13, 3, 8], [14, 3, 8], [15, 3, 8], [16, 3, 8], [17, 3, 8], [18, 3, 8]]
  ROAD_BOULDERS = [[1, 37, 9], [2, 17, 12], [11, 28, 7], [12, 27, 6], [13, 26, 7], [14, 27, 8], [15, 25, 6], [16, 24, 7], [17, 25, 8]]
  ROAD_PEOPLE = [[7, 14, 3], [8, 14, 4], [9, 33, 14], [10, 33, 13], [18, 8, 3], [19, 28, 12], [20, 4, 12], [21, 24, 16]]
  ABOVE = ["############################",
           "################......######",
           "################......######",
           "################......######",
           "################..##########",
           "################..##########",
           "################..##########",
           "###..........###..##########",
           "##............#.......######",
           "#.....................######",
           "#.....#####...........######",
           "#.....#####.##..##....######",
           "#.....##.##.##..##.##.######",
           "##....##.##.##..##.##.######",
           "##....##.##.##..##.#########",
           "##....##........##.#########",
           "#.....##..########.#########",
           "#.....##.#########.#########",
           "#.....#######...##.######..#",
           "#..................######..#",
           "##..............############",
           "###............#############",
           "############################"]
  ABOVE_LEDGES = [[14, 12, 2], [15, 12, 2]]
  ABOVE_SHUT = []
  ABOVE_BOULDERS = [[1, 18, 12]]
  ABOVE_PEOPLE = [[5, 15, 18], [7, 5, 14], [8, 19, 8], [9, 26, 19]]

  test "Al-'Aqrab's plan takes the three boulders onto the three switches, the one at the door moved aside first" do
    ends = follow(AQRAB, PokeAccess::BdxAlAqrabGym::PLAN, AQRAB_BOULDERS, AQRAB_PEOPLE, [15, 16])
    assert_equal [[5, 2], [17, 2], [0, 14]], [ends[5], ends[2], ends[4]]
  end

  test "Mkubwa's plan takes the boulder that counts onto its switch, two neighbours moved aside" do
    ends = follow(MKUBWA, PokeAccess::BdxMkubwaMountain::PLAN, MKUBWA_BOULDERS, MKUBWA_PEOPLE, [36, 12], MKUBWA_LEDGES,
                  MKUBWA_SHUT)
    assert_equal [43, 26], ends[10]
  end

  test "Victory Road's plans take each boulder onto its switch, and the one above into the hole by the ledges" do
    road = PokeAccess::BdxVictoryRoad
    assert_equal [39, 2], follow(ROAD, road::EAST, ROAD_BOULDERS, ROAD_PEOPLE, [38, 13], [], ROAD_SHUT)[1]
    assert_equal [2, 17], follow(ROAD, road::WEST, ROAD_BOULDERS, ROAD_PEOPLE, [18, 12], [], ROAD_SHUT)[2]
    assert_equal [8, 12], follow(ABOVE, road::HOLE, ABOVE_BOULDERS, ABOVE_PEOPLE, [18, 11], ABOVE_LEDGES)[1]
  end

  private

  def setup
    super
    was = $VERBOSE
    $VERBOSE = nil
    Harness.load_puzzles("beyonddx")
  ensure
    $VERBOSE = was
  end

  # Plays a plan over a map: before each push the player walks to the tile behind the boulder, and the boulder moves onto
  # a free tile. Answers where each boulder ends.
  def follow(rows, plan, boulders, people, start, ledges = [], shut = [])
    at = {}
    boulders.each { |id, x, y| at[id] = [x, y] }
    standing = people.map { |_id, x, y| [x, y] }
    player = start
    plan.each_with_index do |(id, x, y, d), i|
      dx, dy = DELTA[d]
      assert_equal [x, y], at[id], "push #{i + 1}: boulder #{id}"
      stand = [x - dx, y - dy]
      assert reach?(rows, player, stand, at.values + standing, ledges, shut), "push #{i + 1}: no walk to #{stand.inspect}"
      to = [x + dx, y + dy]
      assert open?(rows, [x, y], d, shut) && !at.values.include?(to) && !standing.include?(to) &&
             ledges.none? { |lx, ly, _w| [lx, ly] == to }, "push #{i + 1}: #{to.inspect} is not free"
      at[id] = to
      player = [x, y]
    end
    at
  end

  # True when a step from a toward d stays on the map, off a shut tile and through open sides.
  def open?(rows, a, d, shut)
    dx, dy = DELTA[d]
    b = [a[0] + dx, a[1] + dy]
    return false if b[1] < 0 || b[1] >= rows.length || b[0] < 0 || b[0] >= rows[b[1]].length
    return false if rows[b[1]][b[0], 1] == "#"
    !shut.include?([a[0], a[1], d]) && !shut.include?([b[0], b[1], 10 - d])
  end

  # True when the player walks from a to b, hopping ledges the way they go.
  def reach?(rows, a, b, taken, ledges, shut)
    seen = { a => true }
    queue = [a]
    until queue.empty?
      c = queue.shift
      return true if c == b
      DELTA.each do |d, (dx, dy)|
        next unless open?(rows, c, d, shut)
        n = [c[0] + dx, c[1] + dy]
        ledge = ledges.find { |lx, ly, _w| [lx, ly] == n }
        if ledge
          next unless ledge[2] == d
          n = [n[0] + dx, n[1] + dy]
        end
        next if seen[n] || taken.include?(n) || rows[n[1]].nil? || rows[n[1]][n[0], 1] == "#"
        seen[n] = true
        queue.push(n)
      end
    end
    false
  end
end
