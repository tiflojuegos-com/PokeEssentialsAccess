# Essentials 22 rustles the grass a character walks into (Game_Map#animate_tile): a tile of the map's data changes for
# a few frames and goes back. The tiles' fingerprint reads each live animation's tile as it started, so the world's
# memos last through it, while any other change still shows.

# Essentials 22's tile animation (004_Game_Map.rb), as far as the fingerprint reads it.
class Game_Map
  class TileAnimation
    def initialize(map, x, y, layer, instructions, timer_start = nil, start_offset = 0, fps = 20)
      @map = map
      @x = x
      @y = y
      @layer = layer
      @instructions = instructions
      @timer_start = (timer_start || 0) + start_offset
      @fps = fps
      @start_tile_id = @map.data[@x, @y, @layer]
    end

    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end
end

class GrassRustlePrintTest < PokeAccessTest
  Epoch = PokeAccess::World::Epoch

  # Map layers that dump as they stand: a tile id per [x, y, layer], 0 where none was set.
  class Layers
    def initialize; @ids = {}; end
    def [](x, y, layer); @ids[[x, y, layer]] || 0; end
    def []=(x, y, layer, id); @ids[[x, y, layer]] = id; end
  end

  GRASS = 400

  test "the fingerprint holds while a grass tile rustles and once it settles" do
    with_layers do |data|
      before = Epoch.fingerprint
      anim = rustle(data, 3, 4)
      data[3, 4, 1] = GRASS + 1
      assert_equal before, Epoch.fingerprint
      data[3, 4, 1] = GRASS
      anim.dispose
      assert_equal before, Epoch.fingerprint
    end
  end

  test "a rustle started over another reads the first one's tile" do
    with_layers do |data|
      before = Epoch.fingerprint
      rustle(data, 3, 4)
      data[3, 4, 1] = GRASS + 2
      rustle(data, 3, 4)
      data[3, 4, 1] = GRASS + 3
      assert_equal before, Epoch.fingerprint
    end
  end

  test "another tile changed during a rustle still changes the fingerprint" do
    with_layers do |data|
      before = Epoch.fingerprint
      rustle(data, 3, 4)
      data[3, 4, 1] = GRASS + 1
      data[5, 5, 0] = 9
      refute_equal before, Epoch.fingerprint
      assert_equal GRASS + 1, data[3, 4, 1]
    end
  end

  test "a tile read while it rustles is not kept, so it reads as the grass once the rustle ends" do
    terrain = $game_map.instance_variable_get(:@terrain)
    $game_map.set_terrain(3, 4, 10)
    PokeAccess::World::Terrain.reset!
    $game_map.instance_variable_set(:@tile_animations, [])
    anim = Game_Map::TileAnimation.new($game_map, 3, 4, 2, [[0, 1], [1, 2], [2, 0]])
    $game_map.instance_variable_get(:@tile_animations).push(anim)
    terrain[[3, 4]] = 0
    during = PokeAccess::World::Terrain.kind(3, 4)
    terrain[[3, 4]] = 10
    anim.dispose
    assert_equal [nil, :tall_grass], [during, PokeAccess::World::Terrain.kind(3, 4)]
  ensure
    $game_map.instance_variable_set(:@tile_animations, nil)
    $game_map.clear_grid
    PokeAccess::World::Terrain.reset!
  end

  private

  def with_layers
    data = Layers.new
    data[3, 4, 1] = GRASS
    $game_map.define_singleton_method(:data) { data }
    $game_map.instance_variable_set(:@tile_animations, [])
    yield data
  ensure
    class << $game_map; remove_method :data; end
    $game_map.instance_variable_set(:@tile_animations, nil)
  end

  def rustle(data, x, y)
    anim = Game_Map::TileAnimation.new($game_map, x, y, 1, [[0, 1], [4, 0]])
    $game_map.instance_variable_get(:@tile_animations).push(anim)
    anim
  end
end
