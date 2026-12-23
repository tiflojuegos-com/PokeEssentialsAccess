# The Pokedex's evolution page (plugins/pokedex_evolution_page.rb): the family's icons, a row a stage, each with how it
# comes about written under it, said species by species in place of the info page core would read there.
class PokedexEvolutionPageGdTest < PokeAccessTest
  Icon = Struct.new(:x, :y)

  # The Pokedex's scene on the page: its stages as the plugin keeps them and an icon for each species.
  class Entry
    attr_reader :sprites

    def initialize(page, stages, icons)
      @species = :EEVEE
      @page_id = page
      @evolutions = stages
      @sprites = {}
      icons.each_with_index { |i, n| @sprites["evoicon#{n}"] = i }
    end
  end

  STAGES = [[[:EEVEE]], [[:VAPOREON, :Item, :WATERSTONE, :EEVEE], [:UMBREON, :HappinessNight, nil, :EEVEE]]].freeze
  ICONS = [Icon.new(256, 128), Icon.new(154, 256), Icon.new(358, 256)].freeze
  ROWS = [["Water Stone", :positions, 154, 288], ["High friendship", :positions, 358, 288],
          ["(at night)", :positions, 358, 320]].freeze

  def teardown
    page.painted_pairs = nil
    super
  end

  test "each species is said with the lines written under its icon" do
    page.painted_pairs = ROWS
    assert_equal "#{species(:EEVEE)}. #{species(:VAPOREON)}, Water Stone. #{species(:UMBREON)}, High friendship (at night)",
                 page.page_text(Entry.new(:page_evolution, STAGES, ICONS), 4)
  end

  test "a species past the ten the page draws has no icon and is left out" do
    page.painted_pairs = []
    assert_equal "#{species(:EEVEE)}. #{species(:VAPOREON)}",
                 page.page_text(Entry.new(:page_evolution, STAGES, ICONS[0, 2]), 4)
  end

  test "any other page is core's" do
    page.painted_pairs = ROWS
    refute_includes page.page_text(Entry.new(:page_forms, STAGES, ICONS), 3).to_s, "Water Stone"
  end

  private

  def page; PokeAccess::PokedexInfoV21; end
  def species(id); PokeAccess::Data.species_name(id); end
end
