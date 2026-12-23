# The options screen's page tabs (core/menus/v22/options_v22.rb), in both shapes UI::OptionsVisuals takes: v22's, whose
# one bar is repainted by refresh_page_tabs and named by PAGE_HANDLERS, and Sky's backport, which paints through
# draw_page_tabs and names its pages by PageHandlers. The file's registration is evaluated over each shape in turn, as
# it would bind in its game; each class object keeps its own hook, and the name is left undefined afterwards. The cursor
# going back to the tabs and a control's new key, the same in both, are bound on v22's.

# Sky's page registry down to its names: call answers a page's handler hash, its name a proc.
module PageHandlers
  NAMES = { :general => "General", :audio => "Audio", :graphics => "Gráficos", :sound_fx => "Efectos" }
  def self.call(_menu, page); NAMES[page] ? { :name => proc { NAMES[page] } } : nil; end
end unless defined?(PageHandlers)

module OptionsTabShapes
  PATH = File.join(Harness::ROOT, "core", "menus", "v22", "options_v22.rb")

  # Evaluates the file's tab registration at its own lines over UI::OptionsVisuals as it stands, then answers that
  # class and takes the name away again.
  def self.bind_current(*more)
    src = Harness.source(PATH)
    [/^if PokeAccess::Engine\.has\?\("UI::OptionsVisuals#draw_page_tabs"\).*?^end\r?\n/m, *more].each do |pattern|
      found = src.match(pattern)
      eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
    end
    UI.send(:remove_const, :OptionsVisuals)
  end
end

# v22's options visuals cut down to the tab bar: the first page on opening, set_page and the page turns refresh, and
# refresh repaints the bar through refresh_page_tabs, as the game's do. index is the options list's row, -1 on the tabs;
# the loop tells a move of the cursor again after set_index has.
class UI::OptionsVisuals
  PAGE_HANDLERS = {
    :gameplay => { :name => proc { "Juego" }, :order => 10 },
    :audio    => { :name => proc { "Sonido" }, :order => 20 },
    :graphics => { :name => proc { "Gráficos" }, :order => 30 },
    :controls => { :name => proc { "Controles" }, :order => 40 }
  }

  # A list whose row says its name as it is focused.
  List = Struct.new(:index)

  attr_reader :sprites, :asked

  def initialize
    @sprites = { :options_list => List.new(-1), :speech_box => Struct.new(:text).new("Cambia el estilo.") }
    @page = all_pages.first
    refresh
  end

  def index; @sprites[:options_list].index; end

  def set_index(value)
    old_index = index
    @sprites[:options_list].index = value
    2.times { refresh_on_index_changed(old_index) }
  end

  def refresh_on_index_changed(_old_index); refresh_selected_option; end
  def refresh_selected_option; end
  def change_key_or_button; @asked = SpeakCapture.log.dup; end
  def dispose; end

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
OptionsTabShapes::V22 = OptionsTabShapes.bind_current(
  /^PokeAccess::Hooks\.after_hook\("UI::OptionsVisuals", :refresh_on_index_changed.*?^end\r?\n/m,
  /^PokeAccess::Hooks\.around_hook\("UI::OptionsVisuals", :change_key_or_button.*?^end\r?\n/m,
  /^PokeAccess::Hooks\.after_hook\("UI::OptionsVisuals", :refresh_selected_option.*?^end\r?\n/m,
  /^PokeAccess::Hooks\.clear_info_on\("UI::OptionsVisuals", :dispose\)\r?\n/
)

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

  test "back from an option to the tabs the page's tab is said again, once and queued" do
    vis = opened(OptionsTabShapes::V22)
    vis.go_to_next_page
    vis.set_index(0)
    PokeAccess.speak("Volumen: 80", true)
    vis.set_index(1)
    PokeAccess.speak("Efectos: 60", true)
    SpeakCapture.clear
    vis.set_index(-1)
    assert_equal [[tab("Sonido", 2, 4), false]], SpeakCapture.log
  end

  test "going down from the tabs says no tab" do
    opened(OptionsTabShapes::V22).set_index(0)
    assert_nothing_spoken
  end

  test "a control asks for its key before it waits for it" do
    vis = opened(OptionsTabShapes::V22)
    vis.change_key_or_button
    assert_equal [["Press a key or Esc to cancel.", true]], vis.asked
  end

  test "the info key has the focused option's description until the screen closes" do
    vis = opened(OptionsTabShapes::V22)
    vis.set_index(0)
    assert_equal "Cambia el estilo.", PokeAccess::Info.info_text
    vis.dispose
    assert_nil PokeAccess::Info.info_text
  end

  test "a control says its key and its button by the game's names, and dashes where it has none" do
    names = { [:KP_1, :keyboard] => "Num 1", [:DPAD_UP, :gamepad] => "D Up" }
    with_key_names(names) do
      assert_equal ["Num 1, D Up", "---, D Up", "Num 1, ---"],
                   [[:KP_1, :DPAD_UP], [nil, :DPAD_UP], [:KP_1, nil]].map { |pair| control(pair) }
    end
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

  # The value said for a control bound to pair.
  def control(pair)
    win = Object.new
    win.instance_variable_set(:@values, [pair])
    PokeAccess::OptionsV22.value_text(win, 0, :type => :control)
  end

  # Runs the block with v22's Input.key_name answering names by [key, type].
  def with_key_names(names)
    Input.define_singleton_method(:key_name) { |key, type = :keyboard| names.fetch([key, type]) }
    yield
  ensure
    Input.singleton_class.send(:remove_method, :key_name)
  end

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
