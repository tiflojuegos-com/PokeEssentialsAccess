# A shore the engine opens to the player alone, ice here, as a bridge overhead is: Surf starts from it as the game's own
# asks it (World::Probe.surfs_from?: for nobody in particular before Essentials 17), the notice of the water ahead with
# it, and a surfer comes ashore on it, and slides on.
class PlayerShoreTest < PokeAccessTest
  Moves = PokeAccess::Routes::Moves
  Probe = PokeAccess::World::Probe
  SURF = Moves::LEDGE | Moves::SURF_PLAN
  ROWS = ["#########",
          "#@.i~~ii#",
          "#########"]

  test "a tile is asked of the map as the player, or as whoever else is asked for" do
    with_tile_world(ROWS, SideWorld) do
      assert_equal [true, false, true, false], [Probe.open?(3, 1, 6), Probe.open?(3, 1, 6, nil), Probe.open?(2, 1, 6), Probe.open?(0, 1, 6)]
    end
  end

  test "a check that fails is a closed tile" do
    with_tile_world(ROWS, SideWorld) do |world|
      def world.passable?(*_a); raise "unreadable"; end
      assert_equal false, Probe.open?(2, 1, 6)
    end
  end

  test "the game is told a probe is asking, and has the player on the tile where it answers from where they stand" do
    placers = Probe.instance_variable_get(:@placers)
    Probe.place_player_when { true }
    with_tile_world(ROWS, SideWorld) do |world|
      seen = []
      world.define_singleton_method(:passable?) { |*_a| seen.push([$game_player.x, $game_player.direction, Probe.quiet?]); true }
      Probe.open?(3, 1, 6)
      assert_equal [[[3, 6, true]], [1, 2, false]], [seen, [$game_player.x, $game_player.direction, Probe.quiet?]]
    end
  ensure
    placers.pop
  end

  test "before Essentials 17 Surf starts from no such shore, from then on it does" do
    with_tile_world(ROWS, SideWorld) do
      assert_equal [nil, nil], [press(3), ahead]
      with_function(:pbCheckHiddenMoveBadge) { assert_equal [[4, 1, :surf], :surf], [press(3), ahead] }
    end
  end

  test "a game that asks the surfer's whole step wants the water open toward the shore too" do
    with_tile_world(['####', '#@~#', '#.}#', '####']) do
      assert_equal [true, true], [Probe.surfs_from?(1, 1, 6), Probe.surfs_across?(1, 1, 6)]
    end
    with_tile_world(['####', '#}@#', '####']) do
      assert_equal [true, false], [Probe.surfs_from?(2, 1, 4), Probe.surfs_across?(2, 1, 4)]
    end
    with_tile_world(['###', '#@.', '###']) do |world|
      def world.passable?(x, y, *_a); valid?(x, y); end
      assert_equal [true, true], [Probe.surfs_across?(1, 1, 6), Probe.surfs_across?(2, 1, 6)], "the last over another map's water"
    end
  end

  test "a surfer comes ashore on it whatever the engine, sliding on over the ice" do
    with_tile_world(ROWS, SideWorld) { assert_equal [7, 1, :surf], press(5) }
  end

  private

  # Where a press right from (x, 1) ends in a planned surf, [x, y, kind] or nil.
  def press(x)
    s = PokeAccess::Pathfinder.searching { Moves.step(x, 1, 0, [1, 0, 6], SURF) }
    s && [s.x, s.y, s.kind]
  end

  # What the notice says of the water right of the ice, with the player on it.
  def ahead
    $game_player.x = 3
    $game_player.direction = 6
    PokeAccess::Surfaces.water_ahead_kind(4, 1)
  end
end
