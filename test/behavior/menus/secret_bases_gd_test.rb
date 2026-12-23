# Secret bases in the gamedata pass: the decoration shops' prompts, money and descriptions, both copies' category and
# decoration lists and the info key they fill, and what the decorating screen's cursor says of its tile.
module GameData
  # The decorations the tests place: a Pikachu cushion (1x1, set on top), a red mat (2x2) and a desk (2x1) from the
  # tileset, a tall doll (1x2) that is an event's sprite, with no tile offset, a box whose size reads as nothing and a
  # piece without a name.
  class SecretBaseDecoration
    ROWS = { :PIKACHUCUSHION => ["Cojín Pikachu", [1, 1], :decor, 12], :REDMAT => ["Alfombra roja", [2, 2], :mat, 40],
             :DESK => ["Escritorio", [2, 1], :floor, 45], :BIGDOLL => ["Muñeco grande", [1, 2], :floor, nil],
             :ODDBOX => ["Caja rara", nil, :floor, 3], :NONAME => ["", [1, 1], :floor, 0] }
    def self.get(id); ROWS[id] ? new(id) : raise(ArgumentError, "no decoration #{id}"); end
    def initialize(id); @id = id; end
    def name; ROWS[@id][0]; end
    def tile_size; ROWS[@id][1]; end
    def permission; ROWS[@id][2]; end
    def tile_offset; ROWS[@id][3]; end
    def description; "#{name}, para la base."; end
  end

  # Royal's wall and floor decorations, a list of their own.
  class SecretBaseDecorationParedSuelo
    def self.get(id); id == :BRICKWALL ? new : raise(ArgumentError, "no wall #{id}"); end
    def name; "Pared de ladrillo"; end
    def description; "Una pared de ladrillo."; end
  end
end unless defined?(GameData::SecretBaseDecoration)

# The base's decoration bag of each copy, as the plugin and Royal's fork name their categories.
module SecretBag
  def self.pocket_count; 2; end
  def self.pocket_names; ["Sillas", ""]; end
end

module SecretBagParedesSuelos
  def self.pocket_count; 1; end
  def self.pocket_names; ["Paredes"]; end
end

# The category and decoration lists of both copies, which the plugin reads by class name.
class Window_BasePocketsList < Window_DrawableCommand
  def initialize(bag); super([]); @bag = bag; end
end

class Window_BasePocketsListParedSuelo < Window_DrawableCommand
  def initialize(bag); super([]); @bag = bag; end
end

class Window_BaseDecorationsList < Window_DrawableCommand
  def initialize(bag, pocket); super([]); @bag = bag; @pocket = pocket; end
  def pocket=(pocket); @pocket = pocket; self.index = 0; end
  def item; (@bag.pockets[@pocket][self.index] || [])[0]; end
  def describe; item ? GameData::SecretBaseDecoration.get(item).description : "Go back to the previous menu."; end
end

class Window_BaseDecorationsParedSueloList < Window_DrawableCommand
  def initialize(bag, pocket); super([]); @bag = bag; @pocket = pocket; end
end

# The decorating screen: the cursor's tile, the decoration in hand ([id] while placing, nil while removing) and the
# base; each of its loops runs pbUpdate. This one has no check of its own before placing.
class PlaceDecoration_Scene
  def initialize(x, y, item = nil, base = nil); @cursor_x = x; @cursor_y = y; @item = item; @base = base; end
  def move(x, y); @cursor_x = x; @cursor_y = y; end
  def pbUpdate; :updated; end
end

