# Consonancia's Glacio Cave (map 179) leaves to map 180 by a door (16,6) reached only up a diagonal stair: the touch
# event at 14,7, entered facing right, carries the player up and right and right again, Through on, onto the door.
# The tiles drawn here are the map's own around them. A walk to the door takes the stair; a door a walk gets into keeps
# its walk, though a carry beside it would hand the player in.
class ConsonanciaGlacioStairTest < PokeAccessTest
  Planner = PokeAccess::Routes::Planner
  CAVE = ["##################",
          "##################",
          "##################",
          "##############.###",
          "##############.###",
          "##############.###",
          "#########....##..#",
          "######@.........##",
          "######......######",
          "##################"]

  # A hall with a door at (5,3) and, west of it, a tile that carries whoever enters it facing down into the door.
  HALL = ["#######",
          "#@....#",
          "#.....#",
          "#.....#",
          "#.....#",
          "#######"]

  def setup
    super
    @was_map = $game_map.map_id
    $game_map.map_id = 179
    PokeAccess::Caches.reset_all
    World.clear_events
    $game_map.load_grid(CAVE)
    stair(31, 14, 7)
    door(32, 16, 6)
    PokeAccess::Pathfinder.invalidate_cache(true)
  end

  def teardown
    World.clear_events
    $game_map.clear_grid
    $game_map.map_id = @was_map
    PokeAccess::Caches.reset_all
    super
  end

  test "the walk to the cave's door climbs the diagonal stair from the west" do
    plan = Planner.walk(16, 6)
    assert_equal :found, plan.status
    assert_equal [6] * 8, plan.route.to_a, "right along the row and onto the stair from the west, the press that ends it"
  end

  test "the stair carries the player onto the door, not to the tile past it" do
    assert_equal :found, Planner.walk(13, 7, true).status
    refute_equal :found, Planner.walk(15, 7, true).status, "the tile east of the stair is only reached by the stair"
  end

  test "a door walked into keeps its walk: a carry beside it that hands the player in is no shortcut" do
    $game_map.load_grid(HALL)
    World.clear_events
    put(41, 4, 3, TestPage.new(:trigger => 1, :list => [World.if_facing(2), World.move_player([37, 3, 38], 1),
                                                          World.end_(1), World.else_, World.end_, TestCmd.new(0, [])]))
    door(42, 5, 3)
    PokeAccess::Pathfinder.invalidate_cache(true)
    plan = Planner.walk(5, 3)
    assert_equal :found, plan.status
    steps = PokeAccess::Routes::Moves.trace(1, 1, 0, plan.route, PokeAccess::Pathfinder.replay_mode)
    assert_equal [], steps.select { |st| st.kind == :exit }, "the walk ends beside the door, not on the carry"
  end

  private

  # The stair as the map lays it: entered facing right, the player is moved up and right, then right, Through on.
  def stair(id, x, y)
    list = [World.if_facing(6), World.move_player([37, 8, 3, 38], 1), World.end_(1), World.else_, World.end_,
            TestCmd.new(0, [])]
    put(id, x, y, TestPage.new(:trigger => 1, :list => list))
  end

  # The cave's way out: a touch event with no graphic that transfers to map 180.
  def door(id, x, y)
    put(id, x, y, TestPage.new(:trigger => 1, :list => [TestCmd.new(201, [0, 180, 10, 61, 0, 0]), TestCmd.new(0, [])]))
  end

  # Puts an event of one page on the map.
  def put(id, x, y, page)
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    ev
  end
end
