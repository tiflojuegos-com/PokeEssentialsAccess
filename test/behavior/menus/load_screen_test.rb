# The list of saves the load menu of the older multi-save games opens (core/menus/load_screen.rb), with no command window:
# the first save as it opens, each one the cursor moves to, and the normal and automatic halves of one.

# The load scene's list as those games write it (Pokemon Z, Opalo, Iberia, Armonia): each save is [slot, name, has a
# normal save, has an autosave, its date, the autosave's date].
class PokemonLoadScene
  def pbDrawSaveCommands(savefiles)
    @savefiles = savefiles
    pbDrawTextPositions(nil, savefiles.map { |f| [f[1], 0, 0, 0, nil, nil] })
  end

  def pbMoveSaveSel(index); @index = index; end

  def pbChooseAutoSubFile(_index, slot)
    @sprites ||= {}
    return if @sprites["autosavefile"]
    @sprites["autosavefile"] = Object.new
    pbDrawTextPositions(nil, [[@savefiles[slot][1], 0, 30], ["Normal Save", 55, 140], ["Autosave", 350, 140],
                              [@savefiles[slot][4], 30, 163], [@savefiles[slot][5], 315, 163]])
  end
end

# The reader's hooks on that list, which core's own load made before the methods existed; the name of the save on offer,
# after them in the file, was bound then.
load_screen_path = File.join(Harness::ROOT, "core", "menus", "load_screen.rb")
eval(Harness.source(load_screen_path)[/\A.*?(?=^# The name of the save on offer)/m], TOPLEVEL_BINDING, load_screen_path)

class LoadScreenTest < PokeAccessTest
  SAVES = [[0, "Partida 1", true, true, "12/05 18:30", "12/05 19:02"], [1, "Partida 2", true, false, "01/02 09:00", nil]]

  test "the list says its first save as it opens, queued, then each one the cursor moves to, interrupting" do
    scene = opened
    scene.pbMoveSaveSel(1)
    scene.pbMoveSaveSel(0)
    assert_equal [["Partida 1", false], ["Partida 2", true], ["Partida 1", true]], SpeakCapture.log
  end

  test "a save without a name, or a place past the list, says nothing" do
    scene = PokemonLoadScene.new
    scene.pbDrawSaveCommands([[0, "", true, false, "", nil]])
    scene.pbMoveSaveSel(4)
    assert_nothing_spoken
  end

  test "a save with an autosave says its name and normal half, queued, then each half it moves to with its date" do
    scene = opened
    SpeakCapture.clear
    [0, 1, 0].each { |half| scene.pbChooseAutoSubFile(half, 0) }
    normal = "Partida 1. Normal Save, 12/05 18:30"
    assert_equal [[normal, false], ["Autosave, 12/05 19:02", true], [normal, true]], SpeakCapture.log
  end

  private

  # The load scene with its list of saves open.
  def opened
    scene = PokemonLoadScene.new
    scene.pbDrawSaveCommands(SAVES)
    scene
  end
end