# The scenes of the two decoration lists as both copies script them: the category window and the decoration window, left
# awake but for the one whose loop runs, and the loops themselves; keys holds what the player presses, one a frame.
[:SecretBag_Scene, :SecretBagParedSuelo_Scene].each do |name|
  Object.const_set(name, Class.new do
    attr_reader :sprites, :bag
    attr_accessor :keys
    def initialize(pockets = nil, decorations = nil, bag = nil)
      @sprites = { "pocketlistwindow" => pockets, "decorlistwindow" => decorations }
      @bag = bag
    end

    def pbUpdate; @sprites.each_value { |w| w.update if w }; end
    def pbShowPocket(text); text; end
    def pbHidePocket; end
    def pbShowDescription(text); text; end
    def pbEndScene; :closed; end

    def pbDisplay
      pbUpdate
      yield if block_given?
    ensure
      pbUpdate
    end

    def frame(win)
      pbUpdate
      key = @keys.shift || :back
      win.index += 1 if key == :down
      key
    end

    def running(key)
      was = @sprites.map { |_k, w| w.active }
      @sprites.each { |k, w| w.active = (k == key) }
      yield
    ensure
      @sprites.values.each_with_index { |w, i| w.active = was[i] }
    end

    def choose_pocket(win)
      running("pocketlistwindow") do
        loop do
          key = frame(win)
          return nil if key == :back
          next unless key == :use
          return win.index if @bag.current_pocket_size(win.index + 1) > 0
          pbDisplay { SpeakCapture.log.push(["There are no decorations.", false]) }
        end
      end
    end

    def choose_decoration(win)
      running("decorlistwindow") do
        loop do
          old = win.index
          key = frame(win)
          pbShowDescription(win.describe) if win.index != old
          return -1 if key == :back
          return win.item.nil? ? -1 : win.index if key == :use
        end
      end
    end

    def pbChooseItem(continue_selection = false)
      pockets = @sprites["pocketlistwindow"]
      decorations = @sprites["decorlistwindow"]
      pbHidePocket unless continue_selection
      pocket = continue_selection ? pockets.index : nil
      loop do
        pocket ||= choose_pocket(pockets)
        return [-1, -1] if pocket.nil?
        kept = decorations.index
        decorations.pocket = pocket + 1
        decorations.index = kept if continue_selection
        pbShowPocket("")
        pbShowDescription(decorations.describe)
        chosen = choose_decoration(decorations)
        return [pocket + 1, chosen] if chosen >= 0
        pbHidePocket
        pocket = nil
        continue_selection = false
      end
    end
  end)
end

