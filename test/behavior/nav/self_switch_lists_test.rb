# Essentials 22's pbSetSelfSwitch takes a list or a range of events besides one (003_Interpreter.rb): a puzzle's watch
# and the locator's reading of what an event sets on itself count every event such a call names, and no other.

class SelfSwitchListsTest < PokeAccessTest
  Mechanics = PokeAccess::World::Mechanics
  Locator = PokeAccess::Locator

  # An event as own_self_switches_on reads it: its id.
  Ev = Struct.new(:id)

  test "the events a call names: one, a list or a range" do
    assert_equal [7], Mechanics.event_ids("7")
    assert_equal [3, 5, 9], Mechanics.event_ids("[3, 5,9]")
    assert_equal [2, 3, 4], Mechanics.event_ids("2..4").to_a
    assert_equal [2, 3], Mechanics.event_ids("(2...4)").to_a
    assert_nil Mechanics.event_ids("@event_id")
  end

  test "a watch reads a self switch set through a list or a range" do
    list = script('pbSetSelfSwitch([3, 5], "A", true)')
    range = script("pbSetSelfSwitch(2..4, 'B', false)")
    assert_equal true, Mechanics.self_write(list, watch(5, "A"))
    assert_nil Mechanics.self_write(list, watch(4, "A"))
    assert_nil Mechanics.self_write(list, watch(5, "B"))
    assert_equal false, Mechanics.self_write(range, watch(4, "B"))
    assert_nil Mechanics.self_write(script("pbSetSelfSwitch((2...4), 'B', false)"), watch(4, "B"))
  end

  test "a watch still reads a call by one number, the first one naming the event" do
    cmd = script("pbSetSelfSwitch(2, 'A', true); pbSetSelfSwitch(6, 'A', false)")
    assert_equal true, Mechanics.self_write(cmd, watch(2, "A"))
    assert_equal false, Mechanics.self_write(cmd, watch(6, "A"))
    assert_nil Mechanics.self_write(cmd, watch(26, "A"))
  end

  test "an event sets on itself what a list or a range naming it sets" do
    list = [script('pbSetSelfSwitch([3, 5], "A", true)'), script("pbSetSelfSwitch(1..4, 'B', true)")]
    assert_equal ["A"], Locator.own_self_switches_on(Ev.new(5), list)
    assert_equal ["A", "B"], Locator.own_self_switches_on(Ev.new(3), list)
    assert_equal [], Locator.own_self_switches_on(Ev.new(6), list)
    assert_equal ["C"], Locator.own_self_switches_on(Ev.new(6), [script("pbSetSelfSwitch(@event_id, 'C', true)")])
  end

  private

  def script(src); TestCmd.new(355, [src]); end

  def watch(id, letter); { :self => [id, letter, nil] }; end
end
