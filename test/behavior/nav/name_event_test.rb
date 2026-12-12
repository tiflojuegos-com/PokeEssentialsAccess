# Events a profile names by place or sheet with no block of its own (Locator.name_event, the name_event of the profile
# DSL): guarded by sheet, editor name and condition, filed under a category, and giving way to the next rule when it
# names nothing.
class NameEventTest < PokeAccessTest
  Loc = PokeAccess::Locator

  def setup
    super
    $game_map.map_id = 1
  end

  def teardown
    World.clear_events
    super
  end

  test "an event named by its map and id keeps the name only while it wears its sheet and editor name" do
    keeping_locator_rules do
      Loc.name_event(:loc_person, :map => 1, :event => [3, 4], :sprite => "BWLass", :editor => "poiton girl")
      said = [[3, "BWLass", "poiton girl"], [4, "BWLass", "poiton girl"], [3, "", "poiton girl"],
              [3, "BWLass", "Another person"], [5, "BWLass", "poiton girl"]].map do |id, sheet, name|
        Loc.ruled_name(World.event(:id => id, :sprite => sheet, :name => name))
      end
      assert_equal [t(:loc_person), t(:loc_person), nil, nil, nil], said
    end
  end

  test "an event's own map wins over the map shown, and a range of ids names each" do
    keeping_locator_rules do
      Loc.name_event(:loc_person, :map => 9, :event => 1..3)
      neighbour = World.event(:id => 2)
      neighbour.instance_variable_set(:@map_id, 9)
      assert_equal [t(:loc_person), nil], [Loc.ruled_name(neighbour), Loc.ruled_name(World.event(:id => 2))]
    end
  end

  test "a condition holds with or without the event, and the next entry of the same place answers when it fails" do
    keeping_locator_rules do
      $game_switches[265] = false
      Loc.name_event(:loc_exit, :map => 1, :event => 2, :when => lambda { $game_switches[265] })
      Loc.name_event(:loc_person, :map => 1, :event => 2)
      Loc.name_event(:loc_pc, :map => 1, :event => 7, :when => lambda { |ev| ev.x == 4 })
      Loc.name_event(:loc_sign, :map => 1, :event => 8, :when => lambda { |_ev| raise "broken" })
      Loc.name_event(:loc_person, :map => 1, :event => 8)
      table = World.event(:id => 2)
      before = Loc.ruled_name(table)
      $game_switches[265] = true
      said = [before, Loc.ruled_name(table), Loc.ruled_name(World.event(:id => 7, :x => 4)),
              Loc.ruled_name(World.event(:id => 7, :x => 5)), Loc.ruled_name(World.event(:id => 8))]
      assert_equal [t(:loc_person), t(:loc_exit), t(:loc_pc), nil, t(:loc_person)], said
    end
  ensure
    $game_switches[265] = false
  end

  test "a sheet named anywhere files its events under a category, a place's own name winning over it" do
    keeping_locator_rules do
      Loc.name_event(:loc_pc, :sprite => "testRock", :category => :objects)
      Loc.name_event(:loc_person, :map => 1, :event => 6)
      rock = World.event(:id => 5, :sprite => "testRock")
      placed = World.event(:id => 6, :sprite => "testRock")
      assert_equal [t(:loc_pc), :objects], [Loc.ruled_name(rock), Loc.ruled_category(rock)]
      assert_equal [t(:loc_person), :objects], [Loc.ruled_name(placed), Loc.ruled_category(placed)],
                   "a place with no category of its own leaves the sheet's"
    end
  end

  test "a label given by a lambda is handed the event, and naming nothing leaves the event to the profile's rules" do
    keeping_locator_rules do
      Loc.register_rule(:name) { |ev| "regla #{ev.id}" }
      Loc.name_event(lambda { |ev| ev.x == 4 ? "Maria" : nil }, :map => 1, :event => 3)
      assert_equal ["Maria", "regla 3"], [Loc.ruled_name(World.event(:id => 3, :x => 4)),
                                          Loc.ruled_name(World.event(:id => 3, :x => 5))]
    end
  end

  test "an entry with neither a place nor a sheet names nothing, not every event without a graphic" do
    keeping_locator_rules do
      Loc.name_event(:loc_pc, :event => 3)
      Loc.name_event(:loc_pc, :map => 1)
      assert_nil Loc.ruled_name(World.event(:id => 3, :sprite => ""))
    end
  end

  test "the rules a test loads are put back after it" do
    before = Loc.instance_variable_get(:@named)[:places].length
    keeping_locator_rules { Loc.name_event(:loc_person, :map => 1, :event => 99) }
    assert_equal before, Loc.instance_variable_get(:@named)[:places].length
    assert_nil Loc.ruled_name(World.event(:id => 99))
  end

  private

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end
end
