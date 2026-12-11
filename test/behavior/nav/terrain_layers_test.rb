# Essentials 22 reads every layer a map's data holds (Game_Map.load_map_data and data.zsize, for maps made with more
# than RMXP's three): the terrain reads as many as the engine does, and an older engine's three alone.

class TerrainLayersTest < PokeAccessTest
  test "finds a bridge on a fourth layer when the engine reads every layer" do
    with_fourth_layer_bridge(true) do
      assert_equal true, PokeAccess::World::Terrain.bridge_at?(2, 1)
      assert_equal false, PokeAccess::World::Terrain.bridge_at?(3, 1)
    end
  end

  test "leaves a fourth layer alone when the engine reads three" do
    with_fourth_layer_bridge(false) do
      assert_equal false, PokeAccess::World::Terrain.bridge_at?(2, 1)
    end
  end

  private

  def with_fourth_layer_bridge(v22)
    Game_Map.define_singleton_method(:load_map_data) { |_map_id| nil } if v22
    $game_map.load_grid(["#####",
                         "#@..#",
                         "#####"])
    data = $game_map.data
    def data.[](x, y, layer); layer == 3 && x == 2 && y == 1 ? TestMapData::BRIDGE_TILE : super; end
    def data.zsize; 4; end
    $game_map.instance_variable_get(:@terrain_tags)[TestMapData::BRIDGE_TILE] = 15
    PokeAccess::World::Terrain.forget
    yield
  ensure
    Game_Map.singleton_class.send(:remove_method, :load_map_data) if v22
    $game_map.clear_grid
    PokeAccess::World::Terrain.forget
  end
end
