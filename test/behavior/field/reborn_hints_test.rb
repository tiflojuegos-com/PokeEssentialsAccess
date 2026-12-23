# The hints of Reborn's puzzles that have nothing else for the info key (games/reborn/puzzles/): each said with the assist
# alone, while it is of use, and gone once the room is over or where a plan tells its steps.
class RebornHintsTest < PokeAccessTest
  SWITCHES = [289, 1157, 1166, 1170, 1171, 1291, 1294, 1753, 282, 300, 302]
  VARIABLES = [171, 503, 521, 552]

  def setup
    super
    Harness.load_puzzles("reborn")
  end

  test "each hint is said with the assist alone, and no more once its room is over" do
    { 822 => [:rbf_em_hint, { 1291 => true }, {}], 823 => [:rbf_sa_hint, { 1294 => true }, {}],
      85 => [:rbf_fridge_hint, { 1753 => true }, {}], 819 => [:rbf_lifts_hint, {}, { 552 => 6 }],
      791 => [:rbc2_mine_hint, { 1170 => true, 1171 => true }, {}] }.each do |map, (key, switches, variables)|
      refute_includes heard(map).to_s, t(key), "map #{map} without the assist"
      assert_includes heard(map, true).to_s, t(key)
      switches.each { |id, on| $game_switches[id] = on }
      variables.each { |id, n| $game_variables[id] = n }
      refute_includes heard(map, true).to_s, t(key), "map #{map} over"
      clear
    end
  end

  test "the carts' hint gives way to a plan of the mine, and the plan's step is said before the rule" do
    assert_includes heard(790, true), t(:rbc2_mine_hint)
    $game_switches[1157] = true
    place(28, 30, 30, "Cart2")
    line = heard(790, true)
    refute_includes line, t(:rbc2_mine_hint)
    assert line.end_with?(t(:rbc2_mine_rule)), line
    refute_includes heard(784, true).to_s, t(:rbc2_mine_hint)
  end

  test "the Crystal Cavern's hint is said where the stairs that go on can be got to" do
    can = true
    swap(PokeAccess::Locator, :reachable?, lambda { |_t| can }) do
      place(7, 57, 53, "EV007")
      assert_equal t(:rba_cc_hint), heard(179, true)
      can = false
      assert_equal "", heard(179, true).to_s
    end
  end

  test "a stretch of Route 1 says no more once the woods ask for no ride and its own logs are aside" do
    left = 1
    bulls = PokeAccess::RebornRouteBulls
    swap(PokeAccess::RebornAventurineBugs, :rides_left, lambda { left }) do
      assert_includes heard(285, true), t(:rba_r1_hint)
      left = 0
      assert_includes heard(285, true), t(:rba_r1_hint), "its logs still stand"
      refute bulls.over?(285)
      bulls::LOGS.each { |(map, _ev), (sw, _to)| $game_switches[sw] = true if map == 285 }
      assert bulls.over?(285)
      assert_nil heard(285, true)
    end
  end

  def t(key); PokeAccess::I18n.t(key); end

  # What the info key says on a map, or nil when no puzzle answers it.
  def heard(map, assist = false)
    $game_map.map_id = map
    PokeAccess::Config.puzzle_assist = assist
    PokeAccess::World::Mechanics.forget
    World.next_frame
    PokeAccess::Puzzles.active? ? PokeAccess::Puzzles.info_line.to_s : nil
  end

  def place(id, x, y, name)
    page = TestPage.new(:trigger => 0, :sprite => "", :list => [TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :active_page => page)
  end

  # Runs a block with a module's function answering by another body.
  def swap(mod, name, body)
    was = mod.method(name)
    mod.define_singleton_method(name, &body)
    yield
  ensure
    mod.define_singleton_method(name, was)
  end

  def clear
    World.clear_events
    SWITCHES.each { |s| $game_switches[s] = false }
    PokeAccess::RebornRouteBulls::LOGS.each_value { |sw, _to| $game_switches[sw] = false } if defined?(PokeAccess::RebornRouteBulls)
    VARIABLES.each { |v| $game_variables[v] = 0 }
  end
end
