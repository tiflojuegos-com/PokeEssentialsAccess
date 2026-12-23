require "tmpdir"
require "fileutils"

# Pokemon Z's town map with the legendaries drawn on it, its title's version and its two statuses of its own, on the
# shipped profile.
class ZMapAndTitleTest < PokeAccessTest
  test "with the legendaries' picture up, every square a drawing covers says whose it is" do
    assert_equal [mark(:XERNEAS)], marks("mapaLegendarios0.png", 27, 10)
    assert_equal [mark(:YVELTAL)], marks("mapaLegendarios0.png", 5, 17)
    assert_equal [mark(:ZYGARDE)], marks("mapaLegendarios0.png", 14, 3)
    assert_empty marks("mapaLegendarios0.png", 26, 10)
    assert_empty marks("mapaLegendarios0.png", 4, 18), "the place under the drawing, which stays in sight"
  end

  test "the plain map marks nothing and adds no line as it opens" do
    assert_empty marks("mapRegion0.png", 27, 10)
    assert_empty opened("mapRegion0.png")
  end

  test "the three places are told as the map opens, queued" do
    assert_equal [[PokeAccess::ZPictureTitles.text("mapaLegendarios"), false]], opened("mapaLegendarios0.png")
  end

  test "the title says the version its background paints, by the size of the pictures" do
    plain = PokeAccess::ZTitle.version
    assert_nil plain
    in_folder(44385, 249252) { assert_match(/\. V2\.18\z/, PokeAccess::TitleScreen.prompt) }
    in_folder(44380, 249349) { assert_equal "V2.12", PokeAccess::ZTitle.version }
    in_folder(1, 2) { assert_nil PokeAccess::ZTitle.version }
  end

  test "the statuses Z adds are said in the player's language" do
    assert_equal [PokeAccess::I18n.t(:z_st_withered), PokeAccess::I18n.t(:z_st_bleeding)],
                 [6, 7].map { |st| PokeAccess::Party.status_word(st) }
  end

  private

  def mark(species)
    PokeAccess::I18n.t(:z_map_legendary, :name => PokeAccess::Data.species_name(species))
  end

  def scene(picture)
    Object.new.tap { |s| s.instance_variable_set(:@map, ["Kalos", picture, []]) }
  end

  def marks(picture, x, y)
    PokeAccess::RegionMap.square_marks(scene(picture), x, y)
  end

  def opened(picture)
    SpeakCapture.clear
    PokeAccess::RegionMap.opened(scene(picture))
    SpeakCapture.log.dup
  end

  def in_folder(*sizes)
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir_p("Graphics/Titles")
        PokeAccess::ZTitle::BACKGROUNDS.zip(sizes) { |path, n| File.open(path, "wb") { |f| f.write("x" * n) } }
        yield
      end
    end
  end
end
