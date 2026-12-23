# Iberia's puzzles done by following what the assist says and nothing else (games/iberia/puzzles/), over the gyms' own
# floors and the bases' own doors: Murcia's step at its "now", Valencia's Slugma pushed as the routes plan it, the doors of
# Valladolid, the crossings of Bilbao with its Ferroseed on their rounds, the Alhambra, Team Talante's base and Hilario's
# lab, from where they start and from where a mistake leaves the player.
class IberiaHintsTest < PokeAccessTest
  # The floors of maps 35 and 168 from (0,0), as SideWorld draws them: who stands still there shut.
  VALENCIA = ["####################################",
              "####################################",
              "############################...##..#",
              "#..###..#######..##..###############",
              "#######.######........##############",
              "##############........##############",
              "##############........##############",
              "########..####........####..########",
              "########..#####......#####..########",
              "########..################...####..#",
              "#######...################....###..#",
              "#.........######....######.........#",
              "#.............########.............#",
              "#.............................##...#",
              "##.....###..............###.......##",
              "######..##...............####..#####",
              "#####..........######..........#####",
              "#####..........######..........#####",
              "######.........######..........#####",
              "######..#.#..#########....##.#.#####",
              "#####....#....########...###.#.#####",
              "#####.#........#######..####...#####",
              "##########.....##..##.............##",
              "#####..##..........................#",
              "#########..........................#",
              "#########...#.##.#....########..####",
              "#########...#####.....##############",
              "#########.....####....##############",
              "#########.............##############",
              "#########.............##############",
              "###############.......##############",
              "################......##############",
              "#################...################",
              "#################...################",
              "#################...################",
              "#################...################",
              "#################...################",
              "#############..##...################",
              "###########.........################",
              "###########.........################",
              "#############..#####################",
              "####################################",
              "####################################"]
  BILBAO = ["#####################################",
            "############################......###",
            "#####################################",
            "############################..##..###",
            "###########################........##",
            "###########################........##",
            "###########################........##",
            "###########################........##",
            "###########################........##",
            "############################......###",
            "#####...####...##############....####",
            "####.....##.....#############....####",
            "####............#############....####",
            "####....####....#############....####",
            "####..######.........#...........####",
            "####..######.....................####",
            "####....######..................#####",
            "####............#####################",
            "####............#####################",
            "#####..........######################",
            "#########..##########################",
            "#########..##########################",
            "#########..##########################",
            "#########..##########################",
            "#########..##########################",
            "########....#########################",
            "########....#########################",
            "########....#########################",
            "########....#########################",
            "######........#..............########",
            "######.......................########",
            "######.......................########",
            "####################...##D...########",
            "####################...##D...########",
            "#########...####.........D...########",
            "########.....##..........D..#########",
            "######...................D...########",
            "######..........##.....##D...########",
            "#######...#....####....##D...########",
            "#########################D...########",
            "##########################..#########",
            "##########################..#########",
            "##########################..#########",
            "##########################..#########",
            "#########################....########",
            "#########################....########",
            "#######...........#..........########",
            "#######......................########",
            "#######......................########",
            "##..##....B####...###################",
            "##........B####...###################",
            "##........B##......####.....#########",
            "##........B.........##.......########",
            "##.#......B..................########",
            "##........B####...........###########",
            "####..###############################",
            "####..###############################",
            "####..###############################",
            "#####################################",
            "#####################################"]
  # The rounds of Bilbao's Ferroseed: event => [x, y, its page's steps].
  ROUNDS = { 8 => [11, 52, "3333333322222222"], 9 => [19, 54, "43331222"], 10 => [25, 51, "111444"],
             11 => [15, 35, "3333322222"], 12 => [9, 37, "4443311122"], 13 => [24, 34, "2222233333"],
             14 => [14, 17, "2222222224444433333333311111"], 15 => [15, 18, "2222222222233333333333"],
             16 => [14, 19, "222222222333333333"], 17 => [4, 11, "11111114444444"], 18 => [11, 11, "33332222"],
             19 => [15, 12, "1111144444"] }
  # Each wall of smoke with the tiles that push the player back, by the levers that clear it.
  SMOKE = { [226] => [[24, 46], [24, 47], [24, 48]], [227] => [[12, 29], [12, 30], [12, 31]],
            [228, 229] => [[18, 14], [18, 15], [18, 16]] }
  LEVERS = { 29 => [28, 53, 226], 30 => [6, 36, 227], 31 => [6, 10, 228], 32 => [13, 10, 229] }
  # The transfers of a base: [map, event, x, y, map it leads to, x, y].
  ALHAMBRA = [[41, 1, 19, 28, 54, 7, 3], [41, 2, 20, 28, 54, 7, 3], [41, 3, 37, 35, 40, 11, 3], [41, 5, 48, 25, 42, 12, 3],
              [41, 6, 49, 25, 42, 12, 3], [41, 7, 4, 25, 55, 7, 28], [42, 1, 12, 3, 41, 48, 24],
              [42, 19, 12, 20, 56, 10, 15], [54, 1, 7, 3, 41, 19, 27], [54, 2, 28, 12, 55, 15, 3],
              [54, 3, 27, 12, 55, 15, 3], [55, 1, 7, 29, 41, 4, 25], [55, 2, 8, 29, 41, 4, 25], [55, 3, 15, 3, 54, 28, 11]]
  TALANTE = [[68, 9, 3, 5, 69, 25, 5], [69, 1, 26, 5, 68, 4, 5], [69, 3, 4, 5, 71, 8, 5], [69, 4, 8, 5, 70, 14, 5],
             [70, 2, 13, 5, 69, 7, 5], [70, 3, 31, 5, 71, 16, 5], [70, 4, 31, 13, 71, 6, 16], [70, 6, 19, 12, 70, 7, 4],
             [70, 7, 8, 4, 70, 19, 13], [71, 1, 15, 5, 70, 30, 5], [71, 2, 29, 5, 72, 12, 5], [71, 3, 9, 5, 69, 5, 5],
             [71, 4, 5, 16, 70, 30, 13], [71, 5, 4, 4, 71, 29, 15], [71, 6, 4, 9, 72, 6, 4], [71, 7, 10, 16, 72, 9, 13],
             [71, 8, 30, 15, 71, 5, 9], [72, 1, 11, 5, 71, 28, 5], [72, 2, 9, 13, 71, 9, 16], [72, 3, 6, 4, 71, 5, 9],
             [72, 5, 2, 12, 72, 32, 14], [72, 6, 31, 13, 72, 3, 13], [72, 12, 27, 3, 73, 9, 12], [72, 13, 28, 3, 73, 9, 12]]
  LAB = [[144, 2, 4, 6, 144, 44, 4], [144, 3, 45, 4, 144, 5, 6], [144, 4, 5, 23, 145, 4, 6], [144, 5, 43, 33, 145, 35, 26],
         [144, 6, 14, 39, 144, 14, 48], [144, 7, 15, 39, 144, 14, 48], [144, 8, 37, 48, 145, 27, 4],
         [144, 9, 14, 47, 144, 14, 38], [144, 10, 15, 47, 144, 14, 38], [145, 1, 5, 6, 144, 6, 23],
         [145, 2, 26, 4, 144, 36, 48], [145, 3, 34, 26, 144, 42, 33], [145, 4, 34, 36, 146, 54, 5],
         [145, 5, 11, 44, 146, 9, 9], [145, 6, 20, 44, 146, 18, 4], [145, 16, 12, 44, 146, 9, 9],
         [145, 17, 21, 44, 146, 18, 4], [146, 1, 9, 8, 145, 11, 43], [146, 2, 18, 3, 145, 21, 43],
         [146, 3, 43, 5, 147, 5, 32], [146, 4, 55, 5, 145, 35, 36], [147, 1, 6, 32, 146, 44, 5]]
  VALLADOLID = [[122, 4, 8, 16, 122, 27, 9], [122, 5, 11, 16, 122, 9, 9], [122, 9, 8, 2, 123, 24, 36],
                [122, 10, 11, 2, 123, 7, 36], [122, 11, 26, 2, 123, 41, 36], [122, 12, 29, 2, 123, 24, 36],
                [123, 12, 6, 29, 123, 24, 22], [123, 13, 9, 29, 123, 7, 22], [123, 14, 23, 29, 123, 41, 22],
                [123, 15, 26, 29, 123, 24, 22], [123, 16, 40, 29, 123, 7, 22], [123, 17, 43, 29, 123, 41, 22],
                [123, 18, 6, 15, 123, 24, 9], [123, 19, 9, 15, 123, 41, 9], [123, 20, 23, 15, 123, 7, 9],
                [123, 21, 26, 15, 123, 24, 9], [123, 22, 40, 15, 123, 41, 9], [123, 23, 43, 15, 123, 7, 9],
                [123, 24, 6, 2, 124, 9, 21], [123, 25, 9, 2, 124, 9, 21], [123, 26, 23, 2, 124, 9, 21],
                [123, 27, 26, 2, 124, 9, 21], [123, 28, 40, 2, 124, 9, 21], [123, 29, 43, 2, 124, 9, 21]]
  # The tiles of Valladolid's hidden Pokemon.
  HIDDEN = [[122, 27, 9], [123, 7, 36], [123, 41, 22], [123, 7, 22]]
  STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }

  # An event the game moves by its page's route or by a push, on a SideWorld: solid, stopped by a shut side, the player and
  # the other solid events.
  class Walker < TestGameEvent
    attr_accessor :real_x, :real_y

    def initialize(opts)
      super
      self.blocking = true
      @real_x = x * 128
      @real_y = y * 128
      return unless opts[:round]
      @move_route = TestMoveRoute.new(opts[:round].chars.map { |c| TestMoveCmd.new(c.to_i) }.push(TestMoveCmd.new(0)))
      @move_route_index = 0
      @move_speed = 5.0
      @stopped = 0
      start = [x, y]
      page = @event.pages[0]
      page.move_route = @move_route
      @event.define_singleton_method(:x) { start[0] }
      @event.define_singleton_method(:y) { start[1] }
    end

    def passable?(px, py, d)
      nx = px + STEP[d][0]
      ny = py + STEP[d][1]
      return false if [nx, ny] == [$game_player.x, $game_player.y]
      return false unless $game_map.passable?(px, py, d) && $game_map.passable?(nx, ny, 10 - d)
      $game_map.events.values.none? { |e| !e.equal?(self) && e.blocking && !e.through && [e.x, e.y] == [nx, ny] }
    end

    def moving?; @real_x != x * 128 || @real_y != y * 128; end

    # A frame of the game's Game_Character#update: 32 units nearer its tile, or, once still, its route's next command;
    # true when that walks it into the player.
    def frame
      if moving?
        @real_x += [[x * 128 - @real_x, 32].min, -32].max
        @real_y += [[y * 128 - @real_y, 32].min, -32].max
      else
        @stopped += 1
      end
      return false if @stopped == 0 || moving?
      code = @move_route.list[@move_route_index].code
      if code == 0
        @move_route_index = 0
        return false
      end
      dx, dy = { 1 => [0, 1], 2 => [-1, 0], 3 => [1, 0], 4 => [0, -1] }[code]
      return true if [x + dx, y + dy] == [$game_player.x, $game_player.y]
      self.x += dx
      self.y += dy
      @stopped = 0
      @move_route_index += 1
      false
    end
  end

  def setup
    super
    @old_map = $game_map
    @old_player = $game_player
    @selfs = $game_self_switches
    Harness.load_puzzles("iberia")
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $game_map = @old_map
    $game_player = @old_player
    $game_self_switches = @selfs
    PokeAccess::IberiaMurciaGym.reset
    PokeAccess::IberiaBilbaoGym.reset
    PokeAccess::IberiaCue.reset
    PokeAccess::IberiaEncierro.tick
    super
  end

  test "Murcia: a step taken 0.2 to 0.6 seconds after its now lands with the Diglett hidden, wherever its round was" do
    world(["....", "....", "....", "...."], 21, 0, 0)
    gym = PokeAccess::IberiaMurciaGym
    $game_player.x, $game_player.y = 2, 22
    [8, 24].each do |react|
      (0...gym::ROUND).each do |start|
        gym.reset
        on = lambda { |f| (f + start) % gym::ROUND < gym::OUT }
        switch(311, on.call(0))
        press = nil
        f = 0
        until press && f == press + 11
          f += 1
          assert f < 200, "no now"
          SpeakCapture.clear
          PokeAccess::IberiaCue.reset
          gym.tick
          press ||= f + react if SpeakCapture.lines.include?(t(:ib_go))
          switch(311, on.call(f))
        end
        refute $game_switches[311], "caught #{react} frames after now, the round begun at #{start}"
      end
    end
  end

  test "Valencia: pushed as the route to the unlit falla says, the Slugma lights the three, and the hint ends" do
    valencia(7, 21)
    assert_includes info_key, t(:ib_valencia_hint_lever)
    slugma = loose_slugma(11, 24)
    fallas = PokeAccess::IberiaValenciaGym::FALLAS
    pushes = 0
    until fallas.all? { |sw, _at| $game_switches[sw] }
      assert (pushes += 1) < 90, "still pushing, the Slugma on #{[slugma.x, slugma.y].inspect}"
      push_as_told(slugma)
      fallas.each { |sw, at| switch(sw, true) if at == [slugma.x, slugma.y] }
      settle
    end
    refute_includes info_key.to_s, t(:ib_valencia_hint_push)
  end

  test "Valencia: a Slugma no push frees has no route, and the hint's way out, a Vanillite and the lever, is open" do
    valencia(18, 30)
    loose_slugma(9, 27)
    assert_equal :none, falla_plan.kind
    assert_includes info_key, t(:ib_valencia_hint_push)
    loose_slugma(7, 24)
    assert_includes info_key, t(:ib_valencia_hint_pen), "back in its pen on coming in again, the lever still down"
    switch(120, false)
    settle
    assert_includes info_key, t(:ib_valencia_hint_lever), "once a Vanillite is touched"
  end

  test "Bilbao: going where the list says and crossing at now, from the door and from where a Ferroseed sends back" do
    [[0, 4, 56], [0, 16, 49], [1, 21, 32], [2, 9, 22], [3, 9, 22], [4, 9, 22]].each_with_index do |(pulled, x, y), seed|
      bilbao(pulled, x, y)
      play_bilbao(Random.new(seed))
      assert_equal :leader, PokeAccess::IberiaBilbaoGym.part, "from #{[x, y].inspect} with #{pulled} levers"
    end
  end

  test "Pamplona: each leg is said as it starts, wherever a dodge leaves the player, and they end at the finish" do
    world(["#########", "#......##", "#......##", "#####..##", "#####..##", "#####..##", "#####..##", "#########"], 100, 5, 6)
    put(52, 1, 1, :solid => false, :list => [TestCmd.new(121, [137, 137, 1]), TestCmd.new(0, [])])
    switch(137, true)
    settle
    run = PokeAccess::IberiaEncierro
    leg = nil
    heard = []
    30.times do |i|
      SpeakCapture.clear
      run.tick
      heard.push(SpeakCapture.lines[0]) unless SpeakCapture.lines.empty?
      leg = run.leg([$game_player.x, $game_player.y]) unless SpeakCapture.lines.empty?
      break if [$game_player.x, $game_player.y] == [1, 1]
      walk(i == 1 ? 6 : leg[0])
    end
    assert_equal [1, 1], [$game_player.x, $game_player.y]
    said = lambda { |n, dir| t(:loc_leg, :n => n, :dir => t(dir)) }
    assert_equal [said.call(5, :dir_up), said.call(4, :dir_up), said.call(5, :dir_left)], heard, "the second, where the dodge left it"
  end

  test "Valladolid: every door listed as the right way leads to the Monarchs and none onto a hidden Pokemon" do
    reached = follow_doors(VALLADOLID, [122, 9, 27], 124) do |map, _id, land|
      refute_includes HIDDEN, land, "a door of map #{map}"
    end
    assert reached > 5
  end

  test "Valladolid: the doors that land on a hidden Pokemon are told apart with the assist, those and no other" do
    [122, 123].each do |map|
      enter(VALLADOLID, [map, 9, 27])
      trapped = VALLADOLID.select { |m, _id, _x, _y, *land| m == map && HIDDEN.include?(land) }.map { |_m, id, *_r| id }
      named = PokeAccess::Puzzles.category_targets.select { |tg| tg.name == t(:ib_valladolid_trap_door) }
      assert_equal trapped, named.map { |tg| tg.ref }.sort
    end
  end

  test "The Alhambra: the way listed goes by the four fountains and down, whichever are flowing" do
    does = { [54, 4] => 57, [55, 5] => 58, [54, 5] => 56, [41, 16] => 55 }
    at = { [54, 4] => [6, 9], [55, 5] => [8, 11], [54, 5] => [28, 4], [41, 16] => [52, 8] }
    [[], [55], [56, 58], [55, 56, 57]].each do |flowing|
      follow_doors(ALHAMBRA, [41, 37, 34], 56, does, at, flowing) { $game_variables[106] = [55, 56, 57, 58].count { |s| $game_switches[s] } }
    end
  end

  test "Team Talante's base: the way listed gets past the grunt, to the cell, to the panel and to the last room" do
    does = { [68, 2] => 79, [70, 9] => 80, [69, 2] => 82 }
    follow_doors(TALANTE, [68, 17, 8], 73, does, { [68, 2] => [6, 10], [70, 9] => [3, 11], [69, 2] => [18, 12] }, [])
  end

  test "Hilario's lab: the way listed puts out both lasers, notes the name down and opens the doors" do
    does = { [145, 15] => 213, [145, 11] => 212, [144, 21] => 215, [147, 14] => 214 }
    at = { [145, 15] => [42, 5], [145, 11] => [44, 32], [144, 21] => [16, 53], [147, 14] => [22, 43] }
    follow_doors(LAB, [144, 17, 6], 214, does, at, [])
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  def mechanics; PokeAccess::World::Mechanics; end

  def info_key; PokeAccess::Info.map_text; end

  def switch(sw, on); $game_switches[sw] = on; end

  # Reads the world afresh, as after an event's end.
  def settle
    PokeAccess::Caches.reset_all
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
    World.next_frame
  end

  # Puts the player at (x, y) of map, drawn as rows, with nobody on it.
  def world(rows, map, x, y)
    $game_map = SideWorld.new(rows, map)
    $game_player = TileWorldPlayer.new(x, y)
    $game_self_switches = {}
    mechanics.forget
    settle
  end

  # An event of a map, with the page's commands and what Walker takes.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 1), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(0, [])]))
    ev = Walker.new(:id => id, :x => x, :y => y, :pages => [page], :round => opts[:round])
    ev.blocking = opts.fetch(:solid, true)
    $game_map.events[id] = ev
  end

  # Valencia's gym with its Slugma in its pen.
  def valencia(x, y)
    world(VALENCIA, 35, x, y)
    [120, 121, 123, 125, 129].each { |sw| switch(sw, false) }
    settle
  end

  # The Slugma let out, on (x, y).
  def loose_slugma(x, y)
    switch(120, true)
    list = { 2 => 1, 4 => 2, 6 => 3, 8 => 4 }.map do |d, move|
      [TestCmd.new(111, [6, -1, d]), TestCmd.new(209, [0, TestMoveRoute.new([TestMoveCmd.new(move), TestMoveCmd.new(0)])], 1),
       TestCmd.new(0, [], 1), TestCmd.new(412, [])]
    end
    ev = put(7, x, y, :sprite => "218", :list => list.flatten.push(TestCmd.new(0, [])))
    settle
    ev
  end

  # The plan of the route to the falla the puzzles category lists.
  def falla_plan
    PokeAccess::Puzzles.carry_plan(PokeAccess::Puzzles.category_targets.find { |tg| tg.name == t(:ib_valencia_falla) })
  end

  # Walks the route to the falla up to its push, over the gym's floor, and makes it.
  def push_as_told(slugma)
    plan = falla_plan
    assert_equal :assisted, plan.kind, "with the Slugma on #{[slugma.x, slugma.y].inspect}"
    plan.route.each { |d| walk(d) }
    d = STEP.keys.find { |k| [$game_player.x + STEP[k][0], $game_player.y + STEP[k][1]] == [slugma.x, slugma.y] }
    assert d, "not beside the Slugma"
    assert slugma.passable?(slugma.x, slugma.y, d), "the Slugma on #{[slugma.x, slugma.y].inspect} does not go #{d}"
    slugma.x += STEP[d][0]
    slugma.y += STEP[d][1]
  end

  # One step of the player, over open floor.
  def walk(d)
    assert $game_player.passable?($game_player.x, $game_player.y, d), "no step #{d} from #{[$game_player.x, $game_player.y].inspect}"
    $game_player.x += STEP[d][0]
    $game_player.y += STEP[d][1]
  end

  # Bilbao's gym with that many levers pulled and its Ferroseed on their rounds.
  def bilbao(pulled, x, y)
    world(BILBAO, 168, x, y)
    PokeAccess::IberiaBilbaoGym.reset
    LEVERS.values.each_with_index { |(_x, _y, sw), i| switch(sw, i < pulled) }
    switch(230, false)
    smoke
    LEVERS.each { |id, (lx, ly, sw)| put(id, lx, ly, :trigger => 0, :sprite => "palancas", :list => [TestCmd.new(121, [sw, sw, 0]), TestCmd.new(0, [])]) }
    ROUNDS.each do |id, (sx, sy, round)|
      put(id, sx, sy, :trigger => 2, :sprite => "597", :round => round,
                      :list => [TestCmd.new(201, [0, 168, 9, 22, 2, 0]), TestCmd.new(0, [])])
    end
    settle
  end

  # The walls of smoke that stand, shut.
  def smoke
    SMOKE.each_with_index do |(levers, tiles), i|
      up = !levers.all? { |sw| $game_switches[sw] }
      tiles.each_with_index { |(sx, sy), k| up ? put(60 + i * 3 + k, sx, sy, :sprite => "Humo") : $game_map.events.delete(60 + i * 3 + k) }
    end
  end

  # Plays the gym to its leader's room: walks to what the list marks, pulls the lever there or crosses at "now".
  def play_bilbao(chance)
    gym = PokeAccess::IberiaBilbaoGym
    seeds = ROUNDS.keys.map { |id| $game_map.events[id] }
    chance.rand(400).times { seeds.each { |ev| ev.frame } }
    40.times do
      return if gym.part == :leader
      mark = PokeAccess::Puzzles.phase_targets(mechanics.instances.map { |i| i.spec }.find { |s| s[:phases] })
      assert_equal 1, mark.length, "marked from #{[$game_player.x, $game_player.y].inspect} with #{gym.stage} levers"
      plan = PokeAccess::Locator.route_plan(mark[0])
      assert_equal :walk, plan.kind, "to #{[mark[0].x, mark[0].y].inspect} from #{[$game_player.x, $game_player.y].inspect}"
      plan.route.each { |d| step_in_time(d, 8, seeds) }
      lever = LEVERS[mark[0].ref]
      if lever
        switch(lever[2], true)
        smoke
        settle
      else
        cross(gym.station, chance, seeds)
      end
    end
    flunk "the gym never ends"
  end

  # Waits on a station for its "now", then walks its crossing, starting and walking as fast or as slow as a player may.
  def cross(here, chance, seeds)
    assert here, "no station on #{[$game_player.x, $game_player.y].inspect}"
    gym = PokeAccess::IberiaBilbaoGym
    SpeakCapture.clear
    gym.tick
    way = here[3].map { |d, n| [d] * n }.flatten
    assert_equal [t(:ib_bilbao_wait, :way => PokeAccess::Routes::Text.steps(way))], SpeakCapture.lines
    frames = 0
    SpeakCapture.clear
    until SpeakCapture.lines.include?(t(:ib_go))
      assert (frames += 1) < 700, "no now on #{here[1, 2].inspect}"
      caught(seeds)
      PokeAccess::IberiaCue.reset
      gym.tick
    end
    (8 + chance.rand((here[4] * 40).round + 1) + 2).times { caught(seeds) }
    pace = [6, 8][chance.rand(2)]
    way.each_with_index { |d, i| step_in_time(d, pace + (way[i + 1] && way[i + 1] != d ? chance.rand(7) : 0), seeds) }
  end

  # A step of the player that takes that many frames.
  def step_in_time(d, frames, seeds)
    caught(seeds)
    walk(d)
    (frames - 1).times { caught(seeds) }
  end

  # A frame of the Ferroseed, none of which may walk into the player.
  def caught(seeds)
    seeds.each { |ev| refute ev.frame, "Ferroseed #{ev.id} touched the player on #{[$game_player.x, $game_player.y].inspect}" }
  end

  # Comes onto a map of a base at [map, x, y], with the transfers of doors and the events of does on it.
  def enter(doors, at, does = {}, spots = {})
    map, x, y = at
    world(["."], map, x, y)
    doors.each do |m, id, dx, dy, *to|
      next unless m == map
      put(id, dx, dy, :solid => false, :list => [TestCmd.new(201, [0, to[0], to[1], to[2], 0, 0]), TestCmd.new(0, [])])
    end
    does.each do |(m, id), sw|
      next if m != map || $game_switches[sw]
      put(id, spots[[m, id]][0], spots[[m, id]][1], :solid => false, :list => [TestCmd.new(121, [sw, sw, 0]), TestCmd.new(0, [])])
    end
    settle
  end

  # Takes everything listed as the right way, from where the player stands on, until each way ends on map or switch goal;
  # how many places were gone through. does is what an event turns on, spots where it stands; the block gets each door
  # taken, as [map, event, where it lands].
  def follow_doors(doors, from, goal, does = {}, spots = {}, on = [])
    all = does.values
    todo = [[from, on]]
    seen = {}
    until todo.empty?
      at, now = todo.pop
      next if seen[[at, now]]
      seen[[at, now]] = true
      assert seen.length < 400, "the ways go on for ever"
      all.each { |sw| switch(sw, now.include?(sw)) }
      yield(at[0], nil, at) if block_given? && !does.empty?
      enter(doors, at, does, spots)
      listed = PokeAccess::Puzzles.category_targets.select { |tg| tg.name == t(:puzzle_right_way) }.map { |tg| tg.ref }
      refute_empty listed, "nothing listed on #{at.inspect} with #{now.inspect} on"
      listed.each do |id|
        sw = does[[at[0], id]]
        if sw
          x, y = spots[[at[0], id]]
          todo.push([[at[0], x, y], now.dup.push(sw).sort]) unless sw == goal
        else
          to = doors.find { |m, i, *_r| m == at[0] && i == id }[4, 3]
          yield(at[0], id, to) if block_given? && does.empty?
          todo.push([to, now]) unless to[0] == goal
        end
      end
    end
    seen.length
  end
end
