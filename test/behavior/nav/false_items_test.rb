# The items on the ground that are a wild Pokemon (core/nav/false_items.rb): on a map with one, what is drawn like it is an
# object without the puzzle assist; with it, the real ones say their item and the false one its Pokemon.
class FalseItemsTest < PokeAccessTest
  Loc = PokeAccess::Locator
  REAL = "Kernel.pbItemBall(:POTION)"
  FALSE_ONE = "pbWildBattle(PBSpecies::VOLTORB,25)"

  def setup
    super
    @key = Loc.method(:wild_call_species)
    Loc.define_singleton_method(:wild_call_species) { |s| s =~ /VOLTORB/ ? "Voltorb" : nil }
  end

  def teardown
    Loc.define_singleton_method(:wild_call_species, @key)
    super
  end

  test "beside a false one drawn alike, every item is an object; with the assist each says what it is" do
    place(1, "ballsheet", REAL)
    place(2, "ballsheet", FALSE_ONE, "Snivy")
    place(3, "bagsheet", REAL)
    object = t(:loc_object)
    assert_equal [object, object, item], names(1, 2, 3)
    assist
    assert_equal [item, t(:loc_false_item, :look => object, :name => "Voltorb"), item], names(1, 2, 3)
  end

  test "a false one is filed with the objects, as the real ones" do
    place(1, "ballsheet", REAL)
    place(2, "ballsheet", FALSE_ONE, "Snivy")
    assert_equal [:objects, :objects], [1, 2].map { |id| Loc.event_category($game_map.events[id]) }
  end

  test "once the false one is gone the items say their name again" do
    place(1, "ballsheet", REAL)
    place(2, "ballsheet", FALSE_ONE)
    assert_equal [t(:loc_object)], names(1)
    $game_map.events.delete(2)
    assert_equal [item], names(1)
  end

  test "a false ball on a sheet of its own puts in doubt every sheet that draws a ball" do
    place(1, "Object_Item_Ball", REAL)
    place(2, "Object_BallMimic", FALSE_ONE)
    place(3, "003-Brillo Objeto", REAL)
    object = t(:loc_object)
    assert_equal [object, object, item], names(1, 2, 3)
    assist
    assert_equal [item, t(:loc_false_item, :look => object, :name => "Voltorb"), item], names(1, 2, 3)
  end

  test "a rock to smash that hides one, or a bin whose own next page hands an item over, is no false item" do
    place(1, "Object ball", FALSE_ONE, "RockSmash")
    place(2, "Garbage", FALSE_ONE)
    $game_map.events[2].instance_variable_get(:@event).pages.push(TestPage.new(:trigger => 0, :sprite => "Garbage", :list => [TestCmd.new(355, [REAL])]))
    World.next_frame
    assert_equal [], Loc.false_looks
    assert_equal t(:loc_rock_smash), names(1)[0]
  end

  test "what is said once the fight is over, or on touching one dressed as the items, gives no false item away" do
    place(1, "ballsheet", REAL)
    place(2, "ballsheet", FALSE_ONE, "Item", [], [TestCmd.new(101, ["The machines restarted!"])])
    assert_equal [t(:loc_object)] * 2, names(1, 2)
    place(2, "ballsheet", FALSE_ONE, "Item", [TestCmd.new(101, ["It was a Pokemon!"])])
    PokeAccess::Caches.reset_all
    assert_equal [t(:loc_object)] * 2, names(1, 2)
    assist
    assert_equal t(:loc_false_item, :look => t(:loc_object), :name => "Voltorb"), names(2)[0]
  end

  test "a ball that asks before the fight, as a starter's does, is no false item" do
    place(1, "ballsheet", REAL)
    place(2, "ballsheet", FALSE_ONE, "EV002", [TestCmd.new(101, ["Fennekin?"]), TestCmd.new(102, [%w[Yes No], 2])])
    assert_equal item, names(1)[0]
    assert_nil Loc.false_item($game_map.events[2])
  end

  test "someone who speaks and then fights a wild Pokemon is no false item" do
    place(1, "ballsheet", REAL)
    place(2, "hiker", FALSE_ONE, "Hiker", [TestCmd.new(101, ["Look out!"])])
    assert_equal item, names(1)[0]
    assert_nil Loc.false_item($game_map.events[2])
  end

  test "a chest that hides one is a chest without the assist, and with it what it is" do
    place(1, "Cofre2", FALSE_ONE, "Cofre")
    before = names(1)[0]
    refute_equal t(:loc_object), before
    refute_includes before, "Voltorb"
    assist
    assert_equal [t(:loc_false_item, :look => t(:loc_chest), :name => "Voltorb")], names(1)
  end

  test "a Pokemon drawn as itself is no false item, though its event hands one over later" do
    place(1, "ballsheet", REAL)
    place(2, "CRESSELIA", FALSE_ONE)
    place(3, "CRESSELIA", REAL)
    World.next_frame
    drawn = Loc.method(:drawn_species)
    Loc.define_singleton_method(:drawn_species) { |g| g == "CRESSELIA" ? "Cresselia" : nil }
    PokeAccess::Caches.reset_all
    assert_equal [], Loc.false_looks
  ensure
    Loc.define_singleton_method(:drawn_species, drawn)
  end

  test "a Pokemon on a sheet of its own and a chest are no false items" do
    place(1, "ballsheet", REAL)
    place(2, "voltorbsheet", FALSE_ONE)
    place(4, "chest2", REAL)
    place(5, "chest2", FALSE_ONE)
    World.next_frame
    assert_equal [], Loc.false_looks
    assert_equal [item], names(1)
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  def item; t(:loc_object_named, :name => PokeAccess::Data.item_id(:POTION)[1]); end

  # An event drawn with a sheet whose page runs a script, between some commands if given.
  def place(id, sheet, script, name = "EV%03d" % id, before = [], after = [])
    list = before + [TestCmd.new(355, [script])] + after + [TestCmd.new(0, [])]
    page = TestPage.new(:trigger => 0, :sprite => sheet, :list => list)
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => id, :y => 3, :name => name, :pages => [page], :active_page => page)
  end

  def names(*ids)
    World.next_frame
    ids.map { |id| Loc.target_name($game_map.events[id]) }
  end

  def assist
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
  end
end
