# A slide across tiles a trainer sees, on an engine of the GameData era: up to Essentials 20 the slide is a loop that checks
# trainers on each tile it passes, so a walk goes round it; from 21.1 on (Moves.forced_steps?) nothing is checked till it stops.
class RouteSightGdTest < PokeAccessTest
  Planner = PokeAccess::Routes::Planner
  Sight = PokeAccess::Routes::Sight
  # Ice along the middle row, from the player's right to the last tile; the row above has room for the trainer.
  ROWS = ["#########",
          "####.####",
          '#@iiiii.#',
          "#.#####.#",
          "#.......#",
          "#########"]

  test "a slide that passes a tile seen is gone round up to Essentials 20, and taken from 21.1 on" do
    on_ice do
      assert_equal [2, false], way
      with_forced_steps { assert_equal [6, false], way }
    end
  end

  test "with no way round it crosses the sight up to Essentials 20 alone" do
    on_ice(ROWS[0, 3] + ["#########"]) do
      assert_equal [6, true], way
      with_forced_steps { assert_equal [6, false], way }
    end
  end

  private

  # The first press of the way to the ice's far end and whether it crosses a sight.
  def way
    PokeAccess::Pathfinder.invalidate_cache(true)
    r = Planner.walk(7, 2, true)
    [r.route.to_a[0], r.crosses_sight ? true : false]
  end

  def on_ice(rows = ROWS)
    with_tile_world(rows, SideWorld) do |world|
      page = TestPage.new(:trigger => 2, :sprite => "trainer", :direction => 2, :list => [])
      ev = TestGameEvent.new(:id => 1, :x => 4, :y => 1, :name => "Trainer(1)", :pages => [page])
      ev.direction = 2
      world.events[1] = ev
      PokeAccess::Config.avoid_trainers = true
      Sight.declare(nil)
      yield
    end
  ensure
    PokeAccess::Config.avoid_trainers = false
    Sight.clear
  end
end
