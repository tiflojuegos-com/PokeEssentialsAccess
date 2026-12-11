# v22's choice of Pokedex (UI::PokedexDexesVisualsList, read by the command-window reader): each dex with the seen and
# owned counts its row paints, against the dex's length, and the marks its full icons show; Exit by its name.
module UI
  # v22's list as it keeps its rows: @dexes holds [number, name, seen, owned, length] per dex and Exit as a bare name,
  # the commands being the names.
  class PokedexDexesVisualsList < Window_CommandPokemon
    def initialize(dexes, _width = 0)
      @dexes = dexes
      super(dexes.map { |dex| dex.is_a?(Array) ? dex[1] : dex })
    end
  end
end

class PokedexDexesV22GdTest < PokeAccessTest
  DEXES = [[0, "Kanto", 120, 80, 151], [1, "Johto", 251, 251, 251], [2, "Hoenn", 202, 150, 202], [-1, "Nacional", 0, 0, 0],
           "Salir"]

  test "each dex says its seen and owned against its length, and a complete or all-seen dex as such" do
    win = UI::PokedexDexesVisualsList.new(DEXES)
    assert_equal [counts_tot("Kanto", 120, 80, 151), "#{counts_tot('Johto', 251, 251, 251)}, #{t(:dex_region_complete)}",
                  "#{counts_tot('Hoenn', 202, 150, 202)}, #{t(:dex_region_all_seen)}", counts("Nacional", 0, 0), "Salir"],
                 (0..4).map { |i| row(win, i) }
  end

  test "brief says the dex and its mark, medium adds the counts and full the length" do
    win = UI::PokedexDexesVisualsList.new(DEXES)
    assert_equal ["Kanto", counts("Kanto", 120, 80), counts_tot("Kanto", 120, 80, 151)], vb_levels { row(win, 0) }
  end

  test "the info key keeps the whole row at any level" do
    PokeAccess::Config.verbosity = :brief
    row(UI::PokedexDexesVisualsList.new(DEXES), 1)
    assert_equal "#{counts_tot('Johto', 251, 251, 251)}, #{t(:dex_region_complete)}", PokeAccess::Info.info_text
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  # The text the list's row i is read with.
  def row(win, i)
    win.index = i
    PokeAccess::Menus.focused_text(win)
  end

  def counts(name, seen, owned)
    t(:dex_region_counts, :name => name, :seen => seen, :owned => owned)
  end

  def counts_tot(name, seen, owned, tot)
    t(:dex_region_counts_tot, :name => name, :seen => seen, :owned => owned, :tot => tot)
  end
end
