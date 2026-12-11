# The options screen's page tabs (core/menus/v22/options_v22.rb), in both shapes UI::OptionsVisuals takes: v22's, whose
# one bar is repainted by refresh_page_tabs and named by PAGE_HANDLERS, and Sky's backport, which paints through
# draw_page_tabs and names its pages by PageHandlers. The file's registration is evaluated over each shape in turn, as
# it would bind in its game; each class object keeps its own hook, and the name is left undefined afterwards.

# Sky's page registry down to its names: call answers a page's handler hash, its name a proc.
module PageHandlers
  NAMES = { :general => "General", :audio => "Audio", :graphics => "Gráficos", :sound_fx => "Efectos" }
  def self.call(_menu, page); NAMES[page] ? { :name => proc { NAMES[page] } } : nil; end
end unless defined?(PageHandlers)

module OptionsTabShapes
  PATH = File.join(Harness::ROOT, "core", "menus", "v22", "options_v22.rb")

  # Evaluates the file's tab registration at its own lines over UI::OptionsVisuals as it stands, then answers that
  # class and takes the name away again.
  def self.bind_current
    src = Harness.source(PATH)
    found = src.match(/^if PokeAccess::Engine\.has\?\("UI::OptionsVisuals#draw_page_tabs"\).*?^end\r?\n/m)
    eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
    UI.send(:remove_const, :OptionsVisuals)
  end
end

# v22's options visuals cut down to the tab bar: the first page on opening, set_page and the page turns refresh, and
# refresh repaints the bar through refresh_page_tabs, as the game's do.
class UI::OptionsVisuals
  PAGE_HANDLERS = {
    :gameplay => { :name => proc { "Juego" }, :order => 10 },
    :audio    => { :name => proc { "Sonido" }, :order => 20 },
    :graphics => { :name => proc { "Gráficos" }, :order => 30 },
    :controls => { :name => proc { "Controles" }, :order => 40 }
  }

  def initialize
    @page = all_pages.first
    refresh
  end

  def all_pages
    PAGE_HANDLERS.keys.sort_by { |k| PAGE_HANDLERS[k][:order] }
  end

  def set_page(value)
    return if @page == value
    @page = value
    refresh
  end

  def go_to_next_page
    pages = all_pages
    set_page(pages[(pages.index(@page) + 1) % pages.length])
  end

  def go_to_previous_page
    pages = all_pages
    set_page(pages[(pages.index(@page) - 1) % pages.length])
  end

  def refresh; refresh_page_tabs; end
  def refresh_page_tabs; end
end
OptionsTabShapes::V22 = OptionsTabShapes.bind_current

# Sky's backport: refresh_page_tabs paints the main bar through draw_page_tabs(pages, scroll, active); inside a plain
# submenu @page is the submenu's page while the bar still shows the main page it was opened from.
class UI::OptionsVisuals
  PAGES = [:general, :audio, :graphics]

  def initialize
    @menu = :options
    @page = PAGES.first
    @tab_scroll = 0
    @submenu_stack = []
    refresh
  end

  def all_pages; PAGES; end

  def set_page(value)
    return if @page == value
    @page = value
    refresh
  end

  def open_submenu(page)
    @submenu_stack.push(:page => @page)
    @page = page
    refresh
  end

  def refresh; refresh_page_tabs; end

  def refresh_page_tabs
    active_main_page = @submenu_stack.empty? ? @page : @submenu_stack.first[:page]
    draw_page_tabs(all_pages, @tab_scroll, active_main_page)
  end

  def draw_page_tabs(_pages, _tab_scroll, _active_page); end
end
OptionsTabShapes::SKY = OptionsTabShapes.bind_current

class OptionsV22TabsGdTest < PokeAccessTest
  test "v22's screen opens saying its first page's tab and its place, cutting in" do
    OptionsTabShapes::V22.new
    assert_equal [[tab("Juego", 1, 4), true]], SpeakCapture.log
  end

  test "turning v22's page says the new tab, both ways round" do
    vis = opened(OptionsTabShapes::V22)
    vis.go_to_next_page
    vis.go_to_previous_page
    vis.go_to_previous_page
    assert_equal [[tab("Sonido", 2, 4), true], [tab("Juego", 1, 4), true], [tab("Controles", 4, 4), true]],
                 SpeakCapture.log
  end

  test "v22 repainting the page it is on says nothing" do
    opened(OptionsTabShapes::V22).refresh
    assert_nothing_spoken
  end

  test "Sky's screen is still read through its own tab painter and page names" do
    vis = OptionsTabShapes::SKY.new
    vis.set_page(:graphics)
    assert_equal [[tab("General", 1, 3), true], [tab("Gráficos", 3, 3), true]], SpeakCapture.log
  end

  test "Sky inside a submenu repaints the main tab it came from without saying it again" do
    vis = opened(OptionsTabShapes::SKY)
    vis.open_submenu(:sound_fx)
    vis.refresh
    vis.refresh
    assert_nothing_spoken
  end

  private

  # A tab as the reader says it: its name, with its place among the pages.
  def tab(name, pos, total)
    PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:opt_tab_name, :name => name), pos, total)
  end

  # A screen of klass whose opening tab was said, the speech cleared.
  def opened(klass)
    vis = klass.new
    SpeakCapture.clear
    vis
  end
end
