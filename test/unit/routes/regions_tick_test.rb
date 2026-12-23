# The map frames' walk of the regions (regions_background): none for SETTLE_FRAMES once the regions were dropped, also
# when it is the very frame's own reading of the world that finds the change dropping them; and no dump of the map
# to compare its tiles in a frame that walks nothing.

class RegionsTickTest < PokeAccessTest
  test "walks nothing in the frame whose own reading of the events drops the regions" do
    with_background_regions do |rg|
      rg.foot
      rg.instance_variable_set(:@calm, 0)
      World.event(:kind => :sign, :id => 70, :x => 5, :y => 2)
      rg.tick
      assert_equal 0, rg.foot.instance_variable_get(:@head)
    end
  end

  test "dumps no map in the frames once the regions are walked" do
    with_background_regions do |rg|
      rg.foot
      rg.instance_variable_set(:@calm, 0)
      40.times { World.next_frame; rg.tick }
      assert rg.foot.done?
      assert_equal 0, dumps_over(5) { World.next_frame; rg.tick }
    end
  end

  test "is told as going on while it does, and no longer once whole, with the background off or with another router" do
    with_background_regions do |rg|
      planner = PokeAccess::Routes::Planner
      assert planner.working?
      PokeAccess::Config.path_algorithm = :astar
      refute planner.working?, "the way would not be told by the regions"
      PokeAccess::Config.path_algorithm = :regions
      PokeAccess::Config.regions_background = false
      refute planner.working?, "nobody walks on"
      PokeAccess::Config.regions_background = true
      rg.foot.slice(5000)
      refute planner.working?, "walked whole"
    end
  end

  test "at a stand is no longer told as going on, and is again once it goes on" do
    with_background_regions do |rg|
      probe = PokeAccess::World::Probe
      real = probe.method(:stable?)
      begin
        probe.define_singleton_method(:stable?) { false }
        (rg::IDLE_FRAMES - 1).times { World.next_frame; rg.tick }
        assert rg.working?
        World.next_frame
        rg.tick
        refute rg.working?
      ensure
        probe.define_singleton_method(:stable?, real)
      end
      halfway(rg)
      assert rg.working?
    end
  end

  test "dropped whole, as when an event ends, is told as going on again from that very frame" do
    with_background_regions do |rg|
      World.next_frame
      rg.foot.slice(5000)
      (rg::IDLE_FRAMES * 2).times { World.next_frame; rg.tick }
      refute rg.working?
      rg.forget
      assert rg.working?
    end
  end

  test "reading whether the map has water is no stand, unless it goes on for too long" do
    with_background_regions do |rg|
      swapped = PokeAccess::World::Terrain.method(:water_on_map?)
      begin
        PokeAccess::World::Terrain.define_singleton_method(:water_on_map?) { |*_a| nil }
        rg.instance_variable_set(:@calm, 0)
        rg::READ_FRAMES.times { World.next_frame; rg.tick }
        assert rg.working?
        rg::IDLE_FRAMES.times { World.next_frame; rg.tick }
        refute rg.working?
      ensure
        PokeAccess::World::Terrain.define_singleton_method(:water_on_map?, swapped)
      end
    end
  end

  test "dropped halfway over and over is no longer told as going on, until another map" do
    with_background_regions do |rg|
      told = (0..rg::DROPS).map do
        halfway(rg)
        rg.forget
        rg.working?
      end
      assert_equal [true] * rg::DROPS + [false], told
      was = $game_map.map_id
      begin
        $game_map.map_id = was + 1
        rg.forget
        assert rg.working?
      ensure
        $game_map.map_id = was
        rg.forget
      end
    end
  end

  private

  # One map frame that walks some of the states on foot and leaves the rest.
  def halfway(rg)
    set = rg.for(:foot, false)
    set.define_singleton_method(:slice) { |_ms| root; advance(3, nil) }
    rg.instance_variable_set(:@calm, 0)
    World.next_frame
    rg.tick
    assert set.begun? && !set.done?
  end

  def with_background_regions
    $game_map.load_grid(["############", "#@.........#", "#..........#", "############"])
    PokeAccess::Routes::Regions.instance_variable_set(:@here, nil)
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::Config.regions_background = true
    yield PokeAccess::Routes::Regions
  ensure
    PokeAccess::Config.regions_background = false
    World.clear_events
    $game_map.clear_grid
  end

  def dumps_over(frames)
    n = 0
    epoch = PokeAccess::World::Epoch
    epoch.singleton_class.send(:alias_method, :fingerprint_spec, :fingerprint)
    epoch.define_singleton_method(:fingerprint) { n += 1; fingerprint_spec }
    frames.times { yield }
    n
  ensure
    epoch.singleton_class.send(:alias_method, :fingerprint, :fingerprint_spec)
    epoch.singleton_class.send(:remove_method, :fingerprint_spec)
  end
end
