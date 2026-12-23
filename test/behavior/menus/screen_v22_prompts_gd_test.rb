# The v22 prompts that paint their question through the visuals, past UI::BaseScreen#show_choice_message
# (core/menus/v22/screen_v22.rb): show_menu, also behind show_choice_from_menu_handler, the price-multiplied quantity
# prompt and the Pokedex entry's question of a region; the list of Pokedexes on coming back to it; and the party screen's
# help line (UI::PartyVisuals#set_help_text). Their hooks are evaluated again over these stand-ins of the game's methods
# so they bind.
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

  # The entry's area page asks which region's map to see through a choice message of its own.
  class PokedexEntryVisuals < BaseVisuals
    def show_choice_message(text, _options, index = 0); [text, index]; end
  end

  # v22's list of Pokedexes, a command window its loop makes active.
  class PokedexDexesVisuals < BaseVisuals
    def initialize(names)
      super()
      @sprites[:dex_list] = Window_CommandPokemon.new(names)
    end

    def navigate; @sprites[:dex_list].update; end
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
  register(/^PokeAccess::Hooks\.before_hook\("UI::PokedexEntryVisuals".*?^end\r?\n/m)
  register(/^PokeAccess::Hooks\.before_hook\("UI::PokedexDexesVisuals".*?^end\r?\n/m)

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

  test "the question of which region's map to see is said" do
    assert_equal ["Which region?", 1], UI::PokedexEntryVisuals.allocate.show_choice_message("Which region?", %w[Kanto Johto], 1)
    assert_equal [["Which region?", false]], SpeakCapture.log
  end

  test "the list of Pokedexes says its row once on opening, and again on coming back from the one chosen" do
    vis = UI::PokedexDexesVisuals.new(["Kanto", "Johto"])
    vis.update_visuals
    vis.navigate
    assert_equal ["Kanto"], SpeakCapture.lines.map { |l| l[/Kanto|Johto/] }
    vis.navigate
    assert_equal ["Kanto"] * 2, SpeakCapture.lines.map { |l| l[/Kanto|Johto/] }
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
