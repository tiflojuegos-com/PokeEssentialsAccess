# Where falling water carries a surfer who moves down onto it (Moves.carries_down?), walked and in a planned surf: from any
# of its tiles where the engine forces the steps (forced_movement?), before that from the crest with more of it below, or
# from any such tile where the game says so (crestless_falls!). A lone tile of one is crossed in two presses.
class FallsTest < PokeAccessTest
  Moves = PokeAccess::Routes::Moves
  DOWN = [0, 1, 2]

  test "a fall with no crest carries a surfer from its first tile where the engine forces the steps, and before that not" do
    pool([8, 8]) do
      assert_equal [[4, 3], nil], ends(4, 2)
      with_forced_steps { assert_equal [[4, 5], [4, 5]], ends(4, 2) }
    end
  end

  test "before the forced steps a crest carries with more of the fall below, and a lone one holds the surfer on it" do
    pool([9, 8]) { assert_equal [[4, 5], [4, 5]], ends(4, 2) }
    pool([9]) do
      assert_equal [[4, 3], [4, 4]], ends(4, 2), "a surf planned goes on off it"
      assert_equal 2, Moves.falls_step(4, 3, 2, 0).presses
      with_forced_steps do
        assert_equal [[4, 4], [4, 4]], ends(4, 2)
        assert_equal 1, Moves.falls_step(4, 3, 2, 0).presses
      end
      $game_map.block_step(4, 3, 2)
      assert_equal [[4, 3], nil], ends(4, 2), "but where it is shut below"
    end
  end

  test "a game's crestless falls carry from any tile with more of the fall below" do
    pool([8, 8]) do
      crestless do
        assert_equal [[4, 5], [4, 5]], ends(4, 2)
        assert_equal false, Moves.carries_down?(4, 4), "its last tile"
      end
    end
  end

  test "no fall is gone down that the engine keeps the surfer off" do
    pool([9, 8]) do
      $game_map.block_step(4, 2, 2)
      assert_equal [nil, nil], ends(4, 2)
    end
  end

  private

  # Where a press down from (x,y) ends, [x, y] or nil, for a player already afloat and in a surf planned ashore.
  def ends(x, y)
    pf = PokeAccess::Pathfinder
    $PokemonGlobal.surfing = true
    PokeAccess::World::Epoch.dirty!
    afloat = pf.searching { Moves.step(x, y, 0, DOWN, Moves::LEDGE) }
    $PokemonGlobal.surfing = false
    PokeAccess::World::Epoch.dirty!
    planned = pf.searching { Moves.step(x, y, 0, DOWN, Moves::LEDGE | Moves::SURF_PLAN) }
    [afloat, planned].map { |s| s && [s.x, s.y] }
  ensure
    $PokemonGlobal.surfing = false
  end

  # Runs the block on open water with a fall of the terrain numbers given, downward from (4,3).
  def pool(fall)
    $game_map.load_grid(["#########"] + ["#~~~~~~~#"] * 8 + ["#########"])
    fall.each_with_index { |tag, i| $game_map.set_terrain(4, 3 + i, tag) }
    $game_player.x = 1
    $game_player.y = 1
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    $game_map.clear_ledges
    $game_map.clear_grid
  end

  def crestless
    was = Moves.instance_variable_get(:@crestless)
    Moves.crestless_falls!
    yield
  ensure
    Moves.instance_variable_set(:@crestless, was)
  end
end
