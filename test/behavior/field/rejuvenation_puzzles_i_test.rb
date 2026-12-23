# Pokemon Rejuvenation's puzzles of the second lap (games/rejuvenation/puzzles/): the Axis Factory's mine carts and floor
# switches, the computers of Meliuh's Workshop, the three-way crossing of the Apartment Depths and the Blacksteeple
# Playroom's room of four doors.
class RejuvenationPuzzlesITest < PokeAccessTest
  # The walk of a page (Routes::Effects) as far as the carts' rule asks of it.
  Walk = Struct.new(:changes, :move, :through, :unknown, :battle, :transfer, :jump)

  def setup
    super
    Harness.load_puzzles("rejuvenation")
    @selfs = $game_self_switches
    $game_self_switches = {}
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "a cart is listed where it is boarded, at the end of the rails it stands at, and not where it is drawn" do
    on_map(111)
    place(32, 26, 77)
    place(34, 26, 78, "object_cart_1")
    place(33, 37, 77)
    place(31, 37, 78)
    assert_equal [[26, 77, t(:royal_mine_cart)]], listed
    assert PokeAccess::Locator.hidden?($game_map.events[34])
  end

  test "the factory's floor switches are listed until pressed, and those that bring the cart are counted" do
    on_map(111)
    [14, 15, 16].each_with_index { |id, i| place(id, 60 + i, 30) }
    place(20, 40, 8)
    assert_equal 4, listed.length
    $game_self_switches[[111, 14, "B"]] = true
    $game_switches[1381] = true
    World.next_frame
    assert_equal [[61, 30, t(:rj_floor_switch)], [62, 30, t(:rj_floor_switch)]], listed
    assert_includes info_key, t(:rj_floor_switches)
  end

  test "pressing a cart's event carries the player on a route, though it writes which end the cart stands at" do
    effects = PokeAccess::Routes::Effects
    ride = Walk.new(true, [13, 0], true)
    assert_equal [:carry, 13, 0, nil, nil], effects.act_effect_of(ride, 111)
    assert_nil effects.act_effect_of(ride, 112), "elsewhere a page that writes state is no crossing"
    assert_nil effects.act_effect_of(Walk.new(true, [13, 0], true, nil, true), 111), "nor one that fights"
  end

  test "each computer of the workshop is listed until it is used" do
    on_map(340)
    { 19 => [6, 39], 25 => [9, 55] }.each { |id, (x, y)| place(id, x, y) }
    assert_equal [[6, 39, t(:loc_sign_computer)], [9, 55, t(:loc_sign_computer)]], listed.sort
    $game_variables[955] = 1
    assert_equal [[9, 55, t(:loc_sign_computer)]], listed
  end

  test "with the assist the depths say who moves next, by the boulders pushed and the leap Aelita waits at" do
    on_map(591)
    place(11, 33, 18, "Object boulder")
    place(12, 74, 26, "Object boulder")
    PokeAccess::Config.puzzle_assist = true
    { [0, 0] => [:rj_depths_boulder, 33, 18], [1, 2] => [:rj_depths_leap, 50, 24], [1, 3] => [:rj_depths_boost, 50, 26],
      [1, 4] => [:rj_depths_boulder_two, 74, 26], [2, 4] => [:rj_depths_cross, 76, 29] }.each do |(pushed, leap), (key, x, y)|
      $game_variables[602] = 45
      $game_variables[605] = pushed
      $game_variables[606] = leap
      assert_includes info_key, t(key)
      assert_includes listed, [x, y, t(:rj_depths_spot)]
    end
    $game_variables[602] = 46
    assert_nil PokeAccess::RejuvApartmentDepths.step
    PokeAccess::Config.puzzle_assist = false
    $game_variables[602] = 45
    refute_includes info_key, t(:rj_depths_cross)
  end

  test "the four doors are told by the plants beside them, and with the assist the one that goes on is the right way" do
    on_map(461)
    { 56 => [4, 88], 55 => [11, 83], 57 => [18, 88], 58 => [11, 94] }.each { |id, (x, y)| place(id, x, y) }
    [41, 43, 47, 54, 46, 52, 48, 49].each { |id| place(id, 8, 86) }
    $game_player.x = 11
    $game_player.y = 86
    { 41 => 1304, 43 => 1304, 46 => 1304 }.each { |id, tile| $game_map.events[id].tile_id = tile }
    doors = listed
    assert_includes doors, [4, 88, t(:rj_playroom_door_2)]
    assert_includes doors, [18, 88, t(:rj_playroom_door_1)]
    assert_includes doors, [11, 83, t(:rj_playroom_door_0)]
    refute doors.any? { |d| d[2] == t(:puzzle_right_way) }
    PokeAccess::Config.puzzle_assist = true
    $game_variables[456] = 64
    way = (0..6).map do |passed|
      $game_variables[223] = passed
      listed.find { |d| d[2] == t(:puzzle_right_way) }[0, 2]
    end
    assert_equal [[4, 88], [11, 83], [11, 83], [18, 88], [11, 83], [4, 88], [11, 94]], way
  end

  private

  def t(key, args = {}); PokeAccess::I18n.t(key, args); end

  def on_map(map)
    World.clear_events
    $game_map.map_id = map
    $game_player.x = 5
    $game_player.y = 5
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  def place(id, x, y, sprite = "")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(209, [-1, nil]), TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "EV#{id}", :pages => [page], :active_page => page)
    World.next_frame
  end

  def listed
    World.next_frame
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, PokeAccess::Locator.target_name(tg)] }
  end

  def info_key
    World.next_frame
    PokeAccess::Info.map_text.to_s
  end
end
