# Pokemon Reborn's puzzles that end: with the assist on, a map whose way is done gives the info key back to the player's
# own line, and tells the way again only while something past it is still to be taken. The ends are the switches the
# game's own events set.
class RebornEndsTest < PokeAccessTest
  def setup
    super
    Harness.load_puzzles("reborn")
    @selfs = $game_self_switches
    $game_self_switches = Hash.new(false)
    PokeAccess::Config.puzzle_assist = true
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  # Per place, its maps and what the game sets as the last of it is taken.
  TAKEN = {
    [238, 545] => [[1461, 1450], [[238, 2, "A"], [238, 24, "A"], [545, 28, "A"], [546, 14, "A"], [546, 15, "A"],
                                  [546, 20, "A"], [546, 21, "A"], [546, 22, "A"], [546, 23, "A"], [546, 24, "A"],
                                  [546, 25, "A"], [546, 26, "A"], [546, 27, "A"]]],
    [251] => [[636, 1432], [[252, 6, "A"], [252, 17, "A"]]],
    [651, 652, 653, 654, 655, 656, 657, 658, 659] => [[886, 887, 1471], [[662, 21, "B"], [662, 55, "A"], [662, 56, "A"],
                                                               [662, 57, "A"]]],
    [694, 703, 704, 705] => [[821, 822, 1404], [[677, 22, "A"], [669, 2, "A"], [669, 13, "A"]]],
    [645, 649] => [[], [[644, 9, "A"]]]
  }

  test "a way is told until the last thing past it is taken" do
    TAKEN.each do |maps, (switches, selfs)|
      on(switches)
      selfs[0..-2].each { |k| $game_self_switches[k] = true }
      maps.each { |map| assert told?(map), "#{map}, one thing left" }
      $game_self_switches[selfs[-1]] = true
      maps.each { |map| refute told?(map), "#{map}, nothing left" }
    end
  end

  test "an errand that leads back tells the way again" do
    TAKEN.each_value do |switches, selfs|
      on(switches)
      selfs.each { |k| $game_self_switches[k] = true }
    end
    on([1521])
    assert told?(238), "Volcanion waits in the spring"
    on([1541])
    assert told?(654), "Kyodon's door is in the ruin"
    set(616, 3)
    assert told?(251), "Arc waits past the maze"
    set(616, 4)
    refute told?(251)
  end

  test "Glitch City's false ways, the castle and the tower end as the story passes them" do
    [[448, 193, 38, 39], [449, 193, 38, 39], [451, 193, 40, 41], [698, 381, 2, 3], [699, 381, 8, 9]].each do |map, var, before, past|
      set(var, before)
      assert told?(map), "#{map} before"
      set(var, past)
      refute told?(map), "#{map} past"
      set(var, 0)
    end
    $game_map.map_id = 804
    set(523, 1)
    refute_nil PokeAccess::RebornVrSapphirePlan.target
    set(523, 2)
    assert_nil PokeAccess::RebornVrSapphirePlan.target, "Blake beaten below the Sapphire Room"
  end

  test "Blake's passage ends with it found, though the switch that shut the player in stays on" do
    on([507])
    assert told?(457)
    on([508])
    refute told?(457)
  end

  test "the Ruby Tower tells each half's statues once, by the half the player walks" do
    set(150, 17)
    [[8, 7], [8, 61]].each do |x, y|
      assert told?(310, x, y)
      assert_equal 1, PokeAccess::Puzzles.info_line.scan(PokeAccess::I18n.t(:rba_rt_hint)).length, "at #{x}, #{y}"
    end
    set(150, 18)
    refute told?(310, 8, 7), "the lower three are right"
    assert told?(310, 8, 61)
    set(150, 21)
    refute told?(310, 8, 61)
  end

  # Whether a puzzle answers the info key on a map with the player at (x,y).
  def told?(map, x = 30, y = 30)
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    World.next_frame
    PokeAccess::Puzzles.active? && !PokeAccess::Puzzles.info_line.to_s.empty?
  end

  def on(switches)
    switches.each { |s| $game_switches[s] = true }
  end

  def set(var, value)
    $game_variables[var] = value
  end
end
