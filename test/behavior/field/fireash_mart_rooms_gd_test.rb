# Map 971 holds separate shops. The player can enter each from its own town, but no transfer connects them here.
class FireAshMartRoomsGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")
  RUBY

  PLAY = <<-'RUBY'
    def shops
      # Two shops across and a third below. The wall also leaves a local person out of reach.
      rows = Array.new(70) { "#" * 210 }
      [[0, 0], [19, 0], [0, 14]].each do |x, y|
        (1..7).each { |dy| rows[y + dy][x + 1, 7] = "....#.." }
        rows[y + 8][x + 4] = "."
      end
      $game_map = TileWorld.new(rows, 971)
      $game_player = TileWorldPlayer.new(4, 7)
      PokeAccess::Pathfinder.invalidate_cache(true)
      World.event(:id => 1, :x => 2, :y => 3)
      World.touch(:id => 2, :x => 4, :y => 8, :list => [TestCmd.new(201, [0, 43, 24, 18, 2, 1])])
      World.event(:id => 3, :x => 21, :y => 3)
      World.event(:id => 4, :x => 2, :y => 17)
      World.event(:id => 5, :x => 7, :y => 3)
    end

    def listed(mode, category = :all)
      PokeAccess::Config.hide_unreachable = mode
      locator = PokeAccess::Locator
      locator.filtered($game_map.events.values, category).map { |event| event.id }.sort
    end

    probe(:filters) do
      shops
      [:off, :unreachable, :room, :other_rooms].map { |mode| listed(mode) }
    end

    probe(:movement) do
      shops
      [[4, 7], [23, 7], [4, 21]].map do |point|
        $game_player.x, $game_player.y = point
        World.next_frame
        listed(:other_rooms)
      end
    end

    probe(:other_layouts) do
      shops
      $game_map.map_id = 970
      other = listed(:other_rooms)
      $game_map.map_id = 971
      $game_map.width = 211
      resized = listed(:other_rooms)
      $game_map.width = 210
      $game_map.events[2].x = 5
      moved_exit = listed(:other_rooms)
      $game_map.events[2].x = 4
      World.touch(:id => 2, :x => 4, :y => 8, :list => [TestCmd.new(201, [0, 99, 24, 18])])
      [other, resized, moved_exit, listed(:other_rooms), listed(:other_rooms, :marks)]
    end
  RUBY

  profile "fireash", WORLD, PLAY, "gamedata"

  test "room-only retains a blocked local person while no-route and combined hide it" do
    assert_equal [[1, 2, 3, 4, 5], [1, 2], [1, 2], [1, 2, 5]], played(:filters)
  end

  test "changes shops on either axis even when the map number stays the same" do
    assert_equal [[1, 2, 5], [3], [4]], played(:movement)
  end

  test "leaves other maps, changed shop layouts and marks alone" do
    assert_equal Array.new(5, [1, 2, 3, 4, 5]), played(:other_layouts)
  end
end
