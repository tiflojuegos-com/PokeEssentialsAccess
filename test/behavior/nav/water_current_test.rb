# Essentials 22's water currents (terrain tags 18 to 21, water_current with a force_direction): pbRideWaterCurrent
# carries a surfer along each current tile's own way until the way is shut or the current ends. The terrain names
# them with their way, a route arriving on one ends where the current leaves it (none goes against it), the carried
# tiles give no step and the move's line says the current took the player.

class WaterCurrentTest < PokeAccessTest
  Terrain = PokeAccess::World::Terrain
  Moves = PokeAccess::Routes::Moves
  Control = PokeAccess::Control
  Feedback = PokeAccess::Sound::Feedback
  I18n = PokeAccess::I18n

  # Essentials 22's GameData::TerrainTag, as far as the terrain reads it (011_TerrainTag.rb).
  Tag = Struct.new(:id, :id_number, :can_surf, :water_current, :force_direction)
  TAGS = { 18 => Tag.new(:WaterCurrentUp, 18, true, true, :up), 19 => Tag.new(:WaterCurrentDown, 19, true, true, :down),
           20 => Tag.new(:WaterCurrentLeft, 20, true, true, :left),
           21 => Tag.new(:WaterCurrentRight, 21, true, true, :right) }
  UP = 18
  DOWN = 19
  LEFT = 20
  RIGHT = 21
  POOL = ["#######",
          "#.....#",
          "#.....#",
          "#.....#",
          "#.....#",
          "#######"]

  test "a current is named with the way it pushes" do
    on_pool([[3, 2, UP], [4, 2, LEFT]]) do
      assert_equal [:current_up, :surf_water_current_up, 8, true], answers(3, 2)
      assert_equal [:current_left, :surf_water_current_left, 4, true], answers(4, 2)
      assert_equal [nil, nil, nil, false], answers(2, 2)
      assert_equal [true, false], [Terrain.liquid?(3, 2), Terrain.liquid?(2, 2)], "a current is liquid by its surf flag"
    end
  end

  test "tag numbers of an older engine carry no current" do
    on_pool([[3, 2, UP]], {}) do
      assert_equal [nil, nil, nil, false], answers(3, 2)
      assert_equal [3, 2], Moves.arrive(3, 2, 2)
    end
  end

  test "a step onto a current ends where the current leaves it, with it or against it" do
    on_pool([[3, 3, UP], [3, 2, UP]]) do
      assert_equal [3, 1], Moves.arrive(3, 3, 8)
      assert_equal [3, 1], Moves.arrive(3, 2, 2)
      assert_equal [2, 2], Moves.arrive(2, 2, 6)
    end
  end

  test "a current stops where its way is shut, and turns where the next tile pushes another way" do
    on_pool([[3, 1, UP], [2, 3, RIGHT], [3, 3, UP], [3, 2, UP]]) do
      assert_equal [3, 1], Moves.arrive(3, 1, 8)
      assert_equal [3, 1], Moves.arrive(2, 3, 6)
    end
  end

  test "a current that turns in a ring can never be left" do
    on_pool([[2, 2, RIGHT], [3, 2, UP], [3, 1, LEFT], [2, 1, DOWN]]) do
      assert_nil Moves.arrive(2, 2, 6)
    end
  end

  test "a route across a current is planned where the current takes the player, by every search" do
    across = [1, 2, 3, 4].map { |y| [3, y, DOWN] }
    on_pool(across) do
      assert_equal Moves::SPECIAL, Moves.fast(2, 2, PokeAccess::Routes::DIR_OF[6], 0), "the step onto it is no plain one"
      [:astar, :jps, :regions, :hpa].each do |algo|
        PokeAccess::Config.path_algorithm = algo
        $game_player.x = 1
        $game_player.y = 2
        PokeAccess::Pathfinder.invalidate_cache(true)
        path = walk_route(5, 2, true)
        assert_equal [5, 2], spots(traced(1, 2, 0, path)).last[0, 2], "#{algo}: #{path.inspect} ends on the target"
      end
    end
  end

  test "a planned surf onto a current is no plain move, onto still water it is" do
    on_pool([[3, 2, DOWN], [2, 2, 7], [2, 3, 7]]) do
      dir = PokeAccess::Routes::DIR_OF
      assert_equal [Moves::SPECIAL, true],
                   [Moves.fast(2, 2, dir[6], Moves::SURF_PLAN), Moves.fast(2, 3, dir[8], Moves::SURF_PLAN)]
    end
  end

  test "the engine's flag tells the player is carried, and the carried tiles give no step" do
    on_pool([]) do
      with_riding(true) { assert_equal [true, true, true], [Control.sliding?, Control.riding_current?, Feedback.sliding?] }
      with_riding(false) { assert_equal [false, false, false], [Control.sliding?, Control.riding_current?, Feedback.sliding?] }
    end
  end

  test "the move's line says the current carried the player" do
    on_pool([]) do
      with_riding(true) { assert_equal :current, PokeAccess::ForcedMove.slide(:sliding) }
      with_riding(false) { assert_equal true, PokeAccess::ForcedMove.slide(:sliding) }
      text = PokeAccess::Routes::Text
      legs = text.and_list([text.leg(8, 2), text.leg(4, 1)])
      assert_equal I18n.t(:loc_current_path, :legs => legs), PokeAccess::Routes::Text.moved_path([8, 8, 4], :current)
    end
  end

  private

  # (x, y)'s kind, label, the way its current pushes and whether it is surfable.
  def answers(x, y)
    [Terrain.kind(x, y), Terrain.label(x, y), Terrain.current(x, y), Terrain.surfable?(x, y)]
  end

  # POOL with the tag numbers given on its tiles ([x, y, number]), read through tags as the engine's tag objects.
  def on_pool(currents, tags = TAGS)
    $game_map.load_grid(POOL)
    currents.each { |x, y, n| $game_map.set_terrain(x, y, n) }
    real = $game_map.method(:terrain_tag)
    $game_map.define_singleton_method(:terrain_tag) { |*a| tags.fetch(v = real.call(*a), v) }
    Terrain.reset!
    yield
  ensure
    $game_map.singleton_class.send(:remove_method, :terrain_tag)
    $game_map.clear_grid
    Terrain.reset!
  end

  def with_riding(on)
    g = $PokemonGlobal
    was = g.instance_variable_get(:@riding_water_current)
    g.define_singleton_method(:riding_water_current) { on }
    yield
  ensure
    g.singleton_class.send(:remove_method, :riding_water_current)
    g.instance_variable_set(:@riding_water_current, was)
  end
end
