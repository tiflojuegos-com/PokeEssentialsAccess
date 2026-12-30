# The stock options scene draws a sample speech frame in the textbox. It only has help when the text really
# describes the option. Both keys should still be able to repeat the focused row.
class OptionReadbackGdTest < PokeAccessTest
  Info = PokeAccess::Info
  Box = Struct.new(:text)

  test "the first row, changes in place, enum labels and the painted exit are available without help" do
    scene, win = options
    win[0] = 100
    scene.pbUpdate
    assert_readback("Music Volume: 100")
    win[0] = 90
    scene.pbUpdate
    assert_readback("Music Volume: 90")
    win.index = 1
    scene.pbUpdate
    assert_readback("Text Speed: Normal")
    win.index = 2
    scene.pbUpdate
    assert_readback("Salir")
    scene.pbEndScene
    assert_nil Info.info_text
    assert_nil Info.row_text
  end

  test "a proven description stays on T; Ctrl+T follows the row even when the description stays the same" do
    scene, win = options
    scene.pbUpdate
    box = scene.instance_variable_get(:@sprites)["textbox"]
    box.text = "Ajusta el volumen."
    scene.pbUpdate
    assert_equal box.text, Info.info_text
    win[0] = 50
    scene.pbUpdate
    assert_equal box.text, Info.info_text
    assert_equal "Music Volume: 50", Info.row_text
    box.text = ""
    win.index = 2
    scene.pbUpdate
    assert_readback("Salir")
  end

  test "a sample changing with its value is not read as help" do
    scene, win = options
    scene.pbUpdate
    win[0] = 60
    scene.instance_variable_get(:@sprites)["textbox"].text = "Speech frame 2."
    scene.pbUpdate
    assert_readback("Music Volume: 60")
  end

  test "a sample written again the frame after a value changed is not read as help" do
    scene, win = options
    scene.pbUpdate
    win[0] = 60
    scene.pbUpdate
    scene.instance_variable_get(:@sprites)["textbox"].text = "Sample 1."
    2.times { scene.pbUpdate }
    assert_readback("Music Volume: 60")
  end

  test "an inactive option does not take the info keys from its submenu" do
    scene, win = options
    scene.pbUpdate
    win.active = false
    Info.set_info(:text, "Submenu", "Button")
    scene.pbUpdate
    assert_equal "Submenu", Info.info_text
    assert_equal "Button", Info.row_text
  end

  private

  def options
    scene = PokemonOption_Scene.new
    win = Window_PokemonOption.new([SliderOption.new("Music Volume", 0, 100),
                                    EnumOption.new("Text Speed", ["Normal", "Fast"])], "Salir")
    win.refresh
    scene.instance_variable_set(:@sprites, { "option" => win, "textbox" => Box.new("Speech frame 1.") })
    Info.set_info(nil, nil)
    [scene, win]
  end

  def assert_readback(line)
    assert_equal line, Info.info_text
    assert_equal line, Info.row_text
  end
end
