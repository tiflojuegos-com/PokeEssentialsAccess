# The v22 Pokedex search (UI::PokedexVisuals#navigate_search), read off its cursor sprite in the older grid's words:
# each filter with its value and each button on the main page, a filter's page option by option with OK, Cancel and
# the blank cell, the height and weight sliders' stops, its "no match" message, and the list's row once it closes.
# The v22 search block of core/battle/v22/pokedex_v22.rb is evaluated over the stand-ins below so its hooks bind.

# v22's body colours and shapes (010_Data/002_PBS data), down to the ids the search lists and their names.
module GameData
  class BodyColor
    def self.keys; [:Red, :Blue]; end
    def self.get(id); new(id); end
    def initialize(id); @id = id; end
    def name; "Color#{@id}"; end
  end

  class BodyShape
    def self.keys; [:Head, :Serpentine, :Finned]; end
    def self.get(id); new(id); end
    def initialize(id); @id = id; end
    def name; "Shape#{@id}"; end
  end
end

# The search cursor (016_UI/003_UI_Pokedex_Main.rb): built with the visuals on index 0, before any search; its page
# and options set by the visuals, its index placed by both loops. Its bitmap and position are left out.
class UI::PokedexSearchCursor
  attr_accessor :options
  attr_writer :page

  def initialize(viewport = nil)
    @viewport = viewport
    @page = :search
    self.index = 0
  end

  def index=(value)
    @index = value
  end
end

# The search half of UI::PokedexVisuals, in the real call order. Divergences: no drawing, the type list is fixed, and
# the two loops run on_search and on_page (invented names) where the real ones read the input; move_cursor (invented)
# is the loop body that puts the cursor on a new index.
class UI::PokedexVisuals
  HEIGHT_INTERVALS = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
                      10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
                      20, 21, 22, 23, 24, 25, 30, 35, 40, 45,
                      50, 55, 60, 65, 70, 80, 90, 100, 999]
  WEIGHT_INTERVALS = [0, 5, 10, 15, 20, 25, 30, 35, 40, 45,
                      50, 55, 60, 70, 80, 90, 100, 110, 120, 140,
                      160, 180, 200, 250, 300, 350, 400, 500, 600, 700,
                      800, 900, 1000, 1250, 1500, 2000, 3000, 5000, 9999]
  SEARCH_TYPES = [:NORMAL, :FIRE, :WATER]

  attr_accessor :on_search, :on_page
  attr_reader :filters

  def initialize_search_sprites
    @sprites[:search_cursor] = UI::PokedexSearchCursor.new(@viewport)
  end

  def order_texts
    { :number => "Numerical", :alphabetical => "A to Z", :heaviest => "Heaviest", :lightest => "Lightest",
      :tallest => "Tallest", :shortest => "Smallest" }
  end

  def first_letter_texts
    ("A".."Z").to_a
  end

  def clear_filters
    @filters = { :sort_by => :number, :first_letter => nil, :type1 => nil, :type2 => nil, :min_height => nil,
                 :max_height => nil, :min_weight => nil, :max_weight => nil, :color => nil, :shape => nil }
  end

  def refresh; end

  def set_page(new_page)
    @page = new_page
    refresh
  end

  def show_message(text); text; end

  def navigate_search
    @search_index = 0
    @old_filters = @filters.clone
    set_page(:search)
    @sprites[:search_cursor].page = @page
    @sprites[:search_cursor].index = @search_index
    @on_search.call(self) if @on_search
    set_page(:main)
    :searched
  end

  def set_sub_search_initial_values(new_page)
    case new_page
    when :height
      @search_sub_index = 100 + (HEIGHT_INTERVALS.index(@filters[:max_height]) || (HEIGHT_INTERVALS.length - 1))
    when :weight
      @search_sub_index = 100 + (WEIGHT_INTERVALS.index(@filters[:max_weight]) || (WEIGHT_INTERVALS.length - 1))
    else
      @search_sub_index = 0
    end
    case new_page
    when :sort_by      then @sprites[:search_cursor].options = order_texts.keys
    when :first_letter then @sprites[:search_cursor].options = first_letter_texts
    when :type         then @sprites[:search_cursor].options = SEARCH_TYPES
    when :color        then @sprites[:search_cursor].options = GameData::BodyColor.keys
    when :shape        then @sprites[:search_cursor].options = GameData::BodyShape.keys
    end
  end

  def navigate_sub_search(new_page)
    set_sub_search_initial_values(new_page)
    set_page(new_page)
    @sprites[:search_cursor].page = @page
    @sprites[:search_cursor].index = @search_sub_index
    @on_page.call(self, new_page) if @on_page
    set_page(:search)
    @sprites[:search_cursor].page = @page
    @sprites[:search_cursor].index = @search_index
  end

  def move_cursor(index)
    if @page == :search
      @search_index = index
    else
      @search_sub_index = index
    end
    @sprites[:search_cursor].index = index
  end
