# tools/map_data.rb, in a process of its own (it defines RGSS's classes): a layer left empty (tile 0) says nothing of the
# way out of a tile, whatever the tileset gives tile 0, as Essentials' Game_Map#playerPassable? skips it.
require "open3"

class MapDataTest < PokeAccessTest
  TOOL = File.expand_path("../../tools/map_data.rb", File.dirname(__FILE__))
  PLAY = <<-'RUBY'
    require ARGV[0]
    Layers = Struct.new(:tiles) do
      def [](_x, _y, z); tiles[z]; end
    end
    MapStub = Struct.new(:width, :height, :data)
    Tiles = Struct.new(:passages, :priorities)
    tiles = Tiles.new({ 0 => 0, 400 => 15, 401 => 0 }, { 0 => 0, 400 => 0, 401 => 0 })
    [[400, 0, 0], [401, 0, 0], [401, 400, 0]].each do |layers|
      print MapData::Grid.new(1, "x", MapStub.new(1, 1, Layers.new(layers)), tiles).side_open?(0, 0, 2), " "
    end
  RUBY

  test "a wall under empty layers is shut and a floor under them open" do
    out, err, status = Open3.capture3(RbConfig.ruby, "-e", PLAY, TOOL)
    assert status.success?, err
    assert_equal "false true false", out.strip
  end
end
