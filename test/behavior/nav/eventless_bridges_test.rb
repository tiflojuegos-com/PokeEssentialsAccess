# La Base de Sky 1.3 crosses bridges with no events (1e67cf86): Game_Player#move_generic asks bridge_route_for_move
# before each step that has a bridge tile at either end, puts the player on the bridge (:bridge) or under it (:ground)
# for that step or bars it (:blocked), and leaves them on the bridge after it only on a bridge tile. The routes take
# each step at the height the engine would, where it has that mechanism; anywhere else nothing changes.

class EventlessBridgesTest < PokeAccessTest
  Moves = PokeAccess::Routes::Moves
  DIR_OF = PokeAccess::Routes::DIR_OF

  # A river down the middle, its one bridge tile on (3, 2), laid across it left to right.
  RIVER = ["#######",
           "#..~..#",
           "#@.~..#",
           "#..~..#",
           "#######"]
  # The same, with land under the bridge's south side.
  BANK = ["#######",
          "#..~..#",
          "#@.~..#",
          "#.....#",
          "#######"]
  BRIDGE = [3, 2]

  # The terrain tag object a Sky player reads (pbTerrainTagAtCoords), as far as the bridge goes.
  Tag = Struct.new(:bridge)

  test "a route crosses a bridge with no events, on the bridge over it and off it past it" do
    river(RIVER, true) do
      path = walk_route(5, 2, true)
      refute_nil path, "no route over the river"
      assert_equal [[2, 2, 0], [3, 2, 2], [4, 2, 0], [5, 2, 0]], spots(traced(1, 2, 0, path))
    end
  end

  test "where the engine has no eventless bridges, the bridge takes no one up" do
    river(RIVER, false) do
      assert_equal [false, nil], [Moves.auto_bridges?, walk_route(5, 2, true)]
    end
  end

  test "the engine is asked about a bridge as the probe's quiet question, which hooks keep out of" do
    river(RIVER, true) do
      quiet = []
      real = $game_player.method(:bridge_route_for_move)
      $game_player.define_singleton_method(:bridge_route_for_move) do |*a|
        quiet << PokeAccess::World::Probe.quiet?
        real.call(*a)
      end
      walk_route(5, 2, true)
      assert_equal [true], quiet.uniq
    end
  end

  test "a step the engine bars off the bridge's side is no move, one along it is" do
    river(BANK, true) do
      $PokemonGlobal.bridge = 2
      along = Moves.step(3, 2, 2, DIR_OF[6], 0)
      assert_equal [nil, [4, 2, 0]], [Moves.step(3, 2, 2, DIR_OF[2], 0), [along.x, along.y, along.level]]
    end
  end

  private

  # rows with the bridge laid, the engine letting the player on it only from its height up; with sky, the player
  # answers as Sky 1.3's does for a bridge laid left to right (bridge_route_for_move: off or onto it along its way).
  def river(rows, sky)
    $game_map.load_grid(rows)
    $game_map.place_bridge(*BRIDGE)
    real = $game_map.method(:passable?)
    $game_map.define_singleton_method(:passable?) do |x, y, dir|
      dd = PokeAccess::DIR_DELTA[dir]
      onto = dd && [x + dd[0], y + dd[1]] == BRIDGE
      onto && $PokemonGlobal.bridge.to_i > 0 ? true : real.call(x, y, dir)
    end
    sky_player if sky
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    class << $game_map; remove_method :passable?; end
    if sky
      class << $game_player
        remove_method :bridge_route_for_move
        remove_method :pbTerrainTagAtCoords
      end
    end
    $PokemonGlobal.bridge = 0
    $game_map.clear_grid
    PokeAccess::Pathfinder.invalidate_cache(true)
  end

  def sky_player
    def $game_player.bridge_route_for_move(dir, new_x, new_y, debug_through = false)
      source = [@x, @y] == EventlessBridgesTest::BRIDGE
      destination = [new_x, new_y] == EventlessBridgesTest::BRIDGE
      return nil if !source && !destination
      return :blocked if [2, 8].include?(dir)
      :bridge
    end

    def $game_player.pbTerrainTagAtCoords(x, y, count_bridge = false)
      EventlessBridgesTest::Tag.new([x, y] == EventlessBridgesTest::BRIDGE)
    end
  end
end
