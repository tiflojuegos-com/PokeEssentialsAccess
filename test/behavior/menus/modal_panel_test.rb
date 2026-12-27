# pbTopRightWindow, the modal panel the confirm key closes, reads itself, queued, but for the first one of a caller that
# has said it, as the battle scene's pbLevelUp has the gains. The function is an engine stub, so core binds to it at load.

# A level-up that says its own line and mutes the first of the two stat panels it raises.
class TopRightLevelUpScene
  def pbLevelUp(pkmn, _battler, _ohp, _oatk, _odef, _ospa, _ospd, _ospe)
    pbTopRightWindow("Max. HP<r>+3\r\nAttack<r>+2")
    pbTopRightWindow("Max. HP<r>44\r\nAttack<r>30")
    pkmn
  end
end

PokeAccess::Hooks.around_hook("TopRightLevelUpScene", :pbLevelUp) do |_s, nxt, _a|
  PokeAccess.speak("subio de nivel", false)
  PokeAccess::ModalPanel.first_muted { nxt.call }
end

# A level-up whose reader throws before it: the mute rides an around-hook of its own.
class TopRightThrowingScene
  def pbLevelUp(*_a); pbTopRightWindow("Max. HP<r>+1"); :done; end
end

PokeAccess::Hooks.before_hook("TopRightThrowingScene", :pbLevelUp) { |_s, _a| raise "reader boom" }
PokeAccess::Hooks.around_hook("TopRightThrowingScene", :pbLevelUp) do |_s, nxt, _a|
  PokeAccess::ModalPanel.first_muted { nxt.call }
end

# A scene with no panel of its own: it raises the function's.
class TopRightPlainScene
  def raise_panel; pbTopRightWindow("Speed<r>+1"); end
end

class ModalPanelTest < PokeAccessTest
  test "a nested panel returns the info keys to its parent, including after a game error" do
    PokeAccess::Info.set_info(:text, "Previous", "Previous row")
    PokeAccess::ModalPanel.show("Outer") do
      assert_equal ["Outer", "Outer"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
      assert_raises(RuntimeError) { PokeAccess::ModalPanel.show("Inner") { raise "game error" } }
      assert_equal ["Outer", "Outer"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
    assert_equal ["Previous", "Previous row"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
  end

  test "a muted panel exposes the gains already spoken without repeating them" do
    PokeAccess::ModalPanel.first_muted("Defense +2") do
      PokeAccess::ModalPanel.show("Def<r>+2") do
        assert_equal ["Defense +2"] * 3, [PokeAccess::Info.info_text, PokeAccess::Info.row_text, PokeAccess.last_dialogue]
      end
    end
    assert_nothing_spoken
  end

  test "a panel raised on its own is read, queued, its markup and line breaks gone" do
    pbTopRightWindow("Max. HP<r>+3\r\nAttack<r>+2")
    assert_equal [["Max. HP, +3. Attack, +2", false]], SpeakCapture.log
  end

  test "a panel's key hint names the key the player has bound now" do
    was = [PokeAccess::Config.rebinds, PokeAccess::Config.key_hint_letters]
    PokeAccess::Config.key_hint_letters = { "C" => :c }
    PokeAccess::Config.rebinds = { :c => 0x4B }
    pbTopRightWindow("Pulsa C para continuar.")
    assert_equal [["Pulsa K para continuar.", false]], SpeakCapture.log
  ensure
    PokeAccess::Config.rebinds = was[0]
    PokeAccess::Config.key_hint_letters = was[1]
  end

  test "a panel keeps the value its function returns" do
    assert_equal "Speed<r>+1", pbTopRightWindow("Speed<r>+1")
  end

  test "a caller that speaks for the first panel silences that one alone: the new totals after it are read" do
    assert_equal :pkmn, TopRightLevelUpScene.new.pbLevelUp(:pkmn, nil, 1, 2, 3, 4, 5, 6)
    assert_equal [["subio de nivel", false], ["Max. HP, 44. Attack, 30", false]], SpeakCapture.log
  end

  test "the panel after a muted call is read again" do
    TopRightLevelUpScene.new.pbLevelUp(nil, nil, 1, 2, 3, 4, 5, 6)
    SpeakCapture.clear
    pbTopRightWindow("Speed<r>+1")
    assert_equal [["Speed, +1", false]], SpeakCapture.log
  end

  test "a scene that only inherits the function, public as Ruby 1.8.7's engine leaves it, has its panel read once" do
    hidden = Object.private_method_defined?(:pbTopRightWindow)
    Object.send(:public, :pbTopRightWindow)
    PokeAccess::ModalPanel.watch_scene("TopRightPlainScene")
    TopRightPlainScene.new.raise_panel
    assert_equal [["Speed, +1", false]], SpeakCapture.log
  ensure
    Object.send(:private, :pbTopRightWindow) if hidden
  end

  test "a muted call that throws still lets the next panel be read" do
    assert_raises(RuntimeError) { PokeAccess::ModalPanel.first_muted { raise "boom" } }
    pbTopRightWindow("Defense<r>+1")
    assert_equal [["Defense, +1", false]], SpeakCapture.log
  end

  test "a reader that throws costs its line, not the level-up, and the first panel stays muted" do
    failing_bodies_expected
    assert_equal :done, TopRightThrowingScene.new.pbLevelUp(nil)
    assert_nothing_spoken
  end
end
