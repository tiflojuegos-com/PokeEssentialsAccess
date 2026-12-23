# Kyu's list of autosave backups (plugins/kyu_backups.rb) and the load menu behind it, which Edas, Perseida and Awakening
# come back to with the list's rows in its window (PScreen_Load, pbStartLoadScreen), Vitro with its own.

# The load menu's command loop, one frame of it.
class PokemonLoadScene
  def pbChoose(commands)
    win = @sprites["cmdwindow"]
    win.commands = commands
    win.update
    win.index
  end
end

# Core's hook on that loop, which its load made before the method existed.
eval(Harness.source(File.join(Harness::ROOT, "core", "menus", "load.rb"))[/^# Back from the Mystery Gift.*?^end\n/m],
     TOPLEVEL_BINDING, "load.rb command loop")

kyu_backups_path = File.join(Harness::ROOT, "plugins", "kyu_backups.rb")
eval(Harness.source(kyu_backups_path), TOPLEVEL_BINDING, kyu_backups_path)

class KyuBackupsTest < PokeAccessTest
  MENU = ["Continuar", "Respaldo", "Partida Nueva"]
  BACKUPS = ["Pueblo Chizo - 10:00", "----------", "----------"]

  test "an empty slot of the list is said empty, and a backup as it is written" do
    list = Window_DrawableCommand.new(BACKUPS)
    list.update
    list.index = 1
    list.update
    assert_equal [BACKUPS[0], PokeAccess::I18n.t(:row_empty)], SpeakCapture.lines
  end

  test "back from the cancelled list the menu says its own row again, not the backup in its place" do
    scene = menu(1)
    assert_equal 1, scene.pbChoose(MENU)
    SpeakCapture.clear
    scene.pbChoose(BACKUPS)
    assert_equal ["Respaldo"], SpeakCapture.lines
    window(scene).index = 2
    window(scene).update
    assert_equal ["Respaldo", "Partida Nueva"], SpeakCapture.lines
  end

  test "a menu that comes back with its own rows says the one under the cursor again, behind what was said meanwhile" do
    scene = menu(1)
    2.times do
      scene.pbChoose(MENU)
      PokeAccess.speak("No hay regalos.", false)
    end
    assert_equal [["Respaldo", false], ["No hay regalos.", false]] * 2, SpeakCapture.log
  end

  test "a menu whose row was read before its loop starts does not say it twice" do
    scene = menu(1)
    window(scene).commands = MENU
    window(scene).update
    scene.pbChoose(MENU)
    assert_equal ["Respaldo"], SpeakCapture.lines
  end

  test "a scene that keeps no rows of its own takes the ones it is given" do
    scene = menu(0)
    scene.instance_variable_set(:@commands, nil)
    scene.pbChoose(BACKUPS)
    assert_equal [BACKUPS[0]], SpeakCapture.lines
  end

  private

  # The load scene with its panels made, its cursor on a row.
  def menu(index)
    scene = PokemonLoadScene.new
    win = Window_DrawableCommand.new([])
    win.index = index
    scene.instance_variable_set(:@commands, MENU)
    scene.instance_variable_set(:@sprites, { "cmdwindow" => win })
    scene
  end

  def window(scene)
    PokeAccess.sprite(scene, "cmdwindow")
  end
end
