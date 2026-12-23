# Afloat, a route that comes ashore goes on foot from there, as the game ends the surf on landing (pbEndSurf): it
# reaches the land, and never walks back onto water, which needs Surf again. A doorway on the water, which the engine
# starts only under a surfer, is taken as one from the push off the shore on.

class SurfAshoreTest < PokeAccessTest
  ROW = "#.~~.~~#"

  test "reaches the land a surfer comes ashore on" do
    surfing_from(2) do
      assert_equal [6, 6], walk_route(4, 1, true)
    end
  end

  test "keeps to the water it can surf across" do
    surfing_from(5) do
      assert_equal [6], walk_route(6, 1, true)
    end
  end

  test "never walks back onto water after coming ashore" do
    surfing_from(2) do
      assert_nil walk_route(6, 1, true)
    end
  end

  test "a doorway on the water is walked into once the surf starts, with no event ended since" do
    on_foot_from(1) do
      door = World.touch(:id => 7, :x => 6, :y => 1, :list => [TestCmd.new(201, [0, 55, 1, 1])])
      door.define_singleton_method(:over_trigger?) { $PokemonGlobal.surfing ? true : false }
      key = PokeAccess::Routes.pkey(6, 1)
      ashore = PokeAccess::Routes::Effects.touch_index[key][0]
      $PokemonGlobal.surfing = true
      $game_player.x = 5
      World.next_frame
      assert_equal [false, true, [6]],
                   [ashore, PokeAccess::Routes::Effects.touch_index[key][0], PokeAccess::Routes::Planner.plan(6, 1).route],
                   "fires on arrival ashore, afloat; the way into it"
    end
  end

  private

  def on_foot_from(x)
    was = $PokemonGlobal.surfing
    with_tile_world(["########", ROW.sub("#.", "#@"), "########"]) do
      $game_player.x = x
      $game_player.y = 1
      $PokemonGlobal.surfing = false
      PokeAccess::Pathfinder.invalidate_cache(true)
      yield
    end
  ensure
    $PokemonGlobal.surfing = was
  end

  def surfing_from(x)
    was = $PokemonGlobal.surfing
    with_tile_world(["########", ROW.sub("#.", "#@"), "########"]) do
      $game_player.x = x
      $game_player.y = 1
      $PokemonGlobal.surfing = true
      PokeAccess::Pathfinder.invalidate_cache(true)
      yield
    end
  ensure
    $PokemonGlobal.surfing = was
  end
end
