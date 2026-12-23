# Reminiscencia's turns left to hold out (games/reminiscencia/battle_turns.rb), painted beside the command menu while
# variable 47 counts them: the first line the menu paints then, once per number.
path = File.join(Harness::ROOT, "games", "reminiscencia", "battle_turns.rb")
eval(Harness.source(path)[/^module PokeAccess\r?\n.*?^end\r?\n/m], TOPLEVEL_BINDING, path)

class ReminBattleTurnsTest < PokeAccessTest
  TURNS = 47

  def teardown
    $game_variables[TURNS] = 0
    super
  end

  test "the turns left are said queued as the menu opens, once while they stay the same" do
    scene = Object.new
    2.times { assert_equal 1, menu(scene, 7) }
    menu(scene, 6)
    assert_equal [["Aguanta 7 turnos", false], ["Aguanta 6 turnos", false]], SpeakCapture.log
  end

  test "a battle that counts no turns says nothing of what its menu paints" do
    assert_equal 1, menu(Object.new, 0)
    assert_nothing_spoken
  end

  # Runs the command menu with that many turns left: it paints them, then the boxes, over two frames.
  def menu(scene, turns)
    $game_variables[TURNS] = turns
    PokeAccess::ReminTurns.watch(scene) do
      pbDrawTextPositions(nil, [["Aguanta #{turns} turnos", 548, 450, 2]])
      pbDrawTextPositions(nil, [["Lugia", 44, 18, false]])
      2.times { PokeAccess::ReminTurns.poll }
      1
    end
  end
end
