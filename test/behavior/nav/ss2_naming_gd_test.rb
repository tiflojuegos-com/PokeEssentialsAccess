# Soulstones 2's names (games/soulstones2/naming.rb): the way out of the penthouse, the editor's notes and spoilers, the
# split trainer titles, the raid dens, the bubbles over quest givers and the scenery on sheets of its own.
naming = File.join(Harness::ROOT, "games", "soulstones2", "naming.rb")
eval(Harness.source(naming), TOPLEVEL_BINDING, naming)

class Ss2NamingGdTest < PokeAccessTest
  Loc = PokeAccess::Locator
  # The script the penthouse's exit and the game's naps share: the map comes from a variable.
  LEAVE = "$game_temp.player_new_map_id = pbGet(993)".freeze

  test "the penthouse's way out is a door, among the exits" do
    ev = tile("Leave B9K Penthouse")
    assert_equal [true, true], [Loc.transfer_event?(ev), Loc.in_category?(ev, :exits)]
  end

  test "a nap with the same script stays what it was" do
    ev = tile("Size(2,3)")
    assert_equal [false, false], [Loc.transfer_event?(ev), Loc.in_category?(ev, :exits)]
  end

  test "any other door is still one" do
    ev = World.touch(:id => 92, :x => 7, :y => 8, :name => "Entrada", :trigger => 1,
                     :list => [TestCmd.new(355, ["pbTransferPlayer(5,1,1)"])])
    assert_equal true, Loc.transfer_event?(ev)
  end

  test "an ambush goes by what it looks like" do
    said = ["Hiding Spider", "Overqwil Plant", "Fire - Torch Fragment", "Lake Trash Trap", "Final Portal", "Street Light - Volcarona",
            "Street Light - No Pokemon"].map do |name|
      Loc.own_name(named(name, ""))
    end
    assert_equal ["Urn", "Plant", "Fire", "Lake Trash", "Final Portal", "Street Light", "Street Light"], said
  end

  test "a species alone on an unseen event is the thing it hides in, on its map only" do
    klang = named("Klang Size(4,2)", "")
    $game_map.map_id = 447
    here = Loc.target_name(klang)
    $game_map.map_id = 448
    assert_equal [PokeAccess::I18n.t(:ss2_name_shipment), "Klang"], [here, PokeAccess::SS2Naming.own_name("Klang", klang)]
  end

  test "a character's copies and scene notes go by the character" do
    said = [["Cara 2", "Cara"], ["Heal and Story", "Cara"], ["Caitlin Post-Slums", "Caitlin"]].map do |name, who|
      Loc.own_name(named(name, "trainer_TIMEWARDEN_#{who}"))
    end
    assert_equal %w[Cara Cara Caitlin], said
  end

  test "a note that names nobody leaves someone to their sheet" do
    said = ["OC Dialogue 5", "Possibly Victoria NPC 2", "Choice Trade", "Karma Item NPC"].map do |name|
      Loc.own_name(named(name, "trainer_WAITRESS"))
    end
    assert_equal ["", "", "", ""], said
  end

  test "someone nobody names goes by what their sheet of townsfolk draws, and stays a person where it leaves it in doubt" do
    said = ["NPC 01", "NPC 10", "NPC 102", "NPC 118", "NPC 19_1", "NPC 112"].map { |sheet| Loc.target_name(named("NPC", sheet)) }
    assert_equal [:loc_look_guard, :loc_look_old_man, :loc_look_man, :loc_look_woman, :loc_look_woman, :loc_person].map { |k| PokeAccess::I18n.t(k) }, said
  end

  test "a creature loses its ambience note and its copy number, an unnamed one keeps its placeholder" do
    said = answering(:sprite_species_named, lambda { |g| g == "PIKACHU" ? "Pikachu" : nil }) do
      [["Pikachu Ambience", "PIKACHU"], ["Pikachu 3", "PIKACHU"], ["Barricade", "PIKACHU"], ["Trapped Pokemon", "PIKACHU"],
       ["Bat Ambience", "Bat Ambience 1"], ["EV001", "PIKACHU"]].map { |name, sheet| Loc.own_name(named(name, sheet)) }
    end
    assert_equal ["Pikachu", "Pikachu", "Pikachu", "Trapped Pikachu", "Bat", "EV001"], said
  end

  test "a title split between the class and the name is said whole" do
    fight = [TestCmd.new(111, [12, 'TrainerBattle.start(:POKEGANG_FISH, "Pokemon")'])]
    ev = World.touch(:id => 93, :name => "Trainer(3)", :sprite => "LUMINEON_2", :trigger => 2, :list => fight)
    said = answering(:trainer_class_name, lambda { |key| "School of Water" }) { Loc.battle_class(ev) }
    assert_equal "School of Water Pokemon", said
  end

  test "a bubble is no target of its own: it is said after who stands under it" do
    giver = named("Greta", "NPC 05", 6, 9)
    bubble = named("Quest Icon", "Quest Giver", 6, 8)
    marks = [2, 4, 6].map { |dir| bubble.direction = dir; Loc.name_marks(giver) }
    words = [:ss2_quest_new, :ss2_quest_ready, :ss2_quest_going].map { |key| [PokeAccess::I18n.t(key)] }
    assert_equal words.push(true), marks.push(Loc.hidden?(bubble))
  end

  test "whoever has nothing over them has no mark" do
    assert_equal [], Loc.name_marks(named("Greta", "NPC 05", 6, 9))
  end

  test "rocks, lights and webs are objects, and so is a statue on a Pokemon's sheet" do
    kinds = [["Mining Rock", "rock"], ["Mining Rock", "rockE2"], ["Light", "Light"], ["Size(5,4)", "Spider Web_4"],
             ["Throh Statue", "THROH_1"], ["Throh", "THROH_1"]].map { |name, sheet| Loc.event_category(named(name, sheet)) }
    assert_equal [:objects, :objects, :objects, :objects, :objects, :people], kinds
  end

  # The game's own table of dens, down to what names one.
  DenType = Struct.new(:real_name, :den_name) do
    def event_name; "#{real_name}RaidDen"; end
  end

  test "a raid den goes by its type's name, and an empty one says so" do
    kinds = Module.new
    kinds.const_set(:DATA, { :Online => DenType.new("Online", "Unnamed"), :Basic => DenType.new("Basic", "Raid Den") })
    den = named("BasicRaidDen", "Object den (Basic)")
    said = with_const(GameData, :RaidType, kinds) do
      [2, 4, 6, 8].map { |dir| den.direction = dir; Loc.target_name(den) }
    end
    assert_equal ["Raid Den, #{PokeAccess::I18n.t(:ss2_den_empty)}", "Raid Den", "Raid Den", "Raid Den"], said
    assert_equal :objects, Loc.event_category(den)
  end

  private

  # Runs the block with a module's constant set to a value, the one it had, or none, put back after.
  def with_const(mod, name, value)
    had = mod.const_defined?(name, false)
    was = mod.const_get(name) if had
    mod.send(:remove_const, name) if had
    mod.const_set(name, value)
    yield
  ensure
    mod.send(:remove_const, name)
    mod.const_set(name, was) if had
  end

  # Runs the block with one of the locator's answers given by a proc, its own put back after.
  def answering(name, answer)
    was = Loc.method(name)
    Loc.define_singleton_method(name) { |*args| answer.call(*args) }
    yield
  ensure
    Loc.define_singleton_method(name, was)
  end

  # An event with a sheet, under a name, that says something.
  def named(name, sheet, x = 4, y = 4)
    @last = (@last || 100) + 1
    World.touch(:id => @last, :x => x, :y => y, :name => name, :sprite => sheet, :trigger => 0,
                :list => [TestCmd.new(101, ["..."])])
  end

  # A sprite-less touch tile running the shared script, under a name.
  def tile(name)
    World.touch(:id => 91, :x => 6, :y => 8, :name => name, :trigger => 1, :list => [TestCmd.new(355, [LEAVE])])
  end
end
