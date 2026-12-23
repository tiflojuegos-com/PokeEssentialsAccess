# The v22 bag (UI::BagVisuals), whose item list is inactive: the focused item is read on the screen's cursor callback
# (refresh_on_index_changed), a pocket change on set_pocket and the opening as its first loop starts, each priming the
# callback so none repeats another.
class BagV22GdTest < PokeAccessTest
  T = PokeAccess::I18n
  ITEMS = [[:POTION, 3], [:REPEL, 2], [:TM01, 1], [:KEYCARD, 1]]
  MEDICINE = [[:ELIXIR, 7], [:REVIVE, 2]]

  test "reads the focused item with its count, interrupting" do
    bag_screen.set_index(0)
    assert_equal [[T.t(:bag_item, :name => "ItemPOTION", :qty => 3), true]], SpeakCapture.log
  end

  test "says nothing when the screen redraws the entry already read" do
    vis = bag_screen
    vis.set_index(0)
    SpeakCapture.clear
    vis.refresh_on_index_changed(0)
    assert_nothing_spoken
  end

  test "reads the entry the cursor moves to" do
    vis = bag_screen
    vis.set_index(0)
    SpeakCapture.clear
    vis.set_index(1)
    assert_equal [[T.t(:bag_item, :name => "ItemREPEL", :qty => 2), true]], SpeakCapture.log
  end

  test "a bag opened again reads the entry under its cursor again" do
    bag = TestBag.new({ :Items => ITEMS }, :Items)
    UI::BagVisuals.new(bag).set_index(0)
    SpeakCapture.clear
    UI::BagVisuals.new(bag).set_index(0)
    assert_equal [[T.t(:bag_item, :name => "ItemPOTION", :qty => 3), true]], SpeakCapture.log
  end

  test "reads a machine by the display name that carries the move it teaches" do
    bag_screen.set_index(2)
    assert_equal [[T.t(:bag_item, :name => "ItemTM01 MoveTHUNDERBOLT", :qty => 1), true]], SpeakCapture.log
  end

  test "reads an important item by name alone" do
    bag_screen.set_index(3)
    assert_equal [["ItemKEYCARD", true]], SpeakCapture.log
  end

  test "reads the row past the last item as the close-bag label" do
    bag_screen.set_index(4)
    assert_equal [[T.t(:mn_close_bag), true]], SpeakCapture.log
  end

  test "counts a single item as one, and reads one with none left by name alone" do
    lines = { [:POTION, 1] => T.t(:bag_item, :name => "ItemPOTION", :qty => 1), [:ELIXIR, 0] => "ItemELIXIR" }
    lines.each do |entry, line|
      SpeakCapture.clear
      UI::BagVisuals.new(TestBag.new({ :Items => [entry] }, :Items)).set_index(0)
      assert_equal [[line, true]], SpeakCapture.log, "for #{entry.inspect}"
    end
  end

  test "reads an item by name alone when the bag cannot count it" do
    bag = TestBag.new({ :Items => ITEMS }, :Items)
    def bag.quantity(_item); raise NoMethodError, "no quantity"; end
    UI::BagVisuals.new(bag).set_index(0)
    assert_equal [["ItemPOTION", true]], SpeakCapture.log
  end

  test "reads by name alone an item whose data cannot say whether it shows a count" do
    old = Object.new
    def old.display_name; "Pocion vieja"; end
    with_item_data(:OLDPOTION => old) do
      UI::BagVisuals.new(TestBag.new({ :Items => [[:OLDPOTION, 2]] }, :Items)).set_index(0)
    end
    assert_equal [["Pocion vieja", true]], SpeakCapture.log
  end

  test "reads an item the game data does not know by its id" do
    with_item_data(:MYSTERY => nil) do
      UI::BagVisuals.new(TestBag.new({ :Items => [[:MYSTERY, 2]] }, :Items)).set_index(0)
    end
    assert_equal [["MYSTERY", true]], SpeakCapture.log
  end

  test "leaves an item the game data does not know off the info key" do
    with_item_data(:MYSTERY => nil) do
      UI::BagVisuals.new(TestBag.new({ :Items => [[:MYSTERY, 2]] }, :Items)).set_index(0)
    end
    assert_nil PokeAccess::Info.info_text
  end

  test "puts the focused item on the info key, with the move a machine teaches" do
    bag_screen.set_index(2)
    assert_equal "ItemTM01. idescTM01. #{T.t(:it_teaches, :move => 'MoveTHUNDERBOLT')}. descTHUNDERBOLT",
                 PokeAccess::Info.info_text
  end

  test "a pocket change says the pocket and its focused item in one line, interrupting" do
    vis = bag_screen
    vis.set_index(3)
    SpeakCapture.clear
    vis.set_pocket(:Medicine)
    line = "#{T.t(:bag_pocket, :name => 'Medicine')}. #{T.t(:bag_item, :name => 'ItemELIXIR', :qty => 7)}"
    assert_equal [[line, true]], SpeakCapture.log
  end

  test "after a pocket change, the cursor callback on the same entry stays silent" do
    vis = bag_screen
    vis.set_pocket(:Medicine)
    SpeakCapture.clear
    vis.refresh_on_index_changed(3)
    assert_nothing_spoken
  end

  test "after a pocket change, a move inside the new pocket is read" do
    vis = bag_screen
    vis.set_pocket(:Medicine)
    SpeakCapture.clear
    vis.set_index(1)
    assert_equal [[T.t(:bag_item, :name => "ItemREVIVE", :qty => 2), true]], SpeakCapture.log
  end

  test "a pocket with no name says its focused item alone" do
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS, "" => MEDICINE }, :Items))
    vis.set_pocket("")
    assert_equal [[T.t(:bag_item, :name => "ItemELIXIR", :qty => 7), true]], SpeakCapture.log
  end

  test "a pocket change onto an item with no name says the pocket alone" do
    blank = Object.new
    def blank.display_name; ""; end
    def blank.show_quantity?; false; end
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS, :Medicine => [[:NAMELESS, 1]] }, :Items))
    with_item_data(:NAMELESS => blank) { vis.set_pocket(:Medicine) }
    assert_equal [[T.t(:bag_pocket, :name => "Medicine"), true]], SpeakCapture.log
  end

  test "the opening says the pocket and its focused item as the loop starts, not while the screen is built" do
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS, :Medicine => MEDICINE }, :Items))
    assert_nothing_spoken
    vis.navigate
    assert_equal [["#{T.t(:bag_pocket, :name => 'Items')}. #{T.t(:bag_item, :name => 'ItemPOTION', :qty => 3)}", true]],
                 SpeakCapture.log
  end

  test "the choose-item loop says the opening too, and neither loop says it again" do
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS, :Medicine => MEDICINE }, :Items), :choose_item)
    vis.navigate_choose_item
    vis.refresh_on_index_changed(0)
    vis.navigate_choose_item
    vis.navigate
    assert_equal 1, SpeakCapture.log.length
  end

  test "a filter set before the loop says the filtered pocket once, never the unfiltered one" do
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS, :Medicine => MEDICINE }, :Items), :choose_item)
    vis.set_filter_proc(proc { |id| id == :ELIXIR })
    vis.navigate_choose_item
    want = "#{T.t(:bag_pocket, :name => 'Medicine')}. #{T.t(:bag_item, :name => 'ItemELIXIR', :qty => 7)}"
    assert_equal [[want, true]], SpeakCapture.log
  end

  test "a row says its registered icon and its place among the pocket's rows, the close row counted" do
    vis = drawn_bag
    def (vis.instance_variable_get(:@bag)).registered?(item); item == :KEYCARD; end
    vis.set_index(3)
    vis.set_index(4)
    assert_equal ["ItemKEYCARD, #{T.t(:bag_registered)}, #{place(4)}", "#{T.t(:mn_close_bag)}, #{place(5)}"], SpeakCapture.lines
  end

  test "an item being moved is said moving, with each place it takes" do
    vis = drawn_bag
    vis.navigate
    SpeakCapture.clear
    def vis.switching?; true; end
    vis.navigate
    moving = "#{T.t(:bag_item, :name => 'ItemPOTION', :qty => 3)}, #{T.t(:bag_moving)}"
    assert_equal [["#{moving}, #{place(1)}", false]], SpeakCapture.log, "picked up, as the loop starts again"
    vis.instance_variable_get(:@bag).pockets[:Items].reverse!
    vis.set_index(3)
    assert_equal ["#{moving}, #{place(4)}", true], SpeakCapture.log.last
  end

  test "an item used on a Pokemon says which of the team it works on, or that it works on none" do
    vis = drawn_bag
    vis.sprites[:party_icons] = Object.new
    works = lambda { |item, pk| item == :POTION && pk.name == "Pika" }
    team = [Poke.build(:name => "Pika"), Poke.build(:name => "Char")]
    lines = GameFunctions.with(:pbCanUseItemOnPokemon? => lambda { |item| item != :KEYCARD }, :pbItemHasEffectOnPokemon? => works) do
      with_party(team) { [0, 1, 3].map { |i| vis.set_index(i); SpeakCapture.lines.last } }
    end
    assert_equal ["#{T.t(:bag_item, :name => 'ItemPOTION', :qty => 3)}, #{T.t(:bag_effect_on, :list => 'Pika')}, #{place(1)}",
                  "#{T.t(:bag_item, :name => 'ItemREPEL', :qty => 2)}, #{T.t(:bag_effect_none)}, #{place(2)}",
                  "ItemKEYCARD, #{place(4)}"], lines
  end

  test "an item used on a battler in battle says which of the team in the fight it works on" do
    vis = drawn_bag(:battle_choose_item)
    vis.sprites[:party_icons] = Object.new
    team = [Poke.build(:name => "Pika"), Poke.build(:name => "Char")]
    lines = in_battle(lambda { |_item, battler| battler == :char_battler }) do
      with_party(team) do
        [[nil, :char_battler], [nil, nil]].map do |battlers|
          vis.instance_variable_set(:@battlers, battlers)
          PokeAccess::BagV22.effect_text(vis, :XATTACK)
        end
      end
    end
    assert_equal [T.t(:bag_effect_on, :list => "Char"), T.t(:bag_effect_none)], lines
  end

  test "the battle's bag, filtered before it has its battlers, says its pocket once, as its loop starts" do
    vis = drawn_bag(:battle_choose_item)
    vis.set_filter_proc(lambda { |item| item == :ANTIDOTE || item == MEDICINE[0][0] })
    assert_nothing_spoken
    vis.instance_variable_set(:@battlers, [])
    vis.navigate_choose_item
    assert_equal 1, SpeakCapture.lines.length
    vis.set_pocket(:Items)
    assert_equal 2, SpeakCapture.lines.length, "a pocket turned later"
  end

  test "the machine details are said as they are shown and hidden, and with each machine while they stay up" do
    vis = UI::BagVisuals.new(TestBag.new({ :Machines => [[:TM01, 1], [:TM02, 1]] }, :Machines))
    vis.navigate
    SpeakCapture.clear
    toggle(vis, true)
    assert_equal 1, SpeakCapture.lines.length
    assert_match(/\A#{Regexp.escape(T.t(:mv_type, :t => "TypeTYPE1"))}/, SpeakCapture.lines[0], "the row names the move")
    details = SpeakCapture.lines[0]
    vis.navigate
    assert_equal 1, SpeakCapture.lines.length, "the loop starting again adds nothing"
    vis.set_index(1)
    assert_operator SpeakCapture.lines.last, :end_with?, details
    toggle(vis, false)
    assert_equal T.t(:bag_details_off), SpeakCapture.lines.last
  end

  test "what the action button does is said once per pocket that says it, behind the pocket" do
    vis = drawn_bag
    vis.sprites[:overlay] = Object.new
    def vis.refresh_input_indicators
      pbDrawTextPositions(nil, [["Sort pocket", 42, 250]]) unless @pocket == :Medicine
    end
    vis.navigate
    [:Medicine, :Items].each { |p| vis.set_pocket(p) }
    assert_equal ["Z: Sort pocket"] * 2, SpeakCapture.lines.select { |l| l =~ /Sort/ }
    SpeakCapture.clear
    PokeAccess::Config.verbosity = :brief
    [:Medicine, :Items].each { |p| vis.set_pocket(p) }
    assert_equal [], SpeakCapture.lines.select { |l| l =~ /Sort/ }
  end

  test "the mode in which picking an item moves it is said, and leaving it" do
    vis = bag_screen
    [:rearrange_items, :none].each { |mode| vis.set_sub_mode(mode) }
    assert_equal [T.t(:bag_mode_sort), T.t(:pc_mode_normal)], SpeakCapture.lines
  end

  test "a count that changed under the cursor is said as the loop starts again" do
    vis = bag_screen
    vis.navigate
    SpeakCapture.clear
    vis.instance_variable_get(:@bag).pockets[:Items][0] = [:POTION, 1]
    vis.navigate
    assert_equal [[T.t(:bag_item, :name => "ItemPOTION", :qty => 1), false]], SpeakCapture.log
  end

  private

  # Runs the block with an item used on a battler, works answering which battlers it has an effect on.
  def in_battle(works)
    item = Struct.new(:battle_use).new(3)
    GameData::Item.singleton_class.send(:alias_method, :stock_get, :get)
    GameData::Item.define_singleton_method(:get) { |id| id == :XATTACK ? item : stock_get(id) }
    GameFunctions.with(:pbCanUseItemOnBattler? => lambda { |_i| true }, :pbItemHasEffectOnBattler? => works,
                       :pbCanUseItemOnPokemon? => lambda { |_i| false }) { yield }
  ensure
    GameData::Item.singleton_class.send(:alias_method, :get, :stock_get)
    GameData::Item.singleton_class.send(:remove_method, :stock_get)
  end

  # The bag screen with the list it draws, which counts its rows.
  def drawn_bag(mode = :normal)
    vis = UI::BagVisuals.new(TestBag.new({ :Items => ITEMS.dup, :Medicine => MEDICINE }, :Items), mode)
    list = Object.new
    list.define_singleton_method(:itemCount) { vis.pocket_items.length + 1 }
    vis.sprites[:item_list] = list
    vis
  end

  # A row's place in the Items pocket.
  def place(i); T.t(:list_pos, :i => i, :n => 5); end

  # The details panel put up or taken down, as the action button does.
  def toggle(vis, shown)
    vis.instance_variable_set(:@show_move_details, shown)
    vis.refresh_move_details
  end

  # Runs the block with the player's team as given.
  def with_party(team)
    pl = PokeAccess::Engine.player
    pl.define_singleton_method(:party) { team }
    yield
  ensure
    pl.singleton_class.send(:remove_method, :party)
  end

  # A bag screen open on the Items pocket (a stackable item, another, a machine and an important item) with the
  # Medicine pocket beside it.
  def bag_screen
    UI::BagVisuals.new(TestBag.new({ :Items => ITEMS.dup, :Medicine => MEDICINE }, :Items))
  end

  # Runs the block with GameData::Item answering each id of map with its value, raising for a nil one as for an id
  # the data lacks; every other id as the stub answers it.
  def with_item_data(map)
    real = GameData::Item.method(:get)
    GameData::Item.define_singleton_method(:get) do |id|
      next real.call(id) unless map.key?(id)
      map[id] || raise(KeyError, "no item #{id}")
    end
    yield
  ensure
    GameData::Item.define_singleton_method(:get, real)
  end
end
