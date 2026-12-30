# The rooms an indoor map draws apart (PokeAccess::Rooms), as the houses of a town that share a map: hiding what lies in
# other rooms, only the player's own house is listed, and with hiding off what is in another is said to be.
class DrawnRoomsTest < PokeAccessTest
  Locator = PokeAccess::Locator

  # A TileWorld that wears tile ids: '0' the fill, ' ' no tile, '#' a wall, '~' water (an autotile), ',' floor of the
  # fill's place, 'x' the fill with something over it, the rest floor. Nobody stands on the first four.
  class House < TileWorld
    IDS = { "0" => 479, "x" => 479, " " => 0, "#" => 500, "~" => 48, "," => 401 }
    class Data
      def initialize(world); @world = world; end
      def [](x, y, layer)
        c = @world.cell(x, y)
        layer == 0 ? IDS[c] || 400 : (layer == 1 && c == "x" ? 600 : 0)
      end
    end

    def initialize(rows, map_id = 900)
      super
      @passages = { 48 => 15, 479 => 15, 500 => 15 }
      @data = Data.new(self)
    end
    def passable?(x, y, *a); "0 ~x".include?(cell(x, y)) ? false : super; end
  end

  # Two houses side by side: the player's, with Ana behind its counter and Beto, and Carla's; a door out of each.
  TOWN = ["0000000000000",
          "0#####0#####0",
          "0#.#.#0#...#0",
          "0#.#.#0#...#0",
          "0###.#0##.##0",
          "0000000000000"]
  ANA, BETO, CARLA, DOOR, HERS = 11, 12, 13, 14, 15

  test "hiding other rooms leaves the player's own house, those out of reach in it included" do
    in_town do
      assert_equal [ANA, BETO, CARLA, DOOR, HERS], listed(:off)
      assert_equal [ANA, BETO, DOOR], listed(:other_rooms)
      assert_equal [BETO, DOOR], listed(:room), "with those out of reach hidden too"
    end
  end

  test "from the other house, that one is the player's" do
    in_town do
      $game_player.x = 9
      $game_player.y = 3
      World.next_frame
      assert_equal [CARLA, HERS], listed(:other_rooms)
    end
  end

  test "a house with nothing of a kind lists none, not the other's" do
    in_town { |town| assert_empty Locator.filtered([town.events[CARLA]], :all) if hide(:other_rooms) }
  end

  test "a map with no tile between its houses tells them apart as well" do
    in_town(TOWN.map { |row| row.tr("0", " ") }) { assert_equal [ANA, BETO, DOOR], listed(:other_rooms) }
  end

  test "outdoors, over water, or with the houses touching at a corner, it is one place" do
    in_town { outdoors { assert_equal 5, listed(:other_rooms).length } }
    in_town(TOWN.map { |row| row.tr("0", "~") }) { assert_equal 5, listed(:other_rooms).length }
    bridge = TOWN.dup
    bridge[0] = "0000000000000"
    bridge[5] = "000000#000000"
    in_town(bridge) { assert_equal 5, listed(:other_rooms).length }
  end

  test "ground that can be stood on, and the fill with something drawn on it, join what they touch" do
    in_town(TOWN.map { |row| row.tr("0", ",") }) { |town| refute other?(town, CARLA) }
    joined = TOWN.dup
    joined[2] = "0#.#.#x#...#0"
    in_town(joined) { |town| refute other?(town, CARLA) }
  end

  test "a door set in the fill below a house is that house's" do
    in_town do |town|
      town.events[HERS].y = 5
      World.next_frame
      assert other?(town, HERS)
      assert_equal [ANA, BETO, DOOR], listed(:other_rooms)
    end
  end

  test "a way out that opens makes its part of the map a room apart" do
    in_town do |town|
      door = town.events.delete(HERS)
      World.next_frame
      refute other?(town, CARLA)
      town.events[HERS] = door
      World.next_frame
      assert other?(town, CARLA)
    end
  end

  test "another map's rooms are its own" do
    rows = TOWN.map { |r| r.dup }
    in_town(rows) do |town|
      assert other?(town, CARLA)
      rows[3][6] = "#"
      town.map_id = 901
      World.next_frame
      refute other?(town, CARLA)
    end
  end

  test "with the map's borders taken loosely the houses are told apart all the same" do
    in_town do
      PokeAccess::Config.edge_relax = true
      assert_equal [ANA, BETO, DOOR], listed(:other_rooms)
    end
  end

  test "a part of the map with no way out of its own is no room apart" do
    in_town do |town|
      town.events.delete(HERS)
      World.next_frame
      assert_equal [ANA, BETO, CARLA, DOOR], listed(:other_rooms)
    end
  end

  test "houses that a stair of the map joins are told by the transfers, and kept while they are all there is" do
    in_town do |town|
      World.touch(:id => 20, :x => 4, :y => 2, :list => [TestCmd.new(201, [0, town.map_id, 8, 3])])
      PokeAccess::Pathfinder.invalidate_cache(true)
      hide(:other_rooms)
      assert_equal 1, Locator.room_depth(town.events[CARLA])
      refute_includes listed(:other_rooms), CARLA
      assert_equal [CARLA], Locator.filtered([town.events[CARLA]], :all).map { |t| t.id }
    end
  end

  test "with hiding off, a target in another house is said to be in another room, one out of reach at home is not" do
    in_town do |town|
      hide(:off)
      other = PokeAccess::I18n.t(:loc_other_room)
      assert_equal [other, nil], [CARLA, ANA].map { |id| Locator.room_note(town.events[id], nil) }
      from_the_camera { assert_nil Locator.room_note(town.events[CARLA], nil) }
    end
  end

  test "the rooms are read again once the map's tiles change" do
    rows = TOWN.map { |r| r.dup }
    in_town(rows) do
      assert_equal 3, listed(:other_rooms).length
      rows[3][6] = "#"
      PokeAccess::World::Epoch.touch(:tiles)
      assert_equal 5, listed(:other_rooms).length
    end
  end

  private

  # Runs the block in the town's map, the player in the first house.
  def in_town(rows = TOWN)
    with_tile_world(rows.map { |r| r.dup }.tap { |r| r[3][4] = "@" }, Kept.of(rows)) do |town|
      World.event(:id => ANA, :x => 2, :y => 2)
      World.event(:id => BETO, :x => 4, :y => 2)
      World.event(:id => CARLA, :x => 8, :y => 2)
      World.touch(:id => DOOR, :x => 4, :y => 4, :list => [TestCmd.new(201, [0, 70, 5, 5])])
      World.touch(:id => HERS, :x => 9, :y => 4, :list => [TestCmd.new(201, [0, 70, 9, 5])])
      PokeAccess::Pathfinder.invalidate_cache(true)
      yield town
    end
  end

  # A House over the test's own rows, so that a row it changes is the map's.
  class Kept
    def self.of(rows)
      Class.new(House) do
        define_method(:initialize) { |started| super(started); @rows = rows }
      end
    end
  end

  def hide(mode); PokeAccess::Config.hide_unreachable = mode; end

  def listed(mode)
    hide(mode)
    Locator.filtered($game_map.events.values, :all).map { |t| t.id }.sort
  end

  # Whether event id is in another room than the player.
  def other?(town, id); PokeAccess::Rooms.other?(town.events[id].x, town.events[id].y); end

  # Runs the block with the free camera open.
  def from_the_camera
    real = PokeAccess::Camera.method(:active?)
    PokeAccess::Camera.define_singleton_method(:active?) { true }
    yield
  ensure
    PokeAccess::Camera.define_singleton_method(:active?, real)
  end

  # Runs the block with the game calling its maps outdoors.
  def outdoors
    real = PokeAccess::MapMeta.method(:outdoor?)
    PokeAccess::MapMeta.define_singleton_method(:outdoor?) { |_id| true }
    yield
  ensure
    PokeAccess::MapMeta.define_singleton_method(:outdoor?, real)
  end
end
