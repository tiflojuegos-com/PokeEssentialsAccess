# Pokemon Nightmare's gym puzzles (games/nightmare/puzzles/): Vendum's poison terminals, Chartus's disguised leader,
# Merco's holes, Nivium's ice, Volaris's quiz and Ferrum's doors, on the shipped profile over events shaped like the
# game's. Without the puzzle assist the player hears what the screen shows; the answers come with it. Gamedata pass.
class NightmarePuzzlesGdTest < PokeAccessTest
  TileGraphic = Struct.new(:character_name, :pattern, :tile_id)
  MAPS = [11, 32, 39, 40, 42, 51, 56, 57, 58, 63, 64, 68, 71, 81, 103, 107, 108, 113, 119, 132]
  SWITCHES = [6, 7, 10, 11, 71, 72, 73, 74, 75, 76, 77, 78, 87, 117, 121, 138, 183, 184]

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "Vendum's terminals go by their poison's colour, the monitors and the off terminals by what they are" do
    on_vendum
    assert_equal [[6, 33, t(:nmr_pz_vendum_purple)], [6, 39, t(:nmr_pz_vendum_terminal)], [13, 33, t(:nmr_pz_vendum_monitor)],
                  [22, 33, t(:nmr_pz_vendum_orange)], [22, 39, t(:nmr_pz_vendum_pink)], [40, 17, t(:nmr_pz_vendum_teal)],
                  [40, 23, t(:nmr_pz_vendum_maroon)], [49, 17, t(:nmr_pz_vendum_monitor)], [56, 17, t(:nmr_pz_vendum_terminal)],
                  [56, 23, t(:nmr_pz_vendum_gold)]], listed
  end

  test "Vendum's terminals say with the assist alone whether their poison goes in the mix" do
    on_vendum
    { 14 => "No", 18 => "Yes", 19 => "Yes", 24 => "No", 25 => "Yes", 26 => "Yes" }.each do |id, word|
      PokeAccess::Config.puzzle_assist = false
      assert_nil asked(id), "event #{id} unassisted"
      PokeAccess::Config.puzzle_assist = true
      assert_equal t(:puzzle_answer, :a => word), asked(id), "event #{id}"
    end
  end

  test "Vendum's hint follows the room left to mix, with the assist alone, and stops once both doors are open" do
    on_vendum
    frame
    refute_includes info_key.to_s, t(:nmr_pz_vendum_first_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:nmr_pz_vendum_first_hint)
    $game_switches[74] = true
    assert_includes info_key, t(:nmr_pz_vendum_second_hint)
    $game_switches[78] = true
    refute_includes info_key.to_s, t(:nmr_pz_vendum_second_hint)
  end

  test "a poison too many in Vendum's mix is told to be emptied at the monitor before the room's hint, in each room" do
    on_vendum
    PokeAccess::Config.puzzle_assist = true
    [[71, :nmr_pz_vendum_first_hint], [75, :nmr_pz_vendum_second_hint]].each do |poison, hint|
      $game_switches[poison] = true
      assert_includes info_key, t(:nmr_pz_vendum_spoilt_hint)
      $game_switches[poison] = false
      assert_includes info_key, t(hint)
      $game_switches[74] = true
    end
    PokeAccess::Config.puzzle_assist = false
    $game_switches[75] = true
    refute_includes info_key.to_s, t(:nmr_pz_vendum_spoilt_hint)
  end

  test "Chartus's gentlemen go by one name, the editor's Justus told apart with the assist alone" do
    on_map(39)
    { 5 => [19, 19], 6 => [16, 17], 9 => [17, 13], 12 => [22, 10] }.each { |id, (x, y)| gentleman(id, x, y, "FakeTrainer") }
    justus = gentleman(13, 17, 9, "Justus")
    names = @events.values.map { |ev| PokeAccess::Locator.target_name(ev) }
    assert_equal [t(:nmr_pz_chartus_gentleman)], names.uniq
    assert_empty listed, "they stay people"
    refute_includes info_key.to_s, t(:nmr_pz_chartus_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:nmr_pz_chartus_justus), PokeAccess::Locator.target_name(justus)
    assert_equal t(:nmr_pz_chartus_gentleman), PokeAccess::Locator.target_name(@events[12])
    assert_includes info_key, t(:nmr_pz_chartus_hint)
    $game_switches[87] = true
    refute_includes info_key.to_s, t(:nmr_pz_chartus_hint)
  end

  test "Merco's holes stay out of the lists and say why the player is back at the start" do
    on_map(42)
    holes = [[21, 30], [22, 28], [24, 23], [26, 31]].each_with_index.map { |(x, y), i| hole(8 + i, x, y) }
    assert holes.all? { |ev| PokeAccess::Locator.hidden?(ev) }
    assert_includes frame.map(&:first), t(:nmr_pz_merco_rule)
    fire(holes[0])
    assert_equal t(:nmr_pz_merco_back), PokeAccess::Puzzles.sent_back_line([21, 30, 42], [22, 33, 42])
    refute_includes info_key.to_s, t(:nmr_pz_merco_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:nmr_pz_merco_hint)
    $game_switches[6] = true
    refute_includes info_key.to_s, t(:nmr_pz_merco_hint)
  end

  test "Merco's holes are plain ground to the walks without the assist, and a way back to the start with it" do
    on_map(42)
    hole(8, 21, 30)
    walked = [false, true].map do |assist|
      PokeAccess::Config.set(:puzzle_assist, assist)
      World.next_frame
      PokeAccess::Routes::Effects.touch_at(21, 30, 8, true)
    end
    assert_equal [nil, [:warp, 22, 33]], walked
  end

  test "Nivium tells its ice on arriving and the slides of the floor ahead with the assist alone, until the badge" do
    on_map(63)
    assert_includes frame.map(&:first), t(:nmr_pz_ice_rule)
    assert PokeAccess::Puzzles.usual_too?, "unassisted, the info key tells where the ice leads after the rule"
    PokeAccess::Config.puzzle_assist = true
    { [11, 35] => :low, [5, 23] => :low, [1, 19] => :low,
      [10, 19] => :high, [18, 13] => :high, [11, 9] => :high }.each do |at, floor|
      $game_player.x, $game_player.y = at
      told = [:low, :high].select { |f| info_key.include?(t(:"nmr_pz_nivium_#{f}_hint")) }
      assert_equal [floor], told, "from #{at.inspect}"
    end
    $game_switches[7] = true
    refute PokeAccess::Puzzles.active?
  end

  test "the ice floors out of the gym tell their rule on the first arrival, and on the info key before the rest" do
    [51, 56, 57, 58, 119].each do |map|
      on_map(map)
      assert_includes frame.map(&:first), t(:nmr_pz_ice_rule), "map #{map}"
      assert_equal t(:nmr_pz_ice_rule), PokeAccess::Puzzles.info_line, "map #{map}"
      assert PokeAccess::Puzzles.usual_too?, "map #{map}"
    end
  end

  test "Volaris's quiz machines say with the assist alone the answer that brings no trainer" do
    on_map(107)
    { 3 => [183, true], 4 => [183, true], 16 => [184, false], 23 => [184, false], 12 => [185, true], 15 => [186, true] }.each do |id, (wrong, yes)|
      quiz(id, wrong, yes)
      PokeAccess::Config.puzzle_assist = false
      assert_nil asked(id, 2), "event #{id} unassisted"
      PokeAccess::Config.puzzle_assist = true
      assert_equal t(:puzzle_answer, :a => yes ? "Yes" : "No"), asked(id, 2), "event #{id}"
    end
  end

  test "Ferrum's doors go by one name, the right ones told apart with the assist alone" do
    on_ferrum
    doors = (1..6).map { |id| @events[id] }
    assert_equal [t(:nmr_pz_ferrum_door)], doors.map { |ev| PokeAccess::Locator.target_name(ev) }.uniq
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:nmr_pz_ferrum_door), t(:nmr_pz_ferrum_door), t(:nmr_pz_ferrum_door_on), t(:nmr_pz_ferrum_door),
                  t(:nmr_pz_ferrum_door_on), t(:nmr_pz_ferrum_door)], doors.map { |ev| PokeAccess::Locator.target_name(ev) }
    assert_includes info_key, t(:nmr_pz_ferrum_hint)
  end

  test "Ferrum lists the room the player stands in alone, every room with the assist" do
    on_ferrum
    marcus = @events[72]
    assert PokeAccess::Locator.hidden?(marcus), "from the first hall"
    assert PokeAccess::Locator.hidden?(@events[4]), "the second hall's door"
    refute PokeAccess::Locator.hidden?(@events[1])
    PokeAccess::Config.puzzle_assist = true
    refute PokeAccess::Locator.hidden?(marcus)
    PokeAccess::Config.puzzle_assist = false
    $game_player.x, $game_player.y = 64, 27
    refute PokeAccess::Locator.hidden?(marcus), "in his room"
    assert PokeAccess::Locator.hidden?(@events[1])
  end

  test "Victoria names its floor switches and rocks, tells its rule and counts the rocks cleared" do
    on_victoria
    assert_equal [[6, 30, t(:nmr_pz_victoria_switch)], [18, 20, t(:nmr_pz_victoria_switch)], [19, 33, t(:nmr_pz_victoria_switch)],
                  [36, 21, t(:nmr_pz_victoria_switch)]], listed.select { |_x, _y, name| name == t(:nmr_pz_victoria_switch) }
    assert_equal t(:nmr_pz_victoria_rock), PokeAccess::Locator.target_name(@events[26])
    assert_includes frame.map(&:first), t(:nmr_pz_victoria_rule)
    $game_self_switches[[103, 26, "A"]] = true
    gone = t(:puzzle_progress, :label => t(:nmr_pz_victoria_rocks), :n => 1, :of => 4)
    assert_includes frame.map(&:first), gone
    assert_includes info_key, gone
    assert_includes info_key, t(:nmr_pz_victoria_rule)
  end

  test "Victoria's assist names the next switch and its rock as each rock goes, until Octavius is beaten" do
    on_victoria
    frame
    refute_includes info_key.to_s, t(:nmr_pz_victoria_first_hint)
    PokeAccess::Config.puzzle_assist = true
    [26, 12, 30, 32].zip([:nmr_pz_victoria_first_hint, :nmr_pz_victoria_second_hint, :nmr_pz_victoria_third_hint,
                          :nmr_pz_victoria_fourth_hint]).each do |rock, hint|
      assert_includes info_key, t(hint)
      $game_self_switches[[103, rock, "A"]] = true
    end
    assert_includes info_key, t(:nmr_pz_victoria_last_hint)
    $game_switches[11] = true
    refute_includes info_key.to_s, t(:nmr_pz_victoria_last_hint)
  end

  test "a Magearna part stays out of the lists save with the assist, and is counted as it is picked up" do
    on_map(64)
    part = put(21, 8, 1, :name => "Item", :pages => [TestPage.new(:list => [TestCmd.new(111, [12, "pbItemBall(:MACHINEPART)"], 0),
                                                                            TestCmd.new(122, [99, 99, 1, 0, 1], 1),
                                                                            TestCmd.new(123, ["A", 0], 1), TestCmd.new(0, [], 1),
                                                                            TestCmd.new(412, [], 0), TestCmd.new(0, [], 0)])])
    assert PokeAccess::Locator.hidden?(part)
    refute_includes listed.map(&:last), part_name
    PokeAccess::Config.puzzle_assist = true
    refute PokeAccess::Locator.hidden?(part)
    assert_equal [[8, 1, part_name]], listed
    refute PokeAccess::Puzzles.active?, "the info key stays the map's"
    frame
    $game_variables[99] = 1
    $game_self_switches[[64, 21, "A"]] = true
    assert_includes frame.map(&:first), t(:puzzle_progress, :label => t(:nmr_pz_parts), :n => 1, :of => 5)
    assert_empty listed
    refute PokeAccess::Puzzles.active?, "a part found leaves the info key to the map"
  end

  test "Theodore's flat names with the assist alone the maps of the parts still missing" do
    on_map(113)
    $game_variables[99] = 1
    $game_self_switches[[68, 10, "A"]] = true
    missing = t(:nmr_pz_parts_hint, :maps => [32, 64, 71, 81].map { |map| PokeAccess::Locator.map_name(map) }.join(", "))
    refute_includes info_key.to_s, missing
    refute PokeAccess::Puzzles.active?, "the count alone leaves the info key to the map"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, missing
    $game_self_switches[[32, 23, "A"]] = true
    refute_includes info_key, missing
    assert_includes info_key, t(:nmr_pz_parts_hint, :maps => [64, 71, 81].map { |map| PokeAccess::Locator.map_name(map) }.join(", "))
    { 64 => 21, 71 => 17, 81 => 22 }.each { |map, id| $game_self_switches[[map, id, "A"]] = true }
    assert_nil PokeAccess::NightmareParts.missing_hint
  end

  test "a tree with a Pineco, drawn like the rest, is told with the assist alone, until its Pineco is gone" do
    on_map(11)
    put(12, 35, 17, :name => "Pineco Event")
    put(13, 12, 29, :name => "Pineco Event")
    assert_equal [], listed
    assert PokeAccess::Locator.hidden?($game_map.events[12]), "out of every list"
    PokeAccess::Config.puzzle_assist = true
    tree = t(:nmr_pz_pineco_tree)
    assert_equal [[12, 29, tree], [35, 17, tree]], listed
    $game_self_switches[[11, 12, "A"]] = true
    assert_equal [[12, 29, tree]], listed
  end

  test "a row of lasers in the base is one laser on the list, and none once the console takes it away" do
    on_map(132)
    [3, 5, 6, 21, 17, 7, 4].each_with_index do |id, i|
      put(id, 32 + i, 19, :name => ".noshadow", :sprite => "Lazer-1", :list => [TestCmd.new(0, [])])
    end
    assert_equal [t(:nmr_pz_laser)], PokeAccess::Puzzles.category_targets.map { |tg| PokeAccess::Locator.target_name(tg) }
    $game_switches[138] = true
    @events.each_value do |ev|
      ev.character_name = ""
      ev.instance_variable_set(:@page, TestPage.new(:through => true))
    end
    mechanics.forget
    assert_equal [], listed
  end

  test "Volaris's gates, drawn by the map's tiles, are said as what stops a route" do
    on_map(107)
    drawn = TestPage.new(:list => [TestCmd.new(0, [])])
    drawn.graphic = TileGraphic.new("", 0, 876)
    gate = put(5, 26, 6, :name => "Gate", :tile_id => 876, :pages => [drawn])
    assert_equal t(:nmr_pz_volaris_gate), PokeAccess::Locator.target_name(gate)
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The game's own name for a Magearna part.
  def part_name; PokeAccess::Data.item_name(:MACHINEPART); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("nightmare")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on map, with the profile's puzzles declared and no flag of theirs on.
  def on_map(map)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    SWITCHES.each { |i| $game_switches[i] = false }
    World.clear_events
    $game_self_switches = {}
    $game_map.map_id = map
    @events = {}
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Vendum's gym with its terminals and monitors where the map puts them, as their first pages are.
  def on_vendum
    on_map(40)
    { 14 => [6, 33, "Purple", 71], 18 => [22, 33, "Orange", 72], 19 => [22, 39, "Pink", 73],
      24 => [40, 17, "Teal", 75], 25 => [40, 23, "Maroon", 76], 26 => [56, 23, "Gold", 77] }.each do |id, (x, y, colour, sw)|
      terminal(id, x, y, colour, sw)
    end
    [[13, 6, 39], [23, 56, 17]].each { |id, x, y| put(id, x, y, :list => [TestCmd.new(101, ["Inactive terminal."]), TestCmd.new(0, [])]) }
    [[16, 13, 33, 74], [22, 49, 17, 78]].each do |id, x, y, sw|
      put(id, x, y, :list => menu("Calculate the solution?", [TestCmd.new(121, [sw, sw, 0], 2)], []))
    end
  end

  # Ferrum's gym from its first hall: the six doors, the trainers' and Marcus's rooms with their way back, and the cave's.
  def on_ferrum
    on_map(108)
    { 1 => [10, 53, 9, 26], 2 => [15, 53, 31, 26], 3 => [20, 53, 49, 74], 4 => [44, 53, 101, 26], 5 => [49, 53, 64, 27],
      6 => [54, 53, 123, 26], 13 => [9, 27, 10, 54], 15 => [64, 28, 49, 54], 61 => [49, 75, 20, 54] }.each do |id, (x, y, tx, ty)|
      put(id, x, y, :trigger => 1, :list => [TestCmd.new(201, [0, 108, tx, ty, 8, 0]), TestCmd.new(0, [])])
    end
    put(7, 9, 22, :sprite => "trainer_ENGINEER")
    put(72, 64, 12, :sprite => "trainer_LEADER_Marcus")
    $game_player.x, $game_player.y = 15, 60
  end

  # Victoria's gym with its four floor switches, as their pages are, and the rocks they clear, drawn with a tile.
  def on_victoria
    on_map(103)
    { 10 => [6, 30, 26], 27 => [19, 33, 12], 29 => [36, 21, 30], 33 => [18, 20, 32] }.each do |id, (x, y, rock)|
      pressed = [TestCmd.new(355, ["pbSetSelfSwitch(#{rock}, \"A\", true)"]), TestCmd.new(123, ["A", 0]), TestCmd.new(0, [])]
      put(id, x, y, :pages => [TestPage.new(:trigger => 1, :list => pressed),
                               TestPage.new(:through => true, :condition => { :self_switch_valid => true, :self_switch_ch => "A" })])
    end
    { 26 => [6, 32], 12 => [23, 32], 30 => [30, 23], 32 => [15, 23] }.each do |id, (x, y)|
      drawn = TestPage.new(:list => [TestCmd.new(0, [])])
      drawn.graphic = TileGraphic.new("", 0, 450)
      gone = TestPage.new(:through => true, :condition => { :self_switch_valid => true, :self_switch_ch => "A" })
      put(id, x, y, :tile_id => 450, :pages => [drawn, gone])
    end
  end

  # An event on the map: the pages given, else one with the trigger, sprite and commands of opts.
  def put(id, x, y, opts = {})
    pages = opts.fetch(:pages) do
      [TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                    :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))]
    end
    ev = TestGameEvent.new(:id => id, :name => opts.fetch(:name, "EV%03d" % id), :x => x, :y => y,
                           :tile_id => opts.fetch(:tile_id, 0), :pages => pages)
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A Show Text with a yes or no menu after it, each option running its commands, nested one level deeper than the menu.
  def menu(text, yes, no, indent = 0)
    [TestCmd.new(101, [text], indent), TestCmd.new(102, [%w[Yes No], 2], indent), TestCmd.new(402, [0, "Yes"], indent)] +
      yes + [TestCmd.new(0, [], indent + 1), TestCmd.new(402, [1, "No"], indent)] + no +
      [TestCmd.new(0, [], indent + 1), TestCmd.new(404, [], indent), TestCmd.new(0, [], 0)]
  end

  # One of Vendum's terminals: it asks whether to add its poison and, on yes, turns its switch on.
  def terminal(id, x, y, colour, sw)
    yes = [TestCmd.new(101, ["\\PN added #{colour} Poison to the concoction."], 1), TestCmd.new(121, [sw, sw, 0], 1)]
    put(id, x, y, :list => menu("Add #{colour} Poison?", yes, []))
  end

  # One of Chartus's gentlemen, by the editor's name.
  def gentleman(id, x, y, name)
    put(id, x, y, :name => name, :sprite => "trainer_GENTLEMAN", :list => [TestCmd.new(101, ["Am I Justus?"]), TestCmd.new(0, [])])
  end

  # One of Merco's holes: a touch event with no graphic that throws the player back to the start.
  def hole(id, x, y)
    put(id, x, y, :name => "Hole", :trigger => 1, :list => [TestCmd.new(201, [0, 42, 22, 33, 8, 0]), TestCmd.new(0, [])])
  end

  # One of Volaris's quiz machines, answering faced from below: the wrong answer turns its switch on and starts a battle.
  def quiz(id, wrong, yes_right)
    right = [TestCmd.new(101, ["You're absolutely correct!"], 2), TestCmd.new(121, [117, 117, 0], 2)]
    bad = [TestCmd.new(101, ["Wrong!"], 2), TestCmd.new(121, [wrong, wrong, 0], 2),
           TestCmd.new(355, ["TrainerBattle.start(:BIRDKEEPER, \"Phoenix\")"], 2)]
    list = [TestCmd.new(111, [6, -1, 8], 0), TestCmd.new(101, ["Pokémon Quiz!"], 1)] +
           menu("Here comes the question!", yes_right ? right : bad, yes_right ? bad : right, 1)[0..-2] +
           [TestCmd.new(0, [], 1), TestCmd.new(412, [], 0), TestCmd.new(0, [], 0)]
    put(id, 5, 5, :list => list)
  end

  # What the assist says as the event's message at index i of its page opens, or nil.
  def asked(id, i = 0)
    PokeAccess::Puzzles::Answers.forget
    interpreter = Object.new
    { :@list => PokeAccess.ivar(@events[id], :@list), :@index => i, :@event_id => id }.each do |k, v|
      interpreter.instance_variable_set(k, v)
    end
    PokeAccess::Puzzles::Answers.before_text(interpreter)
    PokeAccess.take_tail
  end

  # What the player's use of an event does, as the interpreter's setup tells it.
  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  # What the puzzles say on the next map frame.
  def frame
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.log.dup
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end
end
