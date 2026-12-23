# Pokemon Zeta and Omicron's puzzles (games/zetaomicron/puzzles/) on the shipped profile, over events shaped like the
# game's: the gyms of Superior, Onega, Agassiz, Treader, Blackfist and Caspian, the Inferno Chamber of the Delta Temple,
# six rooms of the Sephirot and the Gold Cuff Temple. Without the puzzle assist the room, its rule and what shows are
# heard; with it, the counts, the answers and the way on.
class ZetaomicronPuzzlesTest < PokeAccessTest
  MAPS = [76, 106, 169, 215, 289, 287, 286, 288, 619, 427, 428, 430, 431, 434, 435, 647, 529, 528, 266, 267, 462, 463,
          464, 465, 466, 620, 628, 623, 119, 689, 690]
  SWITCHES = [4, 5, 6, 9, 10, 172, 182, 184, 185, 196, 276, 277, 279, 280, 281, 282, 284, 286, 287, 288, 289, 290, 291, 292]
  VARS = [22, 37, 53, 85, 86, 87, 95]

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

  test "Superior Gym tells its rule, names the flowers not found yet and counts them on the info key" do
    on_map(76, 9, 19)
    { 9 => [12, 9], 10 => [12, 4], 11 => [7, 4], 15 => [7, 12] }.each { |id, (x, y)| put(id, x, y) }
    assert_equal [t(:zo_superior_rule)], frame
    flower = t(:zo_superior_flower)
    assert_equal [[7, 4, flower], [7, 12, flower], [12, 4, flower], [12, 9, flower]], listed
    $game_self_switches[[76, 10, "A"]] = true
    assert_equal 4, listed.length, "a self switch is not what the game sets"
    @events[10].instance_variable_set(:@tempSwitches, { "A" => true })
    $game_variables[22] = 1
    assert_equal [[7, 4, flower], [7, 12, flower], [12, 9, flower]], listed
    assert_includes info_key, progress(:zo_superior_flowers, 1, 4)
    $game_variables[22] = 4
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Onega Gym tells its rule, and with the assist lists the pad that leads on from each room toward Gideon" do
    on_map(106, 9, 19)
    { 13 => [8, 16, 9, 13], 8 => [12, 15, 7, 3], 6 => [6, 5, 14, 6], 5 => [15, 8, 8, 5], 26 => [7, 6, 9, 16],
      21 => [10, 13, 6, 18] }.each { |id, (x, y, tx, ty)| pad(id, x, y, 106, [tx, ty]) }
    assert_equal [t(:zo_onega_rule)], frame
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_ways({ [9, 19] => [[8, 16]], [9, 14] => [[12, 15]], [6, 4] => [[6, 5]], [14, 7] => [[15, 8]],
                  [8, 8] => [[7, 6]], [9, 5] => [] }, "Onega")
    $game_switches[5] = true
    walk_to(9, 19)
    assert_empty right_way
  end

  test "Agassiz Gym names its rocks and takes each one for the control of the stone beside it" do
    on_map(169, 14, 27)
    rock_and_stone(5, 10, 15, 6, 9, 15)
    rock_and_stone(21, 11, 5, 8, 11, 6)
    assert_equal [t(:zo_agassiz_rule)], frame
    rocks = listed.select { |_x, _y, n| n == t(:zo_agassiz_rock) }
    assert_equal [[10, 15, t(:zo_agassiz_rock)], [11, 5, t(:zo_agassiz_rock)]], rocks
    inst = mechanics.instances.find { |i| i.map_id == 169 }
    assert_equal [5, 21], inst.controls.keys.sort
    $game_self_switches[[169, 5, "A"]] = true
    assert_equal [[11, 5, t(:zo_agassiz_rock)]], listed.select { |_x, _y, n| n == t(:zo_agassiz_rock) }
  end

  test "Treader Gym names its signs, and with the assist lists the ones that open the way, the easy one last" do
    on_map(215, 15, 26)
    { 3 => [7, 19], 18 => [18, 17], 8 => [22, 12], 4 => [22, 8], 9 => [10, 8], 10 => [11, 8] }.each do |id, (x, y)|
      put(id, x, y, :tile_id => 391)
    end
    assert_equal [t(:zo_treader_rule)], frame
    assert_equal 6, listed.count { |_x, _y, n| n == t(:zo_treader_sign) }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[7, 19], [18, 17]], right_way
    $game_self_switches[[215, 18, "A"]] = true
    assert_equal [[22, 12]], right_way
    assert_equal 5, listed.count { |_x, _y, n| n == t(:zo_treader_sign) }
    $game_self_switches[[215, 8, "A"]] = true
    assert_equal [[22, 8]], right_way
    $game_self_switches[[215, 4, "A"]] = true
    assert_equal [[11, 8]], right_way
    assert_includes info_key, t(:zo_treader_hint_easy)
    $game_self_switches[[215, 9, "A"]] = true
    assert_empty right_way
  end

  test "Blackfist Gym lists each barrier once, takes the answer that counts as the right one and says a miss sends back" do
    on_map(289, 19, 18)
    wrong = [TestCmd.new(201, [0, 289, 19, 18, 0, 0], 1), TestCmd.new(122, [37, 37, 0, 0, 0], 1)]
    right = [TestCmd.new(122, [37, 37, 1, 0, 1], 1)]
    list = menu(%w[True False], [wrong, right])
    { 2 => 3, 4 => 1, 5 => 2 }.each { |id, x| put(id, x, 15, :tile_id => 623, :list => list) }
    { 1 => [3, 14], 3 => [3, 16] }.each { |id, (x, y)| put(id, x, y, :tile_id => 631) }
    assert_equal [t(:zo_blackfist_rule)], frame
    assert_equal [[2, 15, t(:zo_blackfist_barrier)]], listed
    assert_equal "False", right_option(2, list)
    fire(@events[2])
    assert_equal t(:loc_teleport_back), PokeAccess::Puzzles.sent_back_line([3, 15, 289], [19, 18, 289])
  end

  test "Caspian Gym names the lava switch of each level" do
    { 287 => 9, 286 => 6, 288 => 5 }.each do |map, id|
      on_map(map, 19, 72)
      put(id, 16, 54, :trigger => 1, :list => [TestCmd.new(201, [0, map, 16, 54, 0, 0]), TestCmd.new(0, [])])
      assert_includes listed, [16, 54, t(:zo_caspian_switch)], "map #{map}"
    end
  end

  test "the Inferno Chamber names its gems and, with the assist, lists the next of one row at a time, the bridge's first" do
    on_map(619, 57, 18)
    { 111 => 59, 112 => 58, 113 => 57 }.each { |id, x| put(id, x, 15) }
    { 114 => 59, 115 => 57, 116 => 58 }.each { |id, x| put(id, x, 21) }
    frame
    assert_equal 3, listed.count { |_x, _y, n| n == t(:zo_inferno_gem_yellow) }
    assert_equal 3, listed.count { |_x, _y, n| n == t(:zo_inferno_gem_red) }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[58, 21]], right_way
    assert_equal 1, info_key.scan(t(:puzzle_right_way_hint)).length
    $game_variables[87] = 2
    assert_equal [[57, 21]], right_way
    $game_variables[85] = 3
    assert_equal [[59, 15]], right_way, "the bridge leads north, to the yellow ones"
    $game_variables[86] = 2
    $game_variables[85] = 0
    $game_switches[276] = true
    assert_equal [[58, 15]], right_way
    $game_switches[277] = true
    assert_empty right_way
  end

  test "the event that sets the bridge back east, which nothing shows, is never listed" do
    on_map(619, 60, 18)
    put(2, 58, 18, :list => [TestCmd.new(122, [84, 84, 0, 0, 0]), TestCmd.new(122, [85, 85, 0, 0, 0]), TestCmd.new(0, [])])
    put(110, 41, 19, :trigger => 1, :list => [TestCmd.new(122, [85, 85, 1, 0, 1]), TestCmd.new(0, [])])
    [false, true].each do |assist|
      PokeAccess::Config.puzzle_assist = assist
      assert_equal [[41, 19, t(:zo_inferno_bridge_plate)]], listed
    end
  end

  test "the Inferno Chamber's plate turns the bridge, which is said by the way it points; the assist counts the steps west" do
    on_map(619, 43, 19)
    put(110, 41, 19, :trigger => 1, :list => [TestCmd.new(122, [85, 85, 1, 0, 1]), TestCmd.new(0, [])])
    frame
    assert_includes listed, [41, 19, t(:zo_inferno_bridge_plate)]
    assert_equal ["#{t(:zo_inferno_bridge)}: #{t(:dir_s)}"], frame { $game_variables[85] = 1 }
    refute_includes info_key.to_s, t(:zo_inferno_bridge_hint, :n => 1)
    PokeAccess::Config.puzzle_assist = true
    refute_includes info_key.to_s, t(:zo_inferno_bridge_hint, :n => 1), "west is shut until both rows are lit"
    $game_switches[276] = $game_switches[277] = true
    assert_includes info_key, t(:zo_inferno_bridge_hint, :n => 1)
    $game_variables[85] = 3
    assert_includes info_key, t(:zo_inferno_bridge_hint, :n => 3)
    $game_variables[85] = 2
    refute_includes info_key.to_s, t(:zo_inferno_bridge_hint, :n => 0)
  end

  test "Yesod names the holes still open and counts the boulders in; the assist tracks the next boulder to its hole" do
    on_map(427, 18, 28)
    { 10 => [13, 17], 11 => [21, 14], 12 => [21, 18], 13 => [21, 25] }.each do |id, (x, y)|
      put(id, x, y, :list => [TestCmd.new(0, [])])
    end
    put(5, 15, 24, :sprite => "Object boulder")
    frame
    holes = lambda { listed.select { |_x, _y, n| n == t(:zo_yesod_hole) }.map { |x, y, _n| [x, y] } }
    assert_equal [[13, 17], [21, 14], [21, 18], [21, 25]], holes.call, "the map draws them, their events do not"
    $game_self_switches[[427, 6, "A"]] = true
    $game_self_switches[[427, 10, "A"]] = true
    assert_equal [[21, 14], [21, 18], [21, 25]], holes.call
    assert_equal progress(:zo_yesod_filled, 1, 4), info_key, "the count is said once"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[21, 14], [21, 18], [21, 25]], holes.call, "the boulder's own hole is its goal, listed once"
    PokeAccess::Config.puzzle_assist = false
    %w[B C D].each { |l| $game_self_switches[[427, 6, l]] = true }
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Binah names its five stones by the colour its riddle tells them by, and the assist lists the blue one" do
    on_map(434, 17, 16)
    { 7 => 16, 3 => 17, 4 => 18, 6 => 19, 5 => 20 }.each { |id, x| put(id, x, 12) }
    frame
    colours = %w[blue purple red gold green].map { |c| t("zo_stone_#{c}".to_sym) }
    assert_equal colours.each_with_index.map { |c, i| [16 + i, 12, c] }, listed.select { |_x, y, _n| y == 12 }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[16, 12]], right_way
    $game_self_switches[[434, 8, "A"]] = true
    assert_empty right_way
  end

  test "Keter's guardians say with the assist which Regi has to lead, until their gate is open" do
    on_map(435, 19, 60)
    { 1 => 57, 31 => 33, 2 => 11 }.each { |id, y| put(id, 19, y) }
    frame
    assert_empty use(1)
    PokeAccess::Config.puzzle_assist = true
    lines = [:zo_keter_regice, :zo_keter_regirock, :zo_keter_registeel].map { |k| [t(k)] }
    (0..3).each do |open|
      $game_variables[53] = open
      assert_equal [[]] * open + lines[open..-1], [1, 31, 2].map { |id| use(id) }
    end
  end

  test "Hod names its two barriers until the stone of Netzach is touched, and the assist says what takes them away" do
    on_map(428, 16, 23)
    put(1, 12, 18, :tile_id => 451, :list => [])
    put(3, 23, 13, :tile_id => 451, :list => [])
    frame
    barrier = t(:zo_hod_barrier)
    assert_equal [[12, 18, barrier], [23, 13, barrier]], listed
    refute_includes info_key.to_s, t(:zo_hod_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:zo_hod_hint)
    $game_switches[184] = true
    assert_empty listed
    refute_includes info_key.to_s, t(:zo_hod_hint)
  end

  test "Netzach names its stone, which the assist lists as the right way until it is touched" do
    on_map(430, 18, 10)
    put(3, 18, 8, :list => [TestCmd.new(101, ["\\pn touched the stone!"]), TestCmd.new(121, [184, 184, 0]),
                            TestCmd.new(0, [])])
    frame
    assert_includes listed, [18, 8, t(:zo_stone_green)]
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[18, 8]], right_way
    $game_switches[184] = true
    assert_empty right_way
  end

  test "Gevurah names its stone and the gap's edge; the assist lists the stone, then where to jump from while the burst lasts" do
    on_map(431, 18, 22)
    put(4, 16, 13)
    [15, 16, 17].each_with_index { |y, i| put(5 + i, 22, y, :trigger => 1) }
    frame
    seen = listed
    assert_includes seen, [16, 13, t(:zo_stone_red)]
    assert_equal 1, seen.count { |_x, _y, n| n == t(:zo_gevurah_gap) }, "the edge's three tiles are one target"
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[16, 13]], right_way
    assert_includes info_key, t(:zo_gevurah_hint)
    $game_switches[185] = true
    walk_to(17, 13)
    assert_equal [[23, 17]], right_way, "the east side of the gap, the only one it is jumped from"
    walk_to(19, 16)
    assert_empty right_way, "west of the gap the way on is Binah's"
    $game_switches[185] = false
    walk_to(15, 9)
    assert_empty right_way
  end

  test "the Gold Cuff Temple's statue says its code with the assist alone" do
    on_map(647, 38, 22)
    put(1, 38, 21, :tile_id => 1358)
    frame
    assert_empty use(1)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:zo_iota_photo)], use(1), "it takes no code before the photograph is seen"
    $game_switches[182] = true
    assert_equal [t(:puzzle_answer, :a => "eternal")], use(1)
  end

  test "Incipio A names the statues still standing and counts the beaten ones with the assist" do
    on_map(529, 26, 60)
    put(22, 16, 56)
    put(23, 20, 56)
    frame
    assert_equal [[16, 56, t(:zo_incipio_statue)], [20, 56, t(:zo_incipio_statue)]], listed
    $game_self_switches[[529, 22, "A"]] = true
    $game_variables[95] = 1
    assert_equal [[20, 56, t(:zo_incipio_statue)]], listed
    refute_includes info_key.to_s, progress(:zo_incipio_beaten, 1, 18)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, progress(:zo_incipio_beaten, 1, 18)
  end

  test "a statue of Incipio A says with the assist the plate its page looks for in the bag, until it is there" do
    on_map(529, 26, 60)
    ask = "$PokemonBag.pbQuantity(PBItems::SKYPLATE) > 0"
    put(22, 16, 56)
    put(23, 20, 56, :list => [TestCmd.new(101, ["The statue reads: Caelitus."]), TestCmd.new(111, [12, ask]), TestCmd.new(0, [])])
    had = PBItems.const_defined?(:SKYPLATE)
    PBItems.const_set(:SKYPLATE, 300) unless had
    frame
    assert_empty use(23)
    PokeAccess::Config.puzzle_assist = true
    plate = PokeAccess::Data.item_name(PBItems::SKYPLATE)
    assert_equal [t(:zo_incipio_plate, :item => plate)], use(23)
    assert_empty use(22), "it asks for none"
  ensure
    PBItems.send(:remove_const, :SKYPLATE) unless had
  end

  test "Frigida Z names the holes drawn in its ice, routes keep off them, and a fall is said to lead back to the entrance" do
    on_map(528, 36, 104)
    pad(3, 47, 96, 528, [36, 104])
    frame
    assert_equal [[47, 96, t(:zo_ice_hole)]], listed
    assert PokeAccess::Routes::Controls.keep_off[PokeAccess::Routes.pkey(47, 96)]
    fire(@events[3])
    assert_equal t(:loc_teleport_back), PokeAccess::Puzzles.sent_back_line([47, 96, 528], [36, 104, 528])
  end

  test "Victory Road's ice names its holes, and a fall says why the player is on the floor below" do
    on_map(266, 26, 47)
    pad(3, 46, 46, 267, [29, 26])
    pad(1, 24, 47, 267, [32, 29])
    frame
    assert_equal [[46, 46, t(:zo_ice_hole)]], listed
    on_map(267, 29, 26)
    frame
    assert_equal t(:zo_ice_fell), PokeAccess::Puzzles.sent_back_line([46, 46, 266], [29, 26, 267], :map)
    assert_equal t(:zo_ice_fell), PokeAccess::Puzzles.sent_back_line([20, 22, 266], [21, 21, 267], :map)
    assert_nil PokeAccess::Puzzles.sent_back_line([24, 47, 266], [32, 29, 267], :map), "the ladder"
  end

  test "Polaris Gym names its holes, routes keep off them, and a fall says why the player is in the hall below" do
    on_map(689, 19, 63)
    pad(3, 26, 62, 690, [19, 24])
    pad(14, 19, 17, 690, [19, 8])
    pad(17, 20, 62, 690, [20, 30])
    frame
    assert_equal [[19, 17, t(:zo_ice_hole)], [26, 62, t(:zo_ice_hole)]], listed
    off = PokeAccess::Routes::Controls.keep_off
    assert off[PokeAccess::Routes.pkey(26, 62)]
    assert off[PokeAccess::Routes.pkey(19, 17)]
    refute off[PokeAccess::Routes.pkey(20, 62)], "the door to the hall"
    on_map(690, 19, 24)
    frame
    assert_equal t(:zo_ice_fell), PokeAccess::Puzzles.sent_back_line([26, 62, 689], [19, 24, 690], :map)
    assert_equal t(:zo_ice_fell), PokeAccess::Puzzles.sent_back_line([19, 17, 689], [19, 8, 690], :map)
    assert_nil PokeAccess::Puzzles.sent_back_line([20, 62, 689], [20, 30, 690], :map), "the door"
  end

  test "the Timelocked Temple names its statues and, with the assist, lists the leg on toward the HM from each part" do
    on_map(462, 7, 33)
    put(6, 30, 5)
    put(7, 27, 6, :sprite => "Object ball")
    pad(3, 24, 23, 463, [24, 23])
    frame
    assert_includes listed, [30, 5, t(:zo_time_statue)]
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[24, 23]], right_way
    walk_to(28, 7)
    assert_equal [[27, 6]], right_way
    on_map(463, 6, 7)
    PokeAccess::Config.puzzle_assist = true
    put(5, 6, 6)
    pad(3, 24, 7, 462, [24, 7])
    assert_equal [[6, 6]], right_way
    walk_to(28, 7)
    assert_equal [[24, 7]], right_way
    on_map(466, 6, 7)
    PokeAccess::Config.puzzle_assist = true
    pad(1, 12, 13, 464, [7, 14])
    assert_equal [[12, 13]], right_way
    $game_switches[196] = true
    assert_empty right_way
  end

  test "a Tesseract zone, which nothing shows, is said as the player steps into it with the assist alone" do
    on_map(119, 10, 34)
    frame
    assert_empty frame { $game_switches[172] = true }
    $game_switches[172] = false
    PokeAccess::Config.puzzle_assist = true
    frame
    assert_equal [t(:zo_tesseract_zone)], frame { $game_switches[172] = true }
    assert_empty frame { $game_switches[172] = false }
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # A count's line as said when it grows.
  def progress(label, n, of); t(:puzzle_progress, :label => t(label), :n => n, :of => of); end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("zetaomicron")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on map at (x, y) with nothing placed, every flag of these puzzles off and the assist off.
  def on_map(map, x, y)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    SWITCHES.each { |i| $game_switches[i] = false }
    VARS.each { |i| $game_variables[i] = 0 }
    $game_self_switches = {}
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    @events = {}
    PokeAccess::Puzzles.instance_variable_set(:@told, {})
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Moves the player to (x, y).
  def walk_to(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  # An event on the map with the trigger, sprite, tile and commands of opts.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => opts.fetch(:tile_id, 0), :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A touch event that only transfers to the tile to of a map, as the pads and pitfalls.
  def pad(id, x, y, map, to)
    put(id, x, y, :trigger => 1, :list => [TestCmd.new(201, [0, map, to[0], to[1], 0, 0]), TestCmd.new(0, [])])
  end

  # An Agassiz rock and its stone: the rock's page turns on the stone's self switch A and its own; the stone, a tile,
  # goes with it.
  def rock_and_stone(rock, rx, ry, stone, sx, sy)
    list = [TestCmd.new(355, ["pbSetSelfSwitch(#{stone},\"A\",true)"]), TestCmd.new(123, ["A", 0]), TestCmd.new(0, [])]
    put(rock, rx, ry, :tile_id => 390, :list => list)
    gone = TestPage.new(:condition => { :self_switch_valid => true, :self_switch_ch => "A" })
    ev = TestGameEvent.new(:id => stone, :x => sx, :y => sy, :tile_id => 442, :pages => [TestPage.new, gone])
    ev.blocking = true
    $game_map.events[stone] = ev
    World.next_frame
    @events[stone] = ev
  end

  # A menu page: the options, each with its commands.
  def menu(options, branches)
    list = [TestCmd.new(102, [options, 1], 0)]
    branches.each_with_index do |cmds, i|
      list.push(TestCmd.new(402, [i, options[i]], 0))
      list.concat(cmds)
      list.push(TestCmd.new(0, [], 1))
    end
    list.push(TestCmd.new(404, [], 0), TestCmd.new(0, [], 0))
  end

  # The option right_choice picks of the menu that opens list on event id.
  def right_option(id, list)
    int = $game_system.map_interpreter
    int.instance_variable_set(:@event_id, id)
    PokeAccess::Puzzles::Answers.right_option(int, list, 0)
  end

  # What the player's use of an event does, as the interpreter's setup tells it.
  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  # The lines said as the player uses event id.
  def use(id)
    frame { mechanics.used(@events[id]) }
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    frame
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end

  # Walks the player to each tile of ways and checks the right way listed from there.
  def assert_ways(ways, what)
    ways.each do |at, want|
      walk_to(*at)
      assert_equal want, right_way, "#{what}, from #{at.inspect}"
    end
  end

  # The tiles the puzzles category lists as the right way, sorted.
  def right_way
    listed.select { |_x, _y, n| n == t(:puzzle_right_way) }.map { |x, y, _n| [x, y] }
  end
end
