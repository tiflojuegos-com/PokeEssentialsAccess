# The Grandeur Club's Mayhem Challenge in Fire Ash (games/fireash/puzzles/mayhem.rb), on the shipped profile over events
# shaped like map 214's: its corridors and gates, the keys held and, with the puzzle assist alone, the rooms that give one
# and the way out. Gamedata pass.
class FireashMayhemGdTest < PokeAccessTest
  MAP = 214

  class << self
    attr_accessor :declared
  end

  def setup
    super
    self.class.declared ||= begin
      Harness.load_puzzles("fireash")
      mechanics.instance_variable_get(:@defs)[MAP]
    end
    mechanics.instance_variable_get(:@defs)[MAP] = self.class.declared
    World.clear_events
    $game_map.map_id = MAP
    $game_player.x = 6
    $game_player.y = 72
    $game_variables[68] = [7]
    $game_variables[69] = 2
    $game_variables[71] = (0...40).to_a
    $game_variables[72] = 0
    gate(74, 71, 62)
    gate(64, 23, 59)
    gate(61, 48, 90)
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  test "the maze's corridors, forks and entrances are listed, as shut gates while its gates are shut" do
    assert_equal [[23, 59, t(:fa_mayhem_fork)], [48, 90, t(:fa_mayhem_entrance)], [71, 62, t(:fa_mayhem_corridor)]], listed
    assert_equal [t(:fa_mayhem_rule)], frame
    said = frame { $game_switches[673] = true }
    assert_equal ["#{t(:fa_mayhem_gates)}: #{t(:fa_mayhem_shut)}"], said
    assert_equal [t(:fa_mayhem_gate)], listed.map { |_x, _y, name| name }.uniq
    said = frame { $game_switches[673] = false }
    assert_equal ["#{t(:fa_mayhem_gates)}: #{t(:fa_mayhem_open)}"], said
  end

  test "the info key counts the keys held, and nothing tells which rooms give one without the assist" do
    refute_includes info_key, t(:fa_mayhem_keys, :n => 0)
    $game_variables[72] = 2
    assert_includes info_key, t(:fa_mayhem_keys, :n => 2)
    refute_includes info_key, t(:fa_mayhem_hint)
    refute_includes listed.map { |_x, _y, name| name }, t(:fa_mayhem_key_room)
  end

  test "with the assist the rooms this draw keeps a key in are listed until their trainer is beaten" do
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[6, 73], [62, 73], [103, 59], [129, 103]], key_rooms
    assert_includes info_key, t(:fa_mayhem_hint)
    $game_variables[69] = 10
    $game_variables[68] = [12, 1]
    assert_equal [[142, 140], [148, 89], [168, 89]], key_rooms
  end

  test "with the five keys the assist lists the entrances as the way out and no room" do
    PokeAccess::Config.puzzle_assist = true
    $game_variables[72] = 5
    assert_equal [], key_rooms
    assert_includes info_key, t(:fa_mayhem_out_hint)
    assert_equal [[48, 90]], listed.select { |_x, _y, name| name == t(:puzzle_right_way) }.map { |x, y, _n| [x, y] }
  end

  test "with the five keys the entrances stand open while the corridors' gates are shut" do
    $game_switches[673] = true
    $game_variables[72] = 5
    assert_equal [[23, 59, t(:fa_mayhem_gate)], [48, 90, t(:fa_mayhem_entrance)], [71, 62, t(:fa_mayhem_gate)]], listed
  end

  test "the club's other challenges, on the same map, hear nothing of the maze" do
    $game_player.y = 40
    mechanics.forget
    PokeAccess::Config.puzzle_assist = true
    assert_equal [], frame
    assert_equal [], listed
  end

  private

  # The spoken text of an i18n key.
  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # A corridor's event: a touch page that shuts the gates and, while they are shut, the gate's tile.
  def gate(id, x, y)
    page = TestPage.new(:trigger => 2, :list => [TestCmd.new(122, [70, 70, 0, 0, 6]), TestCmd.new(121, [673, 673, 0]), TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page])
    World.next_frame
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end

  # The points listed as rooms with a key.
  def key_rooms
    listed.select { |_x, _y, name| name == t(:fa_mayhem_key_room) }.map { |x, y, _n| [x, y] }
  end
end
