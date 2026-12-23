# Regicode's braille walls (plugins/regicode.rb): an unnamed event whose live page opens one is named for it.
class RegicodeWallGdTest < PokeAccessTest
  test "an unnamed event that opens a braille wall is a braille inscription, whatever it wears" do
    wall = PokeAccess::I18n.t(:regi_wall)
    assert_equal [wall, wall], [event("EV002", "RC.show(\"ABCD\")"), event("EV003", "RC.show ('DIG HERE')")].map { |e| said(e) }
  end

  test "one the mapper named, or that opens something else, keeps what it is called" do
    refute_equal PokeAccess::I18n.t(:regi_wall), said(event("Old Wall", "RC.show(\"ABCD\")"))
    refute_equal PokeAccess::I18n.t(:regi_wall), said(event("EV004", "ARC.show(\"ABCD\")"))
  end

  private

  def said(ev)
    PokeAccess::Locator.target_name(ev)
  end

  # An invisible event the player uses, whose page runs code.
  def event(name, code)
    page = TestPage.new(:trigger => 0, :list => [TestCmd.new(355, [code]), TestCmd.new(0, [])])
    TestGameEvent.new(:id => 2, :name => name, :pages => [page])
  end
end