end

dex_v22 = File.join(Harness::ROOT, "core", "battle", "v22", "pokedex_v22.rb")
dex_v22_src = Harness.source(dex_v22)
search_block = dex_v22_src.match(/^if PokeAccess::Engine\.has\?\("UI::PokedexSearchCursor"\).*?^end\r?\n/m)
eval(search_block[0], TOPLEVEL_BINDING, dex_v22, dex_v22_src[0, search_block.begin(0)].count("\n") + 1)

class DexSearchV22GdTest < PokeAccessTest
  test "opening the search says the order row with its value, then each row the cursor moves to" do
    vis = visuals
    assert_equal :searched, search(vis) { |v| [1, 2, 5, 6].each { |i| v.move_cursor(i) } }, "the loop keeps its return"
    assert_equal [row(:dxs_order, "Numerical"), row(:dxs_name, t(:dxs_unset)), row(:dxs_type, t(:dxs_unset)),
                  row(:dxs_color, t(:dxs_unset)), row(:dxs_shape, t(:dxs_unset))], search_lines
  end

  test "the buttons below the filters are said by their names" do
    search(visuals) { |v| [7, 8, 9].each { |i| v.move_cursor(i) } }
    assert_equal [row(:dxs_order, "Numerical"), t(:dxs_clear), t(:dxs_search), t(:dxs_cancel)], search_lines
  end

  test "the cursor built with the visuals and moved after the search closes says nothing" do
    vis = visuals
    search(vis)
    SpeakCapture.clear
    vis.sprites[:search_cursor].index = 3
    UI::PokedexSearchCursor.new.index = 1
    assert_nothing_spoken
  end

  test "each filter's set value is said in the page's words on its row" do
    vis = visuals
    vis.filters.update(:sort_by => :alphabetical, :first_letter => "B", :type1 => :FIRE, :type2 => :WATER,
                       :color => :Blue, :shape => :Head)
    search(vis) { |v| (1..6).each { |i| v.move_cursor(i) } }
    assert_equal [row(:dxs_order, "A to Z"), row(:dxs_name, "B"), row(:dxs_type, "TypeFIRE - TypeWATER"),
                  row(:dxs_height, t(:dxs_unset)), row(:dxs_weight, t(:dxs_unset)), row(:dxs_color, "ColorBlue"),
                  row(:dxs_shape, "ShapeHead")], search_lines
  end

  test "a height or weight range says both limits, an unset one at its slider's end" do
    vis = visuals
    vis.filters.update(:min_height => 5, :max_weight => 500)
    search(vis) { |v| [3, 4].each { |i| v.move_cursor(i) } }
    assert_equal [row(:dxs_height, "0.5 - 99.9"), row(:dxs_weight, "0.0 - 50.0")], search_lines.drop(1)
  end

  test "a filter's page says its options by name, the blank cell past them, then OK and Cancel" do
    search(visuals) do |v|
      v.move_cursor(5)
      v.on_page = lambda { |page_vis, _page| [1, 2, -2, -3].each { |i| page_vis.move_cursor(i) } }
      v.navigate_sub_search(:color)
    end
    said = ["ColorRed", "ColorBlue", chosen(t(:dxs_unset)), t(:dxs_ok), t(:dxs_cancel)].map { |o| row(:dxs_color, o) }
    assert_equal said.push(row(:dxs_color, t(:dxs_unset))), search_lines.drop(2)
  end

  test "the option chosen on a filter's page is said as it is, on opening, on choosing another and past it" do
    vis = visuals
    vis.filters.update(:color => :Red)
    search(vis) do |v|
      v.move_cursor(5)
      v.on_page = lambda do |page_vis, _page|
        page_vis.move_cursor(1)
        2.times { choose(page_vis, :color, :Blue) }
        [2, 0, 1].each { |i| page_vis.move_cursor(i) }
      end
      v.navigate_sub_search(:color)
    end
    said = [chosen("ColorRed"), "ColorBlue", chosen("ColorBlue"), t(:dxs_unset), "ColorRed", chosen("ColorBlue")]
    assert_equal said.map { |o| row(:dxs_color, o) }, search_lines[2..-2]
    assert_equal row(:dxs_color, "ColorBlue"), search_lines.last, "the filter's row, back on the main page"
  end

  test "both types chosen are said so, one let go no longer, and the blank cell only with none left" do
    vis = visuals
    vis.filters.update(:type1 => :FIRE, :type2 => :WATER)
    search(vis) do |v|
      v.on_page = lambda do |page_vis, _page|
        [1, 2].each { |i| page_vis.move_cursor(i) }
        choose(page_vis, :type2, nil)
        page_vis.move_cursor(3)
        choose(page_vis, :type1, nil)
      end
      v.navigate_sub_search(:type)
    end
    said = ["TypeNORMAL", chosen("TypeFIRE"), chosen("TypeWATER"), "TypeWATER", t(:dxs_unset), chosen(t(:dxs_unset))]
    assert_equal said.map { |o| row(:dxs_type, o) }, search_lines[1, 6]
  end

  test "a page closed with its choice undone says its row and not the option let go" do
    search(visuals) do |v|
      v.move_cursor(5)
      v.on_page = lambda do |page_vis, _page|
        choose(page_vis, :color, :Red)
        page_vis.filters.update(:color => nil)
      end
      v.navigate_sub_search(:color)
    end
    assert_equal [row(:dxs_color, "ColorRed"), row(:dxs_color, chosen("ColorRed")), row(:dxs_color, t(:dxs_unset))],
                 search_lines.drop(2)
  end

  test "each grid page names its options: the orders, the letters, the types and the shapes" do
    said = { :sort_by => "A to Z", :first_letter => "B", :type => "TypeFIRE", :shape => "ShapeSerpentine" }
    titles = { :sort_by => :dxs_order, :first_letter => :dxs_name, :type => :dxs_type, :shape => :dxs_shape }
    said.each do |page, option|
      SpeakCapture.clear
      search(visuals) do |v|
        v.on_page = lambda { |page_vis, _page| page_vis.move_cursor(1) }
        v.navigate_sub_search(page)
      end
      assert_equal row(titles[page], option), search_lines[2], page.to_s
    end
  end

  test "back on the main page the row is said with the value it has, changed or not, queued" do
    search(visuals) do |v|
      v.move_cursor(2)
      v.on_page = lambda { |page_vis, _page| page_vis.filters.update(:type1 => :FIRE) }
      v.navigate_sub_search(:type)
      v.on_page = nil
      v.navigate_sub_search(:type)
    end
    fire = row(:dxs_type, "TypeFIRE")
    assert_equal [row(:dxs_type, t(:dxs_unset)), row(:dxs_type, "TypeNORMAL"), fire, row(:dxs_type, "TypeNORMAL"), fire],
                 search_lines.drop(1)
    assert_equal [[fire, false]] * 2, SpeakCapture.log.select { |line, _| line == fire }
  end

  test "the height page opens on the max slider let go, and each stop is said as the sliders move" do
    search(visuals) do |v|
      v.move_cursor(3)
      v.on_page = lambda do |page_vis, _page|
        slide(page_vis, :max_height, 100, 137)
        page_vis.move_cursor(0)
        slide(page_vis, :min_height, 1, 1)
        page_vis.move_cursor(-2)
      end
      v.navigate_sub_search(:height)
    end
    assert_equal [row(:dxs_height, max(t(:dxs_no_limit))), row(:dxs_height, max("10.0")),
                  row(:dxs_height, min(t(:dxs_no_limit))), row(:dxs_height, min("0.1")), row(:dxs_height, t(:dxs_ok)), row(:dxs_height, "0.1 - 10.0")],
                 search_lines.drop(2)
  end

  test "the weight page's max slider let go at its top and the min slider at zero are said as no limit" do
    search(visuals) do |v|
      v.move_cursor(4)
      v.on_page = lambda do |page_vis, _page|
        page_vis.move_cursor(0)
        slide(page_vis, :min_weight, 5, 1)
      end
      v.navigate_sub_search(:weight)
    end
    assert_equal [row(:dxs_weight, max(t(:dxs_no_limit))), row(:dxs_weight, min(t(:dxs_no_limit))),
                  row(:dxs_weight, min("0.5")),
                  row(:dxs_weight, "0.5 - 999.9")], search_lines.drop(2)
  end

  test "the no-match message is said while searching, and the visuals' other messages are left to their screen" do
    vis = visuals
    search(vis) { |v| v.show_message("No matching Pokémon were found.") }
    vis.show_message("Outside the search")
    assert_equal ["No matching Pokémon were found."], SpeakCapture.lines.select { |l| l =~ /match|Outside/ }
  end

  test "once the search closes, the list's focused species is said with the results on show" do
    with_pokedex(fake_dex([:BULBASAUR], [:BULBASAUR])) { search(visuals) }
    assert_equal ["SpeciesBULBASAUR, #{t(:dex_caught)}", true], SpeakCapture.log.last
  end

  private

  # A slider's value after the limit it sets.
  def min(value); "#{t(:dxs_min)}, #{value}"; end
  def max(value); "#{t(:dxs_max)}, #{value}"; end

  # A Pokedex list on Bulbasaur with its search cursor built and its filters clear, as v22's initialize leaves them.
  def visuals
    vis = UI::PokedexVisuals.new([:BULBASAUR])
    vis.initialize_search_sprites
    vis.clear_filters
    vis
  end

  # Runs the search with the block as what the player does inside its loop.
  def search(vis, &moves)
    vis.on_search = moves
    vis.navigate_search
  end

  # An option as its page says it when it is the chosen one.
  def chosen(option); "#{option}, #{t(:dxs_chosen)}"; end

  # What the confirm button does on an option: its filter set and the page drawn again, the cursor where it was.
  def choose(vis, filter, value)
    vis.filters[filter] = value
    vis.refresh
  end

  # What a slider's arrow does: the filter set to the next stop and the cursor put on it.
  def slide(vis, filter, value, index)
    vis.filters[filter] = value
    vis.move_cursor(index)
  end

  # The spoken lines but the list's row the search ends on.
  def search_lines
    SpeakCapture.lines.reject { |l| l.start_with?("Species") || l == t(:dex_unknown) }
  end

  def row(label_key, value)
    "#{t(label_key)}, #{value}"
  end

  # A pokedex owning and seeing the given species.
  def fake_dex(owned, seen)
    dex = Object.new
    dex.define_singleton_method(:owned?) { |species| owned.include?(species) }
    dex.define_singleton_method(:seen?) { |species| seen.include?(species) }
    dex
  end

  # Runs the block with $player's pokedex swapped for dex.
  def with_pokedex(dex)
    previous = $player.pokedex
    $player.instance_variable_set(:@dex, dex)
    yield
  ensure
    $player.instance_variable_set(:@dex, previous)
  end

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end
end
