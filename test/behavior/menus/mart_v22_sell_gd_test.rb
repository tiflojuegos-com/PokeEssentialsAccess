# v22 selling (UI::BagSellVisuals, core/menus/v22/mart_v22.rb): the price box beside the bag, said queued after the
# item line, once per row, whether the bag's cursor callback or its pocket change says that line or the screen's
# opening does; never on its own. The price box hook is evaluated again over a stand-in of the game's method so it
# binds.
module UI
  # The price box as v22's sell visuals paint it: hidden on the close row, the item's price each, or that it cannot be
  # sold (an important item, or no price).
  class BagSellVisuals
    def refresh_unit_price_window
      @sprites[:unit_price_window].visible = !item.nil?
      return if item.nil?
      price = @stock.sell_price(item)
      if GameData::Item.get(item).is_important? || price == 0
        @sprites[:unit_price_window].text = _INTL("You can't sell this item.")
      else
        @sprites[:unit_price_window].text = _INTL("Price each:\n<r>${1}", price.to_s)
      end
    end
  end
end

class MartV22SellGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "core", "menus", "v22", "mart_v22.rb")
  T = PokeAccess::I18n
  ITEMS = [[:POTION, 3], [:REPEL, 2], [:KEYCARD, 1]]
  MEDICINE = [[:ELIXIR, 7]]
  PRICE = "Price each: $250"
  PriceBox = Struct.new(:text, :visible)

  # v22's sell screen as it stands with its stock and price box: built inside the bag's initialize, which paints it once
  # as BaseVisuals' does; its refresh (also set_pocket's) and its cursor callback, which runs the bag's first, repaint
  # the price box, as the game's do.
  class SellScreen < UI::BagSellVisuals
    def initialize(bag)
      @stock = UI::MartStockWrapper.new([])
      super(bag)
    end

    def initialize_sprites
      @sprites[:unit_price_window] = PriceBox.new("", true)
    end

    def refresh
      super
      refresh_unit_price_window
    end

    def refresh_on_index_changed(old_index)
      super
      refresh_unit_price_window
    end
  end

  # Evaluates the file's price box registration at its own lines, binding it to the screen's class as it stands.
  def self.register_hook
    src = Harness.source(PATH)
    head = /^PokeAccess::Hooks\.after_hook\("UI::BagSellVisuals", :refresh_unit_price_window/
    found = src.match(/#{head}.*?^end if .*?\n/m)
    eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
  end
  private_class_method :register_hook
  register_hook

  test "opening says the pocket and the focused row's line, interrupting, then its price each, queued" do
    sell_screen
    assert_equal [["#{T.t(:bag_pocket, :name => 'Items')}. #{potion_line}", true], [PRICE, false]], SpeakCapture.log
  end

  test "opening on the close row says only the pocket and that row" do
    SellScreen.new(TestBag.new({ :Items => [] }, :Items))
    assert_equal [["#{T.t(:bag_pocket, :name => 'Items')}. #{T.t(:mn_close_bag)}", true]], SpeakCapture.log
  end

  test "the next item says its line, then its price again, the same as it is" do
    vis = sell_screen
    SpeakCapture.clear
    vis.set_index(1)
    assert_equal [[T.t(:bag_item, :name => "ItemREPEL", :qty => 2), true], [PRICE, false]], SpeakCapture.log
  end

  test "an item that cannot be sold says so after its line" do
    vis = sell_screen
    SpeakCapture.clear
    vis.set_index(2)
    assert_equal ["You can't sell this item."], SpeakCapture.lines.drop(1)
  end

  test "a repaint of the row already read says nothing" do
    vis = sell_screen
    SpeakCapture.clear
    vis.refresh_unit_price_window
    vis.refresh_on_index_changed(0)
    assert_nothing_spoken
  end

  test "the close row hides the box and says only its own line" do
    vis = sell_screen
    SpeakCapture.clear
    vis.set_index(3)
    assert_equal [T.t(:mn_close_bag)], SpeakCapture.lines
  end

  test "a pocket change says the pocket and its item, interrupting, then the price each, queued" do
    vis = sell_screen
    SpeakCapture.clear
    vis.set_pocket(:Medicine)
    line = "#{T.t(:bag_pocket, :name => 'Medicine')}. #{T.t(:bag_item, :name => 'ItemELIXIR', :qty => 7)}"
    assert_equal [[line, true], [PRICE, false]], SpeakCapture.log
  end

  test "after a pocket change, the cursor callback and a repaint on the same row say nothing" do
    vis = sell_screen
    vis.set_pocket(:Medicine)
    SpeakCapture.clear
    vis.refresh_on_index_changed(0)
    vis.refresh_unit_price_window
    assert_nothing_spoken
  end

  test "a pocket change onto the row already read says its price again behind the line that cut it" do
    vis = sell_screen
    SpeakCapture.clear
    vis.set_pocket(:Items)
    line = "#{T.t(:bag_pocket, :name => 'Items')}. #{potion_line}"
    assert_equal [[line, true], [PRICE, false]], SpeakCapture.log
  end

  test "the money box is said as the screen opens and when a sale changes it" do
    vis = sell_screen
    money = Struct.new(:text).new("Money:\n<r>$3000")
    vis.sprites[:money_window] = money
    SpeakCapture.clear
    2.times { vis.refresh }
    money.text = "Money:\n<r>$3250"
    vis.refresh
    assert_equal [["Money: $3000", false], ["Money: $3250", false]], SpeakCapture.log
  end

  test "a row a sale emptied waits for its own line to say its price" do
    vis = sell_screen
    vis.instance_variable_get(:@bag).pockets[:Items].shift
    SpeakCapture.clear
    vis.refresh
    assert_nothing_spoken "the sale's repaint"
    vis.navigate_choose_item
    assert_equal [[T.t(:bag_item, :name => "ItemREPEL", :qty => 2), false], [PRICE, false]], SpeakCapture.log
  end

  private

  # A sell screen open on the Items pocket (two stackable items and an important one), with the Medicine pocket beside.
  def sell_screen
    SellScreen.new(TestBag.new({ :Items => ITEMS.dup, :Medicine => MEDICINE }, :Items))
  end

  # The bag's line for the first row of the Items pocket.
  def potion_line
    T.t(:bag_item, :name => "ItemPOTION", :qty => 3)
  end
end
