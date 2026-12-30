# A list opened under a line on show (a message with choices, a shop's or a battle's Yes and No): T says the line, and
# Ctrl+T adds the option the cursor is on; both as they were once the line closes.
class MessageOptionTest < PokeAccessTest
  QUESTION = "What do you want to do?"

  test "Ctrl+T says the question and the option under the cursor, T the question alone" do
    PokeAccess::Info.set_info(:text, "Before", "Before, whole")
    [:message, :text].each do |kind|
      PokeAccess::Info.while_shown(QUESTION, kind) do
        assert_equal [QUESTION, QUESTION], keys, "with no list yet"
        list = choices
        assert_equal [QUESTION, "#{QUESTION} Save"], keys
        list.index = 1
        list.update
        assert_equal [QUESTION, "#{QUESTION} New file"], keys
      end
      assert_equal ["Before", "Before, whole"], keys
    end
  end

  test "a screen opened over the question and closed leaves it taking the option again" do
    PokeAccess::Info.while_shown(QUESTION) do
      PokeAccess::Info.kept { PokeAccess::Info.set_info(:text, "Pidgey") }
      choices
      assert_equal [QUESTION, "#{QUESTION} Save"], keys
    end
  end

  test "a list with no line over it leaves the info keys alone" do
    PokeAccess::Info.set_info(:text, "Before", "Before, whole")
    choices
    assert_equal ["Before", "Before, whole"], keys
  end

  test "once a list's own row takes the keys, its options are not added to it" do
    PokeAccess::Info.while_shown(QUESTION) do
      PokeAccess::Info.set_info(:text, "Potion", "Potion, x3")
      choices
      assert_equal ["Potion", "Potion, x3"], keys
    end
  end

  private

  def keys; [PokeAccess::Info.info_text, PokeAccess::Info.row_text]; end

  # A message's list as it opens, on its first option.
  def choices
    list = Window_DrawableCommand.new(["Save", "New file", "Cancel"])
    list.index = 0
    list.active = true
    list.update
    list
  end
end
