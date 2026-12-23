# Soulstones 2's region map (games/soulstones2/region_map.rb): the icon it draws for a Pokemon roaming the region, a dark
# silhouette until its species has been seen, said with its place as the map opens and on its square.
ss2_region_map = File.join(Harness::ROOT, "games", "soulstones2", "region_map.rb")
eval(Harness.source(ss2_region_map), TOPLEVEL_BINDING, ss2_region_map)

class Ss2RegionMapGdTest < PokeAccessTest
  T = PokeAccess::I18n
  RM = PokeAccess::RegionMap
  # A roamer as the game's settings list it: Mew, the second of the list.
  ROAMERS = [[:LATIAS, 30, 53, 0], [:MEW, 40, 56, 0]]
  Spot = Struct.new(:town_map_position)
  Global = Struct.new(:roamPosition)
  Trainer = Struct.new(:seen) do
    def seen?(species); seen.include?(species); end
  end

  # The game's map, naming one square.
  class Scene
    def initialize(sprites); @sprites = sprites; end
    def pbGetMapLocation(x, y); [x, y] == [5, 3] ? "Pallas Town" : ""; end
  end

  test "a roamer not seen yet is said as such, with its place, as the map opens" do
    said = with_roamers([]) { RM.opened(Scene.new("roamer_1" => :icon)); SpeakCapture.log }
    line = T.t(:rmap_roamer, :name => T.t(:ss2_roamer_unseen), :place => "Pallas Town")
    assert_equal [[T.t(:rmap_roamers, :list => line), false]], said
  end

  test "a roamer already seen goes by its name on its square, and on no other" do
    marks = with_roamers([:MEW]) do
      scene = Scene.new("roamer_1" => :icon)
      [RM.square_marks(scene, 5, 3), RM.square_marks(scene, 6, 3)]
    end
    assert_equal [["SpeciesMEW"], []], marks
  end

  test "a map with no roamer drawn says nothing more" do
    said = with_roamers([:MEW]) { RM.opened(Scene.new("map" => :icon)); SpeakCapture.log }
    assert_equal [], said
  end

  private

  # Runs the block with the game's roamers set, Mew loose on a map at square 5, 3, and the species seen.
  def with_roamers(seen)
    was = [$PokemonGlobal, $player, GameData::MapMetadata.method(:try_get)]
    Settings.const_set(:ROAMING_SPECIES, ROAMERS)
    $PokemonGlobal = Global.new({ 1 => 77 })
    $player = Trainer.new(seen)
    GameData::MapMetadata.define_singleton_method(:try_get) { |id| id == 77 ? Spot.new([0, 5, 3]) : nil }
    yield
  ensure
    $PokemonGlobal, $player = was[0], was[1]
    GameData::MapMetadata.define_singleton_method(:try_get, was[2])
    Settings.send(:remove_const, :ROAMING_SPECIES)
  end
end
