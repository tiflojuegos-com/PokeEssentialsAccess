# The v22 prompts that paint their question through the visuals, past UI::BaseScreen#show_choice_message
# (core/menus/v22/screen_v22.rb): show_menu, also behind show_choice_from_menu_handler, and the price-multiplied quantity
# prompt; and the party screen's help line (UI::PartyVisuals#set_help_text). Their hooks are evaluated again over these
# stand-ins of the game's methods so they bind.
module UI
  # v22's BaseScreen methods down to what they hand on: show_menu passes its question to the visuals, the handler menu
  # asks show_menu only when it brings a question and show_choice otherwise.
  class BaseScreen
    def show_menu(text, options, initial_index = 0, align: :horizontal, cmd_side: :right)
      [text, options, initial_index, align, cmd_side]
    end

    def show_choice(options, _initial_index = 0); options; end

    def show_choice_from_menu_handler(menu_handler_id, message = nil)
      commands = { :summary => "#{menu_handler_id} summary", :cancel => "Cancel" }
      return show_menu(message, commands) if message
      show_choice(commands)
    end

    def choose_number_as_money_multiplier(_help_text, _money_per_unit, _maximum, init_value = 1); init_value; end
  end

  # The help line as v22's party visuals take it: the text goes into its help window.
  class PartyVisuals
    def set_help_text(text); @help_text = text; end
  end
end

class ScreenV22PromptsGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "core", "menus", "v22", "screen_v22.rb")

  # v22's party screen, whose show_menu hides its help line around the base one, as UI::Party does.
  class PartyScreen < UI::BaseScreen
    def show_menu(text, options, index = 0, align: :horizontal, cmd_side: :right)
      super(text, options, index, align: align, cmd_side: cmd_side)
    end
  end

  # Evaluates the registration the pattern finds in the file at its own lines, binding it to the classes as they stand.
  def self.register(pattern)
    src = Harness.source(PATH)
    found = src.match(pattern)
    eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
  end
  private_class_method :register
  register(/^  \[:show_menu, :choose_number_as_money_multiplier\]\.each do.*?^  end\r?\n/m)
  register(/^PokeAccess::Hooks\.after_hook\("UI::PartyVisuals".*?^end if [^\n]*\n/m)

  test "a menu's question is said, queued, and the menu still answers what the screen answers" do
    ret = UI::BaseScreen.new.show_menu("¿Qué hacer con Pika?", ["Datos", "Salir"], 1, align: :vertical)
    assert_equal [["¿Qué hacer con Pika?", false]], SpeakCapture.log
    assert_equal ["¿Qué hacer con Pika?", ["Datos", "Salir"], 1, :vertical, :right], ret
  end

  test "a screen whose show_menu wraps the base one says its question once" do
    PartyScreen.new.show_menu("¿Qué hacer con Pika?", ["Datos", "Salir"])
    assert_equal [["¿Qué hacer con Pika?", false]], SpeakCapture.log
  end

  test "a handler menu that brings a question says it" do
    UI::BaseScreen.new.show_choice_from_menu_handler(:party_screen_interact, "¿Qué hacer con un objeto?")
    assert_equal [["¿Qué hacer con un objeto?", false]], SpeakCapture.log
  end

  test "a handler menu with no question says nothing of its own" do
    UI::BaseScreen.new.show_choice_from_menu_handler(:party_screen_interact)
    assert_nothing_spoken
  end

  test "the price-multiplied quantity prompt says its question, queued, and still answers the quantity" do
    assert_equal 1, UI::BaseScreen.new.choose_number_as_money_multiplier("¿Cuántas Pociones quieres?", 300, 10)
    assert_equal [["¿Cuántas Pociones quieres?", false]], SpeakCapture.log
  end

  test "the party's help line is said, queued, as the screen sets it" do
    UI::PartyVisuals.new([]).set_help_text("Elige un Pokémon.")
    assert_equal [["Elige un Pokémon.", false]], SpeakCapture.log
  end

  test "the party's help line set again unchanged says nothing, and a new one is said" do
    vis = UI::PartyVisuals.new([])
    vis.set_help_text("Elige un Pokémon.")
    SpeakCapture.clear
    vis.set_help_text("Elige un Pokémon.")
    assert_nothing_spoken
    vis.set_help_text("¿Adónde lo mueves?")
    assert_equal [["¿Adónde lo mueves?", false]], SpeakCapture.log
  end
end
