# Platinum Dawn's puzzles, shared with Fire Ash through fireash_common: Hearthome's gym of five doors, the ice of
# Snowpoint's gym, whose slides the routes plan over the map's real tiles, the water of Pastoria's and Route 222's unseen
# lines to Spear Pillar; the cave of Lake Acuity is a straight walk to Uxie, its ice out of reach. Gamedata pass.
class PlatinumdawnPuzzlesGdTest < PokeAccessTest
  MAPS = [600, 611, 629, 640]
  ICE = 12

  # Snowpoint Gym's tiles (map 629) from (0,0): '#' shut, '.' floor, 'i' ice; the door is at (6,18), below the floor.
  SNOWPOINT = ["##############",
               "#iiii.....#.i#",
               "#ii#i.....i#i#",
               "#i#iiiiiiiiii#",
               "#i.i#iiii#iii#",
               "#iiii####i#ii#",
               "##iiii#iiiiii#",
               "#iii#iiiiii.i#",
               "#iiiiiiiiiiii#",
               "#iiiiiii#iiii#",
               "#iii.iiiiii#i#",
               "#iiiiii#ii.ii#",
               "#ii#iiiiiiiii#",
               "#iiiiiii#iiii#",
               "#iiii#iiiiiii#",
               "######ii######",
               "...#......#...",
               "...##....##...",
               "##############"]
  # Candice and the four trainers on the ice, by event id: [x, y, facing, sprite].
  SNOWPOINT_PEOPLE = { 2 => [7, 1, 2, "trchar113"], 3 => [10, 11, 8, "trchar035"], 5 => [11, 7, 4, "trchar036"],
                       7 => [11, 1, 6, "trchar035"], 8 => [2, 4, 2, "trchar036"] }
  # Lake Acuity Cave's tiles (map 640) from (0,0): the ice up north is walled off from the floor Uxie stands on.
  ACUITY_CAVE = ["####################",
                 "####################",
                 "####################",
                 "####################",
                 "####################",
                 "####################",
                 "########iiiiiiiiiii#",
                 "########iiiiiiiiiii#",
                 "########iiiiiiiiiii#",
                 "########.....#.....#",
                 "#########...#.#...##",
                 "########.###...###.#",
                 "#########.........##",
                 "########.#.......#.#",
                 "########..###.###..#",
                 "########....#.#....#",
                 "########...#...#...#",
                 "########..#.....#..#",
                 "#############.######"]

  # A TileWorld whose 'i' cells are ice: terrain tag 12 on a tile of its own.
  class IceWorld < TileWorld
    # The tile ids, ice with one of its own.
    class IceData < TileWorld::Data
      def [](x, y, layer); layer == 0 && @world && @world.cell(x, y) == "i" ? 1 + ICE : super; end
    end

    def data; @data ||= IceData.new(self); end
    def terrain_tag(x, y, *_); cell(x, y) == "i" ? ICE : super; end
  end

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

  test "Fantina's five doors are numbered from the common shared with Fire Ash, the assist says the second, her badge ends it" do
    on_map(611)
    { 3 => 16, 9 => 20, 10 => 24, 11 => 28, 12 => 32 }.each { |id, x| pad(id, x, 41, 611, [24, 11]) }
    assert_equal %w[fa_door_1 fa_door_2 fa_door_3 fa_door_4 fa_door_5].map { |k| t(k.to_sym) }, listed.map { |_x, _y, n| n }
    assert_equal [t(:fa_doors_rule)], frame
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:fa_door_2_right), listed[1][2]
    $game_switches[158] = true
    mechanics.forget
    assert_equal [], frame, "Fantina's badge ends the rule"
  end

  test "Snowpoint's gym says the ice rule on arriving, with or without the assist, until Candice's badge" do
    on_map(629)
    assert_equal [t(:fac_ice_rule)], frame
    mechanics.forget
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:fac_ice_rule)], frame
    $game_switches[160] = true
    mechanics.forget
    assert_equal [], frame
  end

  test "Snowpoint's routes reach Candice and each trainer from the door, each ending beside them as the game slides" do
    on_world(629, SNOWPOINT, 6, 17) do
      SNOWPOINT_PEOPLE.each do |id, (x, y, dir, sprite)|
        put(id, x, y, :sprite => sprite, :name => id == 2 ? "Candice" : "Trainer(1)", :dir => dir, :trigger => id == 2 ? 0 : 2)
      end
      put(4, 8, 16, :sprite => "NPC 15", :name => "Gym Guy")
      SNOWPOINT_PEOPLE.each_key do |id|
        ev = @events[id]
        plan = PokeAccess::Locator.route_plan(ev)
        assert_equal :walk, plan.kind, "a way to EV#{id}"
        x, y = stood_after(SNOWPOINT, [6, 17], plan.route.to_a)
        assert_equal 1, (x - ev.x).abs + (y - ev.y).abs, "the presses to EV#{id}, slid as v19 slides, end beside it"
      end
      candice = PokeAccess::Locator.route_plan(@events[2]).route.to_a
      assert_operator slides(SNOWPOINT, [6, 17], candice), :>=, 4, "Candice is reached sliding"
    end
  end

  test "Lake Acuity's cave is six steps up to Uxie, the ice beyond its walls out of reach" do
    on_world(640, ACUITY_CAVE, 13, 17) do
      put(2, 13, 10, :sprite => "UXIE", :name => "Encouter Pokemon")
      plan = PokeAccess::Locator.route_plan(@events[2])
      assert_equal [:walk, [8] * 6], [plan.kind, plan.route.to_a]
      assert_equal 0, slides(ACUITY_CAVE, [13, 17], plan.route.to_a)
      assert_equal :none, PokeAccess::Routes::Planner.plan(13, 7, true).kind, "no way onto the ice"
    end
  end

  test "Pastoria's gym says how to cross the water with the assist alone, on arriving and on the info key, until its badge" do
    on_map(600)
    assert_equal [], frame
    refute_includes info_key, t(:fac_ferry_hint)
    PokeAccess::Config.puzzle_assist = true
    mechanics.forget
    assert_equal [t(:fac_ferry_hint)], frame
    assert_equal [], frame, "said once"
    assert_includes info_key, t(:fac_ferry_hint)
    $game_switches[157] = true
    mechanics.forget
    refute_includes info_key, t(:fac_ferry_hint)
  end

  test "Route 222's unseen lines are no exit and the route to Sunnyshore goes over them, until the scene is over" do
    on_world(630, ["#######", "#.....#", "#######"], 1, 1) do
      line = put(42, 3, 1, :name => "Teleport, size(1,3)", :trigger => 1, :list => [TestCmd.new(201, [0, 970, 18, 36, 8, 0]), TestCmd.new(0, [])])
      door = put(16, 5, 1, :name => "Gate entrance", :trigger => 1, :list => [TestCmd.new(201, [0, 632, 1, 1, 8, 0]), TestCmd.new(0, [])])
      assert PokeAccess::Locator.hidden?(line)
      refute PokeAccess::Locator.hidden?(door)
      plan = PokeAccess::Locator.route_plan(door)
      assert_equal [:walk, [6] * 4], [plan.kind, plan.route.to_a]
    end
    on_world(629, ["#######", "#.....#", "#######"], 1, 1) do
      other = put(42, 3, 1, :trigger => 1, :list => [TestCmd.new(201, [0, 970, 18, 36, 8, 0]), TestCmd.new(0, [])])
      refute PokeAccess::Locator.hidden?(other), "the same number on another map is an exit as any"
    end
  end

  private

  # The spoken text of an i18n key.
  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Declares the profile's puzzles on their maps, the common's with them, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("platinumdawn")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on map with nothing placed, the assist off and the mechanics forgotten.
  def on_map(map)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    $game_self_switches = {}
    $game_map.map_id = map
    @events = {}
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Runs the block on map drawn as rows, the player at (x, y), the real map and player put back after.
  def on_world(map, rows, x, y)
    old_map = $game_map
    old_player = $game_player
    $game_map = IceWorld.new(rows, map)
    $game_player = TileWorldPlayer.new(x, y)
    on_map(map)
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
    yield
  ensure
    $game_map = old_map
    $game_player = old_player
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
  end

  # An event on the map, standing in the way: one page with the trigger, sprite and commands of opts.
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

  # A touch event that only transfers to the tile to of a map, as the doors.
  def pad(id, x, y, map, to)
    page = TestPage.new(:trigger => 1, :sprite => "", :list => [TestCmd.new(201, [0, map, to[0], to[1], 8, 0]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # The tile stood on after the presses from start, moved as v19 moves the player: a press into a wall or a person only
  # turns, a step onto ice slides on until the next tile is shut or the ice ends.
  def stood_after(rows, start, presses)
    walk(rows, start, presses)[0]
  end

  # How many of the presses from start slide past the tile they step onto.
  def slides(rows, start, presses)
    walk(rows, start, presses)[1]
  end

  # [the tile stood on, the slides] after the presses from start.
  def walk(rows, start, presses)
    deltas = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
    taken = @events.values.map { |e| [e.x, e.y] }
    open = lambda { |x, y| y >= 0 && x >= 0 && rows[y] && rows[y][x, 1] && rows[y][x, 1] != "#" && !taken.include?([x, y]) }
    x, y = start
    slid = 0
    presses.each do |d|
      dx, dy = deltas[d]
      next unless open.call(x + dx, y + dy)
      x += dx
      y += dy
      moved = 0
      while rows[y][x, 1] == "i" && open.call(x + dx, y + dy)
        x += dx
        y += dy
        moved += 1
      end
      slid += 1 if moved > 0
    end
    [[x, y], slid]
  end

  # What the puzzles say on the next map frame.
  def frame
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # What the info key says of the map's puzzles.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end
end
