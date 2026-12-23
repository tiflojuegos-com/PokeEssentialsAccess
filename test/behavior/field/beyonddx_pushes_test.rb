require File.join(Harness::ROOT, "test", "support", "rock_words")

# Beyond DX's rooms of boulders over the maps' real tiles, read from the game's data: Al-'Aqrab Gym (map 330), Mkubwa
# Mountain (map 265) and Victory Road (maps 204 and 507). A player who does only what the assist's hint says, taken from
# its own words, gets each boulder where it goes, from the way in and from boulders pushed at random, or out of the room to
# start over; a push that would leave neither is warned of before it is made.
class BeyonddxPushesTest < PokeAccessTest
  include RockWords
  LANGUAGES = %w[es en fr de pl pt]
  DELTA = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
  # Each map's tiles from (0,0), '#' shut.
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
  # The seven boulders that part the west of map 204 from the ladder.
  LOOSE = { 11 => [28, 7], 12 => [27, 6], 13 => [26, 7], 14 => [27, 8], 15 => [25, 6], 16 => [24, 7], 17 => [25, 8] }
  ROAD_PEOPLE = { 7 => [14, 3], 8 => [14, 4], 18 => [8, 3], 19 => [28, 12], 20 => [4, 12], 21 => [24, 16] }
  ROAD_SHUT = (10..18).map { |x| [x, 3, 8] }
  # Each room: its map and tiles, where the player comes in, its boulders, what else stands, the ladders and doors, the
  # ledges and the shut sides as [x, y, way], the switches :on, the switch each tile of :under turns on, once, under a
  # boulder of :by (its check), the tiles the player leaves by (:way) and, where they are others, those the hint names.
  ROOMS = {
    :aqrab => { :map => 330, :rows => AQRAB, :at => [15, 16], :boulders => { 2 => [10, 6], 3 => [10, 8], 4 => [11, 7], 5 => [9, 7] },
                :people => { 12 => [14, 14], 16 => [2, 7], 17 => [2, 6], 19 => [7, 10], 20 => [13, 2], 21 => [0, 8], 22 => [2, 2] },
                :doors => { 1 => [15, 17] }, :way => [[15, 16]], :exits => [[15, 17]],
                :under => { [5, 2] => 149, [17, 2] => 148, [0, 14] => 147 }, :by => { 5 => 15, 2 => 14, 4 => 13 } },
    :mkubwa => { :map => 265, :rows => MKUBWA, :at => [21, 8],
                 :boulders => { 5 => [32, 9], 6 => [33, 9], 7 => [33, 10], 8 => [34, 10], 9 => [35, 10], 10 => [35, 9], 11 => [36, 9] },
                 :people => { 1 => [9, 11], 14 => [20, 23], 15 => [20, 24], 17 => [39, 19], 18 => [9, 16], 19 => [2, 26],
                              20 => [40, 14], 23 => [8, 11], 24 => [10, 11] },
                 :ledges => [[20, 14, 6], [20, 15, 6]], :shut => [[28, 14, 8], [29, 14, 8], [30, 14, 8]],
                 :doors => { 16 => [21, 7] }, :way => [[21, 7]], :under => { [43, 26] => 97 }, :by => { 10 => 0 } },
    :east => { :map => 204, :rows => ROAD, :at => [38, 13], :boulders => { 1 => [37, 9] }.merge(LOOSE),
               :people => { 9 => [33, 14], 10 => [33, 13] }.merge(ROAD_PEOPLE), :shut => ROAD_SHUT,
               :doors => { 4 => [38, 14], 23 => [31, 2] }, :way => [[38, 14]], :under => { [39, 2] => 69 }, :by => { 1 => 0 } },
    :west => { :map => 204, :rows => ROAD, :at => [18, 12], :boulders => { 2 => [17, 12] }.merge(LOOSE), :on => [57, 69],
               :people => ROAD_PEOPLE, :shut => ROAD_SHUT,
               :doors => { 4 => [38, 14], 23 => [31, 2] }, :way => [[31, 2], [38, 14]], :under => { [2, 17] => 70 }, :by => { 2 => 0 } },
    :above => { :map => 507, :rows => ABOVE, :at => [20, 3], :boulders => { 1 => [18, 12] }, :on => [69],
                :people => { 5 => [15, 18], 7 => [5, 14], 8 => [19, 8], 9 => [26, 19] }, :ledges => [[14, 12, 2], [15, 12, 2]],
                :doors => { 2 => [20, 2] }, :way => [[20, 2], [8, 12]], :under => { [8, 12] => 57 }, :by => { 1 => 0 } }
  }

  ROOMS.each_key do |name|
    test "#{name}: from the way in, the hint alone leads to the goal, in every language" do
      LANGUAGES.each do |code|
        enter(name, code)
        assert_equal :goal, follow, code
      end
    end

    test "#{name}: from boulders pushed at random the hint leads to the goal, or out of the room to start over" do
      rng = Random.new(ROOMS[name][:map])
      6.times do
        enter(name, "en")
        done = scramble(rng, 1 + rng.rand(9))
        assert_includes [:goal, :out, :shut], follow, done.inspect
      end
    end
  end

  test "a boulder spent on another's switch, after a lost battle, leaves the hint to the two left" do
    [147, 148].each do |switch|
      enter(:aqrab, "en")
      $game_switches[switch] = true
      $game_self_switches[[330, 13, "A"]] = true
      settle
      assert_equal :goal, follow, "event 4 counted on switch #{switch}"
    end
  end

  test "Strength is asked for first, and the place to push from is listed with the way to push" do
    enter(:east, "en")
    $PokemonMap.strengthUsed = false
    assert_equal "#{t(:ins_rocks_strength)} #{t(:ins_rocks_push, :x => 37, :y => 9, :way => "2 #{t(:dir_left)}")}", hint
    assert_equal [[38, 9, t(:bdx_push_spot, :dir => t(:face_west))]], spots
    $PokemonMap.strengthUsed = true
    refute_includes hint, t(:ins_rocks_strength)
    PokeAccess::Config.puzzle_assist = false
    assert_equal ["", []], [hint.to_s[/boulder.*/].to_s, spots]
  end

  test "after the fall, the one push that shuts the player in is warned of as it comes to hand, and is what it says" do
    LANGUAGES.each do |code|
      enter(:west, code)
      assert_empty warned
      2.times { |i| push([17 - i, 12], 4) }
      assert_equal [[[15, 12], 6]], warned.select { |_at, d| d == 6 }, code
    end
    start = snapshot
    told = warned
    pushes.each do |at, d|
      restore(start)
      push(at, d)
      assert_equal told.include?([at, d]), step_of(hint)[0] == :shut, "#{at.inspect} toward #{d}"
    end
  end

  test "among the loose boulders, the way back to the dropped one is still told, not that everything is shut" do
    enter(:west, "en")
    { 2 => [15, 12], 13 => [27, 7], 15 => [26, 6], 16 => [24, 8], 17 => [26, 8] }.each { |id, xy| put_at(id, xy) }
    stand([26, 7])
    assert_equal :ins_rocks_push, step_of(hint)[0]
    assert_equal :goal, follow
  end

  test "on the floor above, from below the boulder and the ledges that only go down, the hint finds the way round" do
    enter(:above, "en")
    put_at(1, [11, 10])
    stand([11, 12])
    assert_equal [:ins_rocks_push, [11, 10], [1, 8]], step_of(hint)
    assert_equal :goal, follow
  end

  test "the warning and the room shut are said by themselves, once each" do
    enter(:west, "en")
    frames
    push([17, 12], 4)
    push([16, 12], 4)
    assert_equal 1, frames.count { |line| line.include?(caution) }
    assert_empty frames
    push([15, 12], 6)
    assert_equal ["#{t(:ins_rocks_shut)}. #{t(:ins_rocks_save)}"], frames
    $PokemonGlobal.define_singleton_method(:escapePoint) { [203, 1, 1, 2] }
    assert_equal "#{t(:ins_rocks_shut)}. #{t(:ins_rocks_dig)}", hint
  ensure
    $PokemonGlobal.singleton_class.send(:remove_method, :escapePoint) if $PokemonGlobal.singleton_methods(false).include?(:escapePoint)
  end

  test "with the first boulder in place, the hint sends up to the one above, then to the fall, or gives what opens the way" do
    enter(:east, "en")
    $game_switches[69] = true
    [9, 10].each { |id| $game_map.events[id].through = true }
    settle
    assert_equal t(:bdx_road_above), hint
    $game_switches[57] = true
    assert_equal t(:bdx_road_fall), hint
    $game_switches[57] = false
    stand([20, 8])
    refute reached[[31, 2]], "the loose boulders part it from the ladder"
    10.times do
      key, at, (n, d) = step_of(hint)
      break unless key == :ins_rocks_push
      n.times { at = push(at, d) }
    end
    assert_equal t(:bdx_road_above), hint
    assert reached[[31, 2]]
    { 12 => [26, 6], 13 => [27, 6], 11 => [26, 7], 14 => [28, 7], 15 => [25, 8], 16 => [26, 8], 17 => [27, 8] }.each { |id, xy| put_at(id, xy) }
    stand([25, 6])
    assert_equal [:shut], step_of(hint), "among the loose boulders with none that gives way"
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  def setup
    super
    @was = [$PokemonMap, $game_self_switches]
    was = $VERBOSE
    $VERBOSE = nil
    Harness.load_puzzles("beyonddx")
  ensure
    $VERBOSE = was
  end

  def teardown
    $PokemonMap, $game_self_switches = @was
    super
  end

  # Onto a room as the game loads it, the assist on and Strength used, in a language.
  def enter(name, code)
    @room = ROOMS[name]
    PokeAccess::Config.language = code
    PokeAccess::Config.puzzle_assist = true
    (1..300).each { |i| $game_switches[i] = (@room[:on] || []).include?(i) }
    $game_self_switches = {}
    $PokemonMap = Struct.new(:strengthUsed).new(true)
    World.clear_events
    $game_map.clear_ledges
    $game_map.load_grid(@room[:rows])
    (@room[:ledges] || []).each { |x, y, d| $game_map.place_ledge(x, y, d) }
    (@room[:shut] || []).each { |x, y, d| [[x, y, d], [x + DELTA[d][0], y + DELTA[d][1], 10 - d]].each { |side| $game_map.block_step(*side) } }
    $game_map.map_id = @room[:map]
    @room[:boulders].each { |id, xy| place(id, xy, 1, "Object boulder", [TestCmd.new(355, ["pbPushThisBoulder"])]) }
    @room[:people].each { |id, xy| place(id, xy, 0, "trchar000", []) }
    @room[:doors].each { |id, xy| place(id, xy, 1, "", [TestCmd.new(201, [0, 1, 1, 1])]) }
    stand(@room[:at])
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    PokeAccess::Puzzles::Auto.forget
    World.next_frame
    SpeakCapture.clear
  end

  def place(id, xy, trigger, sprite, list)
    page = TestPage.new(:trigger => trigger, :sprite => sprite, :list => list + [TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => xy[0], :y => xy[1], :name => "EV#{id}", :pages => [page])
    ev.through = false
    $game_map.events[id] = ev
  end

  def stand(xy)
    $game_player.x, $game_player.y = xy
    World.next_frame
  end

  def put_at(id, xy); $game_map.events[id].x, $game_map.events[id].y = xy; end
  def here; [$game_player.x, $game_player.y]; end
  def tile_of(id); [$game_map.events[id].x, $game_map.events[id].y]; end

  # The room's checks: a boulder that counts, unspent and on a switch, turns it on, once.
  def settle
    @room[:by].each do |id, check|
      switch = @room[:under][tile_of(id)]
      next if switch.nil? || $game_self_switches[[@room[:map], check, "A"]]
      $game_switches[switch] = true
      $game_self_switches[[@room[:map], check, "A"]] = true
    end
    World.next_frame
  end

  def done?; @room[:under].values.all? { |switch| $game_switches[switch] }; end

  def hint; PokeAccess::Puzzles.info_line.to_s.split("#{t(:bdx_switches_down)}: ")[-1].to_s.sub(/\A\d+ \S+ 3\. /, ""); end
  def spots; PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.reject { |spot| spot[2] == t(:bdx_floor_switch) }; end

  # What is said over a few frames.
  def frames
    SpeakCapture.clear
    80.times do
      World.next_frame
      PokeAccess::Puzzles.tick
    end
    SpeakCapture.log.map { |text, _cut| text }
  end

  # ---- the room by itself ----

  def shut
    $game_map.events.values.reject { |ev| ev.through || @room[:doors].key?(ev.id) }.map { |ev| [[ev.x, ev.y], true] }.to_h
  end

  # True when a step from a toward d stays on the map, off a shut tile and through open sides.
  def open?(a, d)
    b = [a[0] + DELTA[d][0], a[1] + DELTA[d][1]]
    row = b.min < 0 ? nil : @room[:rows][b[1]]
    return false if row.nil? || row[b[0], 1].to_s =~ /\A#?\z/
    sides = @room[:shut] || []
    !sides.include?([a[0], a[1], d]) && !sides.include?([b[0], b[1], 10 - d])
  end

  # The tiles walked to from where the player stands, ledges hopped the way they go; a door ends the walk.
  def reached
    closed = shut
    seen = { here => true }
    queue = [here]
    while (at = queue.shift)
      next if at != here && @room[:doors].value?(at)
      DELTA.each do |d, (dx, dy)|
        next unless open?(at, d)
        to = [at[0] + dx, at[1] + dy]
        ledge = (@room[:ledges] || []).find { |x, y, _way| [x, y] == to }
        next if ledge && ledge[2] != d
        to = [to[0] + dx, to[1] + dy] if ledge
        next if seen[to] || closed[to]
        seen[to] = true
        queue.push(to)
      end
    end
    seen
  end

  # Every push the player can make, as [boulder's tile, way].
  def pushes
    seen = reached
    closed = shut
    ledges = (@room[:ledges] || []).map { |x, y, _way| [x, y] }
    @room[:boulders].keys.map { |id| tile_of(id) }.product(DELTA.keys).select do |at, d|
      to = [at[0] + DELTA[d][0], at[1] + DELTA[d][1]]
      seen[[at[0] - DELTA[d][0], at[1] - DELTA[d][1]]] && open?(at, d) && !closed[to] && !ledges.include?(to) &&
        (!@room[:doors].value?(to) || @room[:under].key?(to))
    end
  end

  # Makes a push, which the room must let the player make; answers where the boulder ends.
  def push(at, d)
    assert_includes pushes, [at, d], "the boulder at #{at.inspect} is pushed toward #{d} from #{here.inspect}"
    id = @room[:boulders].keys.find { |i| tile_of(i) == at }
    to = [at[0] + DELTA[d][0], at[1] + DELTA[d][1]]
    put_at(id, to)
    $game_player.x, $game_player.y = at[0] - DELTA[d][0], at[1] - DELTA[d][1]
    settle
    to
  end

  def scramble(rng, times)
    (0...times).map do
      list = pushes
      next if list.empty? || done?
      push(*list[rng.rand(list.length)])
    end
  end

  def snapshot; [here, $game_map.events.values.map { |ev| [ev, ev.x, ev.y] }]; end

  def restore(was)
    was[1].each { |ev, x, y| ev.x, ev.y = x, y }
    stand(was[0])
  end

  # ---- what the hint says ----

  # Does what the hint says, a step at a time, to its end: :goal and :out reached for real, or :shut.
  def follow
    120.times do
      return :goal if done?
      key, at, ways = step_of(hint)
      return key if key == :shut
      if key == :out
        assert reached[at], "the way out at #{at.inspect} from #{here.inspect}"
        return key
      end
      ways[0].times { at = push(at, ways[1]) }
    end
    :endless
  end

  # What the hint asks for, by its own words: [its key, the tile, [pushes, way]], the way out it sends to or that the room
  # is shut.
  def step_of(text)
    [:ins_rocks_push_out, :ins_rocks_push].each do |key|
      said = match(key, text)
      return [key, [said[:x].to_i, said[:y].to_i], way_of(said[:way])] if said
    end
    return [:out, [31, 2]] if [:bdx_road_above, :bdx_road_fall].any? { |key| text.include?(t(key)) }
    if (said = match(:ins_o2_tower_again, text))
      i = (@room[:exits] || @room[:way]).index([said[:x].to_i, said[:y].to_i])
      return [:out, @room[:way][i]]
    end
    assert_includes text, t(:ins_rocks_shut), "from #{here.inspect}"
    [:shut]
  end

  def caution; t(:ins_rocks_fatal, :x => "\0", :y => "", :way => "").split("\0")[0]; end

  # The pushes the hint warns of, as [boulder's tile, way].
  def warned
    text = hint
    all = []
    while (said = match(:ins_rocks_fatal, text))
      all.push([[said[:x].to_i, said[:y].to_i], way_of(said[:way])[1]])
      text = text.sub(caution, "")
    end
    all
  end
end
