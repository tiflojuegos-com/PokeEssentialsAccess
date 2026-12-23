# An arrow floor whose chain ends in a doorway off the map or in a story block cannot be taken: the arrows bear the
# player there, so the first one is no tile to stand on, as a slide over the same chain on ice. The press onto it is
# then the way into that doorway: an :exit that stays on the tile before, ending a route to the doorway alone.

class CarryChainEndTest < PokeAccessTest
  CORRIDOR = ["##########",
              "#@.......#",
              "##########"]
  BRANCH = ["##########",
            "#.@......#",
            "###.######",
            "###.######",
            "##########"]

  test "takes an arrow whose chain ends in a doorway off the map only as the way into that doorway" do
    with_arrows_to([TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])]) do
      steps = traced(2, 1, 0, [6])
      assert_equal [[2, 1, 0]], spots(steps)
      assert_equal [:exit, PokeAccess::Routes.pkey(5, 1)], [steps[0].kind, steps[0].entry]
    end
  end

  test "that doorway keeps its way in once the regions on foot are walked whole, from the free camera's tile too" do
    with_arrows_to([TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])]) do
      planner = PokeAccess::Routes::Planner
      foot = PokeAccess::Routes::Regions.foot
      foot.slice(5000)
      goal = planner.goal_for(5, 1, false)
      assert_equal [true, :yes, 2], [foot.done?, planner.reach(goal)[0], foot.presses_to(goal.tiles, goal.way_in)]
      plans = [planner.plan(5, 1), planner.plan_from(2, 1, 0, 5, 1)]
      assert_equal [[:walk, [6, 6]], [:walk, [6]]], plans.map { |p| [p.kind, p.route.to_a] }
    end
  end

  test "past an obstacle that doorway keeps its way in too, up to the obstacle" do
    with_arrows_to([TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])], ["##########", "#@.......#", "##########"], 3) do
      planner = PokeAccess::Routes::Planner
      World.event(:kind => :npc, :id => 80, :x => 3, :y => 1, :name => "Tree").blocking = true
      PokeAccess::Pathfinder.invalidate_cache(true)
      [PokeAccess::Routes::Regions.foot, PokeAccess::Routes::Regions.assisted].each { |reg| reg.slice(5000) }
      plan = planner.plan(8, 1)
      assert_equal [:assisted, [6], 3], [plan.kind, plan.route.to_a, plan.gate && plan.gate[:x]]
    end
  end

  test "a doorway both walked into and entered by an arrow is left by once: the arrow's press is the last" do
    column = ["#######", "###.###", "###@###", "###.###", "###..##", "###..##", "#######"]
    left = [false, true].map do |arrow|
      with_tile_world(column) do
        World.event(:kind => :npc, :id => 80, :x => 3, :y => 3, :name => "Tree").blocking = true
        World.touch(:id => 63, :x => 3, :y => 5, :list => [World.move_player([3, 4])]) if arrow
        World.touch(:id => 65, :x => 4, :y => 4, :list => [TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])])
        plan = settled_plan(4, 4)
        [plan.kind, plan.gate && plan.gate[:y], plan.gate && plan.gate[:after]]
      end
    end
    assert_equal [[:assisted, 3, 3]] * 2, left
  end

  test "across the water that doorway keeps its way in" do
    kinds = [false, true].map do |arrows|
      with_tile_world(["############", "#@~~......##", "############"]) do
        [6, 7].each { |x| World.touch(:id => 57 + x, :x => x, :y => 1, :list => [World.move_player([3])]) } if arrows
        World.touch(:id => 65, :x => 8, :y => 1, :list => [TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])])
        settled_plan(8, 1).kind
      end
    end
    assert_equal [:surf, :surf], kinds
  end

  test "cannot take an arrow whose chain ends in a story block" do
    with_arrows_to([TestCmd.new(101, ["..."]), World.move_player([2])]) do
      assert_equal [:barrier], PokeAccess::Routes::Effects.touch_at(5, 1, 6, true)
      assert_equal [], spots(traced(2, 1, 0, [6]))
    end
  end

  test "offers no route on foot over an arrow that bears the player out of the map" do
    with_arrows_to([TestCmd.new(201, [0, $game_map.map_id + 77, 1, 1])], BRANCH) do
      assert_nil walk_route(3, 3, true)
    end
  end

  test "a stair's second step passes over a touch event, on an engine that takes its route's next step on arrival" do
    stair_over_its_way_back do
      assert_equal [[5, 2, 0]], spots(traced(2, 1, 0, [6]))
    end
  end

  test "a touch event on a stair's second step takes over on an engine that asks after every step" do
    with_update_command do
      stair_over_its_way_back do
        assert_equal [], spots(traced(2, 1, 0, [6])), "each bears the player back onto the other"
      end
    end
  end

  test "a route that rests on a tile fires its touch event there" do
    assert PokeAccess::EventPages.rests_after?([TestMoveCmd.new(3), TestMoveCmd.new(16), TestMoveCmd.new(3)], 0)
    assert PokeAccess::EventPages.rests_after?([TestMoveCmd.new(3), TestMoveCmd.new(15, [4]), TestMoveCmd.new(3)], 0)
    assert PokeAccess::EventPages.rests_after?([TestMoveCmd.new(3), TestMoveCmd.new(38), TestMoveCmd.new(0)], 0)
    refute PokeAccess::EventPages.rests_after?([TestMoveCmd.new(3), TestMoveCmd.new(38), TestMoveCmd.new(3)], 0)
  end

  private

  # The plan to (x,y) once every region is walked whole.
  def settled_plan(x, y)
    PokeAccess::Pathfinder.invalidate_cache(true)
    regions = PokeAccess::Routes::Regions
    [regions.foot, regions.water, regions.assisted, regions.over].each { |reg| reg.slice(5000) }
    PokeAccess::Routes::Planner.plan(x, y)
  end

  # Z's diagonal stairs: the tile at (3,1) bears the player two tiles on, over (4,2), whose event bears them back.
  def stair_over_its_way_back
    $game_map.load_grid(["##########", "#.@......#", "####.....#", "##########"])
    World.touch(:id => 63, :x => 3, :y => 1, :list => [World.move_player([37, 6, 3, 38])])
    World.touch(:id => 64, :x => 4, :y => 2, :list => [World.move_player([37, 7, 2, 38])])
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    World.clear_events
    $game_map.clear_grid
  end

  # Runs the block as on an engine from Essentials 19 on, whose Game_Character has update_command.
  def with_update_command
    Object.const_set(:Game_Character, Class.new { define_method(:update_command) {} })
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    Object.send(:remove_const, :Game_Character)
    PokeAccess::Pathfinder.invalidate_cache(true)
  end

  # Runs the block on rows with two arrows in a row, by more tiles along than at first, and the event with last past them.
  def with_arrows_to(last, rows = CORRIDOR, by = 0)
    $game_map.load_grid(rows)
    World.touch(:id => 63, :x => 3 + by, :y => 1, :list => [World.move_player([3])])
    World.touch(:id => 64, :x => 4 + by, :y => 1, :list => [World.move_player([3])])
    World.touch(:id => 65, :x => 5 + by, :y => 1, :list => last)
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    World.clear_events
    $game_map.clear_grid
  end
end
