# Zeta and Omicron's puzzle hints done as they say, over the rooms of the games' own maps (the same floor in both), from
# every tile a player can stand on in every state they can bring the room to: what the assist lists as the right way is
# walked to and used, asked again, until the puzzle is over.
class ZetaomicronHintsTest < PokeAccessTest
  # Rooms by rows: '#' shut, '.' open, 'i' ice open on every side, else the hex digit of the sides that are open (down 1,
  # left 2, right 4, up 8). FROM is the map tile of each one's first character.
  ONEGA = [
    "###..####..###", "###.#....#.###", "###.#....#.###", "##.#.####.#.##", "#..#......#..#", "#...#....#...#",
    "##.#.####.#.##", "###........###", "#####....#####", "###..####..###", "##..#....#..##", "#..#......#..#",
    "#.##.####.##.#", "##..#....#..##", "###.#....#.###", "###.##..##.###", "####......####"
  ].freeze

  IRON = [
    "#################..###..#################", "#################.......#################",
    "#################.......#################", "##################.....##################",
    "##################.....##################", "##################.....##################",
    "##################.....##################", "......############.....##################",
    "........###########...###################", "......#.###########...###################",
    "#.#####.###########...###################", "#.#####.###########...###################",
    "#.#..............##...#############......", "#.#.###.########.##...###########........",
    "#.#.###.########.###.############.#......", "#.#.###.########.###.############.#####.#",
    "#.#.###.########.###.############.#####.#", "#.#.###.#######..###.###..............#.#",
    "#.#.###.########.###.###.###.####.###.#.#", "#.#.###.########.#...###.########.###.#.#",
    "#.#.###.########.#.#.###.########.###.#.#", "#.#.###.########.#.#.###.########.###.#.#",
    "#.#.###..#######...#.###.########.###.#.#", "#.#.###.########.###.###..#######.###.#.#",
    "#.#.###.########.###.###.########.###.#.#", "#.#.###.########.###...#.########.###.#.#",
    "#.#.###.########.###.#.#.#######..###.#.#", "#.#.###.########.###.#.#.########.###.#.#",
    "#.#.###.########.###.#...########.###.#.#", "#.#.###.########.###.###.########.###.#.#",
    "#.#.###.###.####.###.###.########.###.#.#", "#.#.###..............###.########.###.#.#",
    "#.#.################.###.########.###.#.#", "#.#.################.###.########.###.#.#",
    "#.#.################.###.########.###.#.#", "#.#......###########.###.########.###.#.#",
    "#.#......###########.###.####.###.###.#.#", "#........###########..............###.#.#",
    "#.##################.################.#.#", "#.##################.###########......#.#",
    "#.##################.###########......#.#", "#.#################...##########........#",
    "#.#################...#################.#", "#.###############.......###############.#",
    "#.......................................#", "#################.......#################",
    "###################...###################"
  ].freeze

  OCEAN = [
    "#########################################", "######iiiiiiiiii###iii###iii###iii###..##",
    "######iiiiiiiiii###iii###iii###iii###..##", "######ii######ii###iii###iii###iii###..##",
    "######ii######ii###iii###iii###iii###..##", "######ii######ii###iii###iii###iii###..##",
    "######ii######ii###iii###iii###iii###..##", "#...#iii######ii###iii###iii###iii###ii##",
    "#...iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##", "#...iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
    "#########################################"
  ].freeze

  VICTORY = [
    "##############.#######################", "................######################",
    "................######################", "#######i.iiii#####iiiiiiiiiiiiiiiiiii#",
    "##.#####iiiiii####iiiiiiiiiiiiiiiiiii#", "#....##iiiii.i##iiiiiiiiiiiiiiiiiiii##",
    "#....##iiiiiii##iiiiiiiiiiiiiiiiii.ii#", "#....##.i.ii#i###iiiiiiiii......iiiii#",
    "#....##iiiiiii###iiiiiiiii......iiiii#", "#....##iiiiiii###iiiiii.........iiiii#",
    "#....##iiii.ii###i.iiii.........iiiii#", "#....##.iiiiii##iii#iii.........iiiii#",
    "#....###iii#i.##i.iiiii.........iiiii#", "#....##i#..iii##iiiiiiiiiiiiiiiiiiiii#",
    "#######.......##iiiiiiiiiiiiiiiiiiiii#", "#######.......##iiiiiiiiiiiiiiiiiiiii#",
    "########.#######iiiiiiiiiiiiiiiiiiiii#", "#iiii###i#######iiiiiiiiiiiiiiiiiiiii#",
    "#iiiii......ii.iiiiiiiiiiiiiiiiiiiiii#", "#iiiii.....iiiiiiiiiiiiiiiiiiiiiiiiii#",
    "#iiiii.....iiiiiiiiiiiiiiiiiiiiiiiiii#", "#i.iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#",
    "#ii#i#ii#iiiiiiiiiiiiiiiii#iiiiiiiiii#", "#i.iiiiiiiiii.iiiiiiiiiiiiiiiiiiiiiii#",
    "#iiiiiiiiii.iiiiiiiiiiiiiiiiiiiiiiiii#", "#i.iiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.i##",
    "#iiiiiiiiiiiiiiiiiiiiiiii#iiiiiiiiiii#", "#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#",
    "#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#", "#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#",
    "#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#", "#iiiiiiiiiii.iiiiiiiiiiiiiiiiiiiiiiii#",
    "#iiiiiiiiiiiiiiiiii.iiiiiiiiiiii#iiii#", "#.iiiiiiiiiiiiiiii#iiiiiii#iiiiiiiiii#",
    "#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#", "#iiiiiiiiiiiiii#iiiiiiiiiiiiiiiiiiiii#",
    "#iiiiiiiiiii....#.iiiiiiiiiiiiiiiii#i#", "#iiiiii#iii.......iiiiiiiiiiiiiiiii.i#",
    "#iii#iiiiii.......iiiiiiiiiiiiiiiiiii#", "###############i######################"
  ].freeze

  GEVURAH = [
    "#######.###########", "#........##########", "#........#....#..##", "#..#######.#.....##", "#..#.............##",
    "#..#.#...........##", "#..#........#..#.##", "#..777777#.#777777#", "#........#.#......#", "#........#.#......#",
    "##########.#####.##", "###.....#....#...##", "##...............##", "##.....#...#....###", "##.#.............##",
    "#777773.5777777777#"
  ].freeze

  YESOD = [
    "###.####.####.##", "##........#....#", "#............#.#", "#..#####7##....#", "7#.#...#.###.#.#",
    "##.#...#.###...#", "##.....#.##..#.#", "##....##.##....#", "##..#.##.##.####", "#####.#...#.#.##",
    "#####.#...#.#.##", "#####.#...#.#.##", "#7###.#...#.#.#7", "7####.#...#.#.##", "####......#.#.##",
    "####......###.##", "####..........##", "##777773.577777#"
  ].freeze
  FROM = { :ONEGA => [3, 3], :IRON => [6, 14], :OCEAN => [20, 9], :VICTORY => [11, 9], :GEVURAH => [11, 8],
           :YESOD => [10, 11] }.freeze
  SIDES = { 2 => 1, 4 => 2, 6 => 4, 8 => 8 }.freeze
  STEPS = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }.freeze
  ARROWS = { "S" => 2, "W" => 4, "E" => 6, "N" => 8 }.freeze

  # Onega Gym's floor pads: tile => where it carries.
  PADS = { [15, 8] => [8, 5], [6, 5] => [14, 6], [12, 15] => [7, 3], [7, 3] => [12, 15], [14, 6] => [6, 5],
           [4, 15] => [9, 13], [9, 13] => [8, 16], [8, 16] => [9, 13], [11, 16] => [12, 6], [12, 6] => [11, 16],
           [11, 5] => [11, 16], [13, 18] => [10, 16], [5, 16] => [14, 16], [14, 16] => [5, 16], [6, 18] => [10, 13],
           [10, 13] => [6, 18], [11, 8] => [15, 15], [15, 15] => [11, 8], [12, 12] => [8, 8], [8, 8] => [12, 12],
           [7, 6] => [9, 16], [7, 15] => [4, 8], [4, 8] => [7, 15], [5, 9] => [7, 12], [7, 12] => [5, 9],
           [5, 6] => [8, 16], [14, 9] => [15, 15] }.freeze
  PAD_IDS = { 5 => [15, 8], 6 => [6, 5], 8 => [12, 15], 11 => [4, 15], 13 => [8, 16], 17 => [13, 18], 20 => [6, 18],
              24 => [12, 12], 26 => [7, 6], 28 => [4, 8] }.freeze

  # The Iron Chamber's conveyors: tile => the way and tiles each moves the player, and after a switch, the way it moves
  # them once that is on. Only the tile a move ends on moves them again. Then its plates, event => [tile, switch].
  CONVEYORS = {
    [22, 58] => ["E1"], [30, 58] => ["W1"], [44, 55] => ["E1"], [45, 55] => ["S3"], [45, 58] => ["W15"],
    [8, 51] => ["W1"], [7, 51] => ["S7"], [7, 58] => ["E15"], [26, 51] => ["E9", 279, "N6"],
    [26, 45] => ["W4", 280, "N6"], [26, 39] => ["E2", 281, "N6"], [26, 33] => ["W2", 282, "N5"],
    [39, 31] => ["N4", 279, "E4"], [13, 26] => ["N4", 281, "W4"], [7, 44] => ["S7"], [7, 37] => ["S7"],
    [7, 30] => ["S7"], [7, 24] => ["S6"], [26, 54] => ["N3"], [26, 28] => ["N1"], [22, 45] => ["W5"],
    [13, 45] => ["N3"], [13, 42] => ["N3"], [13, 39] => ["N3"], [13, 35] => ["N2"], [13, 33] => ["N3"],
    [13, 30] => ["N4"], [13, 22] => ["W2"], [9, 26] => ["S23"], [24, 33] => ["S3"], [24, 36] => ["W2"],
    [22, 36] => ["N5"], [22, 26] => ["W4"], [28, 39] => ["S3"], [28, 42] => ["E2"], [30, 42] => ["N5"],
    [30, 36] => ["N5"], [30, 31] => ["E4"], [39, 51] => ["N7"], [39, 44] => ["N4"], [39, 39] => ["N8"],
    [39, 27] => ["E2"], [43, 31] => ["S22"], [45, 29] => ["S10"], [45, 39] => ["S10"], [45, 49] => ["S6"],
    [36, 51] => ["E3"], [16, 45] => ["W3"], [35, 31] => ["E4"], [22, 30] => ["N4"], [34, 51] => ["E1"],
    [39, 41] => ["N1"], [33, 31] => ["E1"], [30, 38] => ["N1"], [43, 52] => ["S1"], [40, 27] => ["E1"],
    [9, 48] => ["S1"], [18, 45] => ["W1"], [13, 37] => ["N1"], [22, 32] => ["N1"], [19, 26] => ["W1"],
    [17, 26] => ["W4"], [12, 22] => ["W1"], [18, 26] => ["W1"]
  }.freeze
  PLATES = { 53 => [[45, 27], 279], 54 => [[7, 22], 280], 55 => [[39, 54], 281], 56 => [[13, 50], 282] }.freeze

  # The Ocean Chamber's priests, event => [tile, the switch beating them turns on, the blocks that takes away].
  PRIESTS = { 15 => [[34, 13], 286, [[34, 12], [35, 12]]], 16 => [[29, 11], 287, [[28, 11], [28, 10]]],
              17 => [[27, 14], 288, [[36, 18], [36, 17], [26, 15]]], 18 => [[40, 10], 289, [[42, 17], [42, 18]]],
              19 => [[46, 10], 290, [[48, 18], [48, 17]]], 20 => [[52, 10], 291, [[54, 17], [54, 18]]] }.freeze
  OCEAN_PLATE = [58, 10]

  # The holes of Victory Road's ice.
  HOLES = [[46, 46], [45, 34], [45, 15], [29, 19], [28, 21], [25, 27], [22, 27], [22, 33], [24, 32], [23, 40], [30, 41],
           [12, 42], [13, 34], [13, 32], [13, 30], [20, 22], [21, 22], [24, 21], [22, 19], [20, 16], [18, 16], [19, 12],
           [23, 14]].freeze

  # The Timelocked Temple's rooms: [map, the events that lead out of it, some of its tiles, its corners among them], and
  # where each of those events leaves the player; :hm is the item.
  ROOMS = [
    [462, [1, 2, 3], [[5, 5], [31, 33], [19, 6]]],
    [463, [2, 5, 6], [[5, 5], [31, 31], [29, 33], [15, 18]]],
    [466, [1, 3, 5], [[5, 5], [31, 31], [29, 33], [26, 23]]],
    [464, [1, 5], [[5, 11], [16, 16], [12, 15]]],
    [463, [1], [[5, 12], [11, 13], [10, 14], [7, 13]]],
    [463, [3], [[22, 5], [31, 10], [31, 8]]],
    [462, [4, 6, 7], [[23, 5], [31, 8], [29, 8]]],
    [465, [2, 4, 5, 6], [[5, 30], [31, 33], [23, 5], [31, 26]]]
  ].freeze
  DOORS = { 462 => { 3 => [463, 25, 23], 4 => [463, 23, 7], 6 => [465, 31, 6], 7 => :hm },
            463 => { 1 => [464, 8, 14], 2 => [462, 23, 23], 3 => [462, 25, 7], 5 => [466, 7, 7] },
            464 => { 1 => [463, 11, 13], 5 => [463, 28, 7] },
            465 => { 2 => [463, 23, 7], 4 => [462, 31, 6] },
            466 => { 1 => [464, 8, 14], 3 => [462, 23, 23], 5 => [463, 7, 7] } }.freeze

  # Each language's words for the arrows in Gevurah's hint.
  WORDS = { :es => { "derecha" => 6, "abajo" => 2, "arriba" => 8, "izquierda" => 4 },
            :en => { "right" => 6, "down" => 2, "up" => 8, "left" => 4 },
            :fr => { "\u00e0 droite" => 6, "en bas" => 2, "en haut" => 8, "\u00e0 gauche" => 4 },
            :de => { "rechts" => 6, "runter" => 2, "hoch" => 8, "links" => 4 },
            :pl => { "w prawo" => 6, "w d\u00f3\u0142" => 2, "w g\u00f3r\u0119" => 8, "w lewo" => 4 },
            :pt => { "\u00e0 direita" => 6, "para baixo" => 2, "para cima" => 8, "\u00e0 esquerda" => 4 } }.freeze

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

  test "Onega Gym's listed pads lead to Gideon from every tile of every room, those a wrong pad leaves in included" do
    on_map(106)
    PAD_IDS.each { |id, at| touch(id, at) }
    step = lambda { |x, y, d| (to = walked(:ONEGA, x, y, d)) && (PADS[to] || to) }
    tiles = everywhere([9, 19], step)
    assert_operator tiles.length, :>, 70
    tiles.each do |start|
      at = start
      hops = 0
      until at[1] <= 5 && at[0].between?(8, 11)
        way = right_way(at)
        assert_equal 1, way.length, "from #{at.inspect}"
        assert room(at, :ONEGA).include?(way[0]), "#{way[0].inspect} is not in the room of #{at.inspect}"
        at = PADS[way[0]]
        hops += 1
        assert hops <= 6, "from #{start.inspect}"
      end
    end
  end

  test "the Iron Chamber's listed plates are each within reach of the conveyors as the last one left them, up to David" do
    on_map(623)
    PLATES.each { |id, (at, _sw)| touch(id, at) }
    starts = [[26, 60]]
    PLATES.each_value do |at, sw|
      tiles = starts.map { |s| everywhere(s, method(:conveyed)) }.flatten(1).uniq
      refute tiles.include?([26, 17]), "David waits past the four"
      tiles.each { |tile| assert_equal [at], right_way(tile), "from #{tile.inspect}" }
      assert_empty tiles - leading(tiles, method(:conveyed)) { |to| to == at }, "no way to #{at.inspect}"
      $game_switches[sw] = true
      starts = tiles
    end
    assert_nil PokeAccess::Puzzles.info_line
    tiles = starts.map { |s| everywhere(s, method(:conveyed)) }.flatten(1).uniq
    assert_empty tiles - leading(tiles, method(:conveyed)) { |to| to == [26, 17] }, "no way to David"
  end

  test "the Ocean Chamber lists each priest as the ice lets the player beside them, then the plate that ends it" do
    on_map(628)
    PRIESTS.each { |id, (at, _sw, _blocks)| put(id, at, :sprite => "trchar035") }
    touch(14, OCEAN_PLATE, :tile_id => 455)
    starts = [[22, 17]]
    PRIESTS.each_value do |at, sw, _blocks|
      tiles = starts.map { |s| everywhere(s, method(:slid)) }.flatten(1).uniq
      tiles.each { |tile| assert_equal [at], right_way(tile), "from #{tile.inspect}" }
      beside = leading(tiles, method(:slid)) { |x, y| (x - at[0]).abs + (y - at[1]).abs == 1 }
      assert_empty tiles - beside, "no way beside #{at.inspect}"
      assert_equal t(:zo_ocean_hint), PokeAccess::Puzzles.info_line
      $game_switches[sw] = true
      starts = tiles
    end
    tiles = starts.map { |s| everywhere(s, method(:slid)) }.flatten(1).uniq
    tiles.each { |tile| assert_equal [OCEAN_PLATE], right_way(tile) }
    assert_empty tiles - leading(tiles, method(:slid)) { |to| to == OCEAN_PLATE }, "no way to the plate"
    $game_switches[292] = true
    assert_nil PokeAccess::Puzzles.info_line
    on_map(620)
    $game_switches[292] = false
    touch(2, [22, 17])
    assert_equal [[22, 17]], right_way([23, 8])
    assert_equal t(:zo_ocean_water_hint), PokeAccess::Puzzles.info_line
    $game_switches[292] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the Inferno Chamber's hints light both rows and turn the bridge to Neal, whatever the gems and the bridge stood at" do
    gems = { [59, 15] => [86, 0], [57, 15] => [86, 1], [58, 15] => [86, 2], [58, 21] => [87, 0], [59, 21] => [87, 1], [57, 21] => [87, 2] }
    [0, 1, 2, 3].product([0, 1, 2], [0, 1, 2]).each do |bridge, yellow, red|
      on_map(619)
      { 111 => [59, 15], 112 => [58, 15], 113 => [57, 15], 114 => [59, 21], 115 => [57, 21], 116 => [58, 21] }.each { |id, at| put(id, at) }
      { 85 => bridge, 86 => yellow, 87 => red }.each { |v, n| $game_variables[v] = n }
      (6 - yellow - red).times do
        way = right_way([41, 19])
        assert_equal 1, way.length
        var, turn = gems[way[0]]
        $game_variables[85] = var == 86 ? 3 : 1
        assert_equal turn, $game_variables[var], "#{way.inspect} is the next of its row"
        assert_equal way, right_way([58, var == 86 ? 14 : 22]), "the same one once beside it"
        $game_variables[var] += 1
        $game_switches[var == 86 ? 277 : 276] = true if $game_variables[var] == 3
      end
      assert_empty right_way([41, 19])
      left = (0..3).find { |n| PokeAccess::Puzzles.info_line.to_s.include?(t(:zo_inferno_bridge_hint, :n => n)) }.to_i
      assert_equal 2, ($game_variables[85] + left) % 4, "west"
      $game_variables[85] = 2
      assert_nil PokeAccess::Puzzles.info_line
    end
  end

  test "the Timelocked Temple's listed way leads to the HM from every room, the small one up the stairs of 464 included" do
    ROOMS.each do |start|
      start[2].each do |tile|
        at = [start[0]] + tile
        hops = 0
        until at == :hm
          map, x, y = at
          on_map(map)
          DOORS[map].each_key { |id| put(id, [id, 0]) }
          way = right_way([x, y])
          assert_equal 1, way.length, "at #{at.inspect}"
          id = way[0][0]
          here = ROOMS.find { |m, _evs, tiles| m == map && tiles.include?([x, y]) }
          assert here[1].include?(id), "event #{id} is out of reach at #{at.inspect}" if here
          at = DOORS[map][id]
          hops += 1
          assert hops <= 6, "from #{start.inspect}"
        end
      end
    end
  end

  test "Victory Road says which arrow falls only at the stops of its ice with no other way, and it does fall" do
    on_map(266)
    slide = lambda { |x, y, d| (to = slides(x, y, d, HOLES)) == :hole ? nil : to }
    stops = everywhere([25, 47], slide) | everywhere([24, 24], slide)
    assert_operator stops.length, :>, 200
    ways = leading(stops, slide) { |_x, y| y <= 11 }
    stops.each do |stop|
      at = stop
      open = ways.include?(stop)
      said = arrow_said(at)
      assert_equal open, said.nil?, "at #{stop.inspect}"
      3.times { at = at.is_a?(Array) && (d = arrow_said(at)) ? slides(at[0], at[1], d, HOLES) : at }
      assert_equal :hole, at, "the arrows from #{stop.inspect}" unless open
    end
    PokeAccess::Config.puzzle_assist = false
    place([47, 33])
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Gevurah's steps, in every language, run from the stone to the gap within its burst and end facing it" do
    WORDS.each do |lang, words|
      said = PokeAccess::I18n.entry(lang, "zo_gevurah_hint", nil)
      legs = said.scan(/(\d+) (#{words.keys.join('|')})/).map { |n, w| [n.to_i, words[w]] }
      at = [17, 13]
      frames = 0
      facing = 4
      legs.each do |n, d|
        frames += 3 unless d == facing
        facing = d
        n.times do
          at = walked(:GEVURAH, at[0], at[1], d)
          refute_nil at, "#{lang}: a wall on the way"
          frames += 5
        end
      end
      assert_equal [[23, 17], 4], [at, facing], lang.to_s
      assert_operator frames, :<, 160, lang.to_s
    end
    refute_nil walked(:GEVURAH, 19, 17, 4), "the gap's other side"
  end

  test "Yesod's boulder says how to start over only where no push takes it to its hole" do
    on_map(427)
    boulder = { 5 => [15, 24], 7 => [14, 18], 8 => [23, 14], 9 => [22, 13] }
    with_room(:YESOD) do |world|
      { [15, 24] => nil, [15, 20] => nil, [15, 15] => :zo_yesod_restart }.each do |at, want|
        boulders(world, boulder.merge(5 => at))
        assert_equal [want], [PokeAccess::ZOSephirot.stuck_hint(5, [13, 17])], "at #{at.inspect}"
      end
      boulders(world, boulder)
      cut_short { assert_nil PokeAccess::ZOSephirot.stuck_hint(5, [13, 17]), "nor where the search ran out of time" }
      boulders(world, boulder.merge(5 => [13, 17]), [5])
      plan = PokeAccess::Routes::Planner.carry(world.events[8], [21, 14, 21, 14])
      assert_equal [:assisted, 8], [plan.kind, plan.gate[:ev].id], "the boulder already in its hole is in nobody's way"
    end
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # Runs the block with every plan to push a boulder stopped by the clock.
  def cut_short
    planner = PokeAccess::Routes::Planner
    real = planner.method(:carry)
    planner.define_singleton_method(:carry) { |*_a| PokeAccess::Routes::Plan.new(:cut) }
    yield
  ensure
    planner.define_singleton_method(:carry, real)
  end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Whether d is open on the tile (x, y) of a room, the hex digit or the mark of its rows.
  def open?(room, x, y, d)
    fx, fy = FROM[room]
    return false if x < fx || y < fy
    c = (self.class.const_get(room)[y - fy] || "")[x - fx, 1].to_s
    return false if c.empty? || c == "#"
    c == "." || c == "i" || (c.hex & SIDES[d]) != 0
  end

  # The tile a step from (x, y) toward d gets to in a room, nil where it is shut.
  def walked(room, x, y, d)
    nx = x + STEPS[d][0]
    ny = y + STEPS[d][1]
    open?(room, x, y, d) && open?(room, nx, ny, 10 - d) ? [nx, ny] : nil
  end

  # Every tile got to from start by step, a lambda of (x, y, d) answering the tile a press ends on or nil.
  def everywhere(start, step)
    seen = { start => true }
    queue = [start]
    while (x, y = queue.shift)
      [2, 4, 6, 8].each do |d|
        to = step.call(x, y, d)
        next if to.nil? || seen[to]
        seen[to] = true
        queue.push(to)
      end
    end
    seen.keys
  end

  # Those of tiles from which presses, each as step answers, get to one the block takes.
  def leading(tiles, step)
    out = {}
    tiles.each { |at| out[at] = true if yield(at) }
    onto = {}
    tiles.each { |at| [2, 4, 6, 8].each { |d| (to = step.call(at[0], at[1], d)) && (onto[to] ||= []).push(at) } }
    queue = out.keys
    while (at = queue.shift)
      (onto[at] || []).each do |from|
        next if out[from]
        out[from] = true
        queue.push(from)
      end
    end
    out.keys
  end

  # The tiles of the room (x, y) is in, its pads' too, none stepped off.
  def room(at, name)
    everywhere(at, lambda { |x, y, d| PADS[[x, y]] && [x, y] != at ? nil : walked(name, x, y, d) })
  end

  # A press in the Iron Chamber: the step, then what its conveyors do with the player, whichever way they run now.
  def conveyed(x, y, d)
    at = walked(:IRON, x, y, d)
    guard = 0
    while at && (moves = CONVEYORS[at])
      way = moves[1] && $game_switches[moves[1]] ? moves[2] : moves[0]
      way[1..-1].to_i.times { at = walked(:IRON, at[0], at[1], ARROWS[way[0, 1]]) or flunk("a conveyor runs into a wall") }
      guard += 1
      flunk("conveyors without an end") if guard > 60
    end
    at
  end

  # A press on the Ocean Chamber's ice, the priests and the blocks still there stopping it.
  def slid(x, y, d)
    shut = PRIESTS.values.map { |at, sw, blocks| [at] + ($game_switches[sw] ? [] : blocks) }.flatten(1)
    glide(:OCEAN, x, y, d) { |to| shut.include?(to) ? :shut : nil }
  end

  # A press on Victory Road's ice: where it stops, or :hole.
  def slides(x, y, d, holes)
    glide(:VICTORY, x, y, d) { |to| holes.include?(to) ? :hole : nil }
  end

  # A step and the slide after it, the block telling a tile that is shut or ends it (its answer then); nil for none.
  def glide(room, x, y, d)
    at = nil
    cur = [x, y]
    fx, fy = FROM[room]
    while (to = walked(room, cur[0], cur[1], d))
      what = yield to
      return at if what == :shut
      return what if what
      at = cur = to
      break unless self.class.const_get(room)[to[1] - fy][to[0] - fx, 1] == "i"
    end
    at
  end

  # The arrow the info key tells to press on Victory Road's ice at a tile, as a direction; nil while it says nothing.
  def arrow_said(at)
    place(at)
    line = PokeAccess::Puzzles.info_line
    return nil if line.nil?
    { 2 => :dir_down, 4 => :dir_left, 6 => :dir_right, 8 => :dir_up }.find { |_d, k| line == t(:zo_ice_dead_end, :dir => t(k)) }[0]
  end

  # Turns off every flag these puzzles read.
  def clear_flags
    [4, 5, 172, 196, 276, 277, 279, 280, 281, 282, 284, 286, 287, 288, 289, 290, 291, 292].each { |i| $game_switches[i] = false }
    [85, 86, 87].each { |i| $game_variables[i] = 0 }
    $game_self_switches = {}
  end

  # Puts the player on map with the assist on, nothing placed and every flag off.
  def on_map(map)
    self.class.declared ||= begin
      Harness.load_puzzles("zetaomicron")
      mechanics.instance_variable_get(:@defs).dup
    end
    mechanics.instance_variable_get(:@defs)[map] = self.class.declared[map]
    PokeAccess::Config.puzzle_assist = true
    World.clear_events
    clear_flags
    $game_map.map_id = map
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # An event at a tile with the trigger, sprite and tile of opts.
  def put(id, at, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => at[0], :y => at[1], :tile_id => opts.fetch(:tile_id, 0),
                                             :pages => [page])
    World.next_frame
  end

  # An event at a tile that fires as it is stepped on.
  def touch(id, at, opts = {}); put(id, at, opts.merge(:trigger => 1)); end

  # Stands the player on a tile.
  def place(at)
    $game_player.x, $game_player.y = at
    World.next_frame
  end

  # The tiles listed as the right way from where the player stands at.
  def right_way(at)
    place(at)
    PokeAccess::Puzzles.category_targets.select { |tg| tg.name == t(:puzzle_right_way) }.map { |tg| [tg.x, tg.y] }
  end

  # Runs the block on a room of ROWS as the map, at its own coordinates, the player at the room's south door.
  def with_room(name)
    fx, fy = FROM[name]
    rows = ["#" * (fx + 20)] * fy + self.class.const_get(name).map { |r| "#" * fx + r }
    rows[27] = rows[27][0, 18] + "@" + rows[27][19..-1]
    with_tile_world(rows) do |world|
      test = self
      world.define_singleton_method(:passable?) do |x, y, d = 0, *_|
        d == 0 ? cell(x, y) != "#" : test.send(:open?, name, x, y, d)
      end
      yield world
    end
  end

  # Yesod's boulders where they stand, each let on by the game as its strict step has it, those done spent in their holes:
  # named still, with nothing drawn and walked through.
  def boulders(world, at, done = [])
    world.events = {}
    at.each do |id, (x, y)|
      spent = done.include?(id)
      list = spent ? [TestCmd.new(0, [])] : [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0, [])]
      page = TestPage.new(:trigger => spent ? 0 : 1, :sprite => spent ? "" : "Object boulder", :through => spent, :list => list)
      ev = TestGameEvent.new(:id => id, :name => "Boulder", :x => x, :y => y, :pages => [page])
      ev.through = spent
      ev.define_singleton_method(:blocking) { !through }
      test = self
      ev.define_singleton_method(:passableStrict?) do |ex, ey, d|
        to = test.send(:walked, :YESOD, ex, ey, d)
        !to.nil? && world.events.values.none? { |e| e.blocking && [e.x, e.y] == to }
      end
      world.events[id] = ev
    end
    PokeAccess::Pathfinder.invalidate_cache(true)
    World.next_frame
  end
end
