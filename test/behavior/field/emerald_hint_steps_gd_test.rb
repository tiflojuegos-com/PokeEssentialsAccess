# Pokemon Eternal Emerald's puzzle hints followed step by step over the maps as they are, from the states a mistake
# leaves too, up to the goal: Baobab Lab once the Manectite is taken, the fall of Sky Pillar's fourth floor, the
# boulders of Seafoam and the Regi door; and when each floor that gives way is over.
class EmeraldHintStepsTest < PokeAccessTest
  include TileWorldHelpers

  # Baobab Lab as its doors split it: the area each can is pressed from, with the tile, the two each door joins with its
  # switch on and the two the panels at (47, 22) and (51, 55) always join.
  CANS = { 8 => [:south, [28, 36]], 14 => [:south, [38, 36]], 9 => [:east, [29, 29]], 21 => [:west, [17, 27]],
           22 => [:north, [42, 21]], 33 => [:north, [21, 21]], 39 => [:item, [9, 41]] }
  DOORS = [[245, [:south, :east]], [246, [:south, :west]], [247, [:west, :east]], [248, [:west, :north]],
           [249, [:item, :south]], [249, [:south, :annex]], [nil, [:north, :annex]]]
  # What pressing each can does: the switches turned on, then those turned off.
  PRESSES = { 8 => [[245], [246, 249]], 9 => [[246], [247]], 14 => [[247], [245, 246, 249]],
              21 => [[246, 248], [245, 247]], 22 => [[249], [245, 246, 247, 248]], 33 => [[250], [246]] }

  # Sky Pillar's fourth floor and, below it, the third (maps 578 and 577): '#' wall, '.' firm, 'c' cracked, 'x' stairs.
  FOURTH = ["####################", "####################", "###x###x####x#######", "........#......#####",
            "cc########....######", "##..c.cc.c##...#####", ".#..#######.ccc#####", "....#######.ccc#####",
            ".c#c##xxx##.c#.#####", ".c#c###x###...######", "#c#c##x####....#####", "#c..#######....#####",
            "....c.#.c.#cc..#####", "...#.c.c.c.cc..#####", "#...c.c.#..cc.######"]
  THIRD = ["####################", "####################", "###x####x###x#######", "#...#......#..######",
           ".....#....#....#####", ".#...#...#.....#####", "....#######....#####"]

  # Seafoam's floor of the four boulders (map 728), its west and east sides and its ledge in the north, and the floor
  # two above it (map 726), each split into sides that only stairs join, by map tile.
  BLANK = "#" * 48
  FOUR_ROCKS = [BLANK] * 6 + [
    "#########.........#############........#########", "#########.........#############......#.#########",
    "#########.........#############........#########", "#########.........#############........#########",
    "#########.........##.......#####################", "#########.....#..###.......####........#########",
    "#########.....#....#.......####........#########", "#########.....#....#...##..####........#########",
    "#########..............#########..#....#########", "#########.#............############....#########",
    "#########.##.#..####...############....#########", "#########.......#..#.........####....#.#########",
    "#################..#.........####......#########", "########........#..#.........####......#########",
    "########....#......######..#####################", "########....#.....#........#####################",
    "########....#..............#####################"
  ] + [BLANK] * 9
  THREE_SIDES = [BLANK] * 6 + [
    "####################..........##################", "####################..........##################",
    "########...........#..........#.....#...########", "########...........#..........#.........########",
    "########..#...#...##.....##..##.........########", "########..#.....#.##.....#.....#........########",
    "########..#.......##.....#.....#........########", "########..#....#####.....#.....#........########",
    "########..#....##........#.....#........########", "########..#....##........#.....#........########",
    "########..##..###........#.....#################", "########........#.............#.........########",
    "########........#.............#.........########", "########........#............##.........########",
    "########........#.............#.........########", "########........##..###########.........########",
    "########..............#........#........########", "########..............#.#......#.#......########",
    "########..............#........#........########"
  ] + [BLANK] * 6

  def setup
    super
    @was = [$game_self_switches, $PokemonGlobal, $player]
    $game_self_switches = {}
    $PokemonGlobal = Struct.new(:bicycle, :surfing, :bridge, :escapePoint).new(false, false, 0, [])
    Harness.load_puzzles("emerald")
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $game_self_switches, $PokemonGlobal, $player = @was
    super
  end

  test "Baobab Lab's cans named one after another put the story back from every state the cans leave" do
    states = baobab_states
    assert_operator states.length, :>, 20
    states.each do |at, on|
      3.times do
        break if on.include?(245) && on.include?(246)
        can = said_can(at, on)
        assert_includes areas(CANS[at][0], on), CANS[can][0], "from can #{at}, #{on.inspect} on, can #{can} is shut off"
        at, on = can, pressed(can, on)
      end
      assert_equal [245, 246], on & [245, 246], "three presses are enough"
    end
  end

  test "the fall of Sky Pillar's fourth floor is told in order: a ride to a firm tile, then the crack beside it on foot" do
    on_map(578)
    stand(12, 3)
    fall = PokeAccess::EmCrumble.fall_hint
    x, y = tile_at(fall[1][:place], FOURTH)
    assert_equal ".", FOURTH[y][x, 1], "firm floor to get off the bike on"
    assert rides_to?([12, 3], [x, y]), "reached by bike with no tile twice"
    assert_equal "c", FOURTH[y][x + 1, 1], "the one on its right gives way"
    assert_equal [8, 2], stairs_from(x + 1, y), "and drops to the closed room with the last stairs"
    spot = PokeAccess::Puzzles.category_targets.find { |s| s.name == t(:em_crumble_spot) }
    assert_equal [x, y], [spot.x, spot.y]
    assert PokeAccess::Puzzles.onto?(spot)
    assert_match(/Primero, en bici.*Allí, bajarse de la bici y pisar a pie el suelo agrietado de la derecha/, t(*fall))
    stand(7, 3)
    refute_includes PokeAccess::Puzzles.category_targets.map(&:name), t(:em_crumble_spot)
  end

  test "a floor that gives way leaves the info key once its story is over, and Granite Cave's hint while riding" do
    { 576 => lambda { $game_variables[132] = 7 }, 578 => lambda { $game_variables[132] = 7 },
      810 => lambda { $game_switches[531] = true }, 811 => lambda { $game_switches[532] = true } }.each do |map, over|
      $game_variables[132] = 0
      [531, 532].each { |s| $game_switches[s] = false }
      on_map(map)
      stand(12, 3)
      refute_nil PokeAccess::Puzzles.info_line, "map #{map}"
      over.call
      assert_nil PokeAccess::Puzzles.info_line, "map #{map}, over"
    end
    on_map(144)
    PokeAccess::Config.puzzle_assist = true
    assert_includes PokeAccess::Puzzles.info_line, t(:em_bike_floor_hint)
    $PokemonGlobal.bicycle = true
    assert_equal t(:em_bike_floor_rule), PokeAccess::Puzzles.info_line
  end

  test "Seafoam's pushes, made one after another as they are told, drop both boulders that count, then the stairs" do
    on_seafoam(728, FOUR_ROCKS, [15, 20], [[13, 17], [17, 12], [14, 21], [11, 21]]) do
      four_rocks
      12.times do
        break if foam.calm?
        kind, push = foam.step
        assert_equal :push, kind
        dx, dy = PokeAccess::DIR_DELTA[push.dir]
        assert_equal t(:em_seafoam_push, :place => PokeAccess::EmPuzzles.place(*push.at),
                                         :way => PokeAccess::Puzzles.offset_phrase(dx * push.n, dy * push.n)), info_key
        push.n.times { shove(push.id, push.dir) }
      end
      assert foam.calm?, "both fell"
      assert_equal [:way, [17, 12]], foam.step
    end
  end

  test "Seafoam asks for Strength before a push until it is in use" do
    on_seafoam(728, FOUR_ROCKS, [15, 20], [[13, 17], [17, 12], [14, 21], [11, 21]]) do
      four_rocks
      told = info_key
      $PokemonMap.strengthUsed = false
      assert_equal PokeAccess.sentences([t(:ins_rocks_strength), told]), info_key
    end
  end

  test "Seafoam asks to leave the floor and come back only with no push left, and goes on from there" do
    on_seafoam(728, FOUR_ROCKS, [15, 20], [[13, 17], [17, 12], [14, 21], [11, 21]]) do
      $game_switches[649] = true
      four_rocks
      assert_equal :push, foam.step[0]
      shove(5, 8)
      kind, at = foam.step
      assert_equal :reset, kind, "pushed up its pocket it does not come out again"
      assert_includes foam.walked.keys, at
      assert_equal t(:em_seafoam_reset, :place => PokeAccess::EmPuzzles.place(*at)), info_key
      stand(14, 17)
      four_rocks
      assert_equal :push, foam.step[0], "back where they start after the stairs"
    end
  end

  test "Seafoam tells the way out of each side of a floor, whichever boulders stand on it, with the assist alone" do
    stairs = [[15, 11], [36, 9], [12, 8], [22, 14], [30, 24], [33, 24], [37, 19], [28, 13], [33, 13]]
    ways = { [26, 13] => [22, 14], [12, 9] => [22, 14], [34, 12] => [36, 9], [30, 23] => [30, 24],
             [33, 23] => [37, 19] }
    ways.each do |at, to|
      on_seafoam(726, THREE_SIDES, at, stairs) do
        [650, 651, 652].each { |sw| $game_switches[sw] = true }
        boulder(6, 35, 13)
        assert_equal [:way, to], foam.step, "from #{at.inspect}"
      end
    end
    on_seafoam(726, THREE_SIDES, [35, 13], stairs) do
      [650, 651, 652].each { |sw| $game_switches[sw] = true }
      boulder(6, 34, 13)
      assert_equal [:way, [36, 9]], foam.step, "a push toward its hole changes nothing"
      assert_equal PokeAccess.sentences([t(:em_seafoam_way, :place => PokeAccess::EmPuzzles.place(36, 9)),
                                         t(:em_seafoam_spare)]), info_key
      spot = PokeAccess::Puzzles.category_targets.find { |s| s.name == t(:em_seafoam_spot) }
      assert_equal [36, 9], [spot.x, spot.y]
      $game_player.x, $game_player.y = 36, 9
      assert_equal t(:puzzle_right_way_again), info_key, "arrived on the very stairs that lead on"
      $game_player.x, $game_player.y = 35, 13
      PokeAccess::Config.puzzle_assist = false
      refute_includes PokeAccess::Puzzles.category_targets.map(&:name), t(:em_seafoam_spot)
      assert_nil PokeAccess::Puzzles.info_line
    end
  end

  test "Seafoam's water: where to board and to land, to Articuno once the current is calm, and nothing past it" do
    on_seafoam(728, FOUR_ROCKS, [33, 13], [[36, 19]]) do
      assert_equal [:cross, [33, 17]], foam.step
      $PokemonGlobal.surfing = true
      assert_equal [:land, [25, 13]], foam.step
      $PokemonGlobal.surfing = false
    end
    on_seafoam(729, [BLANK] * 11 + ["#" * 16 + "......" + "#" * 26] * 7 + [BLANK] * 5, [20, 15], [[20, 14]]) do
      assert_equal [:way, [20, 14]], foam.step
      [648, 649].each { |sw| $game_switches[sw] = true }
      assert_equal [:calm, [18, 17]], foam.step
      $PokemonGlobal.surfing = true
      assert_equal [:land, [15, 9]], foam.step
      $PokemonGlobal.surfing = false
      stand(14, 8)
      assert_nil PokeAccess::Puzzles.info_line
      stand(20, 15)
      refute_nil PokeAccess::Puzzles.info_line
      $game_self_switches[[729, 10, "A"]] = true
      assert_nil PokeAccess::Puzzles.info_line
    end
  end

  test "Seafoam's hint is said again as the next push is another, not while the same one goes on" do
    on_seafoam(728, FOUR_ROCKS, [15, 20], [[13, 17], [17, 12], [14, 21], [11, 21]]) do
      $game_switches[649] = true
      four_rocks
      tick
      assert_equal [7, 8, 2], [foam.step[1].id, foam.step[1].dir, foam.step[1].n]
      shove(7, 8)
      assert_empty tick, "the second push of two"
      shove(7, 8)
      assert_equal [foam.hint], tick
    end
  end

  test "the Regi door's hint has the game take Dig: into the room first, or out by diving once the way out is spent" do
    on_map(475)
    party(:PIKACHU, :RELICANTH)
    assert_equal :em_sealed_hint, story.sealed_hint
    party(:WAILORD, :RELICANTH)
    assert_equal :em_sealed_enter, story.sealed_hint, "Dig is refused before the room"
    $game_switches[1077] = true
    $PokemonGlobal.escapePoint = [475, 12, 21, 2]
    assert_equal :em_sealed_ready, story.sealed_hint
    $PokemonGlobal.escapePoint = []
    assert_equal :em_sealed_dive, story.sealed_hint, "an Escape Rope spent it"
    $game_switches[1077] = false
    assert_equal :em_sealed_enter, story.sealed_hint, "diving lets the room note it again"
  end

  private

  def baobab; PokeAccess::EmBaobab; end
  def story; PokeAccess::EmStorySwitches; end
  def foam; PokeAccess::EmSeafoam; end

  # Runs a block on a floor of Seafoam drawn as rows, the player at a tile and its stairs and holes where they are.
  def on_seafoam(map, rows, at, exits)
    was = $PokemonMap
    $PokemonMap = Struct.new(:strengthUsed).new(true)
    rows = rows.map(&:dup)
    rows[at[1]][at[0], 1] = "@"
    with_tile_world(rows) do |world|
      world.map_id = map
      (648..655).each { |sw| $game_switches[sw] = false }
      exits.each_with_index do |(x, y), i|
        page = TestPage.new(:trigger => 1, :list => [TestCmd.new(201, [0, 725, 1, 1, 2, 0])])
        id = 80 + i
        world.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
        world.events[id].through = true
      end
      foam::ROOM.forget
      PokeAccess::World.reset!
      World.next_frame
      yield
    end
  ensure
    $PokemonMap = was
  end

  # The four boulders of map 728 where the map draws them.
  def four_rocks
    { 2 => [11, 20], 5 => [17, 19], 6 => [14, 19], 7 => [18, 19] }.each { |id, (x, y)| boulder(id, x, y) }
  end

  # Pushes boulder id a tile with the player behind it, and drops it through its own hole as the map's checks do.
  def shove(id, dir)
    ev = $game_map.events[id]
    dx, dy = PokeAccess::DIR_DELTA[dir]
    assert ev.passable?(ev.x, ev.y, dir), "boulder #{id} does not move that way"
    stand(ev.x - dx, ev.y - dy)
    ev.x += dx
    ev.y += dy
    job = foam::JOBS.find { |i, hole, _sw| i == id && hole == [ev.x, ev.y] }
    if job
      $game_switches[job[2]] = true
      $game_map.events.delete(id)
    end
    World.next_frame
  end

  # One frame of the puzzle: what it said.
  def tick
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.log.map(&:first)
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The spoken text of an i18n key.
  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end

  # Puts the player on map with no events, its crossings mended.
  def on_map(map)
    $game_map.map_id = map
    $game_map.events.clear
    World.next_frame
  end

  # Puts the player on (x, y).
  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  # A party of these species, in order.
  def party(*species)
    mon = Struct.new(:species)
    $player = Struct.new(:party).new(species.map { |s| mon.new(s) })
  end

  # The areas of the lab open from area with the switches of on.
  def areas(area, on)
    seen = [area]
    seen.each do |a|
      DOORS.each { |sw, ends| seen.concat(ends - seen) if (sw.nil? || on.include?(sw)) && ends.include?(a) }
    end
    seen
  end

  # The switches on once a can is pressed.
  def pressed(can, on)
    now, off = PRESSES[can]
    ((on - off) | now).sort
  end

  # Every [last can pressed, switches on] the cans can leave from beside the Manectite, with it taken.
  def baobab_states
    seen = [[39, [249]]]
    seen.each do |at, on|
      open = areas(CANS[at][0], on)
      PRESSES.each_key do |can|
        s = [can, pressed(can, on)]
        seen << s if open.include?(CANS[can][0]) && !seen.include?(s)
      end
    end
    seen
  end

  # The can the hint says to press, by where it says it lies, from beside the can at with the switches of on.
  def said_can(at, on)
    on_map(536)
    (245..250).each { |s| $game_switches[s] = on.include?(s) }
    stand(*CANS[at][1])
    place = baobab.restore_hint[1][:place]
    baobab::CANS.keys.find { |id| PokeAccess::EmPuzzles.place(*baobab::CANS[id]) == place }
  end

  # The tile of rows that place names from where the player stands.
  def tile_at(place, rows)
    rows.each_with_index do |row, y|
      x = (0...row.length).find { |i| PokeAccess::EmPuzzles.place(i, y) == place }
      return [x, y] if x
    end
    nil
  end

  # The tiles of rows walked to from start, short of its stairs.
  def walked(rows, start)
    seen = [start]
    seen.each do |x, y|
      [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dx, dy|
        to = [x + dx, y + dy]
        next if to.min < 0 || seen.include?(to) || !".c".include?((rows[to[1]] || "")[to[0], 1] || "#")
        seen << to
      end
    end
    seen
  end

  # Whether a ride over the fourth floor joins two tiles, the shortest crossing no tile twice.
  def rides_to?(from, to); walked(FOURTH, from).include?(to); end

  # The stairs of the third floor a fall onto (x, y) leaves within reach.
  def stairs_from(x, y)
    room = walked(THIRD, [x, y])
    THIRD.each_with_index do |row, j|
      (0...row.length).each { |i| return [i, j] if row[i, 1] == "x" && room.include?([i, j + 1]) }
    end
    nil
  end

  # A Strength boulder of the map now, its page's tile where it stands.
  def boulder(id, x, y)
    page = TestPage.new(:trigger => 1, :sprite => "Object boulder", :list => [TestCmd.new(355, ["pbPushThisBoulder"])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
    def ev.blocking; !through; end
    home = Struct.new(:pages, :x, :y).new([page], x, y)
    ev.define_singleton_method(:instance_variable_get) { |sym| sym == :@event ? home : super(sym) }
    def ev.passable?(x, y, d)
      nx = x + (d == 6 ? 1 : (d == 4 ? -1 : 0)); ny = y + (d == 2 ? 1 : (d == 8 ? -1 : 0))
      $game_map.passable?(x, y, d) && $game_map.passable?(nx, ny, 10 - d)
    end
    $game_map.events[id] = ev
    World.next_frame
    ev
  end
end
