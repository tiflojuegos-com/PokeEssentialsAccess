# The PC of Reborn, Desolation and Rejuvenation as its box takes the keys: Desolation and Rejuvenation paint the slot's
# panel again there, where core reads it, and Reborn does not (its Storage.rb leaves the call out). In the three each square
# is said once as the PC opens and as the cursor moves, and again on the way back from a menu.
Harness.load_common("rv_common")

# The PC's scene as the three write it: opening paints the panel, and the box's loop starts from the slot kept in
# @selection, then paints it at each move.
class RvStorageScene
  attr_accessor :walk

  def initialize(storage, screen)
    @storage = storage; @screen = screen; @selection = 0; @walk = []; @aMultiSelectedMons = []
  end

  def pbStartBox(_screen, _command); pbUpdateOverlay(@selection); end

  # The loop, its keys the slots of walk in turn, then the button on the last.
  def pbSelectBoxInternal(_party)
    selection = @selection
    entered(selection)
    @walk.each do |slot|
      selection = slot
      pbUpdateOverlay(selection)
    end
    @walk = []
    @selection = selection
    [@storage.currentBox, selection]
  end

  def pbSelectPartyInternal(_party, _depositing); nil; end
  def pbUpdateOverlay(_selection, _party = nil); nil; end
  def pbSetQuickSwap(value); @quickswap = value; end
end

# Desolation's and Rejuvenation's: the panel painted as the loop starts.
class RvStorageRepainting < RvStorageScene
  def entered(selection); pbUpdateOverlay(selection); end
end

# Reborn's: the call left out.
class RvStorageSilent < RvStorageScene
  def entered(_selection); nil; end
end

# The screen's grabs with Ctrl held, of a slot and of the whole box.
class RvStorageScreen
  attr_accessor :held, :scene
  alias pbHeldPokemon held

  def pbHold(selected, multimove = false)
    list = @scene.instance_variable_get(:@aMultiSelectedMons)
    left = list.reject { |entry| entry == selected }
    left.push(selected) if left.length == list.length
    @scene.instance_variable_set(:@aMultiSelectedMons, left) if multimove
  end

  def selectAll; [[0, 0], [0, 1]].each { |slot| pbHold(slot, true) }; end
end

Harness.named(:PokemonStorageScene => RvStorageRepainting, :PokemonStorageScreen => RvStorageScreen) do
  Harness.evaluate("core/party/gen6/party_g6.rb")
  PokeAccess::StorageRV.bind
end
Harness.named(:PokemonStorageScene => RvStorageSilent) do
  Harness.evaluate("core/party/gen6/party_g6.rb")
  Harness.evaluate("games/reborn/storage.rb")
end

class RvStorageTest < PokeAccessTest
  T = PokeAccess::I18n
  GAMES = { "Reborn" => RvStorageSilent, "Desolation and Rejuvenation" => RvStorageRepainting }

  # The storage as the reader asks it: storage[box] a box, storage[box, index] a slot's Pokemon.
  Storage = Struct.new(:mons, :currentBox) do
    def [](box, index = nil); index.nil? ? Struct.new(:name).new("Box #{box + 1}") : mons[[box, index]]; end
  end

  test "opening the PC says the first square once, its box before it" do
    each_game do |scene, game|
      scene.pbStartBox(nil, 0)
      scene.pbSelectBoxInternal([])
      assert_equal ["Box 1. #{mon('Bulba', 1)}"], SpeakCapture.lines, game
    end
  end

  test "each square the cursor moves over is said once" do
    each_game do |scene, game|
      open(scene)
      scene.walk = [1, 2, 1]
      scene.pbSelectBoxInternal([])
      assert_equal [mon("Char", 2), empty(3), mon("Char", 2)], SpeakCapture.lines, game
    end
  end

  test "back from a menu the square is said again, once" do
    each_game do |scene, game|
      open(scene)
      PokeAccess.speak("Cancel", true)
      SpeakCapture.clear
      2.times { scene.pbSelectBoxInternal([]) }
      assert_equal [[mon("Bulba", 1), true]], SpeakCapture.log, game
    end
  end

  test "with a Pokemon just picked up the square says where it would go, and once left there who is in it" do
    each_game do |scene, game, screen|
      storage = scene.instance_variable_get(:@storage)
      open(scene)
      screen.held = storage.mons.delete([0, 0])
      scene.pbSelectBoxInternal([])
      storage.mons[[0, 0]] = screen.held
      screen.held = nil
      scene.pbSelectBoxInternal([])
      assert_equal [T.t(:pc_place, :held => "Bulba \xE2\x99\x82") + place(1), mon("Bulba", 1)], SpeakCapture.lines, game
    end
  end

  test "a box jumped to from its name is said by it" do
    each_game do |scene, game|
      open(scene)
      scene.walk = [-1]
      scene.pbSelectBoxInternal([])
      PokeAccess.speak("Jump", true)
      scene.instance_variable_get(:@storage).currentBox = 1
      SpeakCapture.clear
      scene.pbSelectBoxInternal([])
      assert_equal [PokeAccess::Party.box_row("Box 2")], SpeakCapture.lines, game
    end
  end

  test "a square marked with Ctrl, or the whole box, says the mark and not the square after it" do
    each_game do |scene, game, screen|
      open(scene)
      grabs = [lambda { screen.pbHold([0, 0], true) }, lambda { screen.pbHold([0, 0], true) }, lambda { screen.selectAll }]
      said = grabs.map do |grab|
        SpeakCapture.clear
        grab.call
        scene.pbSelectBoxInternal([])
        SpeakCapture.lines
      end
      assert_equal [[T.t(:rv_pc_marked)], [T.t(:rv_pc_unmarked)], [T.t(:rv_pc_all_marked, :n => 2)]], said, game
    end
  end

  test "after a grab with Ctrl, Ctrl+T says the square as it is marked now" do
    each_game do |scene, game, screen|
      open(scene)
      rows = Array.new(2) do
        screen.pbHold([0, 0], true)
        PokeAccess::Info.row_text
      end
      assert_equal ["#{mon('Bulba', 1)}, #{T.t(:rv_pc_marked)}", mon("Bulba", 1)], rows, game
    end
  end

  private

  # Runs the block with each game's PC over a box with a Pokemon in its first two slots, the speech empty: the scene, the
  # game's name and the screen.
  def each_game
    GAMES.each do |game, cls|
      screen = RvStorageScreen.new
      mons = { [0, 0] => Poke.build(:name => "Bulba", :level => 5), [0, 1] => Poke.build(:name => "Char", :level => 9) }
      screen.scene = cls.new(Storage.new(mons, 0), screen)
      SpeakCapture.clear
      yield screen.scene, game, screen
    end
  end

  # The PC opened, its first reading cleared.
  def open(scene)
    scene.pbStartBox(nil, 0)
    scene.pbSelectBoxInternal([])
    SpeakCapture.clear
  end

  def place(col); T.t(:pc_pos, :row => 1, :col => col); end
  def empty(col); T.t(:pc_empty) + place(col); end

  # A Pokemon's square in the first row, at its column.
  def mon(name, col)
    level = { "Bulba" => 5, "Char" => 9 }[name]
    [T.t(:pc_slot, :name => "#{name} \xE2\x99\x82", :level => level) + place(col), T.t(:pc_ability, :a => "Habilidad1"),
     T.t(:pc_no_item)].join(", ")
  end
end
