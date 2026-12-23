# The diagonal stairs of Solar Light and its Anime Chronicles (games/solar_common/stairs.rb and the pages they share): a
# route holds the arrow across them along the slope, sets off from one standing on it as the page that waits there does,
# and climbs onto one from below as onto plain ground.
class SolarStairsTest < PokeAccessTest
  # A stair two tiles tall going down to the right, level ground at both ends: columns 2 and 3 are the stairs.
  SLOPE = ["######", "#..###", "#....#", "###..#", "######"].freeze
  ON_IT = "($game_map.events[@event_id].y - $game_player.y).abs == 0 && ($game_map.events[@event_id].x - $game_player.x).abs == 0"
  LEVEL_LEFT = [37, 17, 2, 38].freeze
  LEVEL_RIGHT = [37, 18, 3, 38].freeze
  UP_LEFT = [37, 17, 7, 38].freeze
  DOWN_RIGHT = [37, 18, 6, 38].freeze

  test "a press onto a stair is carried along the slope to its far end, on the row the slope leads to" do
    on_slope do
      assert_equal [[6], [6]], [route(1, 1, 4, 2), route(1, 2, 4, 3)]
      assert_equal [[4], [4]], [route(4, 2, 1, 1), route(4, 3, 1, 2)]
    end
  end

  test "from a stair the player stands on, a press goes along the slope, and up or down changes rows first" do
    on_slope do
      assert_equal [[6], [8, 6]], [route(2, 2, 4, 3), route(2, 2, 4, 2)]
      standing(2, 2)
      assert_equal [6], route(2, 2, 4, 3), "with the page that waits for a key on, as the game leaves it"
    end
  end

  private

  # The stairs' page: its own switch on, then, with the player on it, the move of the key held and the switch off again.
  def stair_page(left, right, waiting = false)
    off = lambda { |i| TestCmd.new(123, ["A", 1], i) }
    list = [TestCmd.new(111, [12, ON_IT]), TestCmd.new(111, [11, 4], 1), World.move_player(left, 2), off.call(2), World.else_(1),
            TestCmd.new(111, [11, 6], 2), World.move_player(right, 3), off.call(3), World.end_(2), World.end_(1),
            World.else_, waiting ? off.call(1) : TestCmd.new(0, [], 1), World.end_]
    waiting ? list : [TestCmd.new(123, ["A", 0])] + list
  end

  # The block with the profiles' stairs rule on and the slope laid.
  def on_slope
    was = $game_self_switches
    $game_self_switches = {}
    with_files("games/solar_common/stairs.rb") do
      World.clear_events
      $game_map.load_grid(SLOPE)
      [[1, 2, 1, LEVEL_LEFT, DOWN_RIGHT], [2, 2, 2, LEVEL_LEFT, DOWN_RIGHT], [3, 3, 2, UP_LEFT, LEVEL_RIGHT],
       [4, 3, 3, UP_LEFT, LEVEL_RIGHT]].each do |id, x, y, left, right|
        World.touch(:id => id, :name => "stairs", :x => x, :y => y, :list => stair_page(left, right))
      end
      yield
    end
  ensure
    $game_self_switches = was
  end

  # The stair on (x,y) as the player's stay leaves it: its switch on, on the parallel page that waits for a key.
  def standing(x, y)
    old = $game_map.events.values.find { |ev| [ev.x, ev.y] == [x, y] }
    $game_self_switches[[$game_map.map_id, old.id, "A"]] = true
    left, right = [LEVEL_LEFT, DOWN_RIGHT]
    World.touch(:id => old.id, :name => "stairs", :x => x, :y => y, :trigger => 4, :list => stair_page(left, right, true))
  end

  # The presses of the way planned from (sx,sy) to (tx,ty), on foot.
  def route(sx, sy, tx, ty)
    $game_player.x = sx
    $game_player.y = sy
    World.next_frame
    PokeAccess::Pathfinder.invalidate_cache(true)
    plan = PokeAccess::Routes::Planner.plan(tx, ty, true)
    plan.route ? plan.route.map { |step| step.is_a?(Array) ? step[2] : step } : plan.kind
  end
end
