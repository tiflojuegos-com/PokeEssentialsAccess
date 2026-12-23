# InfoWindow, gamedata pass: the modern dex header, painted from pbRefresh with no windows, is read as the list opens
# and when a total changes, each count with its label and the key hints last, in every layout the games paint; a declared window a screen lacks is noted for the diagnostic, and a hidden one waits.

class InfoWindowGdTest < PokeAccessTest
  test "reads the modern dex header as the list opens, without the focused species the list reader says" do
    SpeakCapture.clear
    PokemonPokedex_Scene.new.pbStartScene
    assert_equal [["Pokedex, Seen: 42, Owned: 40", false]], SpeakCapture.log
  end

  test "says both counts of the dex header when they are the same number" do
    assert_equal ["Pokédex, Seen: 1, Owned: 1"],
                 header([["Pokédex", 256, 10], ["Seen:", 42, 314], ["1", 182, 314], ["Owned:", 42, 346], ["1", 182, 346]])
  end

  test "says each count with its label in every layout of the dex header" do
    {
      [["Pokédex", 256, 10], ["Avistados:", 26, 314], ["7", 136, 314], ["Capturados:", 26, 346], ["7", 152, 346]] =>
        "Pokédex, Avistados: 7, Capturados: 7",
      [["National Pokédex", 20, 14], ["Seen", 126, 60], ["3", 242, 60], ["Snatched", 334, 60], ["3", 494, 60]] =>
        "National Pokédex, Seen 3, Snatched 3",
      [["Pokédex", 256, 10], ["Search results", 112, 314], ["12", 112, 346]] => "Pokédex, Search results 12",
      [["Pokédex", 256, 10], ["Resultados:", 112, 314], ["12", 112, 346]] => "Pokédex, Resultados: 12"
    }.each { |rows, want| assert_equal [want], header(rows), want }
  end

  test "says the dex header's keys last, on the keys the player has now" do
    lettered do
      assert_equal ["Pokédex, Avistados: 12, Capturados: 5, [A]/[S]: Desplazarse, [D]: Buscar, [Z]: Filtro"], header(LBDS)
      PokeAccess::Config.rebinds = { :y => 0x4B, :a => 0x56 }
      assert_equal ["Pokédex, Avistados: 12, Capturados: 5, [A]/[K]: Desplazarse, [D]: Buscar, [V]: Filtro"], header(LBDS)
    end
  ensure
    PokeAccess::Config.rebinds = {}
  end

  test "leaves the dex header's keys out while key hints are off, function keys and all" do
    said = vb_levels { header(LBDS) }
    moved = LBDS.map { |r| [r[0].sub("[A]/[S]", "[F5]/[F6]"), r[1], r[2]] }
    PokeAccess::Config.verbosity = :brief
    assert_equal ["Pokédex, Avistados: 12, Capturados: 5"] * 2, [said[0][0], header(moved)[0]]
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "does not repeat the dex header when only the focused species changes" do
    scene = PokemonPokedex_Scene.new
    scene.pbStartScene
    scene.focus_species = 4
    SpeakCapture.clear
    scene.pbRefresh
    assert_nothing_spoken
  end

  test "reads the dex header again when a total changes" do
    scene = PokemonPokedex_Scene.new
    scene.pbStartScene
    scene.seen_total = 43
    SpeakCapture.clear
    scene.pbRefresh
    assert_equal [["Pokedex, Seen: 43, Owned: 40", false]], SpeakCapture.log
  end

  test "notes none of the header windows the modern dex lacks" do
    PokemonPokedex_Scene.new.pbStartScene
    SpeakCapture.clear
    PokeAccess::InfoWindow.tick
    assert_equal [], PokeAccess::InfoWindow.silent.grep(/Pokedex/)
  end

  test "notes a declared window the screen lacks, once, and says nothing for it" do
    with_absent_window do |iw, before|
      PokemonPhone_Scene.new.pbStartScene
      SpeakCapture.clear
      iw.tick
      iw.tick
      assert_nothing_spoken
      assert_equal ["PokemonPhone_Scene.no_such_window"], iw.silent - before
    end
  end

  test "notes no more than twenty missing windows" do
    with_absent_window do |iw, _before|
      iw.silent.replace((1..20).map { |i| "SpecScene#{i}.window" })
      PokemonPhone_Scene.new.pbStartScene
      iw.tick
      assert_equal 20, iw.silent.length
      refute_includes iw.silent, "PokemonPhone_Scene.no_such_window"
    end
  end

  test "leaves a hidden window unread, and reads what it holds the moment it is shown" do
    scene = PokemonPhone_Scene.new
    scene.pbStartScene
    scene.sprites["bottom"].visible = false
    scene.sprites["bottom"].text = "<ac>Ruta 9"
    SpeakCapture.clear
    PokeAccess::InfoWindow.tick
    assert_nothing_spoken "hidden"
    scene.sprites["bottom"].visible = true
    PokeAccess::InfoWindow.tick
    assert_equal [["Ruta 9", false]], SpeakCapture.log, "shown"
  end

  # The header as Royal and World Frontier paint it, their keys ahead of the counts.
  LBDS = [["Pokédex", 256, 10], ["[A]/[S]: Desplazarse", 20, 410], ["[D]: Buscar", 276, 410], ["[Z]: Filtro", 492, 410],
          ["Avistados:", 26, 314], ["12", 136, 314], ["Capturados:", 26, 346], ["5", 152, 346]].freeze

  private

  # What a list just opened says of a header painted as these rows, [text, x, y] each.
  def header(rows)
    scene = PokemonPokedex_Scene.new
    scene.define_singleton_method(:header_rows) { rows }
    SpeakCapture.clear
    scene.pbStartScene
    SpeakCapture.lines
  end

  # Runs the block with RPG Maker XP's letters as the ones the game paints.
  def lettered
    was = PokeAccess::Config.key_hint_letters
    PokeAccess::Config.key_hint_letters = PokeAccess::KeyHints::RGSS_LETTERS
    yield
  ensure
    PokeAccess::Config.key_hint_letters = was
  end

  # Runs the block with a watch on a phone window that does not exist, yielding InfoWindow and the diagnostic's list
  # as it stood; the watch and the list are put back afterwards.
  def with_absent_window
    iw = PokeAccess::InfoWindow
    before = iw.silent.dup
    iw.watch("PokemonPhone_Scene", "no_such_window", :spec_absent)
    yield iw, before
  ensure
    iw.watches.reject! { |w| w[2] == :spec_absent }
    iw.silent.replace(before)
  end
end
