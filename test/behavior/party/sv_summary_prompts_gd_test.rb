# The SV Summary Screen's key buttons, whose key is a picture, and its item and ability panels, which say what they
# paint on their loop's first frame: title, name and description, then the Close button behind its key; the reader is
# loaded again over the screen stubbed here, as hooks bind at load.
class PokemonSummary_Scene
  # The button's picture and its text, as the plugin paints them.
  def drawButton(overlay, x, y, text, type)
    pbDrawImagePositions(overlay, [["Graphics/UI/Summary/button_desc", x, y, 0, 24 * type, 84, 24]])
    pbDrawTextPositions(overlay, [[text, x + 92, y + 4]])
    :button_drawn
  end

  def pbItemPrompt
    drawButton(nil, 180, 276, "Cerrar", 2)
    pbDrawTextPositions(nil, [["Objeto Equipado", 232, 86], ["Baya Zidra", 232, 118]])
    drawTextEx(nil, 50, 152, 416, 4, "Restaura PS cuando quedan pocos.")
    Input.update
    :closed
  end

  def pbAbilityPrompt
    drawButton(nil, 180, 276, "Cerrar", 2)
    pbDrawTextPositions(nil, [["Habilidad", 256, 86], ["Electricidad Estatica", 256, 118]])
    drawTextEx(nil, 50, 152, 416, 4, "Puede paralizar al contacto.")
    Input.update
    :closed
  end
end
sv_prompts = File.join(Harness::ROOT, "plugins", "sv_summary_prompts.rb")
begin
  verbose = $VERBOSE
  $VERBOSE = nil
  eval(Harness.source(sv_prompts), TOPLEVEL_BINDING, sv_prompts)
ensure
  $VERBOSE = verbose
end

class SvSummaryPromptsGdTest < PokeAccessTest
  test "the item panel says its title, the item and its description, then the Close button, interrupting" do
    scene.pbItemPrompt
    assert_equal [["Objeto Equipado. Baya Zidra. Restaura PS cuando quedan pocos. #{close}", true]], SpeakCapture.log
  end

  test "the ability panel says its title, the ability and its description, then the Close button" do
    scene.pbAbilityPrompt
    assert_equal [["Habilidad. Electricidad Estatica. Puede paralizar al contacto. #{close}", true]], SpeakCapture.log
  end

  test "with the hints left out, the Close button is left out" do
    PokeAccess::Config.verbosity = :brief
    scene.pbItemPrompt
    assert_equal [["Objeto Equipado. Baya Zidra. Restaura PS cuando quedan pocos.", true]], SpeakCapture.log
  end

  test "the frames after the panel's first say nothing" do
    scene.pbItemPrompt
    SpeakCapture.clear
    Input.update
    assert_nothing_spoken
  end

  test "a panel that paints nothing says nothing" do
    PokeAccess::SVSummaryPrompts.arm
    Input.update
    assert_nothing_spoken
  end

  test "the panels return what the game's do" do
    assert_equal [:closed, :closed], [scene.pbItemPrompt, scene.pbAbilityPrompt]
  end

  test "a button's text is captured behind the key its picture draws, in its place, and its paint answers the same" do
    PokeAccess::PaintCapture.arm(:sv_button)
    pbDrawTextPositions(nil, [["Ataque", 40, 100]])
    answer = scene.drawButton(nil, 220, 306, "Detalles", 1)
    assert_equal [:button_drawn, ["Ataque", "[D] Detalles"]], [answer, PokeAccess::PaintCapture.take(:sv_button)]
  end

  test "a button of a frame the picture does not have keeps its text alone" do
    PokeAccess::PaintCapture.arm(:sv_button)
    scene.drawButton(nil, 220, 306, "Detalles", 7)
    assert_equal ["Detalles"], PokeAccess::PaintCapture.take(:sv_button)
  end

  private

  # The Close button as a hint of its key.
  def close; PokeAccess::KeyHints.localize("[X] Cerrar"); end

  def scene
    PokemonSummary_Scene.new(Poke.build(:name => "Chispa"))
  end
end
