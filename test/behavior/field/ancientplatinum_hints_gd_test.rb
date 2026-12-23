# Ancient Platinum's hints played out over the maps' real tiles: Pastoria Gym (map 163), Veilstone Gym (map 245), the
# Pokemon Mansion (map 157) and the Old Chateau (map 123). With the puzzle assist on, each step does what the hint on
# show says, with the thing it names and the mod's route to it, pressed one by one as the game moves the player, until
# the puzzle is over. Gamedata pass.
class AncientplatinumHintsGdTest < PokeAccessTest
  PASTORIA = ["###################################################",
              "###################################################",
              "##A8888888888888888C.#...#.A88888888888888888888C##",
              "##2################4.......2####################4##",
              "##2#################88C.A88#####################4##",
              "##2###################4.2#######################4##",
              "##2####################8########################4##",
              "##2#############################################4##",
              "##2#############################################4##",
              "##31111111111111111111...1111111111111111####1114##",
              "##.......................................2##4...###",
              "##.......................................2##4...E##",
              "##.......................................2##4...###",
              "##...A888888888888888888888888888888C....2###888C##",
              "##...2##############################4....2######4##",
              "##...2##############################4....2######4##",
              "##...2##############################4....2######4##",
              "##...2##############################4....2######4##",
              "##...2###############################8888#######4##",
              "##...2####11111111111###########################4##",
              "##...2###4...........2##########################4##",
              "##...2###4...........2##########################4##",
              "##...2###4...........2##########################4##",
              "##...2####88888888C..2##########################4##",
              "##...2####111111115..2##########################4##",
              "##...2###4...........2##########################4##",
              "##...31115...........3111111111111111111111111115##",
              "###################################################",
              "###################################################"]
  MANSION = ["############################################################",
             "############################################################",
             "############################################################",
             "############################################################",
             "########..######..######..##################.#########.#####",
             "######....####....####....#################E...........E####",
             "###.......#.......#.......##################...........#####",
             "###.......#.......#.......##################.....#.....#####",
             "###.......#.......#.......##################...........#####",
             "###......E#......E#......E##################...........#####",
             "###......##......##......#########.########.............####",
             "##################################.#########################",
             "######.#######.#######.######..#.....#..#########.##########",
             "######.#######.#######.#####....E...E....########.##########",
             "#.#.......#.......#.......#.....#...#.....#..............#.#",
             "#.#......................................................#.#",
             "#.#.............................E...E....................#.#",
             "############################....#...#....###################",
             "############################.............###################",
             "############################....E...E....###################",
             "############################....#...#....###################",
             "############################.............###################",
             "#############################..#.....#..####################",
             "############################################################",
             "############################################################"]
  CHATEAU = ["###################################",
             "###################################",
             "###################################",
             "###################################",
             "####.....##################..######",
             "##.......##################.......#",
             "##.#.....##################.......#",
             "##.......##################...#####",
             "###......##################...#####",
             "####.#..###################......##",
             "###################################",
             "###################################",
             "###################################",
             "###################################",
             "###################################",
             "###################################",
             "###################################",
             "#############..###.###..###########",
             "##################.################",
             "##########.................########",
             "##########.................########",
             "##########.................########",
             "##########....#########....########",
             "##########....####.####....########",
             "##########....####.####....########",
             "##########....#.#.....#....########",
             "##########.....##...##.....########",
             "##########......#...#......########",
             "##########.....#.....#.....########",
             "#################...###############",
             "###############.......#############",
             "###########...............#########",
             "##########.................########",
             "##########.................########",
             "##########.................########",
             "###################################",
             "###################################"]
  VEILSTONE = ["###################################################",
               "###################################################",
               "###################################################",
               "##....##....##.......................##....##....##",
               "##....##....##.......................##....##....##",
               "##....##....##......E.........E......##....##....##",
               "##....##....##.......................##....##....##",
               "##....##....##.......................##....##....##",
               "##....##....##.......................##....##....##",
               "##....##....##.......................##....##....##",
               "##....##....##.......................##....##....##",
               "##..........##.......................##..........##",
               "##..........##.......................##..........##",
               "###################################################",
               "###################################################",
               "###################################################",
               "###################################################",
               "##..........##.......#...............##..........##",
               "##..........##.......#...............##..........##",
               "##..........##...E.E.#...............##..##########",
               "#####....#########.###...............##..........##",
               "#####....#########.###...............##..........##",
               "#####....#####.......................##########..##",
               "##..........##.......................##########..##",
               "##..........##.......................##..........##",
               "##..........##.......E...E...........##..........##",
               "##..........##.......#...#...........##..........##",
               "###################################################",
               "###################################################"]
  STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
  # Pastoria's trainers, by event id: [x, y]; and its platforms: [x, y, trainers beaten for it to stand, where it leads].
  SWIMMERS = { 6 => [19, 24], 7 => [15, 20], 8 => [4, 21], 9 => [15, 10], 10 => [40, 15] }
  PLATFORMS = { 2 => [10, 22, 2, [3, 25]], 3 => [2, 26, 2, [11, 21]], 4 => [22, 11, 5, [23, 5]] }
  # Veilstone's stairs, by event id: [x, y, whether they go up, where they leave the player].
  FLIGHTS = { 2 => [35, 17, true, [10, 24]], 3 => [3, 17, true, [40, 24]], 4 => [47, 17, true, [3, 3]],
              5 => [40, 4, true, [15, 10]], 6 => [47, 4, true, [10, 3]], 7 => [10, 26, false, [35, 18]],
              9 => [40, 26, false, [3, 18]], 10 => [3, 5, false, [47, 18]], 11 => [10, 5, false, [47, 5]],
              12 => [15, 12, false, [40, 5]] }
  # The rooms of the two gyms' leaders: x0, x1, y0, y1.
  LEADERS = { 163 => [19, 27, 2, 6], 245 => [14, 36, 3, 12] }
  # The mansion's grunts, and the touch events that carry the player through the hall's north wall, up or down.
  GRUNTS = { 18 => [6, 7], 19 => [14, 7], 20 => [22, 7] }
  CORRIDORS = { 10 => [6, 13, 8], 11 => [14, 13, 8], 12 => [22, 13, 8], 13 => [6, 11, 2], 14 => [14, 11, 2],
                15 => [22, 11, 2] }
  # The six tiles of the mansion's shut door.
  DOOR = { 1 => [48, 13], 2 => [48, 12], 3 => [49, 12], 4 => [50, 12], 5 => [50, 13], 6 => [49, 13] }
  # The chateau's trainers, its doors with where each leads, and its stairs with the diagonals of right and left.
  GUESTS = { 7 => [2, 5], 8 => [33, 5] }
  DOORS = { 3 => [9, 23, 8, 7], 4 => [27, 23, 27, 7], 5 => [26, 7, 26, 23], 6 => [9, 7, 10, 23] }
  STAIRS = { 10 => [16, 28, 1, -1], 21 => [15, 27, 1, -1], 11 => [20, 28, -1, 1], 22 => [21, 27, -1, 1] }

  class << self
    attr_accessor :declared
  end

  # Runs as on the game's engine, whose Game_Character#update_command lets each step of a move route touch an event.
  def setup
    super
    Object.const_set(:Game_Character, Class.new { define_method(:update_command) {} })
    PokeAccess::Caches.reset_all
    @was = [$game_map, $game_player, $game_self_switches]
    declare_puzzles
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    Object.send(:remove_const, :Game_Character)
    $game_map, $game_player, $game_self_switches = @was
    super
  end

  test "Pastoria's hints, followed from the door, lead platform by platform to Crasher Wake" do
    world(163, PASTORIA, 15, 26)
    told = play(6, 102, SWIMMERS, :pastoria, PASTORIA_STEPS)
    first, cross, rest, wake = PASTORIA_STEPS.keys
    assert_equal [first, first, cross, rest, rest, rest, wake], told
    assert_equal [23, 5], here
  end

  test "Pastoria's hints lead there too from the door again, whoever is beaten by then" do
    [[2, [6, 7]], [4, [6, 7, 8, 9]], [5, [6, 7, 8, 9, 10]]].each do |n, beaten|
      world(163, PASTORIA, 15, 26)
      play(6, 102, SWIMMERS, :pastoria, PASTORIA_STEPS, beaten)
      assert_equal [23, 5], here, "with #{n} beaten"
    end
  end

  test "Pastoria's platforms are named as such where the hints speak of them, with where each leads" do
    world(163, PASTORIA, 15, 26)
    $game_variables[102] = 5
    pastoria(SWIMMERS.keys)
    names = [2, 4].map { |id| PokeAccess::Locator.target_name(@events[id]) }
    assert_equal [:dir_so, :dir_n].map { |d| "#{t(:ap_platform)}, #{t(:loc_passage_dir, :dir => t(d))}" }, names
  end

  test "Veilstone's hints, followed from the door or a room above, climb to Maylene's room" do
    way_on, twice, again = VEILSTONE_STEPS.keys
    world(245, VEILSTONE, 23, 26)
    assert_equal [way_on, way_on, way_on, twice, way_on], play(8, 0, {}, :veilstone, VEILSTONE_STEPS)
    $game_switches[91] = false
    world(245, VEILSTONE, 10, 5)
    assert_equal [again, way_on], play(8, 0, {}, :veilstone, VEILSTONE_STEPS), "standing on the stairs that go on"
  end

  test "the Mansion's hints, followed from its front door or a room, lead to Saturn" do
    [[34, 22], [6, 9]].each do |at|
      world(157, MANSION, *at)
      told = play(135, 105, GRUNTS, :mansion, MANSION_STEPS)
      assert_equal [MANSION_STEPS.keys[0]] * 3 + [MANSION_STEPS.keys[1]], told, "from #{at.inspect}"
      assert_equal [49, 13], here
      $game_switches[135] = false
    end
  end

  test "the Old Chateau's hints, followed from the front door or a side room, bring Cheryl out" do
    [[18, 34], [5, 7]].each do |at|
      world(123, CHATEAU, *at)
      told = play(121, 101, GUESTS, :chateau, CHATEAU_STEPS)
      assert_equal [CHATEAU_STEPS.keys[0]] * 2 + [CHATEAU_STEPS.keys[1]], told, "from #{at.inspect}"
      assert_equal [18, 26], here
      $game_switches[121] = false
    end
  end

  private

  # What each hint asks for: a trainer of the ids beaten, the platform of the right way used, or the thing of a name
  # stepped into, or the stairs of the right way stepped on, once or again.
  PASTORIA_STEPS = { :ap_pastoria_hint_first => [:beat, 6, 7], :ap_pastoria_hint_cross => [:ride],
                     :ap_pastoria_hint_rest => [:beat, 8, 9, 10], :ap_pastoria_hint_wake => [:ride] }
  VEILSTONE_STEPS = { :puzzle_right_way_hint => [:climb], :ap_veilstone_twice_hint => [:climb, :again],
                      :puzzle_right_way_again => [:again] }
  MANSION_STEPS = { :ap_mansion_hint => [:beat, 18, 19, 20], :ap_mansion_saturn_hint => [:enter, :puzzle_right_way] }
  CHATEAU_STEPS = { :ap_chateau_hint_trainers => [:beat, 7, 8], :ap_chateau_hint_cheryl => [:enter, :ap_chateau_spot] }

  def t(*args); PokeAccess::I18n.t(*args); end
  def mechanics; PokeAccess::World::Mechanics; end
  def here; [$game_player.x, $game_player.y]; end

  # Declares the profile's puzzles on these maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("ancientplatinum")
      all = mechanics.instance_variable_get(:@defs)
      [123, 157, 163, 245].map { |map| [map, all[map]] }
    end
    self.class.declared.each { |map, list| mechanics.instance_variable_get(:@defs)[map] = list }
  end

  # Puts the player at (x, y) of map, drawn as rows, with nothing placed.
  def world(map, rows, x, y)
    $game_map = SideWorld.new(rows, map)
    $game_player = TileWorldPlayer.new(x, y)
    $game_self_switches = {}
    mechanics.forget
    fresh
  end

  def fresh
    PokeAccess::Caches.reset_all
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
    World.next_frame
  end

  # Does what the hint on show says until the puzzle is over, the map staged again after each step by the method stage:
  # the hints followed, in order.
  # param over the switch of the puzzle, var the count of the people beaten (0 for none), people who they are
  def play(over, var, people, stage, steps, beaten = [])
    @people = people
    @beaten = beaten.dup
    @over = over
    told = []
    12.times do
      break if $game_switches[over] || beside_leader?
      $game_variables[var] = @beaten.length if var > 0
      send(stage, @beaten)
      line = PokeAccess::Info.map_text.to_s
      key = steps.keys.find { |k| line.include?(t(k)) }
      assert key, "a hint is on show at #{here.inspect} with #{@beaten.length} beaten: #{line}"
      told.push(key)
      do_step(*steps[key])
    end
    told
  end

  def beside_leader?
    x0, x1, y0, y1 = LEADERS[$game_map.map_id]
    x0 && here[0].between?(x0, x1) && here[1].between?(y0, y1)
  end

  def do_step(what, *args)
    case what
    when :beat then beat(args.reject { |id| @beaten.include?(id) })
    when :ride then ride(target(:puzzle_right_way))
    when :enter then enter(target(args[0]))
    when :climb
      follow(target(:puzzle_right_way))
      step_again if args[0]
    when :again then step_again
    end
  end

  # Off the player's tile, whichever way is open, and back onto it.
  def step_again
    from = here
    d = [2, 4, 6, 8].find { |way| press(way) && here != from }
    press(10 - d)
    refute_equal from, here, "the stairs carry the player the second time"
  end

  # What the puzzles category lists under a name.
  def target(key)
    found = PokeAccess::Puzzles.category_targets.find { |tg| tg.name == t(key) }
    assert found, "#{t(key)} is listed"
    found
  end

  # The first of these people the mod has a way to, walked up to and beaten.
  def beat(ids)
    id = ids.find { |i| (pl = PokeAccess::Locator.route_plan(@events[i])) && pl.kind == :walk && pl.route }
    assert id, "a way to one of #{ids.inspect} from #{here.inspect}"
    follow(@events[id])
    assert_equal 1, (here[0] - @events[id].x).abs + (here[1] - @events[id].y).abs, "beside EV#{id}"
    @beaten.push(id)
  end

  # A platform walked onto and used with the action button, which works on the player's own tile alone.
  def ride(tg)
    follow(tg)
    id, spec = PLATFORMS.find { |_i, (x, y, _n, _to)| here[0].between?(x, x + 2) && here[1].between?(y - 2, y) }
    assert id, "the route ends on a platform, not at #{here.inspect}"
    $game_player.x, $game_player.y = spec[3]
  end

  # A tile the hint says to step into: the walk to it and, where that ends below it, one press up.
  def enter(tg)
    follow(tg)
    press(8) unless here == [tg.x, tg.y]
    assert_equal [tg.x, tg.y], here
    $game_switches[@over] = true
  end

  # The mod's route to a target, pressed.
  def follow(tg)
    plan = PokeAccess::Locator.route_plan(tg)
    assert plan && plan.kind == :walk && plan.route, "a way to #{tg.x},#{tg.y} from #{here.inspect}"
    plan.route.to_a.each { |d| press(d) }
  end

  # An arrow pressed as the game takes it: the stairs the player stands on carry them along their diagonal, else a step
  # where the sides and nobody in the way let it, and then the door, the corridor or the stair stepped on or pushed
  # against.
  def press(d)
    return true if climb(d)
    ahead = [here[0] + STEP[d][0], here[1] + STEP[d][1]]
    $game_player.x, $game_player.y = ahead if $game_player.passable?($game_player.x, $game_player.y, d)
    to = @touch[ahead]
    to = to.call if to.respond_to?(:call)
    $game_player.x, $game_player.y = to if to
    climb(d)
    true
  end

  # Whether the arrow held carried the player along the stairs from the one they stand on, to past the last.
  def climb(d)
    from = here
    while @stairs[here] && [4, 6].include?(d)
      dx = d == 6 ? 1 : -1
      dy = @stairs[here][0] * dx
      $game_player.x += dx
      $game_player.y += dy
    end
    here != from
  end

  # An event on the map: one page with the trigger, sprite, tile and commands of opts, standing in the way when solid.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."])]) + [TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => opts.fetch(:name, "EV#{id}"),
                           :tile_id => opts.fetch(:tile_id, 0), :pages => [page])
    ev.blocking = opts[:solid] || !opts[:sprite].to_s.empty?
    $game_map.events[id] = ev
    @events[id] = ev
  end

  def transfer(map, x, y); TestCmd.new(201, [0, map, x, y, 0, 0]); end

  # A move route of the player, with nothing in the way: 1 down, 6 down right, 7 up left, 4 up...
  def carried(*moves)
    TestCmd.new(209, [-1, TestMoveRoute.new([37, *moves, 38].map { |c| TestMoveCmd.new(c, []) })], 1)
  end

  # Everything off the map, then the people, who stay once beaten.
  def clear_stage
    $game_map.events.clear
    @events = {}
    @touch = {}
    @stairs = {}
    @people.each do |id, (x, y)|
      put(id, x, y, :sprite => "dp_man_18", :name => "Trainer(4)", :trigger => @beaten.include?(id) ? 0 : 2)
    end
  end

  def pastoria(beaten)
    @people = SWIMMERS
    @beaten = beaten
    clear_stage
    PLATFORMS.each do |id, (x, y, n, to)|
      put(id, x, y, :name => "size(3,3)", :tile_id => 2101, :list => [transfer(163, *to)]) if beaten.length >= n
    end
    fresh
  end

  # Each stair as the game's: up, it leaves switch 91 on; down with 91 on, it only turns it off.
  def veilstone(_beaten)
    clear_stage
    FLIGHTS.each do |id, (x, y, up, to)|
      mine, theirs = up ? [91, 90] : [90, 91]
      put(id, x, y, :trigger => 1, :list => [
        TestCmd.new(111, [0, theirs, 0]), TestCmd.new(119, ["Ladder"], 1), TestCmd.new(411),
        TestCmd.new(121, [mine, mine, 0], 1), transfer(245, *to), TestCmd.new(412), TestCmd.new(118, ["Ladder"]), TestCmd.new(121, [theirs, theirs, 1])
      ])
      @touch[[x, y]] = lambda do
        carries = up || !$game_switches[91]
        $game_switches[91] = up
        carries ? to : nil
      end
    end
    fresh
  end

  def mansion(beaten)
    clear_stage
    if beaten.length < 3
      DOOR.each { |id, (x, y)| put(id, x, y, :tile_id => 3763, :solid => true, :list => []) }
    else
      put(6, 49, 13, :trigger => 1, :list => [carried(4, 4, 4), TestCmd.new(355, ["Dialogue.call(:Saturn,:Mansion)"])])
    end
    CORRIDORS.each do |id, (x, y, d)|
      out = TestCmd.new(209, [-1, TestMoveRoute.new([TestMoveCmd.new(1, [])])])
      put(id, x, y, :trigger => 1, :list => d == 8 ? [carried(4, 4, 4)] : [carried(1, 1, 1), TestCmd.new(210), out])
      @touch[[x, y]] = [x, d == 8 ? y - 3 : y + 3]
    end
    fresh
  end

  def chateau(beaten)
    clear_stage
    DOORS.each do |id, (x, y, tx, ty)|
      put(id, x, y, :trigger => 1, :list => [transfer(123, tx, ty)])
      @touch[[x, y]] = [tx, ty]
    end
    STAIRS.each do |id, (x, y, right, left)|
      put(id, x, y, :trigger => 2, :list => [TestCmd.new(111, [11, 6]), carried(right == 1 ? 6 : 8), TestCmd.new(412, []),
                                             TestCmd.new(111, [11, 4]), carried(left == 1 ? 5 : 7), TestCmd.new(412, [])])
      @stairs[[x, y]] = [right, left]
    end
    fresh
  end
end
