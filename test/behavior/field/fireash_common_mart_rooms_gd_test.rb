# The marts Fire Ash and Platinum Dawn keep on one map (games/fireash_common/mart_rooms.rb): the player enters each from
# its own town and no transfer links them, so hiding what lies in other rooms goes by the place each takes on the map.
class FireashCommonMartRoomsGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")
  RUBY

  PLAY = <<-'RUBY'
    def shops
      # Three shops across and two more below. The wall also leaves a local person out of reach.
      rows = Array.new(70) { "#" * 210 }
      [[0, 0], [19, 0], [38, 0], [0, 14], [0, 28]].each do |x, y|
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
      World.event(:id => 6, :x => 39, :y => 3)
      World.event(:id => 7, :x => 2, :y => 29)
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
      marks = listed(:other_rooms, :marks)
      $game_map.map_id = 970
      other = listed(:other_rooms)
      $game_map.map_id = 971
      $game_map.width = 211
      wider = listed(:other_rooms)
      $game_map.width = 210
      $game_map.height = 71
      taller = listed(:other_rooms)
      $game_map.height = 70
      $game_map.events[2].x = 5
      moved_exit = listed(:other_rooms)
      $game_map.events[2].x = 4
      World.touch(:id => 2, :x => 4, :y => 8, :list => [TestCmd.new(201, [0, 99, 24, 18])])
      [marks, other, wider, taller, moved_exit, listed(:other_rooms)]
    end

    probe(:none_reached) do
      shops
      PokeAccess::Config.hide_unreachable = :room
      PokeAccess::Locator.filtered([$game_map.events[5], $game_map.events[3]], :all).map { |event| event.id }
    end

    probe(:camera) do
      shops
      camera = (class << PokeAccess::Camera; self; end)
      camera.send(:define_method, :active?) { true }
      listed(:other_rooms)
    end
  RUBY

  profile "fireash", WORLD, PLAY, "gamedata"

  ALL = [1, 2, 3, 4, 5, 6, 7]

  test "hiding other rooms alone keeps a blocked local person, hiding what has no route leaves them out" do
    assert_equal [ALL, [1, 2], [1, 2], [1, 2, 5]], played(:filters)
  end

  test "the mart listed is the one the player is in, on either axis" do
    assert_equal [[1, 2, 5], [3], [4]], played(:movement)
  end

  test "another map, another layout or exit, and the marks list everything" do
    assert_equal Array.new(6, ALL), played(:other_layouts)
  end

  test "with nothing of the mart in reach, hiding both leaves the mart's own" do
    assert_equal [5], played(:none_reached)
  end

  test "the free camera leaves the list on the player's mart" do
    assert_equal [1, 2, 5], played(:camera)
  end
end

# Platinum Dawn, whose map 971 is the same.
class PlatinumDawnMartRoomsGdTest < ProfileProcessTest
  profile "platinumdawn", FireashCommonMartRoomsGdTest::WORLD, FireashCommonMartRoomsGdTest::PLAY, "gamedata"

  test "the mart listed is the one the player is in, on either axis" do
    assert_equal [[1, 2, 5], [3], [4]], played(:movement)
  end
end
