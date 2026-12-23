# Beyond DX's puzzles on the shipped profile: the eight gyms, Victory Road and the optional rooms, each as it is heard
# without the puzzle assist and with it.
class BeyonddxPuzzlesTest < PokeAccessTest
  test "Alpha Centre names its trash cans and the beam, and with the assist lists the next switch of the drawn variant" do
    on_map(171)
    cans = ((6..16).to_a + (27..30).to_a).map { |id| place(id, id, 10, [say("3")]) }
    [17, 18, 19].each { |id| place(id, id - 13, 7, [TestCmd.new(0, [])], :sprite => "frlg_beam_animated") }
    cans.each { |ev| assert_equal t(:bdx_trash_can), PokeAccess::Locator.target_name(ev) }
    assert_equal t(:bdx_beam), PokeAccess::Locator.target_name($game_map.events[17])
    $game_variables[62] = 2
    refute_includes names, t(:puzzle_right_way)
    PokeAccess::Config.puzzle_assist = true
    { [] => 30, [76] => 29, [76, 77] => 28, [76, 77, 78] => 27 }.each do |on, can|
      [76, 77, 78, 79].each { |s| $game_switches[s] = on.include?(s) }
      assert_equal [[can, 10]], right_way, "after #{on.inspect}"
      assert_includes info_key, t(:bdx_alpha_hint)
    end
    $game_variables[62] = 3
    [76, 77, 78, 79].each { |s| $game_switches[s] = false }
    assert_equal [[29, 10]], right_way
    $game_switches[80] = true
    assert_empty right_way, "the beam is off"
    refute_includes names, t(:bdx_beam)
  end

  test "Naban names the flowers, says why the player is back, and counts them with the assist alone" do
    on_map(105)
    flower = place(9, 9, 8, [TestCmd.new(122, [27, 27, 1, 0, 1]), TestCmd.new(0, [])], :trigger => 1)
    assert_equal t(:bdx_flower), PokeAccess::Locator.target_name(flower)
    assert_equal [], tick { $game_variables[27] = 1 }
    assert_equal t(:bdx_naban_back), PokeAccess::Puzzles.sent_back_line([5, 5, 105], [7, 14, 105])
    assert_nil PokeAccess::Puzzles.sent_back_line([5, 5, 105], [7, 13, 105])
    PokeAccess::Config.puzzle_assist = true
    assert_equal [progress(:bdx_naban_flowers, 2, 3)], tick { $game_variables[27] = 2 }
    assert_includes info_key, t(:bdx_naban_hint)
  end

  test "Starburg names its pads and, with the assist, lists the pad that leads on from each room" do
    on_map(104)
    pads = { 25 => [8, 7], 28 => [0, 15], 24 => [0, 23], 21 => [18, 4], 2 => [18, 20], 17 => [20, 7], 13 => [20, 15], 5 => [20, 20],
             7 => [28, 20], 3 => [28, 23] }
    pads.each { |id, (x, y)| place(id, x, y, transfer(104, 1, 1), :trigger => 1) }
    assert_equal t(:bdx_warp_pad), PokeAccess::Locator.target_name($game_map.events[3])
    stand(14, 21)
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    { [14, 21] => 2, [24, 21] => 5, [24, 12] => 13, [4, 12] => 28, [4, 4] => 25, [4, 20] => 24, [14, 4] => 21,
      [24, 4] => 17 }.each do |(x, y), pad|
      stand(x, y)
      assert_equal [pads[pad]], right_way, "standing at #{x},#{y}"
    end
    stand(14, 12)
    assert_empty right_way, "Eve's room"
    $game_switches[5] = true
    stand(14, 21)
    assert_empty right_way, "Eve beaten"
  end

  test "Jiwe names each arrow by the way it carries, the pad that sends back, and the arrows of the way with the assist" do
    on_map(266)
    { 18 => [6, 21], 30 => [8, 17], 28 => [6, 13], 13 => [2, 16] }.each do |id, (x, y)|
      place(id, x, y, [TestCmd.new(355, ["pbSlide"]), TestCmd.new(0, [])], :trigger => 1)
    end
    pad = place(10, 2, 12, transfer(266, 6, 24), :trigger => 2)
    assert_equal t(:bdx_arrow, :dir => t(:face_north)), PokeAccess::Locator.target_name($game_map.events[18])
    assert_equal t(:bdx_arrow, :dir => t(:face_east)), PokeAccess::Locator.target_name($game_map.events[30])
    assert_equal t(:bdx_arrow, :dir => t(:face_west)), PokeAccess::Locator.target_name($game_map.events[28])
    assert_equal t(:bdx_arrow, :dir => t(:face_south)), PokeAccess::Locator.target_name($game_map.events[13])
    assert_equal t(:bdx_warp_pad), PokeAccess::Locator.target_name(pad)
    assert_empty right_way
    fire(pad)
    assert_equal t(:loc_teleport_back), PokeAccess::Puzzles.sent_back_line([2, 12, 266], [6, 24, 266])
    PokeAccess::Config.puzzle_assist = true
    stand(6, 25)
    assert_equal [[6, 21]], right_way, "one arrow at a time, by where the player stands"
    stand(6, 18)
    assert_equal [[8, 17]], right_way
    stand(4, 13)
    assert_empty right_way, "Jengo is walked to"
    stand(6, 25)
    $game_switches[6] = true
    assert_empty right_way
  end

  test "Motobonde tells its switches from its buttons by look, and with the assist the traps and each room's switch" do
    on_map(123)
    switches = { 6 => [23, 10], 5 => [22, 2], 15 => [13, 10], 16 => [21, 29], 21 => [1, 21], 22 => [5, 14] }
    switches.each { |id, (x, y)| place(id, x, y, [TestCmd.new(121, [62, 62, 0]), TestCmd.new(0, [])], :trigger => 2) }
    trap = place(48, 1, 10, transfer(123, 26, 29), :trigger => 2)
    assert_equal t(:bdx_floor_switch), PokeAccess::Locator.target_name($game_map.events[6])
    assert_equal t(:bdx_gym_button), PokeAccess::Locator.target_name(trap)
    fire(trap)
    assert_equal t(:bdx_motobonde_back), PokeAccess::Puzzles.sent_back_line([1, 10, 123], [26, 29, 123])
    stand(26, 28)
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:bdx_gym_button_trap), PokeAccess::Locator.target_name(trap)
    [[6, 62], [5, 63], [15, 64], [16, 65], [21, 66], [22, 67]].each do |switch, door|
      assert_equal [switches[switch]], right_way, "from the entrance too, the doors before open"
      $game_switches[door] = true
    end
    assert_empty right_way, "every door open"
    refute_includes info_key, t(:puzzle_right_way_hint)
  end

  test "Lei keeps its loops out of every list, says why the surfer is back, and tells the right lane with the assist" do
    on_map(270)
    loops = [11, 16, 26].map { |id| place(id, id - 3, 48, surf_back, :trigger => 1, :name => id == 26 ? "Exit" : "Loop") }
    exits = PokeAccess::Locator.candidates(:exits).map { |tg| [tg.x, tg.y] }
    loops.each do |ev|
      refute_includes exits, [ev.x, ev.y]
      refute_includes listed.map { |x, y, _n| [x, y] }, [ev.x, ev.y]
    end
    assert_equal [t(:bdx_lei_endless)], tick { fire(loops[0]) }, "a tile back is no teleport to tell"
    assert_equal [], tick { fire(loops[0]) }, "nor said at each tile while the arrow is held"
    fire(loops[2])
    assert_equal t(:bdx_lei_back), PokeAccess::Puzzles.sent_back_line([12, 28, 270], [12, 49, 270])
    stand(11, 50)
    refute_includes info_key, t(:bdx_lei_right)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:bdx_lei_right)
    stand(2, 30)
    assert_includes info_key, t(:bdx_lei_left)
    stand(8, 12)
    refute_includes info_key, t(:bdx_lei_left)
  end

  test "Al-'Aqrab lists its floor switches and counts them" do
    on_map(330)
    { 5 => [9, 7], 2 => [10, 6], 4 => [11, 7], 3 => [10, 8] }.each do |id, (x, y)|
      place(id, x, y, push_page, :sprite => "Object boulder")
    end
    assert_equal [[0, 14], [5, 2], [17, 2]], named(t(:bdx_floor_switch))
    assert_equal [progress(:bdx_switches_down, 1, 3)], tick { $game_switches[149] = true }
    assert_equal [[0, 14], [17, 2]], named(t(:bdx_floor_switch)), "a pressed switch is no longer listed"
    $game_switches[149] = false
    assert_empty listed.select { |_x, _y, n| n.to_s.start_with?(t(:bdx_push_spot, :dir => "")) }
  end

  test "a boulder that opens walls says so once, after the count of switches" do
    on_map(330)
    PokeAccess::Config.verbosity = :medium
    boulder = place(4, 1, 14, push_page, :sprite => "Object boulder", :trigger => 1)
    walls = [16, 17, 18].map { |id| wall(id, 2, id - 9, 952) }
    $game_switches[147] = $game_switches[148] = true
    tick
    fire(boulder)
    $game_switches[149] = true
    walls.each { |w| w.tile_id = 0 }
    assert_equal [progress(:bdx_switches_down, 3, 3), t(:chg_open_one)], frames(PokeAccess::Puzzles::Auto::SETTLE + 2)
    on_map(204)
    PokeAccess::Config.verbosity = :medium
    road = place(1, 38, 2, push_page, :sprite => "Object boulder", :trigger => 1)
    blocks = [wall(9, 33, 14, 589), wall(10, 33, 13, 581)]
    tick
    fire(road)
    $game_switches[69] = true
    blocks.each { |w| w.tile_id = 0 }
    assert_equal [t(:chg_open_one)], frames(PokeAccess::Puzzles::Auto::SETTLE + 2)
  end

  test "1st of May says where Kalau shows from each tile and when he appears; the tiles and the count need the assist" do
    on_map(276)
    { 10 => [1, 12], 15 => [11, 7], 17 => [7, 2] }.each do |id, (x, y)|
      place(id, x, y, [TestCmd.new(121, [112, 112, 0]), TestCmd.new(0, [])], :trigger => 1)
    end
    assert_equal [t(:bdx_kalau_glimpse, :dir => t(:face_north))], tick { fire($game_map.events[15]) }
    assert_equal [t(:bdx_kalau_glimpse, :dir => t(:face_west))], tick { fire($game_map.events[10]) }
    assert_equal [t(:bdx_kalau_glimpse, :dir => t(:face_south))], tick { fire($game_map.events[17]) }
    assert_empty listed
    assert_equal [], tick { $game_switches[112] = true }
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[7, 2], [11, 7]], named(t(:bdx_kalau_tile)), "the tile already seen is no longer listed"
    assert_includes info_key, t(:bdx_may_hint, :list => "14, 17; 11, 7; 7, 2")
    assert_equal [progress(:bdx_kalau_seen, 2, 4)], tick { $game_switches[113] = true }
    $game_switches[114] = $game_switches[115] = true
    assert_includes info_key, t(:bdx_may_call)
    PokeAccess::Config.puzzle_assist = false
    assert_equal [t(:bdx_kalau_here)], tick { $game_switches[117] = true }
  end

  test "Victory Road lists its two floor switches, and with the assist the hole to fall through once its boulder has" do
    on_map(204)
    place(1, 37, 9, push_page, :sprite => "Object boulder")
    place(2, 17, 12, push_page, :sprite => "Object boulder")
    assert_equal [[2, 17], [39, 2]], named(t(:bdx_floor_switch))
    PokeAccess::Config.puzzle_assist = true
    $game_switches[57] = $game_switches[69] = true
    $game_switches[70] = true
    assert_empty named(t(:bdx_floor_switch))
    refute PokeAccess::Puzzles.active?, "the info key is free once both are in place"
    on_map(507, true)
    place(1, 18, 12, push_page, :sprite => "Object boulder")
    $game_switches[57] = false
    assert_empty named(t(:bdx_hole))
    $game_switches[57] = true
    assert_equal [[8, 12]], named(t(:bdx_hole)), "then the fall after it"
    assert_includes info_key, t(:bdx_road_hole)
  end

  test "Resort Saturni names its ghosts, and with the assist tells where the next waits and lists it" do
    on_map(344)
    ghost = place(3, 10, 6, [say("..."), TestCmd.new(0, [])], :sprite => "trchar018", :name => "Ghost")
    assert_equal t(:bdx_saturni_gentleman), PokeAccess::Locator.target_name(ghost), "drawn as a person"
    assert_empty listed, "nor told apart from one by the puzzles category"
    refute_includes info_key, t(:bdx_saturni_basement)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:bdx_ghost), PokeAccess::Locator.target_name(ghost)
    assert_includes info_key, t(:bdx_saturni_basement)
    assert_equal [[10, 6]], right_way
    $game_switches[172] = true
    assert_includes info_key, t(:bdx_saturni_upstairs)
    assert_empty right_way, "the next ghost is on another floor"
    on_map(343, true) { $game_switches[172] = true }
    place(2, 3, 7, [say("..."), TestCmd.new(0, [])], :sprite => "trchar017", :name => "Ghost")
    assert_equal [[3, 7]], right_way
    $game_switches[171] = true
    assert_includes info_key, t(:bdx_saturni_east)
    $game_switches[170] = true
    refute_includes info_key, t(:bdx_saturni_east)
  end

  test "Lamdalt lists with the assist the switch or stairs that leads on from where the player stands on each floor" do
    on_map(348)
    switches = { 5 => [8, 2], 4 => [16, 10], 8 => [1, 11] }
    switches.each { |id, (x, y)| place(id, x, y, [say("A secret switch! Press it?"), TestCmd.new(0, [])], :name => "Switch") }
    stairs = place(36, 2, 16, transfer(349, 3, 16), :trigger => 1)
    $game_switches[173] = true
    stand(3, 3)
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[8, 2]], right_way, "just down the stairs"
    $game_switches[173] = false
    stand(10, 5)
    assert_equal [[16, 10]], right_way
    $game_switches[173] = true
    assert_equal [[1, 11]], right_way
    $game_switches[173] = false
    stand(4, 14)
    assert_equal [[stairs.x, stairs.y]], right_way
    $game_switches[175] = true
    assert_empty right_way, "the base raided"
    refute PokeAccess::Puzzles.active?
  end

  test "Lak's secret switch stays out of the lists without the assist and is named with it" do
    on_map(15)
    switch = place(3, 28, 21, [say("Huh? There's a hidden switch here! Press it?"), TestCmd.new(0, [])],
                   :name => "HiddenItem")
    refute_includes PokeAccess::Locator.candidates(:objects), switch
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[28, 21, t(:bdx_secret_switch)]], listed
  end

  test "Lak's room of two caves tells with the assist the one that goes further in, until Terrakion is caught" do
    on_map(18, true)
    { 1 => 21, 2 => 11, 5 => 21 }.each do |place, x|
      $game_variables[81] = place
      assert_includes info_key, t(:bdx_lak_cave, :x => x, :y => 8)
    end
    $game_self_switches[[19, 1, "B"]] = true
    refute PokeAccess::Puzzles.active?
  end

  test "Dian's code panels, drawn on the wall by the map's tiles, are listed until their door opens" do
    { 513 => [16, 16, 1, 271], 514 => [10, 22, 9, 270], 515 => [5, 17, 5, 266] }.each do |map, (id, x, y, open)|
      on_map(map)
      place(id, x, y, [TestCmd.new(103, [1, 4]), TestCmd.new(0, [])], :name => "Code")
      assert_equal [[x, y, t(:bdx_code_panel)]], listed, "without the assist, as they are seen"
      $game_switches[open] = true
      assert_empty listed
    end
  end

  test "Lak's room with the open wall lists it as a way on, and not before" do
    on_map(17)
    wall = place(3, 9, 12, [TestCmd.new(0, [])], :trigger => 4)
    exits = lambda { PokeAccess::Locator.candidates(:exits).map { |tg| [tg.x, tg.y] } }
    refute_includes exits.call, [9, 12]
    open_page = TestPage.new(:trigger => 1, :sprite => "", :list => transfer(23, 10, 12))
    wall.instance_variable_set(:@pages, [open_page])
    wall.instance_variable_set(:@page, open_page)
    wall.instance_variable_set(:@list, open_page.list)
    wall.instance_variable_set(:@trigger, 1)
    World.next_frame
    assert_includes exits.call, [9, 12]
  end

  test "the Sealed Chamber counts its corners and lists the next with the assist alone; a corner out of order says so" do
    on_map(147)
    corners = { 36 => [17, 3], 37 => [17, 21], 38 => [3, 21], 39 => [3, 3] }
    corners.each { |id, (x, y)| place(id, x, y, [TestCmd.new(121, [134, 134, 0]), TestCmd.new(0, [])], :trigger => 1) }
    assert_equal [], tick { $game_switches[134] = true }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[17, 21]], right_way
    assert_equal [progress(:bdx_corners, 2, 4)], tick { $game_switches[135] = true }
    assert_equal [[3, 21]], right_way
    reset = tick { $game_switches[134] = $game_switches[135] = false }
    assert_equal [PokeAccess.sentences([t(:bdx_corners_reset), progress(:bdx_corners, 0, 4)])], reset
    assert_includes info_key, t(:bdx_corners_hint)
    stand(17, 3)
    assert_includes info_key, t(:bdx_corners_again), "wiped on the first corner, it has to be stepped on again"
    $game_switches[133] = true
    assert_empty right_way
  end

  test "the optional rooms: the ruins' mechanism by the time still missing, the tombs' rocks, Deoxys and the ice" do
    on_map(337)
    mechanism = place(7, 9, 7, [say("It sounded like you activated a hidden mechanism..."), TestCmd.new(0, [])],
                      :name => "HiddenItem")
    refute_includes PokeAccess::Locator.candidates(:objects), mechanism
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:bdx_primordial_both)
    assert_includes listed, [9, 7, t(:bdx_hidden_mechanism)]
    $game_switches[108] = true
    assert_includes info_key, t(:bdx_primordial_night)
    $game_switches[108] = false
    $game_switches[109] = true
    assert_includes info_key, t(:bdx_primordial_day)
    on_map(207)
    rock = place(24, 49, 9, [say("..."), TestCmd.new(0, [])], :name => "Switch")
    assert_equal t(:bdx_rock), PokeAccess::Locator.target_name(rock), "drawn as a rock, whatever the editor calls it"
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:bdx_rock_switch), PokeAccess::Locator.target_name(rock)
    assert_equal({ :switch => 71, :to => true }, PokeAccess::BdxEternalTombs.takes(24))
    assert_includes info_key, t(:bdx_tombs_hint, :list => "49, 9; 55, 9")
    $game_switches[71] = true
    assert_nil PokeAccess::BdxEternalTombs.takes(24), "nothing right once it is on"
    assert_includes info_key, t(:bdx_tombs_hint, :list => "55, 9")
    on_map(307)
    place(1, 15, 12, [TestCmd.new(0, [])])
    refute_includes info_key.to_s, t(:bdx_deoxys), "a rock is all there is to see until it runs off"
    assert_equal ["#{t(:bdx_deoxys)}: #{t(:bdx_deoxys_away)}"], tick { $game_variables[73] = 1 }
    assert_equal ["#{t(:bdx_deoxys)}: #{t(:bdx_deoxys_rock)}"], tick { $game_variables[73] = 0 }
    $game_variables[74] = 50
    assert_includes info_key, t(:bdx_deoxys_rock), "seen once, and back in the middle"
    $game_variables[74] = 0
    PokeAccess::Config.puzzle_assist = true
    deoxys_followed
    on_map(265, true)
    assert_equal [[43, 26]], named(t(:bdx_floor_switch))
    $game_switches[97] = true
    assert_empty listed, "nothing more to push once the blocks are gone"
    on_map(467)
    ice = place(8, 15, 14, [TestCmd.new(355, ["pbCrack"]), TestCmd.new(0, [])], :trigger => 1)
    assert_equal t(:bdx_ice_cracked), PokeAccess::Locator.target_name(ice)
    $game_self_switches[[467, 8, "A"]] = true
    assert_equal t(:bdx_ice_breaking), PokeAccess::Locator.target_name(ice)
    on_map(469)
    [[11, 19], [14, 14], [15, 14], [15, 13], [14, 13], [14, 6], [20, 3], [21, 10]].each do |x, y|
      assert_equal t(:bdx_ice_fell), PokeAccess::Puzzles.sent_back_line([15, 14, 467], [x, y, 469], :map)
    end
    [[14, 23], [19, 17], [16, 5]].each do |x, y|
      assert_nil PokeAccess::Puzzles.sent_back_line([16, 24, 467], [x, y, 469], :map), "a ladder is no fall"
    end
  end

  test "Lamdalt's secret switches stay out of the lists without the assist; Lak's tunnels, the Mew panels and Dian's poster" do
    on_map(348)
    switch = place(33, 22, 17, [say("A secret switch! Press it?"), TestCmd.new(0, [])], :name => "Switch")
    refute_includes PokeAccess::Locator.candidates(:all), switch, "a secret switch is no object without the assist"
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    assert_includes PokeAccess::Locator.candidates(:all), switch
    assert_equal t(:bdx_secret_switch), PokeAccess::Locator.target_name(switch)
    on_map(149)
    panel = place(3, 13, 2, [say("..."), TestCmd.new(0, [])])
    assert_equal t(:bdx_puzzle_panel), PokeAccess::Locator.target_name(panel)
    on_map(515)
    place(8, 17, 1, [TestCmd.new(0, [])])
    int = Object.new
    note = [say("S\\c[2]n\\c[0]itch"), say("in c\\c[2]a\\c[0]se"), TestCmd.new(0, [])]
    { :@list => note, :@index => 0, :@event_id => 8 }.each { |k, v| int.instance_variable_set(k, v) }
    PokeAccess::Puzzles::Reach.before_text(int)
    assert_nil PokeAccess.take_tail, "not on the first text"
    int.instance_variable_set(:@index, 1)
    PokeAccess::Puzzles::Reach.before_text(int)
    assert_equal t(:bdx_dian_poster_letters), PokeAccess.take_tail
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Puzzles::Reach.forget
    PokeAccess::Puzzles::Reach.before_text(int)
    assert_includes PokeAccess.take_tail.to_s, t(:bdx_dian_poster_code), "the rule, with the assist"
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  def declare
    was = $VERBOSE
    $VERBOSE = nil
    Harness.load_puzzles("beyonddx")
  ensure
    $VERBOSE = was
  end

  def on_map(map, assist = false)
    declare
    PokeAccess::Config.puzzle_assist = assist
    World.clear_events
    (1..300).each { |s| $game_switches[s] = false }
    [27, 62, 73, 74].each { |v| $game_variables[v] = 0 }
    $game_self_switches = {}
    PokeAccess::Puzzles::Auto.forget
    $game_map.map_id = map
    stand(0, 0)
    yield if block_given?
    World.next_frame
    @arrival = tick
  end

  # Speaks to Deoxys as the hints say, each count the shortest walk to the tile they name, and then loses a count.
  def deoxys_followed
    walked = 0
    $PokemonGlobal.define_singleton_method(:stepcount) { walked }
    stand(15, 13)
    assert_equal [[15, 13]], named(t(:bdx_deoxys_stand))
    { 1 => [3, [11, 13]], 2 => [7, [19, 14]], 3 => [8, [15, 8]] }.each do |phase, (steps, deoxys)|
      $game_variables[73] = phase
      $game_variables[74] = walked
      x, y = named(t(:bdx_deoxys_stand))[0]
      assert_includes info_key, t(:bdx_deoxys_hint, :n => steps, :x => x, :y => y)
      assert_equal steps, ($game_player.x - x).abs + ($game_player.y - y).abs, "the walk of phase #{phase}"
      assert_equal 1, (deoxys[0] - x).abs + (deoxys[1] - y).abs, "beside Deoxys"
      stand(x, y)
      walked += steps
    end
    walked += 1
    assert_includes info_key, t(:bdx_deoxys_lost)
    assert_empty named(t(:bdx_deoxys_stand))
  ensure
    $PokemonGlobal.singleton_class.send(:remove_method, :stepcount)
  end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
  end

  def say(text)
    TestCmd.new(101, [text])
  end

  def transfer(map, x, y)
    [TestCmd.new(201, [0, map, x, y, 8, 1]), TestCmd.new(0, [])]
  end

  def surf_back
    [TestCmd.new(355, ["Kernel.pbTransferSurfing(270,8,49)"]), TestCmd.new(0, [])]
  end

  def push_page
    [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0, [])]
  end

  def place(id, x, y, list, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""), :list => list)
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page,
                           :name => opts.fetch(:name, "EV#{id}"))
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  def move(ev, x, y)
    ev.instance_variable_set(:@x, x)
    ev.instance_variable_set(:@y, y)
    World.next_frame
  end

  def wall(id, x, y, tile)
    page = TestPage.new(:trigger => 0, :list => [TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => tile, :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  def frames(n)
    SpeakCapture.clear
    n.times do
      PokeAccess::World::Events.sync(true)
      PokeAccess::Puzzles.tick
    end
    SpeakCapture.lines
  end

  def progress(label, n, of)
    t(:puzzle_progress, :label => t(label), :n => n, :of => of)
  end

  def tick
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.log.dup.map { |line| line[0] }
  end

  def info_key
    PokeAccess::Info.map_text
  end

  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  def listed
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, n| [x, y, n.to_s] }
  end

  def names
    listed.map { |_x, _y, n| n }
  end

  def named(label)
    listed.select { |_x, _y, n| n == label }.map { |x, y, _n| [x, y] }
  end

  def right_way
    named(t(:puzzle_right_way))
  end
end
