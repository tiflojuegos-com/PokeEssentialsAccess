# The grounds with wild Pokemon that games older than v19 add under terrain tags of their own: Solar Light's
# (games/solarlight/terrain.rb) and those of the engine Reborn, Rejuvenation and Desolation share
# (games/rv_common/terrain_rv.rb).
Harness.load_common("rv_common")

class OwnGroundsTest < PokeAccessTest
  include GroundsHelpers

  # A map's encounters: whether it has land ones.
  Rolls = Struct.new(:land) do
    def isGrass?; land; end
  end

  test "Solar Light's deep sand is the swamp's shallows, and its other grass the beach's" do
    with_files("games/solarlight/terrain.rb") do
      assert_equal [:solar_surf_deep_sand, :surf_beach_grass, :surf_sand], ground_labels([17, 22, 3], :id => 79)
      assert_equal [:surf_shallows], ground_labels([17], :id => 133)
    end
  end

  test "the shared engine's wading water and sand are named where the map has land encounters" do
    on_rv_grounds do
      assert_equal [:surf_shallows, :surf_sand, :surf_grass], ground_labels([18, 25, 2], :encounters => Rolls.new(true))
      assert_equal [nil, nil, :surf_grass], ground_labels([18, 25, 2], :encounters => Rolls.new(false)),
                   "a tower's floor, tagged for its reflections"
    end
  end

  test "an engine without those tags gets no rule" do
    with_constants({}) do
      rules = PokeAccess::World::Terrain.instance_variable_get(:@label_rules)
      count = rules.length
      PokeAccess::TerrainRV.bind
      assert_equal count, rules.length
    end
  end

  private

  # Runs the block with the shared engine's two tags, which its pbIsGrassTag? counts as grass, and their labels bound.
  def on_rv_grounds
    rules = PokeAccess::World::Terrain.instance_variable_get(:@label_rules)
    kept = rules.dup
    with_constants(:PokePuddle => 18, :PokeSand => 25) do
      Object.send(:define_method, :pbIsGrassTag?) { |tag| [2, 18, 25].include?(tag) }
      Object.send(:private, :pbIsGrassTag?)
      PokeAccess::TerrainRV.bind
      yield
    end
  ensure
    Object.send(:remove_method, :pbIsGrassTag?)
    rules.replace(kept)
  end

  # Runs the block with PBTerrain given those of the shared engine's names, and none else of them.
  def with_constants(names)
    gone = [:PokePuddle, :PokeSand].select { |n| PBTerrain.const_defined?(n) }
    was = gone.inject({}) { |h, n| h.merge(n => PBTerrain.send(:remove_const, n)) }
    names.each { |n, v| PBTerrain.const_set(n, v) }
    PokeAccess::World::Terrain.reset!
    yield
  ensure
    names.each_key { |n| PBTerrain.send(:remove_const, n) }
    was.each { |n, v| PBTerrain.const_set(n, v) }
    PokeAccess::World::Terrain.reset!
  end
end
