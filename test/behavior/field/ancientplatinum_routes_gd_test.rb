# The two Ancient Platinum puzzles the routes solve alone, over the maps' real tiles: the ice of Snowpoint's gym (map
# 249), slid up to Candice, and the jumps between the Distortion World's platforms (map 211), crossed to its panel on.
# Gamedata pass.
class AncientplatinumRoutesGdTest < PokeAccessTest
  ICE = 12
  # Snowpoint Gym's tiles from (0,0): '#' shut, '.' floor, 'i' ice; a tile open on some sides only is the hex digit of
  # them (down 1, left 2, right 4, up 8), or for ice the letter that many past 'F' ('T': all but down).
  SNOWPOINT = ["###################################################",
               "###################################################",
               "###################################################",
               "###################################################",
               "##.iiiiiiiiiiiiii.iii#.....#iiiiiTiiiiiiiiiiTiiii##",
               "##iiiiiiiiiiiiiiiiiii.......iiiii#iiiiiiiiii#iiii##",
               "##iiiiiiiiiiiiiiiiiiii.....iiiiiiiiiiiTiiiiiiiiTi##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#iiiiiiii#i##",
               "##iiiiiiiiiTiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiii#Tii.iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii.##",
               "##iiiiiiiiii#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiTiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##ii#iiiiiiiTiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiiii#iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiTiiiiiiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#iiiiiTiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiii.iiiiiiiiiiiiii#iiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiTiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii#iiii##",
               "##iiiiiiiiiiiiiiiiiiiTiiiiiiiiiiiiiiiTiiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiT#iiiiiiiTiiiiiii#iiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiii#iiiiiiii#iiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii##",
               "##iiiiiiiiiiTiiiiEiiiiiiiiiiiiiiiiiiiiiiiiTiiiii.##",
               "##T...Tiiiii#Tiii#iiiiiiiiiTiiiiiiiiiiiiii#iiiiii##",
               "###...#iiiiii#i.iiiiiiii.ii#iiiiiiiiiiiiiiiiiiiii##",
               "###################################################",
               "###################################################"]
  # Candice and her six trainers, who see one tile, by event id: [x, y, facing].
  SNOWPOINT_PEOPLE = { 2 => [24, 4, 2], 3 => [18, 4, 4], 4 => [48, 25, 8], 5 => [48, 8, 2], 6 => [14, 9, 6],
                       7 => [14, 26, 6], 8 => [25, 26, 4] }
  # The Distortion World's second map (211) from (0,0), drawn the same way.
  DISTORTION = ["###################################################",
                "###7###############################################",
                "###################################################",
                "###.###############77777###########################",
                "###.###############...#.###############7###########",
                "###.###############.....########777################",
                "######.#77777777777.....##7##7##...####.###########",
                "######.#.......##....###########...####.###########",
                "######.#...##..##..###..##.##.#########.###########",
                "######.#...##......###..##.##.##.#.################",
                "######.###############.###.##.##.#.################",
                "######.#...........#.###########.##################",
                "######.#...........#.##############################",
                "######.#....####.#.############################7###",
                "######.############################################",
                "######.########################################.###",
                "######.########################################.###",
                "######.##############################777#######.###",
                "######.#######77777############7##7##...###########",
                "######.#######...#.##################...###########",
                "######.########....###7##7##7##7##.################",
                "######.#7#####.....###############.##...###########",
                "######.#.77777..######.##.##.##.#####...###########",
                "##7###########..######.##.##.##.####7##.###########",
                "##############..####7#.#####.##.########7##########",
                "##.###########.#####################.##############",
                "##.###########.#####.###############.###.##########",
                "##.#################.###############.###.##########",
                "##############.#####.###################.##########"]
  # The jumps of map 211, by event id: [x, y, tiles], across facing left or right, or along facing up or down with :up.
  JUMPS = { 5 => [23, 20, 3], 6 => [24, 20, 3], 7 => [26, 20, 3], 8 => [27, 20, 3], 9 => [29, 20, 3], 10 => [21, 20, 4],
            11 => [19, 20, 4], 12 => [30, 20, 3], 13 => [32, 18, 3], 14 => [33, 18, 3], 15 => [35, 18, 3],
            16 => [36, 18, 3], 17 => [24, 6, 3], 18 => [25, 6, 3], 19 => [27, 6, 3], 20 => [28, 6, 3], 21 => [30, 6, 3],
            22 => [31, 6, 3], 23 => [31, 19, 2, :up] }

  # A TileWorld drawn as the rows above: ice tagged 12, and the sides of a tile open on some sides only.
  class SideWorld < TileWorld
    SIDES = { 2 => 1, 4 => 2, 6 => 4, 8 => 8 }

    # The tile ids, ice with one of its own.
    class IceData < TileWorld::Data
      def [](x, y, layer); layer == 0 && @world && @world.ice?(x, y) ? 1 + ICE : super; end
    end

    def data; @data ||= IceData.new(self); end
    def terrain_tag(x, y, *_); ice?(x, y) ? ICE : super; end
    def ice?(x, y); c = cell(x, y); c == "i" || (c >= "G" && c <= "U"); end

    # The open sides of (x, y) as a mask, 15 for every side, 0 for none.
    def sides(x, y)
      c = cell(x, y)
      return 0 if c == "#" || !valid?(x, y)
      return c.to_i(16) if c =~ /\A[1-9A-E]\z/
      return c.ord - 70 if c >= "G" && c <= "U"
      15
    end

    def passable?(x, y, d = 0); SIDES[d] ? (sides(x, y) & SIDES[d]) != 0 : sides(x, y) > 0; end
  end

  def setup
    super
    @was = [$game_map, $game_player, $game_map.map_id]
    PokeAccess::Config.puzzle_assist = false
  end

  def teardown
    World.clear_events if $game_map.respond_to?(:events)
    $game_map, $game_player = @was
    $game_map.map_id = @was[2]
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
    PokeAccess::Caches.reset_all
    super
  end

  test "Snowpoint's routes slide from the door up to Candice and to each trainer, ending beside them as the game slides" do
    world(249, SNOWPOINT, 4, 26)
    SNOWPOINT_PEOPLE.each do |id, (x, y, dir)|
      put(id, x, y, :sprite => "dp_gym_07", :name => id == 2 ? "Candice" : "Trainer(1)", :dir => dir,
                    :trigger => id == 2 ? 0 : 2)
    end
    SNOWPOINT_PEOPLE.each_key do |id|
      ev = @events[id]
      plan = PokeAccess::Locator.route_plan(ev)
      assert_equal :walk, plan.kind, "a way to EV#{id}"
      x, y, _slid = slid_to([4, 26], plan.route.to_a)
      assert_equal 1, (x - ev.x).abs + (y - ev.y).abs, "the presses to EV#{id}, slid as v21 slides, end beside it"
    end
    assert_operator slid_to([4, 26], PokeAccess::Locator.route_plan(@events[2]).route.to_a)[2], :>=, 4,
                    "Candice is reached sliding"
  end

  test "the Distortion World's route jumps from platform to platform up to the panel on, with the teleport in between" do
    world(211, DISTORTION, 38, 18)
    pad(1, 38, 18, 210, [13, 26])
    pad(2, 33, 6, 212, [7, 24])
    pad(3, 8, 22, 211, [8, 8])
    pad(4, 8, 8, 211, [8, 22])
    JUMPS.each { |id, (x, y, n, along)| jump(id, x, y, n, along) }
    plan = PokeAccess::Locator.route_plan(@events[2])
    assert_equal :walk, plan.kind
    pf = PokeAccess::Pathfinder
    steps = PokeAccess::Routes::Moves.trace(38, 18, pf.bridge_level, plan.route, pf.replay_mode)
    assert_operator steps.count { |s| s.kind == :carry }, :>=, 8, "the gaps are jumped"
    assert_equal 1, steps.count { |s| s.kind == :warp }, "and the panel within the map taken once"
    last = steps.last
    assert_equal 1, (last.x - 33).abs + (last.y - 6).abs, "ending at the panel on"
  end

  private

  # Puts the player at (x, y) of map, drawn as rows.
  def world(map, rows, x, y)
    $game_map = SideWorld.new(rows, map)
    $game_player = TileWorldPlayer.new(x, y)
    @events = {}
    PokeAccess::Caches.reset_all
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
  end

  # An event on the map: one page with the trigger, sprite and commands of opts, standing in the way when drawn.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => opts.fetch(:name, "EV#{id}"), :pages => [page])
    ev.direction = opts.fetch(:dir, 2)
    ev.blocking = true unless opts[:sprite].to_s.empty?
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A touch event that only transfers to the tile to of a map, as the panels.
  def pad(id, x, y, map, to)
    put(id, x, y, :trigger => 1, :list => [TestCmd.new(201, [0, map, to[0], to[1], 0, 0]), TestCmd.new(0, [])])
  end

  # A jump as the map's: facing one way of its axis, the player jumps n tiles that way.
  def jump(id, x, y, n, along = nil)
    ways = along ? [[2, 0, n], [8, 0, -n]] : [[4, -n, 0], [6, n, 0]]
    list = ways.flat_map do |face, dx, dy|
      [TestCmd.new(111, [6, -1, face]),
       TestCmd.new(209, [-1, TestMoveRoute.new([TestMoveCmd.new(14, [dx, dy])])], 1), TestCmd.new(412, [])]
    end
    put(id, x, y, :trigger => 1, :list => list + [TestCmd.new(0, [])])
  end

  # [x, y, slides] after the presses from start, moved as v21 moves the player: a press the tile's sides or a person
  # stop only turns, a step onto ice slides on until the next step is stopped or the ice ends.
  def slid_to(start, presses)
    deltas = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
    taken = @events.values.map { |e| [e.x, e.y] }
    open = lambda do |x, y, d|
      dx, dy = deltas[d]
      $game_map.passable?(x, y, d) && $game_map.passable?(x + dx, y + dy, 10 - d) && !taken.include?([x + dx, y + dy])
    end
    x, y = start
    slid = 0
    presses.each do |d|
      dx, dy = deltas[d]
      next unless open.call(x, y, d)
      x += dx
      y += dy
      moved = 0
      while $game_map.ice?(x, y) && open.call(x, y, d)
        x += dx
        y += dy
        moved += 1
      end
      slid += 1 if moved > 0
    end
    [x, y, slid]
  end
end
