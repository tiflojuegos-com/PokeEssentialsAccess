# A way that both crosses water and takes an assisted step (Routes::Launch.over, Planner.over): the push-off or the step,
# whichever comes first, for a target neither surfing nor the assisted steps get to alone; and the assisted regions as a
# router.
class OverWaterTest < PokeAccessTest
  Routes = PokeAccess::Routes
  Planner = PokeAccess::Routes::Planner
  Regions = PokeAccess::Routes::Regions
  Moves = PokeAccess::Routes::Moves
  # Two tiles of water, a tile of shore and a cliff past it at (6,1), with ground above.
  FAR_CLIFF = ["##########",
               "#@~~..#..#",
               "##########"].freeze
  # The cliff first, at (2,1), then the water.
  NEAR_CLIFF = ["##########",
                "#@#..~~..#",
                "##########"].freeze

  test "a cliff climbed past the water starts by pushing off from this shore" do
    on(FAR_CLIFF, 6) do
      plan = Planner.plan(8, 1, true)
      assert_equal [:surf, [], 6], [plan.kind, plan.route.to_a, plan.launch]
    end
  end

  test "a cliff climbed past the water is found again once there and back" do
    on(FAR_CLIFF, 6) do
      [[8, 1], [5, 1], [1, 1]].each do |x, y|
        $game_player.x = x
        $game_player.y = y
        [Regions.foot, Regions.water].each { |r| r.root; r.slice(5000) }
      end
      plan = Planner.plan(8, 1, true)
      assert_equal [:surf, [], 6], [plan.kind, plan.route.to_a, plan.launch]
    end
  end

  test "shallows walked on foot are walked, and the push-off told where the walk ends" do
    on(['##########', '#@s~..#..#', '##########'], 6) do
      plan = Planner.plan(8, 1, true)
      assert_equal [:surf, [6], 6], [plan.kind, plan.route.to_a, plan.launch]
    end
  end

  test "water under a bridge is pushed off onto too, on a way that ends up on one" do
    up = lambda { World.touch(:id => 71, :x => 6, :y => 1, :list => [TestCmd.new(355, ["pbBridgeOn"])]) }
    on(["##########", "#@.B~..#.#", "##########"], 7, :kind => BridgedWorld, :put => up) do
      plan = Planner.plan(8, 1, true)
      assert_equal [:surf, [6], 6], [plan.kind, plan.route.to_a, plan.launch]
    end
  end

  test "a cliff before the water is climbed first" do
    on(NEAR_CLIFF, 2) do
      plan = Planner.plan(8, 1, true)
      assert_equal [:assisted, [], :ROCKCLIMB], [plan.kind, plan.route.to_a, plan.gate[:move]]
    end
  end

  test "with someone along the game bars from surfing, the crossing is told as barred" do
    on(FAR_CLIFF, 6) do
      real = PokeAccess::Pathfinder.method(:surf_with_company?)
      PokeAccess::Pathfinder.define_singleton_method(:surf_with_company?) { false }
      begin
        assert_equal :company, Planner.plan(8, 1, true).kind
      ensure
        PokeAccess::Pathfinder.define_singleton_method(:surf_with_company?, real)
      end
    end
  end

  test "a target neither gets to has no way, and with no step leading on from the water the regions with both stay unwalked" do
    on(["##########", "#@~~..#..#", "##########"], nil) do
      refute Regions.water.leads_to?([[8, 1]])
      assert_equal :none, Planner.plan(8, 1, true).kind
      refute Regions.over.done?
    end
  end

  test "a cliff past the water that leads nowhere near the target leaves the regions with both unwalked" do
    on(["###########", "#@~~.#.#..#", "###########"], 5) do
      assert Regions.water.leads_to?([[6, 1]]), "the pocket past the cliff"
      refute Regions.water.leads_to?([[8, 1]])
      assert_equal :none, Planner.plan(8, 1, true).kind
      refute Regions.over.done?
      assert_equal :surf, Planner.plan(6, 1, true).kind
    end
  end

  test "a way with both kinds of step still being walked for is a search cut short, not a target with no way" do
    on(FAR_CLIFF, 6) do
      over = Regions.over
      halfway = Object.new
      def halfway.status(*_a); PokeAccess::Routes::Regions::UNKNOWN; end
      kinds = [halfway, over].map do |regions|
        Regions.define_singleton_method(:over) { regions }
        Planner.forget
        Planner.plan(8, 1, true).kind
      end
      assert_equal [:cut, :surf], kinds
    end
  ensure
    Regions.define_singleton_method(:over) { self.for(:over) }
  end

  test "the assisted regions, walked whole, answer an assisted way at the search's own cost" do
    on(["###########", "#@.#..#...#", "#.........#", "###########"], 3, 6) do
      goal = PokeAccess::Pathfinder.with_gates_open { Routes::Goal.onto(8, 1) }
      Regions.assisted.status([[0, 0]])
      mode = Moves::LEDGE | Moves::ASSIST
      cost = Routes::CostModel.new(:shortest)
      routed, searched = PokeAccess::Pathfinder.searching do
        PokeAccess::Pathfinder.with_gates_open do
          [Regions.searched(goal, cost, mode, nil), Routes::Search.run(goal, cost, mode, :astar, nil)]
        end
      end
      assert_equal [:found, :regions], [routed.status, routed.algo]
      assert_equal [searched.cost, searched.route.length], [routed.cost, routed.route.length], "round by the row below, not over two cliffs"
    end
  end

  private

  # The block in the tile world of rows, of another kind and with events put on it if opts say so, with a cliff climbed
  # along its row at each column of cliffs, landing past it.
  def on(rows, *cliffs)
    opts = cliffs.last.is_a?(Hash) ? cliffs.pop : {}
    kept = Moves.instance_variable_get(:@assist_sources)
    Moves.instance_variable_set(:@assist_sources, [])
    with_tile_world(rows, opts[:kind] || TileWorld) do
      opts[:put].call if opts[:put]
      PokeAccess::Pathfinder.invalidate_cache(true)
      cliffs.compact.each do |cx|
        Moves.assist_source(:front_tiles => lambda { |x, y| x == cx && y == 1 }) do |x, y, dir, lvl|
          next nil unless dir[1] == 0
          gate = { :kind => :field, :label => :loc_rock_climb, :move => :ROCKCLIMB, :x => cx, :y => y }
          Moves::Step.new(x + 2 * dir[0], y, lvl, 1, gate)
        end
      end
      [Regions.foot, Regions.water, Regions.assisted].each { |r| r.status([[0, 0]]) }
      yield
    end
  ensure
    Moves.instance_variable_set(:@assist_sources, kept)
    Moves.forget_map
  end
end