# No stub has the decorating screen or the list scenes, so the plugin's hooks on them, evaluated at boot, bound nothing:
# those registrations (from the decorating screen's hook to the shop's) are evaluated once more over the classes above.
secret_bases_path = File.join(Harness::ROOT, "plugins", "secret_bases.rb")
secret_bases_src = Harness.source(secret_bases_path)
secret_bases_at = secret_bases_src.index(/^PokeAccess::Hooks\.after_hook\("PlaceDecoration_Scene"/)
secret_bases_end = secret_bases_src.index(/^%w\[SecretBaseMart_Scene/)
eval(secret_bases_src[secret_bases_at...secret_bases_end], TOPLEVEL_BINDING, secret_bases_path,
     secret_bases_src[0, secret_bases_at].count("\n") + 1)

class SecretBasesGdTest < PokeAccessTest
  # The base's bag: pockets of [decoration, count] rows, each category's [count, maximum], and the placed slots.
  class BaseBag
    attr_reader :pockets
    def initialize(pockets = {}, sizes = {}, placed = []); @pockets = pockets; @sizes = sizes; @placed = placed; end
    def current_pocket_size(pocket); (@sizes[pocket] || [])[0]; end
    def max_pocket_size(pocket); (@sizes[pocket] || [])[1]; end
    def is_placed?(_pocket, i); @placed.include?(i); end
  end

  # A bag as the game keeps it: rows of [decoration, place in the base or -1], with no maximum.
  LiveBag = Struct.new(:pockets) do
    def current_pocket_size(pocket); pockets[pocket].length; end
    def max_pocket_size(_pocket); -1; end
    def is_placed?(pocket, i); pockets[pocket][i][1] >= 0; end
  end

  # A bag that counts a category's decorations but keeps no maximum for it.
  class UncappedBag
    def current_pocket_size(_pocket); 3; end
  end

  # A bag that lists its decorations but cannot tell which are placed in the base.
  PlainBag = Struct.new(:pockets)

  # The shop's adapter: each decoration's name and the description the buy list shows beside it.
  class ShopAdapter
    ROWS = { :DESK => ["Escritorio", "Un escritorio pequeño."], :CHAIR => ["Silla", "Una silla."],
             :PLANT => ["Planta", ""] }
    def getDisplayName(item); ROWS[item][0]; end
    def getDescription(item); ROWS[item][1]; end
  end

  # The decorating screen of a copy that checks a tile before placing, refusing the blocked ones.
  class CheckingScene < PlaceDecoration_Scene
    def initialize(x, y, item, blocked = []); super(x, y, item); @blocked = blocked; end
    def can_place_here?(_data, x, y); !@blocked.include?([x, y]); end
  end

  Base = Struct.new(:decorations)
  ItemList = Struct.new(:item)
  LEAVE = "Go back to the previous menu."
  QUESTION = "¿Así que quieres Cojín Pikachu?\nSerían $300. ¿Te parece bien?"

  test "says the shop's question before its choices, keeping the shop's answer" do
    assert_equal true, SecretBaseMart_Scene.new("$1.500").pbConfirm(QUESTION)
    assert_equal [[PokeAccess.clean(QUESTION), false]], SpeakCapture.log
  end

  test "says the shop's results as it shows them, queued" do
    shop = SecretBaseMart_Scene.new("$1.500")
    shop.pbDisplayPaused("¡Gracias!\nTe lo enviaré al PC de tu casa.")
    shop.pbDisplay("No tienes suficiente dinero.")
    assert_equal [[PokeAccess.clean("¡Gracias!\nTe lo enviaré al PC de tu casa."), false],
                  ["No tienes suficiente dinero.", false]], SpeakCapture.log
  end

  test "says the money on the shop's first frame, queued, and the frame runs as it would" do
    assert_equal :updated, SecretBaseMart_Scene.new("$1.500").update
    assert_equal [[money("$1.500"), false]], SpeakCapture.log
  end

  test "says the money no more while it stays the same" do
    shop = SecretBaseMart_Scene.new("$1.500")
    shop.update
    SpeakCapture.clear
    shop.update
    assert_nothing_spoken
  end

  test "says the money again when a purchase changes it" do
    shop = SecretBaseMart_Scene.new("$1.500")
    shop.update
    shop.sprites["moneywindow"].text = "Dinero:\r\n<r>$1.200"
    SpeakCapture.clear
    shop.update
    assert_equal [[money("$1.200"), false]], SpeakCapture.log
  end

  test "says nothing while the money window is hidden" do
    shop = SecretBaseMart_Scene.new("$1.500")
    shop.update
    shop.sprites["moneywindow"].visible = false
    shop.sprites["moneywindow"].text = "Dinero:\r\n<r>$1.000"
    SpeakCapture.clear
    shop.update
    assert_nothing_spoken
  end

  test "says nothing for a money window that cannot tell whether it shows" do
    shop = SecretBaseMart_Scene.new("$1.500")
    shop.sprites["moneywindow"] = Struct.new(:text).new("Dinero:\r\n<r>$700")
    shop.update
    assert_nothing_spoken
  end

  test "says the focused decoration's description after its row, queued, in full" do
    shop_on(:DESK).update
    assert_equal [["Un escritorio pequeño.", false]], SpeakCapture.log
  end

  test "keeps the decoration's name and description for the info key" do
    shop_on(:DESK).update
    assert_equal "Escritorio. Un escritorio pequeño.", PokeAccess::Info.info_text
  end

  test "adds the description to the row Ctrl+T repeats" do
    PokeAccess::Info.set_info(:item, :DESK, "Escritorio, $45")
    shop_on(:DESK).update
    assert_equal "Escritorio, $45. Un escritorio pequeño.", PokeAccess::Info.row_text
  end

  test "says a decoration's description once while it stays focused" do
    shop = shop_on(:DESK)
    shop.update
    SpeakCapture.clear
    shop.update
    assert_nothing_spoken
  end

  test "says the next decoration's description as the focus moves to it, the info key taking it up" do
    shop = shop_on(:DESK)
    shop.update
    shop.sprites["itemwindow"].item = :CHAIR
    SpeakCapture.clear
    shop.update
    assert_equal [["Una silla.", false]], SpeakCapture.log
    assert_equal "Silla. Una silla.", PokeAccess::Info.info_text
  end

  test "below full, keeps the description for the info key without saying it" do
    PokeAccess::Config.verbosity = :medium
    shop_on(:CHAIR).update
    assert_nothing_spoken
    assert_equal "Silla. Una silla.", PokeAccess::Info.info_text
  end

  test "says nothing for a decoration without a description" do
    shop_on(:PLANT).update
    assert_nothing_spoken
    assert_nil PokeAccess::Info.info_text
  end

  test "leaves descriptions to the base's own list while selling" do
    shop = shop_on(:DESK)
    shop.instance_variable_set(:@subscene, Object.new)
    shop.update
    assert_nothing_spoken
  end

  test "the row that leaves the shop says its own line once the list redraws, never the last piece's, and keeps it" do
    [SecretBaseMart_Scene, SecretBaseMartParedSuelo_Scene].each do |mart|
      shop = shop_on(:CHAIR, mart)
      shop.sprites["itemtextwindow"] = FakeTextWin.new("Una silla.")
      shop.instance_variable_set(:@leave, "Dejar de comprar.")
      shop.update
      SpeakCapture.clear
      shop.sprites["itemwindow"].item = nil
      shop.update
      assert_nothing_spoken
      2.times { shop.pbRefresh }
      shop.update
      assert_equal [["Dejar de comprar.", false]], SpeakCapture.log, mart.name
      assert_equal "Dejar de comprar.", PokeAccess::Info.info_text, mart.name
      shop.sprites["itemwindow"].item = :CHAIR
      shop.update
      assert_equal ["Dejar de comprar.", "Una silla."], SpeakCapture.lines, "back on the piece"
      SpeakCapture.clear
    end
  end

  test "both shops say the row under their cursor again as a question gives the list the keys back, not on a first read" do
    [SecretBaseMart_Scene, SecretBaseMartParedSuelo_Scene].each do |mart|
      shop = shop_on(:DESK, mart)
      list = shop.sprites["itemwindow"]
      { :cmd_focus => [0], :cmd_seq => PokeAccess.spoken_seq }.each { |slot, v| PokeAccess::Cursor.store(list, slot, v) }
      shop.pbChooseBuyItem
      refute PokeAccess::Cursor.pending?(list, :cmd_focus), "#{mart.name}: nothing said since it was read"
      shop.pbConfirm("¿Comprar en #{mart.name}?")
      shop.pbChooseBuyItem
      assert PokeAccess::Cursor.pending?(list, :cmd_focus), "#{mart.name}: back from its question"
    end
  end

  test "Royal's wall and floor shop says its question, its money and the focused piece's description like the other" do
    shop = shop_on(:DESK, SecretBaseMartParedSuelo_Scene)
    shop.sprites["moneywindow"].visible = true
    assert_equal true, shop.pbConfirm(QUESTION)
    2.times { shop.update }
    assert_equal [[PokeAccess.clean(QUESTION), false], [money("$1.500"), false], ["Un escritorio pequeño.", false]], SpeakCapture.log
  end

  test "a category row says its name and how full the base's bag is" do
    { [3, 10] => "Sillas, #{PokeAccess::I18n.t(:sb_qty, :cur => 3, :max => 10)}",
      [1, 1] => "Sillas, #{PokeAccess::I18n.t(:sb_qty, :cur => 1, :max => 1)}", [3, 0] => "Sillas, 3",
      [nil, 10] => "Sillas" }.each do |(count, max), want|
      list = Window_BasePocketsList.new(BaseBag.new({}, { 1 => [count, max] }))
      assert_equal want, PokeAccess::Menus.focused_text(list), "#{count.inspect} of #{max.inspect}"
    end
  end

  test "a category row says the count alone for a bag that keeps no maximum" do
    assert_equal "Sillas, 3", PokeAccess::Menus.focused_text(Window_BasePocketsList.new(UncappedBag.new))
  end

  test "a category without a name gives no row" do
    list = Window_BasePocketsList.new(BaseBag.new)
    list.index = 1
    assert_nil PokeAccess::Menus.focused_text(list)
  end

  test "the category row past the last is Cancel" do
    list = Window_BasePocketsList.new(BaseBag.new)
    list.index = 2
    assert_equal PokeAccess::I18n.t(:pc_cancel), PokeAccess::Menus.focused_text(list)
  end

  test "a decoration row says its name and the description the list shows beside it, in full" do
    whole = "Cojín Pikachu. Cojín Pikachu, para la base."
    assert_equal whole, decoration_row(0)
    assert_equal [whole, whole], [PokeAccess::Info.info_text, PokeAccess::Info.row_text], "the info key and Ctrl+T"
  end

  test "below full, a decoration row is its name, marked when placed, while the info key keeps its description" do
    PokeAccess::Config.verbosity = :medium
    placed = PokeAccess::I18n.t(:sb_placed, :name => "Alfombra roja")
    assert_equal placed, decoration_row(1)
    assert_equal "#{placed}. Alfombra roja, para la base.", PokeAccess::Info.info_text
  end

  test "a decoration row is nothing for an empty slot, a decoration the data lacks or one without a name" do
    assert_nil decoration_row(2), "an empty slot"
    assert_nil decoration_row(3), "an unknown decoration"
    assert_nil decoration_row(4), "a decoration without a name"
  end

  test "the decoration row past the last is Cancel" do
    assert_equal PokeAccess::I18n.t(:pc_cancel), decoration_row(5)
  end

  test "a decoration row is the plain name in a bag that cannot tell what is placed" do
    list = Window_BaseDecorationsList.new(PlainBag.new({ 1 => [[:REDMAT, 1]] }), 1)
    assert_equal "Alfombra roja. Alfombra roja, para la base.", PokeAccess::Menus.focused_text(list)
  end

  test "a decoration row is nothing for a pocket the bag lacks" do
    list = Window_BaseDecorationsList.new(BaseBag.new({ 1 => [[:DESK, 1]] }), 7)
    assert_nil PokeAccess::Menus.focused_text(list)
  end

  test "reads Royal's wall and floor lists by their own bag and decorations" do
    pockets = Window_BasePocketsListParedSuelo.new(BaseBag.new({}, { 1 => [2, 5] }))
    walls = Window_BaseDecorationsParedSueloList.new(BaseBag.new({ 1 => [[:BRICKWALL, 1]] }), 1)
    assert_equal "Paredes, #{PokeAccess::I18n.t(:sb_qty, :cur => 2, :max => 5)}",
                 PokeAccess::Menus.focused_text(pockets)
    assert_equal "Pared de ladrillo. Una pared de ladrillo.", PokeAccess::Menus.focused_text(walls)
  end

  test "the row that leaves a decoration list says its own line, which takes the last decoration's off the info key" do
    PokeAccess::Info.set_info(:text, "Escritorio. Un escritorio.", "Escritorio")
    desk = ItemList.new(:DESK)
    SecretBag_Scene.new(nil, desk).pbShowDescription("Un escritorio.")
    assert_empty SpeakCapture.log, "a decoration's own row says it already"
    leave = ItemList.new(nil)
    PokeAccess::Cursor.store(leave, :cmd_focus, [1, nil, nil])
    SecretBag_Scene.new(nil, leave).pbShowDescription("Volver al menú anterior.")
    assert_equal [["Volver al menú anterior.", false]], SpeakCapture.log
    assert_equal "Volver al menú anterior.", PokeAccess::Info.info_text
  end

  test "each time a category opens its decoration is said, and each time it closes, the category, in both copies" do
    [SecretBag_Scene, SecretBagParedSuelo_Scene].each do |cls|
      scene = decorating([[:DESK, -1]], cls)
      said = playing(scene, [:use, :back, :use, :back, :back]) { scene.pbChooseItem }
      assert_equal ["Sillas, 1", desk, "Sillas, 1", desk, "Sillas, 1"], said, cls.to_s
    end
  end

  test "back from placing or tossing a decoration, the one the cursor is left on is said once" do
    scene = decorating([[:DESK, -1], [:REDMAT, -1]])
    assert_equal ["Sillas, 2", desk], playing(scene, [:use, :use]) { scene.pbChooseItem }
    said = playing(scene, [:back, :back]) do
      scene.pbDisplay { scene.bag.pockets[1].delete_at(0) }
      scene.pbChooseItem(true)
    end
    assert_equal [mat, "Sillas, 1"], said
  end

  test "tossing the category's last decoration leaves the cursor on Cancel, said before its own line" do
    scene = decorating([[:DESK, -1]])
    playing(scene, [:use, :use]) { scene.pbChooseItem }
    said = playing(scene, [:back, :back]) do
      scene.pbDisplay { scene.bag.pockets[1].clear }
      scene.pbChooseItem(true)
    end
    assert_equal [PokeAccess::I18n.t(:pc_cancel), LEAVE, "Sillas, 0"], said
  end

  test "an empty category answers its message and is said again, the decoration list behind it unsaid" do
    scene = decorating([])
    said = playing(scene, [:use, :back]) { scene.pbChooseItem }
    assert_equal ["Sillas, 0", "There are no decorations.", "Sillas, 0"], said
  end

  test "while a question runs over the lists, the arrows that move them behind it say none of their rows" do
    scene = decorating([[:DESK, -1], [:REDMAT, -1]])
    playing(scene, [:use, :use]) { scene.pbChooseItem }
    said = playing(scene, []) do
      scene.sprites["decorlistwindow"].index = 1
      scene.pbUpdate
    end
    assert_empty said
  end

  test "closing either decoration list takes its description off the info key" do
    [SecretBag_Scene, SecretBagParedSuelo_Scene].each do |scene|
      decoration_row(0)
      assert_equal :closed, scene.new.pbEndScene, "#{scene} closes as it would"
      assert_nil PokeAccess::Info.info_text, "after #{scene} closes"
    end
  end

  test "the removing cursor's tile names the cushion on top before the mat beneath, leaving the slots as they are" do
    base = Base.new([[:REDMAT, 5, 5], [:PIKACHUCUSHION, 4, 4]])
    assert_equal ["Cojín Pikachu", "Alfombra roja"], PokeAccess::SecretBases.names_at(base, 4, 4)
    assert_equal [[:REDMAT, 5, 5], [:PIKACHUCUSHION, 4, 4]], base.decorations
  end

  test "finds a piece on every tile of its footprint, anchored at its bottom right, and on none beside it" do
    { [:REDMAT, 5, 5] => [[[4, 4], [5, 4], [4, 5], [5, 5]], [[3, 5], [6, 5], [5, 3], [5, 6], [3, 3]]],
      [:DESK, 9, 2] => [[[8, 2], [9, 2]], [[7, 2], [10, 2], [9, 1], [9, 3]]] }.each do |slot, (inside, outside)|
      base = Base.new([slot])
      name = GameData::SecretBaseDecoration.get(slot[0]).name
      inside.each { |x, y| assert_equal [name], PokeAccess::SecretBases.names_at(base, x, y), "#{name} at #{x}, #{y}" }
      outside.each do |x, y|
        assert_equal [], PokeAccess::SecretBases.names_at(base, x, y), "beside #{name}: #{x}, #{y}"
      end
    end
  end

  test "finds an event's sprite only on its bottom row, as removing does" do
    base = Base.new([[:BIGDOLL, 7, 7]])
    assert_equal [["Muñeco grande"], []], [[7, 7], [7, 6]].map { |x, y| PokeAccess::SecretBases.names_at(base, x, y) }
  end

  test "finds nothing in an empty slot, for a decoration the data lacks, or one whose size it cannot read" do
    base = Base.new([nil, [:GONE, 1, 1], [:ODDBOX, 3, 3]])
    assert_equal [[], []], [[1, 1], [3, 3]].map { |x, y| PokeAccess::SecretBases.names_at(base, x, y) }
  end

  test "finds nothing in a base without its list of decorations" do
    [Base.new(nil), Object.new].each { |base| assert_equal [], PokeAccess::SecretBases.names_at(base, 1, 1) }
  end

  test "the decorating screen's frame says the removing cursor's tile and what it holds, the top one first" do
    scene = PlaceDecoration_Scene.new(4, 4, nil, Base.new([[:REDMAT, 5, 5], [:PIKACHUCUSHION, 4, 4]]))
    assert_equal :updated, scene.pbUpdate, "the frame runs as it would"
    assert_equal [["#{tile(4, 4)}, Cojín Pikachu, Alfombra roja", true]], SpeakCapture.log
  end

  test "the removing cursor says a tile with no decoration as such" do
    PlaceDecoration_Scene.new(3, 3, nil, Base.new([[:DESK, 9, 2]])).pbUpdate
    assert_equal [["#{tile(3, 3)}, #{PokeAccess::I18n.t(:sb_nothing)}", true]], SpeakCapture.log
  end

  test "the removing cursor says what its tile holds at every level" do
    PokeAccess::Config.verbosity = :brief
    PlaceDecoration_Scene.new(8, 2, nil, Base.new([[:DESK, 9, 2]])).pbUpdate
    assert_equal [["#{tile(8, 2)}, Escritorio", true]], SpeakCapture.log
  end

  test "says a tile once until the cursor moves" do
    scene = PlaceDecoration_Scene.new(3, 3, nil, Base.new([]))
    scene.pbUpdate
    SpeakCapture.clear
    scene.pbUpdate
    assert_nothing_spoken "the same tile"
    scene.move(4, 3)
    scene.pbUpdate
    assert_equal [["#{tile(4, 3)}, #{PokeAccess::I18n.t(:sb_nothing)}", true]], SpeakCapture.log, "the next one"
  end

  test "says nothing for a cursor without a column or a row" do
    [[nil, 3], [3, nil]].each do |x, y|
      PlaceDecoration_Scene.new(x, y, nil, Base.new([])).pbUpdate
      assert_nothing_spoken "at #{x.inspect}, #{y.inspect}"
    end
  end

  test "carrying a decoration, says the tile, its name and that it fits" do
    CheckingScene.new(9, 2, [:DESK]).pbUpdate
    assert_equal [["#{tile(9, 2)}, Escritorio, #{PokeAccess::I18n.t(:sb_can_place)}", true]], SpeakCapture.log
  end

  test "carrying a decoration, says it blocked where a tile of the piece is taken" do
    CheckingScene.new(9, 2, [:DESK], [[8, 2]]).pbUpdate
    assert_equal [["#{tile(9, 2)}, Escritorio, #{PokeAccess::I18n.t(:sb_blocked)}", true]], SpeakCapture.log
  end

  test "at brief, leaves the decoration in hand to the info key" do
    PokeAccess::Config.verbosity = :brief
    CheckingScene.new(9, 2, [:DESK]).pbUpdate
    can = PokeAccess::I18n.t(:sb_can_place)
    assert_equal [["#{tile(9, 2)}, #{can}", true]], SpeakCapture.log
    assert_equal "#{tile(9, 2)}, Escritorio, #{can}", PokeAccess::Info.info_text
  end

  test "says no fit where the screen has no check of its own" do
    PlaceDecoration_Scene.new(9, 2, [:DESK]).pbUpdate
    assert_equal [["#{tile(9, 2)}, Escritorio", true]], SpeakCapture.log
  end

  test "says the tile alone for a decoration in hand the data lacks" do
    CheckingScene.new(9, 2, [:GONE]).pbUpdate
    assert_equal [[tile(9, 2), true]], SpeakCapture.log
  end

  private

  # The money window's text as painted, cleaned as the reader says it.
  def money(amount)
    PokeAccess.clean_fields("Dinero:\r\n<r>#{amount}")
  end

  # A decoration shop focused on item in its buy list, its money window hidden.
  def shop_on(item, mart = SecretBaseMart_Scene)
    shop = mart.new("$1.500")
    shop.instance_variable_set(:@adapter, ShopAdapter.new)
    shop.sprites["itemwindow"] = ItemList.new(item)
    shop.sprites["moneywindow"].visible = false
    shop
  end

  # Row i of a decoration list holding a cushion, a placed mat, an empty slot, a decoration the data lacks and one
  # without a name.
  def decoration_row(i)
    bag = BaseBag.new({ 1 => [[:PIKACHUCUSHION, 1], [:REDMAT, 1], nil, [:GONE, 1], [:NONAME, 1]] }, {}, [1])
    list = Window_BaseDecorationsList.new(bag, 1)
    list.index = i
    PokeAccess::Menus.focused_text(list)
  end

  # The desk and the red mat as the decoration list says them.
  def desk; "Escritorio. Escritorio, para la base."; end
  def mat; "Alfombra roja. Alfombra roja, para la base."; end

  # The screen of a decoration list over a bag with these rows in its first category.
  def decorating(rows, cls = SecretBag_Scene)
    bag = LiveBag.new({ 1 => rows })
    cls.new(Window_BasePocketsList.new(bag), Window_BaseDecorationsList.new(bag, 1), bag)
  end

  # What the screen says while the block runs with these keys pressed, one a frame.
  def playing(scene, keys)
    SpeakCapture.clear
    scene.keys = keys
    yield
    SpeakCapture.log.map { |line| line[0] }
  end

  # How the cursor names a tile.
  def tile(x, y)
    PokeAccess::I18n.t(:mg_rowcol, :row => y, :col => x)
  end

  # Runs the block, putting back after it the scene whose standing windows were watched before it.
  def keeping_live_scene
    held = PokeAccess::InfoWindow.live
    yield
  ensure
    held ? PokeAccess::InfoWindow.enter(held) : PokeAccess::InfoWindow.leave
  end
end
