# Golden Crown's summary marks (games/goldencrown/summary_marks.rb): the header says the Alpha, Noble and Totem
# symbols its edited summary paints, by the game's own checks (alpha?, isSpecies? on the forms it lists), after the
# marks core says.
class GoldencrownSummaryMarksGdTest < PokeAccessTest
  T = PokeAccess::I18n
  # A Pokemon as the header asks it: Alpha or not, the forms isSpecies? answers for, and shiny or not.
  Mon = Struct.new(:alpha, :forms, :shiny) do
    def alpha?; alpha; end
    def isSpecies?(form); forms.include?(form); end
    def shiny?; shiny; end
  end

  test "an Alpha Pokemon's header says the Alpha symbol after the shiny star" do
    assert_equal "#{T.t(:pk_shiny)}, #{T.t(:bt_m_alpha)}", header(Mon.new(true, [], true))
  end

  test "a Noble form and a Totem form say their symbols, each by the forms the summary checks" do
    assert_equal T.t(:bt_m_noble), header(Mon.new(false, [:KLEAVOR_1], false))
    assert_equal T.t(:bt_m_totem), header(Mon.new(false, [:MIMIKYU_2], false))
    assert_equal "", header(Mon.new(false, [:KLEAVOR], false)), "the base form paints none"
  end

  test "a Pokemon that answers none of the checks keeps the header as core says it" do
    pk = Object.new
    assert_equal PokeAccess::Summary.header_icons(pk), header(pk)
  end

  private

  # The header for pk with the profile's marks.
  def header(pk)
    with_files("games/goldencrown/summary_marks.rb") { PokeAccess::Summary.header_icons(pk) }
  end
end
