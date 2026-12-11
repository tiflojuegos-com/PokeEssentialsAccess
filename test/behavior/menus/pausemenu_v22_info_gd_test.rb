# The v22 pause menu's info box (UI::PauseMenuVisuals#show_info: Safari steps and balls, the contest's catch), read as
# the older pause menus read theirs, queued, with the first command queued behind it instead of cutting it. Its hook
# is evaluated again over a stand-in of the game's method so it binds.
module UI
  # The info box as v22's pause visuals take it: the text goes into its own window.
  class PauseMenuVisuals
    def show_info(text); @info_text = text; end
  end
end

class PausemenuV22InfoGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "core", "menus", "v22", "pausemenu_v22.rb")
  COMMANDS = [[:pokedex, :pokemon, :bag], ["Pokedex", "Pokemon", "Bolsa"]].freeze
  SAFARI = "Pasos: 120/600\nBalls: 30"

  # Evaluates the file's show_info registration at its own lines, binding it to the screen's class as it stands.
  def self.register_hook
    src = Harness.source(PATH)
    found = src.match(/^  PokeAccess::Hooks\.before_hook\("UI::PauseMenuVisuals", :show_info.*?^  end\r?\n/m)
    eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
  end
  private_class_method :register_hook
  register_hook

  test "the info box is said queued, a piece per line" do
    menu.show_info(SAFARI)
    assert_equal [["Pasos: 120/600, Balls: 30", false]], SpeakCapture.log
  end

  test "the contest's catch joins a heading to the line under it" do
    menu.show_info("Capturado:\nCaterpie\nBalls: 12")
    assert_equal [["Capturado: Caterpie, Balls: 12", false]], SpeakCapture.log
  end

  test "the first command after the info box queues behind it" do
    vis = menu
    vis.show_info(SAFARI)
    vis.update_visuals
    assert_equal [["Pasos: 120/600, Balls: 30", false], ["Pokedex", false]], SpeakCapture.log
  end

  test "a later move cuts in again" do
    vis = menu
    vis.show_info(SAFARI)
    vis.update_visuals
    SpeakCapture.clear
    vis.sprites[:commands].index = 2
    vis.update_visuals
    assert_equal [["Bolsa", true]], SpeakCapture.log
  end

  test "the box shown again on returning from a screen leaves the next move cutting in" do
    vis = menu
    vis.update_visuals
    vis.show_info(SAFARI)
    vis.update_visuals
    SpeakCapture.clear
    vis.sprites[:commands].index = 1
    vis.update_visuals
    assert_equal [["Pokemon", true]], SpeakCapture.log
  end

  test "an empty box says nothing and leaves the first command cutting in" do
    vis = menu
    vis.show_info("")
    vis.update_visuals
    assert_equal [["Pokedex", true]], SpeakCapture.log
  end

  private

  # A pause menu with COMMANDS set, its cursor on the first.
  def menu
    vis = UI::PauseMenuVisuals.new
    vis.set_commands(COMMANDS)
    vis
  end
end
