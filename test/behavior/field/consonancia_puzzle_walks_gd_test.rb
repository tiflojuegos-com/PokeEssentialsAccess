# Pokemon Consonancia's puzzles walked by what the assist says and nothing else, over the game's own floors and doors: the
# glass tiles of the Karulina Tower run by run, the gears of Elektra's first room from every turn they can be found in,
# the pen of Rifo's Mudbray with the animal behind and every place where the animal can shut the player in, and the way of
# the Praula Fortress, the Ushiromiya mansion, Alik's palace and the Folieca Jungle from every room to its end. Gamedata
# pass.
class ConsonanciaPuzzleWalksGdTest < PokeAccessTest
  MAPS = [153, 199, 200, 201, 202, 231, 265, 266, 267, 278, 457, 458, 459, 460, 517, 518, 519]
  MOVES = { :dir_up => [0, -1], :dir_down => [0, 1], :dir_left => [-1, 0], :dir_right => [1, 0] }
  HOLES = [[6, 18], [6, 19], [7, 14], [9, 19], [10, 14], [12, 13], [14, 19], [15, 13], [16, 13], [17, 15], [17, 16]]

  # The floor of Elektra's first room, from column 3 and row 3, at each turn of its gears.
  GEARS = [["########.#########", "######.....#######", "#######....#######", "######.....#######", "######.....#######",
            "##############.###", "#..#####.......###", "##.#####.#########", "#####............#", "#####............#",
            "#####..........###", "#####.#..##..#####", "#####........#####", "#####........#####", "#######...########"],
           ["########.#########", "######.....#######", "#######....#######", "######.....#######", "######.....#######",
            "##################", "##.......#.....###", "##.#####.#####.###", "#####............#", "#####............#",
            "#####..........###", "#####.#..##..#####", "#####........#####", "#####........#####", "#######...########"],
           ["########.#########", "######.....#######", "#######....#######", "######.....#######", "######.....#######",
            "##.#####.#########", "##.......#####..##", "##############.###", "#####............#", "#####............#",
            "#####..........###", "#####.#..##..#####", "#####........#####", "#####........#####", "#######...########"],
           ["########.#########", "######.....#######", "#######....#######", "######.....#######", "######.....#######",
            "##.#####.#####.###", "#..#####.....#..##", "##################", "#####............#", "#####............#",
            "#####..........###", "#####.#..##..#####", "#####........#####", "#####........#####", "#######...########"]]
  # The floor of Rifo's gym, from column 2 and row 9: its three parts with their pens, the gates between them open.
  FARM = %w[
    #######################################.....
    #######################################.....
    #######################################.....
    #########################################.
    ########################################...##...##...##...##...
    #######################################.........................
    ########################################.##...........##......
    ##################################################...
    #############################################............
    #######################################.........................
    #######################################..###.###..#.....#.##....
    #######################################..###.........##...###...
    #########################################...........###......##.
    #######################################.......###.#.....###.....
    ########################################.##...###.......###.....
    ########################...############.......................#####..
    ########################.................###.#......##.....#.........
    #########################......................##....................
    ##################################################...
    ############################################...............
    ##############################################..##...##.
    ##################################################...
    ##################################################...
    ##################################################...
    ##################################################...
    ##################################################...
    ##################################################...
    ##################################################...
    ##############################################...........
    ##################################################....
    ##################################################...
    ###################################################..
    ##################################################...
    ##################################################...
    ##################################################..
    ###############.....##################.....#######...
    ###############.....##################.....#######...
    ###############.....##################.....########..
    #################.######################.#########...
    #...##...##...##...###############...##...##...###...
    ....................#############...............##..
    #...##..............##############.##.........####...
    ########....###########################...########...
    #.................#####################........###...
    ###...........####..######...................##........
    #######.......#.........................#...#.........
    ######..##.###.............######........#.......##.
    .##........####.....#############.....##......#.......
    ......#............##############..#.#..........
    ##.#.....##......#################....###...
    ##..................#############...#.###.
    ####..###########################.##........#...
    ................##################..............
    ....................##################...#......
    #..##.........##.#######################.###...........
    #######.....############################......#.......
    #######.....
    ########..
    #######.....
    ########...
    ########...
  ].freeze

  # Where the doors, stairs and teleporters the assist sends to lead, as [map, event] => [map, x, y].
  PRAULA = { [457, 10] => [457, 76, 8], [457, 14] => [457, 54, 9], [457, 17] => [457, 6, 14], [457, 20] => [458, 11, 7],
             [458, 17] => [458, 29, 11], [458, 19] => [457, 41, 9], [457, 22] => [458, 36, 7], [458, 18] => [458, 5, 7],
             [458, 16] => [457, 9, 9], [457, 18] => [457, 58, 14], [457, 16] => [457, 69, 8], [457, 12] => [457, 50, 30],
             [457, 15] => [457, 71, 8], [459, 16] => [458, 16, 7], [457, 8] => [458, 36, 25], [458, 6] => [458, 94, 11],
             [458, 15] => [459, 85, 6], [459, 12] => [459, 45, 33], [459, 15] => [460, 5, 19], [460, 7] => [460, 2, 41],
             [460, 10] => [460, 48, 39], [457, 9] => [460, 30, 22], [458, 9] => [458, 71, 22], [458, 11] => [458, 71, 32],
             [458, 13] => [458, 22, 42], [459, 9] => [459, 56, 14], [459, 11] => [459, 54, 14] }
  # A tile of each of its rooms: those before the first barrier, and those past it.
  PRAULA_NEAR = [[457, 23, 46], [457, 75, 12], [457, 80, 34], [457, 56, 9], [457, 7, 12], [457, 28, 11], [458, 10, 9],
                 [458, 32, 8], [459, 13, 7]]
  PRAULA_FAR = [[457, 71, 35], [458, 55, 22], [458, 85, 9], [458, 10, 44], [458, 6, 28], [458, 86, 43], [459, 59, 8],
                [459, 69, 31], [459, 79, 30], [459, 46, 32], [460, 5, 19], [460, 13, 44], [460, 48, 38]]
  MANSION = { [199, 13] => [201, 11, 21], [201, 2] => [202, 25, 35], [202, 12] => [201, 14, 6], [201, 7] => [199, 16, 22],
              [200, 2] => [199, 3, 16], [200, 3] => [199, 3, 25], [200, 4] => [199, 42, 16], [200, 5] => [199, 42, 25],
              [200, 6] => [199, 10, 7], [200, 7] => [199, 18, 7], [200, 8] => [199, 27, 7], [200, 9] => [199, 35, 7],
              [202, 8] => [201, 3, 14], [202, 9] => [201, 3, 25], [202, 10] => [201, 25, 14], [202, 11] => [201, 25, 25] }
  MANSION_ROOMS = [[199, 31, 40], [200, 60, 30], [200, 60, 10], [200, 5, 30], [200, 40, 30], [200, 5, 8], [200, 40, 8],
                   [200, 25, 8], [200, 25, 30], [201, 14, 20], [202, 25, 33], [202, 40, 30], [202, 40, 8], [202, 5, 30],
                   [202, 5, 8]]
  PALACE = { [517, 2] => [518, 25, 31], [517, 3] => [518, 39, 31], [517, 4] => [518, 24, 13], [517, 5] => [518, 40, 13],
             [518, 1] => [517, 9, 27], [518, 2] => [517, 35, 27], [518, 3] => [517, 9, 14], [518, 4] => [517, 35, 14],
             [518, 17] => [519, 14, 42], [518, 18] => [519, 37, 42], [518, 19] => [519, 60, 42], [518, 20] => [519, 83, 42],
             [518, 21] => [519, 14, 18], [518, 22] => [519, 37, 18], [518, 23] => [519, 60, 18], [518, 24] => [519, 83, 18],
             [519, 1] => [518, 14, 27], [519, 2] => [518, 18, 27], [519, 3] => [518, 46, 27], [519, 4] => [518, 50, 27],
             [519, 5] => [518, 14, 9], [519, 6] => [518, 18, 9], [519, 7] => [518, 46, 9], [519, 8] => [518, 50, 9] }
  LEADERS = { 12 => 9, 16 => 13, 21 => 17, 26 => 22, 31 => 27, 35 => 32, 39 => 36, 43 => 40 }
  JUNGLE = { [265, 56] => [266, 1, 50], [266, 8] => [265, 58, 21], [266, 99] => [267, 34, 48], [267, 3] => [266, 24, 1] }

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @was = [$game_self_switches, $bag]
    declare_puzzles
    $game_self_switches = {}
    $bag = Bag.new
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $game_self_switches, $bag = @was
    super
  end

  test "the glass is crossed run by run to its last tile and off by the side told, with no tile stepped on twice" do
    glass_room(11, 21)
    assert_equal [106, [12, 21]], walk_glass
    assert_includes info_key, t(:cons_glass_door)
  end

  test "from the rooms before the glass its doorstep is the way on, and off its course the assist sends to start over" do
    glass_room(68, 26)
    assert_includes info_key, t(:cons_glass_away)
    assert_equal [[11, 21]], right_way
    glass_room(11, 21)
    %w[U L U].each { |m| glass_step(PokeAccess::CNKarulina::STEPS[m]) }
    assert_includes info_key, t(:cons_glass_restart)
    refute_includes info_key, t(:cons_glass_rule), "the rule is not said again over the hint"
    glass_step([0, 1])
    assert_equal [0, 11, 22], [cracked.length, $game_player.x, $game_player.y]
    assert_equal [106, [12, 21]], walk_glass
  end

  test "a player who left the glass by its edge goes on from the floor round it, or starts over where the next tile is inside" do
    glass_room(11, 21)
    3.times { |i| glass_step(i == 0 ? [0, -1] : [-1, 0]) }
    stand(153, 9, 21)
    assert_equal [[8, 20]], right_way
    assert_includes info_key, t(:cons_glass_enter, :place => "1 #{t(:dir_left)}, 1 #{t(:dir_up)}")
    order = PokeAccess::CNKarulina.glass_order
    inside = (0...order.length).find { |i| order[i][0] > 6 && order[i][0] < 16 && order[i][1] > 13 && order[i][1] < 19 }
    order[0, inside].each { |x, y| $game_self_switches[[153, @cells.index([x, y]) + 1, "A"]] = true }
    stand(153, 4, 15)
    assert_includes info_key, t(:cons_glass_restart)
    assert_equal 1, right_way.length
    assert_includes cracked, right_way[0]
  end

  test "the gears take the player from the way in to the next room's door from every turn they can be found in" do
    (0..3).each do |turn|
      gears(turn, 11, 17)
      assert(walk_gears, "from turn #{turn}")
    end
  end

  test "Mudbray led to the spot by the hay stops on the middle of the pen, whichever way it breaks its ties" do
    [true, false].each do |sideways|
      stand(231, 21, 56)
      put(2, 21, 55)
      $game_switches[133] = true
      spot = listed.find { |_x, _y, n| n == t(:cons_rifo_pen_spot) }
      assert_equal [19, 45], lead([21, 55], spot[0, 2], sideways)
      $game_switches[133] = false
    end
  end

  test "the animal's place is said as it follows, without the assist too" do
    stand(231, 21, 52)
    put(2, 21, 55)
    $game_switches[133] = true
    PokeAccess::Config.puzzle_assist = false
    frame
    animal = PokeAccess::Data.species_name(:MUDBRAY).to_s
    assert_equal [t(:puzzle_track_rel, :label => animal, :dist => "2 #{t(:dir_down)}")], frame { @events[2].y = 54 }
    refute_includes info_key, t(:cons_rifo_lead, :animal => animal)
  end

  test "a player the animal shuts in a dead end is told so without the assist too, that only an earlier save is left" do
    rifo = PokeAccess::CNRifo
    pen = carrying(2)
    name = PokeAccess::Data.species_name(:WOOLOO).to_s
    PokeAccess::Config.puzzle_assist = false
    rifo::CORNERS.each do |run|
      tiles = rifo.tiles(run)
      (1...tiles.length).each do |i|
        i.times do |j|
          place_both(pen, tiles[i], tiles[j])
          assert_includes info_key, t(:cons_rifo_stuck, :animal => name), "#{tiles[i].inspect} #{tiles[j].inspect}"
        end
        assert shut_for_good?(tiles[i], tiles[i - 1], pen[:spot]), "#{tiles[i].inspect} is no dead end"
      end
    end
    PokeAccess::Config.puzzle_assist = true
    assert_empty listed.select { |_x, _y, n| n == t(:cons_rifo_pen_spot) }, "no way to the pen to list"
    place_both(pen, [54, 28], [53, 28])
    frame
    assert_equal t(:cons_rifo_stuck, :animal => name), frame { place_both(pen, [55, 28], [54, 28]) }.first
  end

  test "in a dead end with a cave's entrance kept, Dig or an Escape Rope is what is left" do
    was = $PokemonGlobal
    $PokemonGlobal = Struct.new(:escapePoint).new([47, 10, 10, 2])
    pen = carrying(0)
    name = PokeAccess::Data.species_name(:MUDBRAY).to_s
    place_both(pen, [16, 52], [15, 52])
    assert_includes info_key, t(:cons_rifo_stuck, :animal => name), "nothing to use it with"
    $bag.add(:ESCAPEROPE)
    assert_includes info_key, t(:cons_rifo_stuck_rope, :animal => name)
    $PokemonGlobal.escapePoint = []
    assert_includes info_key, t(:cons_rifo_stuck, :animal => name)
  ensure
    $PokemonGlobal = was
  end

  test "at the corner of each dead end the assist warns before the step in, and inside to come out, while the animal is in sight" do
    rifo = PokeAccess::CNRifo
    pen = carrying(2)
    name = PokeAccess::Data.species_name(:WOOLOO).to_s
    rifo::CORNERS.each do |run|
      corner, inside = rifo.tiles(run)
      behind = [corner[0], corner[1] + 3]
      place_both(pen, [corner[0], corner[1] + 40], behind)
      frame
      told = frame { place_both(pen, corner, behind) }.join(" ")
      side = t({ "U" => :side_up, "D" => :side_down, "L" => :side_left, "R" => :side_right }[run[2][0, 1]])
      assert_includes told, side
      assert_equal t(:cons_rifo_corner, :animal => name, :side => rifo.corner_sides), told
      assert_equal t(:cons_rifo_inside, :animal => name), frame { place_both(pen, inside, behind) }.first
      PokeAccess::Config.puzzle_assist = false
      refute_includes info_key, t(:cons_rifo_inside, :animal => name)
      PokeAccess::Config.puzzle_assist = true
      place_both(pen, corner, [corner[0], corner[1] + 10])
      assert_includes info_key, t(:cons_rifo_lead, :animal => name), "an animal off the screen does not walk"
    end
  end

  test "where the animal shuts the way with room to draw it out, the tile listed frees it, whichever way it breaks its ties" do
    rifo = PokeAccess::CNRifo
    3.times do |number|
      pen = carrying(number)
      name = PokeAccess::Data.species_name(pen[:species]).to_s
      runs = pen[:turns].values.flatten(1)
      runs.concat(rifo::TURNS.values.flatten(1)) if number == 2
      runs.each do |run|
        me, animal = rifo.tiles(run).last(2).reverse
        [true, false].each do |sideways|
          place_both(pen, me, animal)
          assert_includes info_key, t(:cons_rifo_shut, :animal => name)
          assert_includes info_key, t(:puzzle_right_way_hint)
          assert freed?(pen, me, animal, sideways), "#{me.inspect} #{animal.inspect}"
        end
      end
    end
  end

  test "no step in Mudbray's part shuts the player in for good but from a tile the assist warns on" do
    pen = carrying(0)
    rifo = PokeAccess::CNRifo
    stuck = {}
    farm_reach([19, 50], nil).each_key do |me|
      next if me[0] > 27
      MOVES.values.each do |dx, dy|
        animal = [me[0] + dx, me[1] + dy]
        next if !pen_floor?(animal) || animal == [19, 45] || farm_reach(me, animal).length > 12
        next unless shut_for_good?(me, animal, pen[:spot])
        stuck[[me, animal]] = true
        place_both(pen, me, animal)
        assert_equal :stuck, rifo.plight(pen), "#{me.inspect} #{animal.inspect}"
        place_both(pen, animal, [animal[0] - dx, animal[1] - dy])
        assert_includes [:corner, :inside, :stuck], rifo.plight(pen), "before #{me.inspect}"
      end
    end
    assert_equal 21, stuck.length
  end

  test "every room of the Praula Fortress leads to the card, back to the barrier with it and on to Paolo" do
    pr = PokeAccess::CNPraula
    PRAULA_NEAR.dup.concat(PRAULA_FAR).each do |room|
      fortress
      past_barrier if PRAULA_FAR.include?(room)
      follow(pr, PRAULA, room) { |at| praula_event(at) }
      assert $game_switches[164], "from #{room.inspect}"
    end
    assert_empty pr.way
  end

  test "every room of the mansion leads to the ring, the portrait, the lock, the gold and the chest, and then to nothing" do
    MANSION_ROOMS.each do |room|
      $game_self_switches = {}
      $game_variables[115] = 0
      $bag = Bag.new
      follow(PokeAccess::CNRokkenjima, MANSION, room) { |at| mansion_event(at) }
      assert_nil PokeAccess::CNRokkenjima.link, "from #{room.inspect}"
    end
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Alik's palace leads to the eight leaders, out of each room and to the last door" do
    follow(PokeAccess::CNAlik, PALACE, [517, 22, 38], 60) { |at| palace_event(at) }
    assert $game_self_switches[[517, 16, "A"]]
    assert_equal 8, $game_variables[126]
    assert_empty PokeAccess::CNAlik.way
  end

  test "the jungle leads to the bag first, then to each ingredient left and back, from any of its maps" do
    [[265, 3, 32], [266, 24, 1], [267, 34, 40]].each do |room|
      $game_self_switches = {}
      $game_variables[119] = 0
      $bag = Bag.new
      stand(*room)
      assert_includes info_key, t(:cons_jungle_bag)
      follow(PokeAccess::CNJungle, JUNGLE, room) { |at| jungle_event(at) }
      assert_equal 5, $game_variables[119], "from #{room.inspect}"
    end
  end

  test "a riddle says the letters whose Unown is still unseen, and nothing once its door is open" do
    was = $player
    $player = Object.new
    dex = Object.new
    def dex.seen_form?(_species, _gender, form); ![0, 20].include?(form); end
    $player.define_singleton_method(:pokedex) { dex }
    Object.const_set(:UNOWN_SHAPE, "ABCDEFGHIJKLMNOPQRSTUVWXYZ?!") unless Object.const_defined?(:UNOWN_SHAPE)
    place = PokeAccess::Locator.map_name(382).to_s
    assert_equal PokeAccess.sentences([t(:puzzle_answer, :a => "ARCEUS"), t(:cons_riddle_letters, :list => "A, U", :place => place)]),
                 PokeAccess::CNRiddle.line("ARCEUS")
    assert_equal t(:puzzle_answer, :a => "DESTELLO"), PokeAccess::CNRiddle.line("DESTELLO")
    shut = PokeAccess::CNRiddle.shut(163, [1])
    door = Struct.new(:id).new(1)
    assert shut.call(door)
    $game_self_switches[[163, 1, "A"]] = true
    refute shut.call(door)
  ensure
    $player = was
  end

  private

  # The bag of the test: what it was given.
  class Bag
    def initialize; @items = {}; end
    def add(item); @items[item] = 1; end
    def quantity(item); @items[item] || 0; end
    def has?(item, n = 1); quantity(item) >= n; end
  end

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("consonancia")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player at (x, y) of a map, dropping what was kept of the last one.
  def stand(map, x, y)
    other = $game_map.map_id != map
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    return World.next_frame unless other
    World.clear_events
    @events = {}
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # An event of the map that can be used.
  def put(id, x, y)
    page = TestPage.new(:trigger => 0, :sprite => "x", :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    $game_map.events[id] = (@events ||= {})[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page])
    World.next_frame
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  def info_key; PokeAccess::Info.map_text.to_s; end

  # The puzzles category as [x, y, name].
  def listed; PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }; end

  # The tiles listed as the right way.
  def right_way; listed.select { |_x, _y, n| n == t(:puzzle_right_way) }.map { |x, y, _n| [x, y] }.uniq; end

  # What the info key says in the place of the value of a line's key, or nil when it is not that line.
  def told(key, value)
    info_key[Regexp.new(Regexp.escape(t(key, value => "@@")).sub("@@", "(.+?)")), 1]
  end

  # An offset as the assist words it, as [dx, dy] runs.
  def runs(text)
    text.split(", ").map do |part|
      n, word = part.split(" ", 2)
      dx, dy = MOVES[MOVES.keys.find { |k| t(k) == word }]
      [dx, dy, n.to_i]
    end
  end

  # The glass room with every tile whole and the player at (x, y).
  def glass_room(x, y)
    $game_self_switches = {}
    $game_variables[110] = 0
    @cells = (12..20).map { |cy| (5..17).map { |cx| [cx, cy] } }.flatten(1) - HOLES
    stand(1, 0, 0)
    stand(153, x, y)
    @cells.each_with_index do |(cx, cy), i|
      ev = TestGameEvent.new(:id => i + 1, :x => cx, :y => cy, :pages => [TestPage.new(:trigger => 1, :list => [TestCmd.new(0, [])])])
      $game_map.events[i + 1] = ev
    end
    put(118, 11, 7)
  end

  def cracked; PokeAccess::CNKarulina.cracked; end

  # One step on the glass as its events take it: a whole tile cracks, a cracked one or a hole starts it all over.
  def glass_step(move)
    x = $game_player.x + move[0]
    y = $game_player.y + move[1]
    i = @cells.index([x, y])
    if HOLES.include?([x, y]) || (i && $game_self_switches[[153, i + 1, "A"]])
      $game_self_switches = {}
      $game_variables[110] = 0
      x, y = 11, 22
    elsif i
      $game_self_switches[[153, i + 1, "A"]] = true
      $game_variables[110] += 1
    end
    stand(153, x, y)
  end

  # Crosses the glass by the info key alone, from the floor before it: [tiles stepped on, where it was left].
  def walk_glass
    glass_step([0, -1]) while $game_player.y > 21
    200.times do
      if (legs = told(:cons_glass_next, :place))
        runs(legs).each { |dx, dy, n| n.times { glass_step([dx, dy]) } }
      elsif (side = told(:cons_glass_leave, :dir))
        glass_step(MOVES[MOVES.keys.find { |k| t(k.to_s.sub("dir", "toward").to_sym) == side }])
        return [$game_variables[110], [$game_player.x, $game_player.y]]
      else
        place = told(:cons_glass_enter, :place)
        assert place, info_key
        runs(place).each { |dx, dy, n| n.times { glass_step([dx, dy]) } }
      end
    end
    nil
  end

  # Elektra's first room with its gears at a turn and the player at (x, y).
  def gears(turn, x, y)
    [138, 139, 140].each_with_index { |s, i| $game_switches[s] = turn > i }
    stand(278, x, y)
    { 1 => [11, 18], 2 => [5, 9], 3 => [17, 9], 32 => [11, 3] }.each { |id, (ex, ey)| put(id, ex, ey) } unless @events[32]
    World.next_frame
  end

  # True when (x, y) is floor at the turn the gears stand at.
  def gear_floor?(x, y)
    row = GEARS[PokeAccess::CNElektra.level(278)][y - 3]
    y >= 3 && x >= 3 && row && row[x - 3, 1] == "."
  end

  # Whether the player walks from where they stand to goal over floor, stepping on no button on the way.
  def reaches?(goal, buttons)
    open = [[$game_player.x, $game_player.y]]
    seen = { open[0] => true }
    until open.empty?
      x, y = open.shift
      return true if [x, y] == goal
      next if buttons.include?([x, y]) && seen.size > 1 && [x, y] != [$game_player.x, $game_player.y]
      MOVES.values.each do |dx, dy|
        n = [x + dx, y + dy]
        next if seen[n] || !gear_floor?(*n)
        seen[n] = true
        open.push(n)
      end
    end
    false
  end

  # Crosses the gear room by the info key alone: true once the door is said and walked to.
  def walk_gears
    buttons = [[5, 9], [17, 9]]
    12.times do
      here = [$game_player.x, $game_player.y]
      turn = PokeAccess::CNElektra.level(278)
      if info_key.include?(t(:cons_gear_exit))
        return reaches?([11, 3], buttons) && right_way == [[11, 3]]
      elsif info_key.include?(t(:cons_gear_reset))
        return false unless reaches?([11, 17], buttons) && right_way == [[11, 18]]
        gears(0, 11, 17)
      elsif info_key.include?(t(:cons_gear_again))
        gears((turn + 1) % 4, *here)
      else
        to = here.dup
        runs(told(:cons_gear_press, :place)).each { |dx, dy, n| to = [to[0] + dx * n, to[1] + dy * n] }
        return false unless buttons.include?(to) && right_way == [to] && reaches?(to, buttons)
        gears((turn + 1) % 4, *to)
      end
    end
    false
  end

  # Where the animal ends as the player walks from (21, 56), the side the pen is on, to spot, a step whenever it is two
  # tiles away or less; it steps toward the player as the engine does, the longer way first, a tie broken sideways or not.
  def lead(animal, spot, sideways)
    me = [21, 56]
    200.times do
      animal = chase(animal, me, sideways)
      return animal if animal == [19, 45] || (me == spot && chase(animal, me, sideways) == animal)
      next if (animal[0] - me[0]).abs + (animal[1] - me[1]).abs > 2 || me == spot
      me = pen_path(me, spot, animal)[0]
    end
    animal
  end

  def pen_floor?(tile); tile[0] >= 2 && tile[1] >= 9 && (FARM[tile[1] - 9] || "")[tile[0] - 2, 1] == "."; end

  # One step of the animal toward the player.
  def chase(at, me, sideways)
    dx = me[0] - at[0]
    dy = me[1] - at[1]
    across = [at[0] + (dx <=> 0), at[1]]
    along = [at[0], at[1] + (dy <=> 0)]
    first = dx.abs > dy.abs || (dx.abs == dy.abs && sideways) ? [across, along] : [along, across]
    first.find { |tile| tile != at && tile != me && pen_floor?(tile) } || at
  end

  # Every tile the player can walk to in the gym with the animal's tile closed.
  def farm_reach(from, animal)
    seen = { from => true }
    open = [from]
    until open.empty?
      at = open.shift
      MOVES.values.each do |dx, dy|
        n = [at[0] + dx, at[1] + dy]
        next if seen[n] || n == animal || !pen_floor?(n)
        seen[n] = true
        open.push(n)
      end
    end
    seen
  end

  # The tiles the animal can stop at with the player still, whichever way it breaks its ties.
  def rests(animal, me)
    seen = { animal => true }
    open = [animal]
    stops = []
    until open.empty?
      at = open.shift
      ways = [true, false].map { |sideways| chase(at, me, sideways) }.uniq
      stops.push(at) if ways == [at]
      ways.each { |n| open.push(n) if !seen[n] && seen[n] = true }
    end
    stops
  end

  # The pens with their animals and heaps on the map, hay in hand for the one numbered, those before it shut.
  def carrying(number)
    stand(1, 0, 0)
    stand(231, 11, 63)
    pens = PokeAccess::CNRifo::PENS
    pens.each_with_index do |pen, i|
      $game_switches[pen[:carry]] = i == number
      $game_self_switches[[231, pen[:door], "A"]] = i < number
      put(pen[:animal], 0, 0)
    end
    pens[number]
  end

  # Moves the player and the animal of a pen, as one frame.
  def place_both(pen, me, animal)
    @events[pen[:animal]].x, @events[pen[:animal]].y = animal
    stand(231, *me)
  end

  # Whether nothing the player at me walks to draws the animal out of their way to the heap.
  def shut_for_good?(me, animal, heap)
    seen = { [me, animal] => true }
    open = [[me, animal]]
    until open.empty?
      at, beast = open.shift
      return false if farm_reach(at, beast)[heap]
      MOVES.values.each do |dx, dy|
        n = [at[0] + dx, at[1] + dy]
        next if n == beast || !pen_floor?(n)
        rests(beast, n).each { |r| open.push([n, r]) if !seen[[n, r]] && seen[[n, r]] = true }
      end
    end
    true
  end

  # Whether the player who walks to the tile the assist lists while the animal shuts the way ends with it open.
  def freed?(pen, me, animal, sideways)
    20.times do
      place_both(pen, me, animal)
      return true if animal == [pen[:spot][0], pen[:spot][1] + 1] || (right_way.empty? && farm_reach(me, animal)[pen[:spot]])
      to = right_way[0] || me
      return false unless farm_reach(me, animal)[to]
      me = pen_path(me, to, animal)[0] unless to == me
      animal = chase(animal, me, sideways)
    end
    false
  end

  # The player's shortest way over the pen's floor, the animal's tile closed.
  def pen_path(from, to, animal)
    prev = { from => nil }
    open = [from]
    until open.empty?
      at = open.shift
      break if at == to
      MOVES.values.each do |dx, dy|
        n = [at[0] + dx, at[1] + dy]
        next if prev.key?(n) || n == animal || !pen_floor?(n)
        prev[n] = at
        open.push(n)
      end
    end
    path = [to]
    path.unshift(prev[path[0]]) while prev[path[0]] && prev[path[0]] != from
    path
  end

  # Goes on from a room by the first event a puzzle's way gives, through links, the block doing what any other does, until
  # there is no way left.
  def follow(puzzle, links, room, limit = 40)
    stand(*room)
    limit.times do
      id = puzzle.way.first
      return unless id
      at = [$game_map.map_id, id]
      links[at] && !blocked_link?(at) ? stand(*links[at]) : yield(at)
    end
    flunk "no end from #{room.inspect}"
  end

  # Doors that open only once something else is done.
  def blocked_link?(at)
    at == [202, 13] && !$game_self_switches[[202, 13, "A"]]
  end

  # The fortress as the player comes in, its card and barriers untouched.
  def fortress
    $game_self_switches = {}
    [163, 164].each { |s| $game_switches[s] = false }
    $bag = Bag.new
  end

  # The fortress with the card taken and the first barrier open.
  def past_barrier
    praula_event([457, 29])
    praula_event([457, 43])
    praula_event([457, 23])
  end

  # What the fortress' ball, scene, barriers and Paolo do.
  def praula_event(at)
    case at
    when [457, 29]
      $bag.add(:ELECTRONICCARD)
      $game_self_switches[[457, 43, "A"]] = true
    when [457, 43]
      $game_switches[163] = true
      stand(457, 38, 11)
    when [460, 38] then $game_switches[164] = true
    else
      lower = PokeAccess::CNPraula::BARRIERS[at[0]][1]
      assert_includes lower, at[1]
      assert $bag.has?(:ELECTRONICCARD)
      lower.each { |id| $game_self_switches[[at[0], id, "A"]] = true }
    end
  end

  # What the mansion's ball, portrait, lock, chest and gold do.
  def mansion_event(at)
    case at
    when [202, 18] then $bag.add(:GOLDENRING)
    when [199, 12]
      assert $bag.has?(:GOLDENRING)
      $bag = Bag.new
      $bag.add(:GOLDENKEY)
      $game_self_switches[[199, 12, "A"]] = true
    when [202, 13]
      return stand(202, 25, 14) if $game_self_switches[[202, 13, "A"]]
      assert $bag.has?(:GOLDENKEY)
      $game_self_switches[[202, 13, "A"]] = true
    when [202, 7] then $game_variables[115] = 1
    when [202, 17] then $game_self_switches[[202, 17, "A"]] = true
    else flunk "nothing at #{at.inspect}"
    end
  end

  # What stepping into a leader's room and the palace's last door do.
  def palace_event(at)
    if at[0] == 519
      leader = LEADERS[at[1]]
      refute $game_self_switches[[519, leader, "A"]]
      $game_self_switches[[519, leader, "A"]] = true
      $game_variables[126] += 1
      return stand(519, $game_player.x, $game_player.y - 7)
    end
    assert_equal [517, 16], at
    assert_equal 8, $game_variables[126]
    $game_self_switches[[517, 16, "A"]] = true
  end

  # What the jungle's sparkles and Lulu do.
  def jungle_event(at)
    if at == [266, 101]
      return $bag.add(:FORAGEBAG) unless $bag.has?(:FORAGEBAG)
      assert_equal 4, $game_variables[119]
      $game_variables[119] = 5
    else
      assert $bag.has?(:FORAGEBAG), "a sparkle gives nothing without the bag"
      assert_includes PokeAccess::CNJungle::INGREDIENTS[at[0]], at[1]
      $game_self_switches[[at[0], at[1], "A"]] = true
      $game_variables[119] += 1
    end
  end
end
