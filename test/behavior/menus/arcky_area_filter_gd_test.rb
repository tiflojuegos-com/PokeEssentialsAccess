# The Pokedex's area page in Arcky's Region Map 3.3 (plugins/arcky_region_map.rb): the menu that filters its squares and
# the key that changes the region draw it again by themselves, so what it shows then is said from there.
class ArckyAreaFilterGdTest < PokeAccessTest
  ARCKY = PokeAccess::ArckyRegionMap
  PAGE = PokeAccess::PokedexInfoV21

  # The scene on its area page: the places its squares light, as the page's reader finds them.
  class AreaPage
    attr_accessor :places
    def initialize(places); @species = :PIKACHU; @page_id = :page_area; @places = places; end
  end

  def setup
    super
    @scene = AreaPage.new(["Ruta 1", "Bosque"])
    @was = PAGE.method(:area_places)
    PAGE.define_singleton_method(:area_places) { |scene| scene.places }
    ARCKY.area_drawn([["Kanto", :positions, 414, 50], ["Pikachu's area [C] Move", :positions, 256, 358]])
  end

  def teardown
    PAGE.define_singleton_method(:area_places, @was)
    PAGE.painted = nil
    PAGE.painted_rows = nil
    super
  end

  test "an encounter type under the filter's cursor says the places it lights, queued behind its name" do
    ARCKY.filter_previewed(@scene)
    @scene.places = []
    ARCKY.filter_previewed(@scene)
    assert_equal [[places("Ruta 1", "Bosque"), false]], SpeakCapture.log
  end

  test "a filter picked or another region says the page it leaves, once while it shows the same" do
    2.times { ARCKY.area_changed(@scene) }
    ARCKY.area_drawn([["Johto", :positions, 414, 50]])
    @scene.places = ["Bosque"]
    ARCKY.area_changed(@scene)
    assert_equal [["Kanto, Pikachu's area [C] Move. #{places('Ruta 1', 'Bosque')}", false],
                  ["Johto. #{places('Bosque')}", false]], SpeakCapture.log
  end

  private

  def places(*list); PokeAccess::I18n.t(:pdx_places, :list => list.join(", ")); end
end
