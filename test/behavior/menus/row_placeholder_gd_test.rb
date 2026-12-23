# A list row of nothing but dashes, dots, underscores or spaces (Awakening's empty autosave slots) is a placeholder,
# said as empty by the list readers, save one of dots alone, an answer of a dialogue, said as such; every other row, an
# empty one included, is not.
class RowPlaceholderGdTest < PokeAccessTest
  test "a row of nothing but dashes, dots, underscores or spaces is a placeholder" do
    ["----------", " . . . ", "____", "-", "-_. ", "   "].each do |row|
      assert_equal true, PokeAccess::Menus.placeholder?(row), "for #{row.inspect}"
    end
  end

  test "a row with any other character is not, nor an empty or missing one" do
    ["Ruta 1 - 12:00", "Poké-Ball", "...a", "-1", "", nil].each do |row|
      assert_equal false, PokeAccess::Menus.placeholder?(row), "for #{row.inspect}"
    end
  end

  test "a command window says a placeholder row as empty and a filled row as it is" do
    win = Window_CommandPokemon.new(["----------", "Ruta 1 - 12:00"])
    win.update
    win.index = 1
    win.update
    assert_equal [[PokeAccess::I18n.t(:row_empty), false], ["Ruta 1 - 12:00", true]], SpeakCapture.log
  end

  test "a dialogue's answer of nothing but dots is said as dots, on the way in and back on it" do
    win = Window_CommandPokemon.new(["...", "Let's wake up together."])
    [0, 1, 0].each do |i|
      win.index = i
      win.update
    end
    dots = PokeAccess::I18n.t(:row_dots)
    assert_equal [dots, "Let's wake up together.", dots], SpeakCapture.lines
  end

  test "only a row of dots alone is said as dots, the dashes and underscores staying empty" do
    dots, empty = PokeAccess::I18n.t(:row_dots), PokeAccess::I18n.t(:row_empty)
    { "..." => dots, " . . . " => dots, "......" => dots, "----------" => empty, "____" => empty, "-_. " => empty,
      "   " => empty, "...a" => "...a", "...?" => "...?", "" => "", nil => nil }.each do |row, want|
      assert_equal [want], [PokeAccess::Menus.row_words(row)], "for #{row.inspect}"
    end
  end
end
