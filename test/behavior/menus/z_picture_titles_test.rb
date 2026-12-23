# Pokemon Z's text pictures on the shipped profile (games/pokemon_z/picture_titles.rb): each said as it is shown, queued,
# in the language of the build, and the two with no words told in the player's.
class ZPictureTitlesTest < PokeAccessTest
  Titles = PokeAccess::ZPictureTitles

  test "a card shown by an event is said once, queued, without holding the locator as a menu" do
    assert_equal [["Acto 1: Pokétour", false]], shown("cartelActo1")
    assert_equal [["Hibis", false], ["Esclavista de mentes", false]], shown("rot1Lider7") + shown("rot2Lider7")
    assert_nil PokeAccess::PictureCues.text_for("cartelActo1")
  end

  test "the logo that opens the story says its author's name in every build" do
    [:es, :en, :fr].each { |build| in_build(build) { assert_equal "Eric Lostie", Titles.text("presIntro") } }
  end

  test "each build says its own words, an English one the Spanish picture it kept" do
    in_build(:fr) { assert_equal ["Annelotte", "De capes et d'épées"], %w[rot1Canola rot1Canola2].map { |n| Titles.text(n) } }
    in_build(:en) { assert_equal ["Canola", "Swords master"], %w[rot1Canola rot1Canola2].map { |n| Titles.text(n) } }
  end

  test "the bar of the battle says how many parts are Crisanto's" do
    assert_equal [t(:zn_battle_bar, :n => 5, :total => 8), t(:zn_battle_bar, :n => 8, :total => 8)],
                 [Titles.text("barraBatalla3"), Titles.text("barraBatalla0")]
  end

  test "of the bars a win shows one after another, only the last is said, once it stays up" do
    settle = Titles::BAR_SETTLE
    said = %w[barraBatalla7 barraBatalla6 barraBatalla5].map { |name| shown(name) + pulses(2) }
    assert_empty said.flatten
    assert_empty pulses(settle - 3)
    assert_equal [[t(:zn_battle_bar, :n => 3, :total => 8), false]], pulses(1)
    assert_empty pulses(settle)
  end

  test "a full bar is said at once, before the line that ends the battle, and drops the one before it" do
    assert_empty shown("barraBatalla2")
    assert_equal [[t(:zn_battle_bar, :n => 8, :total => 8), false]], shown("barraBatalla0")
    assert_empty pulses(Titles::BAR_SETTLE)
  end

  test "the portraits to pick a look from are told after the question that follows them" do
    assert_empty shown("introBoyRaza")
    assert_equal t(:zn_looks), PokeAccess.take_tail
    assert_empty shown("introBoyRaza0")
    assert_nil PokeAccess.take_tail
  end

  test "the map Olivier hands over tells the place under each legendary drawn on it" do
    names = ["Villa Pokemon", "Pueblo Sanguino", "Ruta 23", "Expansiones de Luminalia"]
    east, southwest, north, below = names.map { |p| PokeAccess::DexEntry.place_name(p) }
    want = t(:z_legend_map, :east => east, :southwest => southwest, :north => north, :below => below)
    assert_equal want, Titles.text("mapaLegendarios")
    assert_includes want, below
  end

  test "the key drawn under a credit is said as a hint, and a picture with no words is not" do
    assert_equal t(:title_press, :key => "C"), Titles.text("flechaCreditos1")
    assert_nil Titles.text("epilogo0")
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  def shown(name)
    SpeakCapture.clear
    PokeAccess::PictureCues.on_picture(name, [name])
    SpeakCapture.log.map { |said, interrupt| [said, interrupt] }
  end

  # What n pulses of the game say.
  def pulses(n)
    SpeakCapture.clear
    n.times { PokeAccess::Frame.pulse }
    SpeakCapture.log.map { |said, interrupt| [said, interrupt] }
  end

  def in_build(code)
    singleton = PokeAccess::GameLang.singleton_class
    original = PokeAccess::GameLang.method(:code)
    singleton.send(:define_method, :code) { code }
    yield
  ensure
    singleton.send(:define_method, :code, original)
  end
end
