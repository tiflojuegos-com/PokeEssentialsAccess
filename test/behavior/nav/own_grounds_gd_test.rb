# The grounds with wild Pokemon that modern games add under terrain tags of their own (games/<profile>/terrain.rb): each is
# a surface with a name of its own, by what the game draws there, and the ones that are not that ground are left out.
class OwnGroundsGdTest < PokeAccessTest
  include GroundsHelpers

  # A tag object as the game registers it: its number and the kind of its own encounters, or "land".
  class Tag
    attr_reader :id, :id_number, :land_wild_encounters, :can_surf

    def initialize(number, kind = nil, surf = false)
      @id = :Own
      @id_number = number
      @can_surf = surf
      @land_wild_encounters = kind == "land"
      instance_variable_set("@#{kind}_wild_encounters", true) if kind
    end
  end

  # A map whose tags roll the kinds of wild encounter kinds gives by number, and are surfed where surfed lists them.
  class TagMap < GroundsMap
    class << self
      attr_reader :kinds, :surfed

      # The map class for a game's tags.
      def of(kinds, surfed = [])
        Class.new(self) { @kinds = kinds; @surfed = surfed }
      end
    end

    def tag_of(number); Tag.new(number, self.class.kinds[number], self.class.surfed.include?(number)); end
    def skipped(tag); self.class.kinds[tag] == "passed over"; end
  end

  LAND = lambda { |numbers| numbers.inject({}) { |h, n| h.merge(n => "land") } }
  TECTONIC = TagMap.of(LAND.call(19..25).merge(34 => "passed over"), [25, 33, 44])
  SOULSTONES2 = TagMap.of(17 => "beach", 18 => "desert")
  KEISHOU = TagMap.of(29 => "sand")
  ROYAL = TagMap.of(18 => "arena")
  HERO_LEGACY = TagMap.of(LAND.call(17..22), [22])
  GOLDEN_CROWN = TagMap.of(17 => "darkgrass", 20 => "redflower", 26 => "purpleflower", 40 => "caves")
  # What the encounter types of those games are called.
  TYPES = [:Land, :BeachDay, :DesertNight, :SandEncounterStorm, :Sandy, :Arena, :HighBridge, :DarkGrassNight, :RedFlower,
           :Snow, :SnowWeather, :Caves, :Desert]
  EncounterType = Struct.new(:id)

  def setup
    super
    @types = GameData.const_defined?(:EncounterType, false) ? GameData.send(:remove_const, :EncounterType) : nil
    types = Module.new
    types.define_singleton_method(:each) { |&blk| TYPES.each { |id| blk.call(EncounterType.new(id)) } }
    GameData.const_set(:EncounterType, types)
  end

  def teardown
    GameData.send(:remove_const, :EncounterType)
    GameData.const_set(:EncounterType, @types) if @types
    super
  end

  test "Tectonic's grounds go by their name in the DexNav, and its deep water is not plain water" do
    with_files("games/tectonic/terrain.rb") do
      assert_equal [:tec_surf_sparse_grass, :tec_surf_dark_ground, :surf_yellow_flowers, :surf_blue_flowers,
                    :tec_surf_dirty_floor, :tec_surf_sewer_water, :surf_deepwater, :surf_water_grass],
                   ground_labels([19, 20, 21, 22, 24, 25, 33, 44], :map => TECTONIC)
      assert_equal [:surf_grass, nil], ground_labels([2, 0], :map => TECTONIC, :encounters => rolling)
    end
  end

  test "Tectonic's dark clouds are found under what its terrain passes over, its tinted grass only named with Pokemon in it" do
    with_files("games/tectonic/terrain.rb") do
      assert_equal [:tec_surf_dark_clouds, :tec_surf_dark_clouds, :tec_surf_dark_clouds, nil, :surf_grass],
                   ground_labels([34, [23, 34, 0], [0, 0, 34], 23, [34, 2, 0]],
                                 :map => TECTONIC, :tileset => "Outside_cloud", :encounters => rolling)
      assert_equal [:tec_surf_secret_grass], ground_labels([23], :map => TECTONIC, :encounters => rolling(:LandTinted))
    end
  end

  test "Soulstones 2's beach and desert are named by what the tileset draws, only where they roll wild Pokemon" do
    with_files("games/soulstones2/terrain.rb") do
      labels = lambda do |tileset, id, *here|
        ground_labels([17, 18], :map => SOULSTONES2, :tileset => "Time Wardens - #{tileset}", :id => id,
                                :encounters => rolling(*here))
      end
      assert_equal [:surf_beach_grass, nil], labels.call("Beach and Volcano", 136, :BeachDay)
      assert_equal [:surf_sand, nil], labels.call("Base Outside", 446, :BeachDay)
      assert_equal [nil, :surf_sand], labels.call("Desert", 186, :DesertNight)
      assert_equal [:surf_wild, nil], labels.call("Libram City", 453, :BeachDay), "the docks"
      assert_equal [nil, :surf_wild], labels.call("Desert", 37, :DesertNight), "the bazaar's paving"
      assert_equal [nil, nil], labels.call("Desert", 449), "a city with no wild Pokemon"
    end
  end

  test "Keishou's encounter sand is sand, but for the stone of the graveyard that wears it" do
    with_files("games/keishou/terrain.rb") do
      sand = rolling(:SandEncounterStorm)
      assert_equal [:surf_sand], ground_labels([29], :map => KEISHOU, :encounters => sand)
      assert_equal [:surf_wild], ground_labels([29], :map => KEISHOU, :id => 183, :encounters => sand)
    end
  end

  test "Royal's beach is sand, with or without wild Pokemon" do
    with_files("games/royal/terrain.rb") do
      [rolling(:Arena), rolling].each do |here|
        assert_equal [:surf_sand], ground_labels([18], :map => ROYAL, :encounters => here)
      end
    end
  end

  test "Hero Legacy's grounds go by their name in its encounter list" do
    with_files("games/herolegacy/terrain.rb") do
      assert_equal [:hl_surf_grass_blades, :hl_surf_scrub, :surf_seaweed, :surf_shallows, :hl_surf_flower_field,
                    :surf_water_grass],
                   ground_labels((17..22).to_a, :map => HERO_LEGACY)
    end
  end

  test "Golden Crown's grounds are said as they are drawn, the red flowers' tag only where they grow and a cave's floor never" do
    with_files("games/goldencrown/terrain.rb") do
      labels = lambda { |*here| ground_labels([17, 20, 26, 40], :map => GOLDEN_CROWN, :encounters => rolling(*here)) }
      assert_equal [:gcr_dark_grass, nil, :surf_purple_flowers, nil], labels.call(:DarkGrassNight, :Caves)
      assert_equal [:gcr_dark_grass, :surf_red_flowers, :surf_purple_flowers, nil], labels.call(:RedFlower)
    end
  end

  test "a game's own ground is wild where the map has encounters of the kind its tag's flag names, at any hour" do
    wild = lambda do |kind, *here|
      ground_labels([50], :map => TagMap.of(50 => kind), :encounters => rolling(*here)) == [:surf_wild]
    end
    { "beach" => [:BeachDay], "desert" => [:DesertNight, :Desert], "sand" => [:Sandy, :SandEncounterStorm],
      "high_bridge" => [:HighBridge], "snow" => [:Snow], "darkgrass" => [:DarkGrassNight] }.each do |kind, own|
      own.each { |type| assert wild.call(kind, type), "#{kind} by #{type}" }
      refute wild.call(kind, *(TYPES - own)), "#{kind} by every other kind"
    end
    refute wild.call("caves", :Caves), "a cave's floor is no ground of its own"
    refute wild.call("double", :Land)
  end

  test "Infinite Fusion's flowers are named by the colour that changes an Oricorio, and the rest are not" do
    with_files("games/infinitefusion_common/terrain_kinds.rb") do
      assert_equal [:surf_red_flowers, :surf_yellow_flowers, :surf_pink_flowers, :surf_blue_flowers, nil],
                   ground_labels([17, 18, 19, 20, 21])
    end
  end

  private

  # A map's encounters: land ones, and the types given.
  def rolling(*here)
    out = Object.new
    out.define_singleton_method(:has_land_encounters?) { true }
    out.define_singleton_method(:has_encounter_type?) { |type| here.include?(type) }
    out
  end
end
