# Whether the probe lets a pushable move: by the strict check where the game's push asks it, and by the plain passable?
# where the game declared its pushes loose (the Reborn engine and Sevii comment the strict one out).

class ProbePushesTest < PokeAccessTest
  test "asks the strict check where the event has one and the game declared nothing" do
    assert_equal false, PokeAccess::World::Probe.event_movable?(boulder, 3, 3, 2)
  end

  test "asks the plain passable? where the game declared its pushes loose" do
    PokeAccess::World::Probe.loose_pushes!

    assert_equal true, PokeAccess::World::Probe.event_movable?(boulder, 3, 3, 2)
  end

  test "asks the plain passable? for a boulder its own page steps, whatever the game declared, and the routes do" do
    stand = [3, 3, 3, 2]
    assert_equal [false, true], [false, true].map { |steps| PokeAccess::World::Probe.event_movable?(boulder, 3, 3, 2, stand, steps) }
    down = PokeAccess::Routes::DIRS.find { |dir| dir[2] == 2 }
    moved = [nil, [2], [4]].map { |ways| PokeAccess::Routes::Pushes.rolls?([boulder, nil, :walk, false, ways], 3, 3, down) }
    assert_equal [false, true, false], moved, "a stock boulder, one stepped down and one that only goes left"
  end

  private

  def boulder
    ev = Object.new
    def ev.through; false; end
    def ev.through=(_v); end
    def ev.passableStrict?(_x, _y, _d); false; end
    def ev.passable?(_x, _y, _d); true; end
    def ev.x; 3; end
    def ev.y; 3; end
    def ev.moveto(_x, _y); end
    ev
  end
end
