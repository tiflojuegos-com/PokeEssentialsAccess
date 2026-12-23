# A boulder's goal (Routes::Pushes::RockGoal) estimates the pushes the game would make to take it into the box, read
# off a field walked back from the box, not its straight distance; a boulder the game cannot push there gets no
# estimate a search would follow.

class RockGoalTest < PokeAccessTest
  ROOM = ["#########",
          "#.......#",
          "#.......#",
          "#..###..#",
          "#.......#",
          "#.......#",
          "#########"]

  test "estimates the pushes around a wall, not the straight distance" do
    with_boulder(4, 2) do |goal|
      price = 1 + PokeAccess::Pathfinder::GATE_COST
      assert_equal 6 * price, goal.bound(0, 0, [])
    end
  end

  test "gives no estimate to follow for a boulder stuck in a corner" do
    with_boulder(1, 1) do |goal|
      assert_equal PokeAccess::Routes::FAR, goal.bound(0, 0, [])
    end
  end

  test "looks at no more of the floor than the boulder's tile takes, and tells each tile the same as if asked first" do
    with_boulder(4, 2) do |goal|
      near = [[goal.rock, 5, 4, false]]
      floor = (1..7).map { |x| (1..5).map { |y| [[goal.rock, x, y, false]] } }.inject { |all, col| all.concat(col) }
      few = asked { goal.bound(0, 0, near) }
      many = asked { goal.bound(0, 0, []) }
      assert_operator few * 3, :<, many, "the tile beside the box, then the one round the wall"
      assert_equal floor.map { |moved| goal.afresh.bound(0, 0, moved) }, floor.map { |moved| goal.bound(0, 0, moved) }
    end
  end

  test "estimates by the straight distance where the field was cut, and never gives up on it" do
    goal_class = PokeAccess::Routes::Pushes::RockGoal
    was = goal_class::FIELD_CAP
    goal_class.send(:remove_const, :FIELD_CAP)
    goal_class.const_set(:FIELD_CAP, 0)
    with_boulder(1, 1) do |goal|
      price = 1 + PokeAccess::Pathfinder::GATE_COST
      assert_equal goal.manhattan(1, 1) * price, goal.bound(0, 0, [])
    end
  ensure
    goal_class.send(:remove_const, :FIELD_CAP)
    goal_class.const_set(:FIELD_CAP, was)
  end

  private

  # How many times the block asks the game whether an event moves.
  def asked
    probe = PokeAccess::World::Probe
    real = probe.method(:event_movable?)
    n = 0
    probe.define_singleton_method(:event_movable?) { |*a| n += 1; real.call(*a) }
    yield
    n
  ensure
    probe.define_singleton_method(:event_movable?, real)
  end

  def with_boulder(x, y)
    $game_map.load_grid(ROOM)
    ev = World.touch(:id => 61, :name => "Boulder", :x => x, :y => y, :trigger => 0, :sprite => "boulder",
                     :list => [TestCmd.new(355, ["pbPushThisBoulder"])])
    ev.blocking = true
    def ev.passableStrict?(x, y, d)
      nx = x + (d == 6 ? 1 : (d == 4 ? -1 : 0)); ny = y + (d == 2 ? 1 : (d == 8 ? -1 : 0))
      return true if through
      !$game_map.blocked?(nx, ny)
    end
    PokeAccess::Pathfinder.invalidate_cache(true)
    fx = PokeAccess::Routes::Effects
    key = PokeAccess::Routes.pkey(x, y)
    goal = PokeAccess::Routes::Pushes::RockGoal.new(key, x, y, [4, 4, 4, 4], fx.boulder_index[key])
    PokeAccess::Pathfinder.searching { yield goal }
  ensure
    World.clear_events
    $game_map.clear_grid
  end
end
