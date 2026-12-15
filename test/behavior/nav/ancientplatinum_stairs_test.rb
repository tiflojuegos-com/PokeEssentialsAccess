# Ancient Platinum's stairs within one map (games/ancientplatinum/stairs.rb), as Veilstone Gym and Iron Island have them:
# a stair up lands the player on the ladder of the floor above and walks them two tiles up; a ladder down lands them in
# the wall above the stair below and walks them back over it, two tiles down. The routes take each as a warp to where
# that walk ends, so a way down exists, also while a latch is left on (its touch clears it and the next one goes), and
# leave alone a transfer that sets no latch.
class AncientplatinumStairsTest < PokeAccessTest
  Effects = PokeAccess::Routes::Effects
  STAIRS = File.join(Harness::ROOT, "games", "ancientplatinum", "stairs.rb")
  MAP = 245
  # Two floors of one map, a wall between them: the stair up at (7, 5), the ladder down at (2, 3).
  FLOORS = ["##########",
            "#........#",
            "#........#",
            "#........#",
            "##########",
            "#........#",
            "#........#",
            "#........#",
            "##########"]

  def setup
    super
    @sources = Effects.instance_variable_get(:@touch_sources).dup
    verbose = $VERBOSE
    $VERBOSE = nil
    eval(Harness.source(STAIRS), TOPLEVEL_BINDING, STAIRS)
    $VERBOSE = verbose
    @was_map = $game_map.map_id
    @was_at = [$game_player.x, $game_player.y]
    $game_map.map_id = MAP
    PokeAccess::Caches.reset_all
    World.clear_events
    $game_map.load_grid(FLOORS)
  end

  def teardown
    Effects.instance_variable_set(:@touch_sources, @sources)
    [90, 91].each { |s| $game_switches[s] = false }
    World.clear_events
    $game_map.clear_grid
    $game_map.map_id = @was_map
    $game_player.x, $game_player.y = @was_at
    PokeAccess::Caches.reset_all
    super
  end

  test "a ladder down is a warp to the tile two below the stair it lands above, so the floor below is reached" do
    stair_up(1, 7, 5, [2, 3])
    ladder_down(2, 2, 3, [7, 4])
    assert_equal [:warp, 7, 6], Effects.touch_at(2, 3, 2, true)
    assert_equal [[7, 6], :found], walk(5, 2, 5, 7)
  end

  test "a stair up is a warp to the tile two above the ladder it lands on" do
    stair_up(1, 7, 5, [2, 3])
    ladder_down(2, 2, 3, [7, 4])
    assert_equal [:warp, 2, 1], Effects.touch_at(7, 5, 8, true)
    assert_equal [[2, 1], :found], walk(5, 7, 5, 2)
  end

  test "a ladder whose latch is left on, as Veilstone Gym's after a stair up, still leads down past it" do
    stair_up(1, 7, 5, [2, 3])
    ladder_down(2, 2, 3, [7, 4])
    $game_switches[91] = true
    assert_equal [:warp, 7, 6], Effects.touch_at(2, 3, 2, true)
    assert_equal [[7, 6], :found], walk(5, 2, 5, 7)
    forked = latched(91, 90, [TestMoveCmd.new(19)], [7, 4], [TestMoveCmd.new(13), TestMoveCmd.new(13)])
    forked.insert(8, transfer(8, 4))
    assert_nil PokeAccess::APStairs.warp(place(3, 4, 3, forked)), "two transfers past the latch: which one is unknown"
  end

  test "a stair fired by the action button, leading off the map or walking no one on, is left to core" do
    stair_up(1, 7, 5, [2, 3])
    up = [TestMoveCmd.new(4), TestMoveCmd.new(4)]
    plain = place(3, 5, 7, [TestCmd.new(121, [50, 50, 0]), player_route(TestMoveCmd.new(19)), transfer(2, 3), player_route(*up)])
    acted = place(4, 6, 7, latched(90, 91, [TestMoveCmd.new(19)], [2, 3], up), 0)
    away = place(5, 4, 7, latched(90, 91, [TestMoveCmd.new(19)], [2, 3], up, 99))
    still = place(6, 3, 6, latched(90, 91, [TestMoveCmd.new(19)], [2, 3], [TestMoveCmd.new(38)]))
    [plain, acted, away, still].each { |ev| assert_nil PokeAccess::APStairs.warp(ev), "event #{ev.id}" }
    assert_equal [:warp, 2, 1], PokeAccess::APStairs.warp($game_map.events[1])
  end

  test "the walk after the transfer starts facing the way the transfer turns the player, else the way the walk before left them" do
    ahead = [TestMoveCmd.new(12), TestMoveCmd.new(12)]
    turned = place(7, 3, 6, latched(90, 91, [TestMoveCmd.new(19)], [5, 2], ahead, MAP, 2))
    left = place(8, 4, 6, latched(90, 91, [TestMoveCmd.new(17)], [5, 2], ahead))
    right = place(9, 5, 6, latched(90, 91, [TestMoveCmd.new(18)], [5, 2],
                                   [TestMoveCmd.new(12), TestMoveCmd.new(1), TestMoveCmd.new(12)]))
    down = place(10, 6, 6, latched(90, 91, [TestMoveCmd.new(19), TestMoveCmd.new(16)], [5, 2], [TestMoveCmd.new(12)]))
    assert_equal [[:warp, 5, 4], [:warp, 3, 2], [:warp, 6, 4], [:warp, 5, 3]],
                 [turned, left, right, down].map { |ev| PokeAccess::APStairs.warp(ev) }
  end

  private

  # A stair up as the game's: unless switch 90 is on, it turns 91 on, steps the player up into the wall, transfers them
  # to dest within the map and walks them two tiles up; then turns 90 off.
  def stair_up(id, x, y, dest)
    place(id, x, y, latched(90, 91, [TestMoveCmd.new(37), TestMoveCmd.new(19), TestMoveCmd.new(4)], dest,
                            [TestMoveCmd.new(4), TestMoveCmd.new(4), TestMoveCmd.new(38)]))
  end

  # A ladder down as the game's: unless switch 91 is on, it turns 90 on, steps the player back facing up, transfers
  # them to dest within the map and walks them two tiles back, down; then turns 91 off.
  def ladder_down(id, x, y, dest)
    place(id, x, y, latched(91, 90, [TestMoveCmd.new(37), TestMoveCmd.new(19), TestMoveCmd.new(13)], dest,
                            [TestMoveCmd.new(13), TestMoveCmd.new(13), TestMoveCmd.new(38), TestMoveCmd.new(16)]))
  end

  # The commands of a stair or ladder: a branch on latch that skips to the end, else set the other latch, walk before,
  # transfer to dest of map turning the player to dir (0 keeps the facing), walk after; at the end, latch off.
  def latched(latch, other, before, dest, after, map = MAP, dir = 0)
    [TestCmd.new(111, [0, latch, 0]), TestCmd.new(119, ["Ladder"], 1), TestCmd.new(411, []),
     TestCmd.new(121, [other, other, 0], 1), TestCmd.new(209, [-1, TestMoveRoute.new(before)], 1),
     TestCmd.new(250, [nil], 1), TestCmd.new(201, [0, map, dest[0], dest[1], dir, 0], 1),
     TestCmd.new(209, [-1, TestMoveRoute.new(after)], 1), TestCmd.new(412, []), TestCmd.new(118, ["Ladder"]),
     TestCmd.new(121, [latch, latch, 1]), TestCmd.new(0, [])]
  end

  # A transfer within the map to (x, y).
  def transfer(x, y); TestCmd.new(201, [0, MAP, x, y, 0, 0]); end

  # A move route on the player.
  def player_route(*moves); TestCmd.new(209, [-1, TestMoveRoute.new(moves)]); end

  # An event at (x, y) with no graphic running list, fired by touch unless trigger says otherwise.
  def place(id, x, y, list, trigger = 1)
    page = TestPage.new(:trigger => trigger, :list => list + [TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  # The way from (fx, fy) to stand on (tx, ty): the tile its warp lands on and the search's status.
  def walk(fx, fy, tx, ty)
    $game_player.x = fx
    $game_player.y = fy
    PokeAccess::Pathfinder.invalidate_cache(true)
    r = PokeAccess::Routes::Planner.walk(tx, ty, true)
    return [nil, r.status] unless r.status == :found
    pf = PokeAccess::Pathfinder
    steps = PokeAccess::Routes::Moves.trace(fx, fy, pf.bridge_level, r.route, pf.replay_mode)
    warp = steps.find { |s| s.kind == :warp }
    [warp && [warp.x, warp.y], r.status]
  end
end
