# The options screen's rows (core/menus/options.rb), each row past the options as painted, and the change of the
# focused row's value; back on it from a submenu, on the load screen from the options, or on the Pokegear from an app,
# the focused row is said again.

# An RMXP-style Pokegear (Uranium's kind): every frame of its loop reselects its buttons, and its apps open in place,
# inside that loop.
class Scene_Pokegear
  def initialize(names); @buttons = names.map { |n| PokegearButton.new(n) }; @index = 0; end
  def update; @buttons.each_with_index { |b, i| b.selected = (i == @index) }; end
end

# Sevii's options list: two rows past the options, Set Controls and then the exit row.
class SeviiOptionsWindow < Window_PokemonOption
  def drawItem(index, count, rect)
    @exit_word = index == @options.length ? "Set Controls" : "Cancel"
    super
  end
  def refresh; (@options.length + 2).times { |i| drawItem(i, @options.length + 2, nil) }; end
end

class MenuReturnsGdTest < PokeAccessTest
  test "the last row says the word the screen paints there" do
    win = options([ButtonOption.new("System & Audio")], "Confirm")
    win.refresh
    assert_equal "Confirm", focused(win, 1)
  end

  test "a submenu row says its name alone" do
    assert_equal "System & Audio", focused(options([ButtonOption.new("System & Audio")]), 0)
  end

  test "a valued row keeps its value" do
    win = options([ButtonOption.new("System & Audio"), EnumOption.new("Text Speed", ["Slow", "Fast"])])
    win[1] = 1
    assert_equal "Text Speed: Fast", focused(win, 1)
  end

  test "each row past the options says the word painted there, as Sevii paints Set Controls before Cancel" do
    win = SeviiOptionsWindow.new([EnumOption.new("Text Speed", ["Slow", "Fast"])])
    win.refresh
    assert_equal ["Set Controls", "Cancel"], [focused(win, 1), focused(win, 2)]
  end

  test "back on the load screen from the options, its focused command is said again, queued" do
    win = Window_CommandPokemon.new(["Continue", "New Game", "Options"])
    win.index = 2
    win.update
    SpeakCapture.clear
    PokemonOption_Scene.new.pbEndScene
    win.update
    win.update
    assert_equal [["Options", false]], SpeakCapture.log
  end

  test "an unpainted last row answers nothing twice, so the reader asks again, then the mod's own word" do
    win = options([])
    assert_equal [nil, nil, PokeAccess::I18n.t(:sm_exit), PokeAccess::I18n.t(:sm_exit)], Array.new(4) { focused(win, 0) }
  end

  test "a change of the focused row's value says the new value alone, interrupting" do
    win = valued_options
    win.update
    SpeakCapture.clear
    win[0] = 1
    win.update
    assert_equal [["Fast", true]], SpeakCapture.log
  end

  test "a value whose setter rewrites another row says that row too, queued, once the screen repaints it" do
    win = valued_options
    win.update
    SpeakCapture.clear
    win[0] = 1
    win.update
    win[1] = 1
    2.times { win.update }
    assert_equal [["Fast", true], ["Frame: Dos", false]], SpeakCapture.log
  end

  test "a window given another option list says none of its rows as rewritten" do
    win = valued_options
    win.update
    SpeakCapture.clear
    other = [EnumOption.new("Text Speed", ["Slow", "Fast"]), EnumOption.new("Sound", ["Off", "On"])]
    win.instance_variable_set(:@options, other)
    win[1] = 1
    win.update
    assert_nothing_spoken
  end

  test "a valued row updated without a change says nothing more" do
    win = valued_options
    win.update
    SpeakCapture.clear
    win.update
    assert_nothing_spoken
  end

  test "a move to another valued row says that row, not a change of value" do
    win = valued_options
    win.update
    SpeakCapture.clear
    win.index = 1
    win.update
    assert_equal [["Frame: Uno", true]], SpeakCapture.log
  end

  test "a value changed while the window is not active is not said" do
    win = valued_options
    win.update
    SpeakCapture.clear
    win.active = false
    win[0] = 1
    win.update
    assert_nothing_spoken
  end

  test "back from a submenu the focused row is said again, once, queued as on opening" do
    win = options([ButtonOption.new("System & Audio"), ButtonOption.new("Gameplay")])
    win.update
    assert_equal [["System & Audio", false]], SpeakCapture.log, "the opening row"
    SpeakCapture.clear
    win.update
    assert_nothing_spoken "silent while nothing moves"
    PokemonOption_Scene.new.pbEndScene
    win.update
    win.update
    assert_equal [["System & Audio", false]], SpeakCapture.log, "the submenu closed: the row once more"
    SpeakCapture.clear
    win.update
    assert_nothing_spoken "and not on the frames after"
  end

  test "both info keys follow the focused Pokegear button and the return from an app" do
    PokeAccess::Info.set_info(:text, "Trainer card", "Trainer card")
    gear = PokemonPokegear_Scene.new(["Map", "Questlog"])
    gear.pbStartScene
    assert_equal ["Map", "Map"], keys_now
    gear.index = 1
    gear.pbUpdate
    assert_equal ["Questlog", "Questlog"], keys_now
    gear.pbScene
    PokeAccess::Info.set_info(:text, "Ongoing: 0", "Ongoing: 0")
    gear.pbUpdate
    assert_equal "Ongoing: 0", PokeAccess::Info.info_text, "a repeated selection preserves the app's info"
    gear.pbScene
    assert_equal ["Questlog", "Questlog"], keys_now
  end

  test "a Pokegear with a clock keeps it on the info key whichever button has the focus, which Ctrl+T says" do
    gear = PokemonPokegear_Scene.new(["Map", "Phone"])
    gear.pbStartScene
    PokeAccess::PokegearWatch.opened(clocked(gear, "Sunday 10:42:13"))
    heard = [keys_now]
    gear.index = 1
    gear.pbUpdate
    heard << keys_now
    PokeAccess::PokegearWatch.ticked(clocked(gear, "Sunday 10:43:00"))
    heard << keys_now
    assert_equal [["Sunday 10:42", "Map"], ["Sunday 10:42", "Phone"], ["Sunday 10:43", "Phone"]], heard
    PokemonPokegear_Scene.new(["Map"]).pbStartScene
    assert_equal ["Map", "Map"], keys_now, "a Pokegear opened with no clock"
  end

  test "closing the Pokegear restores the parent menu's info and row" do
    screen = Class.new do
      def pbStartScreen
        PokemonPokegear_Scene.new(["Map"]).pbStartScene
        PokeAccess::Info.clear_text
        :closed
      end
    end
    with_files("core/menus/v21/ui_v21.rb", named: { :PokemonPokegearScreen => screen }) do
      PokeAccess::Info.set_info(:text, "Trainer card", "Pokegear, 4 of 7")
      assert_equal :closed, screen.new.pbStartScreen
      assert_equal ["Trainer card", "Pokegear, 4 of 7"], keys_now
      assert_equal ["Map"], SpeakCapture.lines
    end
  end

  test "back from an app the Pokegear says the focused option again" do
    gear = PokemonPokegear_Scene.new(["Map", "Phone"])
    gear.pbStartScene
    gear.pbScene
    assert_equal [["Map", true]], SpeakCapture.log, "the opening and its first loop say the option once"
    SpeakCapture.clear
    gear.pbScene
    assert_equal [["Map", true]], SpeakCapture.log, "the loop entered again after an app says it again"
  end

  test "back on an RMXP-style Pokegear from an app opened in place, the focused option is said again" do
    gear = Scene_Pokegear.new(["Map", "Phone"])
    with_scene(gear) do
      gear.update
      SpeakCapture.clear
      PokeAccess::Info.set_info(:text, "App", "App")
      app_returns
      gear.update
    end
    assert_equal [["Map", true]], SpeakCapture.log
    assert_equal ["Map", "Map"], keys_now
  end

  test "a return while the running scene is not the Pokegear leaves its option unsaid" do
    gear = Scene_Pokegear.new(["Map", "Phone"])
    gear.update
    SpeakCapture.clear
    with_scene(Object.new) { app_returns }
    gear.update
    assert_nothing_spoken
  end

  private

  # What the info key and Ctrl+T say now.
  def keys_now; [PokeAccess::Info.info_text, PokeAccess::Info.row_text]; end

  # The Pokegear with date painted by its watch.
  def clocked(gear, date)
    gear.instance_variable_set(:@date_string, date)
    gear
  end

  # Runs the block with scene as the running $scene, the one before it put back after.
  def with_scene(scene)
    was = $scene
    $scene = scene
    yield
  ensure
    $scene = was
  end

  # An app's screen closing back to its caller, no other subscreen open: the outermost return seam fires its
  # listeners. The return nesting is put at rest before and after.
  def app_returns
    PokeAccess::MenuReturn.reset_nesting
    PokeAccess::MenuReturn.enter!
    PokeAccess::MenuReturn.leave!
  ensure
    PokeAccess::MenuReturn.reset_nesting
  end

  # An options window over rows, its last row painting exit_word.
  def options(rows, exit_word = "Close")
    Window_PokemonOption.new(rows, exit_word)
  end

  # An options window over two valued rows, Text Speed (Slow or Fast) and Frame (Uno or Dos), on the first.
  def valued_options
    options([EnumOption.new("Text Speed", ["Slow", "Fast"]), EnumOption.new("Frame", ["Uno", "Dos"])])
  end

  # What the reader says for the row at index.
  def focused(win, index)
    win.index = index
    PokeAccess::Menus.focused_text(win)
  end
end
