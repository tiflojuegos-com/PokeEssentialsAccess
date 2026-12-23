# The v22 Pokedex entry (UI::PokedexEntryVisuals) in the v21 pages' words. Its area page: the zone line, then the town
# map's names for the squares the region's encounter maps light, top row first and once each; "Area unknown" in the
# game's words when the region lights nothing, the region's name first when several are unlocked, and the page said
# again for the region the chooser switches to. Its forms page: the form shown, and each one moved to, by the name
# painted under it. Its info page: the types it draws for a species owned. The entry block of core/battle/v22/pokedex_v22.rb is evaluated over
# the stand-in below so its hooks bind.

# A v22 town map (GameData::TownMap) down to what the page reads: its name and its points, hashes with :position and
# :real_name.
PokedexAreaV22TownMap = Struct.new(:name, :points)

# The entry visuals (016_UI/004_UI_Pokedex_Entry.rb) in the real call order. Divergences: no drawing; the town maps,
# the unlocked regions, each species' encounter maps ([region][map id, [[x, y], ...]], as get_encounter_maps builds
# them) and the chooser's answer come from class-level tables (invented names) instead of the game's data and input.
class UI::PokedexEntryVisuals < UI::BaseVisuals
  PAGES = [:info, :area, :forms]

  class << self
    attr_accessor :town_maps, :unlocked, :encounters, :answer, :forms, :owned
  end

  attr_reader :index, :region

  def initialize(dex, initial_index = 0, mode = :normal, region = -1)
    super()
    @dex = dex
    @index = initial_index
    @mode = mode
    @page = PAGES.first
    @unlocked_regions = self.class.unlocked
    @region = (region < 0 || !@unlocked_regions.include?(region)) ? @unlocked_regions.first : region
    @town_map_data = self.class.town_maps[@region]
    set_species
  end

  def set_species
    @species = @dex[@index].is_a?(Array) ? @dex[@index][1] : @dex[@index]
    @species_data = GameData::Species.get(@species)
    @viewable_forms = self.class.forms || []
    @form_index = 0
    get_encounter_maps
  end

  def owned_species?; self.class.owned; end

  def refresh_shown_form; end

  # The forms page's browsing over those moves of the cursor, drawn on entry, on each move and on leaving, when alone
  # the species' data follows the form.
  def navigate_forms(moves)
    refresh_shown_form
    moves.each do |by|
      @form_index += by
      refresh_shown_form
    end
    @species_data = GameData::Species.get(@species)
    refresh_shown_form
    refresh
  end

  def get_encounter_maps
    @encounter_maps = self.class.encounters[@species] || []
  end

  def go_to_next_page
    at = PAGES.index(@page)
    return if at >= PAGES.length - 1
    @page = PAGES[at + 1]
    refresh
  end

  def go_to_previous_page
    at = PAGES.index(@page)
    return if at == 0
    @page = PAGES[at - 1]
    refresh
  end

  def set_dex_index(new_index)
    return if @index == new_index
    @index = new_index
    set_species
    refresh
  end

  def choose_region
    new_region = self.class.answer
    return if !new_region || new_region < 0 || new_region == @region
    @region = new_region
    @town_map_data = self.class.town_maps[@region]
    refresh
  end
end

dex_entry_v22 = File.join(Harness::ROOT, "core", "battle", "v22", "pokedex_v22.rb")
dex_entry_v22_src = Harness.source(dex_entry_v22)
entry_block = dex_entry_v22_src.match(/^if PokeAccess::Engine\.has\?\("UI::PokedexEntryVisuals"\).*?^end\r?\n/m)
eval(entry_block[0], TOPLEVEL_BINDING, dex_entry_v22, dex_entry_v22_src[0, entry_block.begin(0)].count("\n") + 1)

