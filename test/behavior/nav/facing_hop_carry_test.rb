# A touch page whose hop over a gap goes the way the player faces (Tectonic's alloyed logs, Alloyed Thicket's shortcut:
# a branch on the player's facing hops right, its else left, each with the follower stowed by script around it): the
# routes take it as a carry each way, landing where the game lands the player.
class FacingHopCarryTest < PokeAccessTest
  Effects = PokeAccess::Routes::Effects

  test "a hop that goes the way the player faces carries right from the left and left from the right" do
    ev = World.touch(:id => 93, :x => 3, :y => 1, :list => log_page)
    effects = Effects.touch_effects(ev, false, 20, nil, nil)
    assert_equal [:carry, 5, 0, true], effects[6][0, 4]
    assert_equal [:carry, -5, 0, true], effects[4][0, 4]
  end

  private

  # The log's page: the follower stowed, then the hop the facing picks (jump 2, a step, jump 2, through on), and the
  # follower back.
  def log_page
    [TestCmd.new(355, ["stowFollowerIfActive"]), TestCmd.new(111, [6, -1, 6], 0), TestCmd.new(209, [-1, hop(3, 2)], 1),
     TestCmd.new(0, [], 1), World.else_(0), TestCmd.new(209, [-1, hop(2, -2)], 1), TestCmd.new(0, [], 1), World.end_(0),
     TestCmd.new(355, ["unstowFollowerIfAllowed"]), TestCmd.new(0, [])]
  end

  # A hop over the log: through on, a jump, a wait, a step, a wait, a jump, through off.
  def hop(step, dx)
    cmds = [[37, []], [14, [dx, 0]], [15, [4]], [step, []], [15, [4]], [14, [dx, 0]], [38, []], [0, []]]
    TestMoveRoute.new(cmds.map { |c, pr| TestMoveCmd.new(c, pr) })
  end
end