class PokedexAreaV22GdTest < PokeAccessTest
  KANTO = PokedexAreaV22TownMap.new("Kanto", [
    { :position => [3, 2], :real_name => "Ruta 1" }, { :position => [4, 2], :real_name => "Ruta 1" },
    { :position => [10, 5], :real_name => "Bosque" }, { :position => [6, 1], :real_name => "Cabo Lejano" }
  ])
  JOHTO = PokedexAreaV22TownMap.new("Johto", [{ :position => [1, 1], :real_name => "Cueva Unión" }])
  # Pikachu on three Kanto maps, listed bottom row first, one of them two squares of one place and one on a square
  # without a point; and on one Johto map. Rattata nowhere.
  ENCOUNTERS = { :PIKACHU => [[[2, [[10, 5]]], [1, [[3, 2], [4, 2]]], [4, [[6, 1], [7, 1]]]], [[3, [[1, 1]]]]] }

  def setup
    super
    UI::PokedexEntryVisuals.town_maps = { 0 => KANTO, 1 => JOHTO }
    UI::PokedexEntryVisuals.unlocked = [0]
    UI::PokedexEntryVisuals.encounters = ENCOUNTERS
    UI::PokedexEntryVisuals.answer = nil
    UI::PokedexEntryVisuals.forms = nil
    UI::PokedexEntryVisuals.owned = false
  end

  test "the area page names the places its region's encounter maps light, top row first, once each" do
    area_of(:PIKACHU)
    assert_equal [zone("SpeciesPIKACHU", "placeCabo Lejano, placeRuta 1, placeBosque")], SpeakCapture.lines
  end

  test "a species the region lights nowhere is said with the page's own Area unknown" do
    area_of(:RATTATA)
    assert_equal ["#{t(:pdx_zone, :name => 'SpeciesRATTATA')}. Area unknown"], SpeakCapture.lines
  end

  test "with several regions unlocked, the region the page paints leads the line" do
    UI::PokedexEntryVisuals.unlocked = [0, 1]
    area_of(:PIKACHU)
    assert_equal ["Kanto. #{zone('SpeciesPIKACHU', 'placeCabo Lejano, placeRuta 1, placeBosque')}"], SpeakCapture.lines
  end

  test "the region the chooser switches to is said with its own places" do
    UI::PokedexEntryVisuals.unlocked = [0, 1]
    vis = area_of(:PIKACHU)
    SpeakCapture.clear
    UI::PokedexEntryVisuals.answer = 1
    vis.choose_region
    assert_equal ["Johto. #{zone('SpeciesPIKACHU', 'placeCueva Unión')}"], SpeakCapture.lines
  end

  test "the area page redrawn on the same species and region is not said again" do
    vis = area_of(:PIKACHU)
    SpeakCapture.clear
    vis.set_dex_index(0)
    UI::PokedexEntryVisuals.answer = 0
    vis.choose_region
    assert_nothing_spoken
  end

  test "the next species is said on the area page with its own places" do
    vis = area_of(:PIKACHU, :RATTATA)
    SpeakCapture.clear
    vis.set_dex_index(1)
    assert_equal ["#{t(:pdx_zone, :name => 'SpeciesRATTATA')}. Area unknown"], SpeakCapture.lines
  end

  test "the forms page says the form shown by its painted name, then each one moved to, its shiny as such" do
    UI::PokedexEntryVisuals.forms = [["Male", 0, 0, false], ["Male", 0, 0, true], ["Female", 1, 0, false]]
    vis = area_of(:PIKACHU)
    SpeakCapture.clear
    vis.go_to_next_page
    vis.navigate_forms([1, 1])
    male, female = %w[Male Female].map { |f| t(:pdx_form, :name => "SpeciesPIKACHU", :f => f) }
    assert_equal [male, "#{male}, #{t(:pk_shiny)}", female], SpeakCapture.lines
  end

  test "the info page says the types it draws for a species owned, and for one only seen that it is not caught" do
    said = [true, false].map do |owned|
      UI::PokedexEntryVisuals.owned = owned
      vis = area_of(:PIKACHU)
      SpeakCapture.clear
      vis.go_to_previous_page
      SpeakCapture.lines.join
    end
    types = t(:pdx_type, :t => GameData::Species.get(:PIKACHU).types.map { |ty| GameData::Type.get(ty).name }.join(" "))
    assert_includes said[0], types
    refute_includes said[1], types
    assert_includes said[1], t(:pdx_not_caught)
  end

  private

  # An entry opened on the first species, turned to its area page, with only that page's line left to hear.
  def area_of(*species)
    vis = UI::PokedexEntryVisuals.new(species.each_with_index.map { |sp, i| [i + 1, sp] })
    SpeakCapture.clear
    vis.go_to_next_page
    vis
  end

  # The zone line followed by the places, as the v21 page says them.
  def zone(name, places)
    "#{t(:pdx_zone, :name => name)}. #{t(:pdx_places, :list => places)}"
  end

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end
end
