# The items of the maps by how they are handed over: the unseen ones a mapper left under the engine's own name for them
# (Locator.unseen_find?), out of the lists without the puzzle assist whatever another page of theirs says, and never said by
# that name; and those drawn as objects that come as a present (Locator.received_item).
class HiddenFindsTest < PokeAccessTest
  Loc = PokeAccess::Locator
  FIND = TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"])
  COINS = TestCmd.new(355, ["$player.coins += 25"])

  test "an item whose next page speaks, and some coins, are kept from the lists to those without the assist" do
    place(1, [FIND], [text("It seems nothing else is in here...")])
    place(2, [COINS, text("You found 25 coins!")])
    assert_equal [true, true], hidden(1, 2)
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    assert_equal [false, false], hidden(1, 2)
    assert_equal [t(:loc_object_named, :name => PokeAccess::Data.item_id(:POTION)[1]), t(:loc_hidden_item)],
                 [1, 2].map { |id| Loc.target_name($game_map.events[id]) }
  end

  test "an item nobody sees drawn is an object alone, whatever the mapper called it, and named with the assist or once drawn" do
    potion = PokeAccess::Data.item_id(:POTION)[1]
    said = lambda do |own, sheet, tile|
      page = TestPage.new(:trigger => 0, :sprite => sheet, :tile_id => tile, :list => [FIND, TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => 1, :x => 1, :y => 3, :name => own, :tile_id => tile, :pages => [page], :active_page => page)
      PokeAccess::Caches.reset_all
      Loc.target_name(ev)
    end
    named = t(:loc_object_named, :name => potion)
    assert_equal [t(:loc_object)] * 3, [said.call("EV021", "", 0), said.call("Item", "", 0), said.call(potion, "", 0)]
    assert_equal [named, "Desk drawer"], [said.call("EV021", "", 400), said.call("Desk drawer", "", 0)]
    PokeAccess::Config.puzzle_assist = true
    assert_equal [named, potion], [said.call("EV021", "", 0), said.call(potion, "", 0)]
  end

  test "a sign and a bin left under that name stay, said by what they are" do
    place(1, [text("Multiple copies of the same sign.")])
    place(2, [text("Aquí solo hay basura."), FIND])
    assert_equal [false, false], hidden(1, 2)
    names = [1, 2].map { |id| Loc.target_name($game_map.events[id]) }
    assert_equal [], names.grep(/hidden/i), names.inspect
  end

  test "an item ball that hands its item over as a present is named by it, but for one of two, a statue that speaks and people" do
    gift = lambda { |*items| items.map { |id| TestCmd.new(355, ["Kernel.pbReceiveItem(:#{id})"]) } }
    either = gift.call(:POTION).push(TestCmd.new(411, [])).concat(gift.call(:POKEBALL))
    lists = [["Object ball", gift.call(:POTION)], ["Object ball", gift.call(:POTION, :POKEBALL).push(text("A key!"))],
             ["itemball2", either], ["Object_Statue", [text("A statue.")].concat(gift.call(:POTION))], ["hiker", gift.call(:POTION)]]
    said = lists.map do |sheet, list|
      page = TestPage.new(:trigger => 0, :sprite => sheet, :list => list.push(TestCmd.new(0, [])))
      ev = TestGameEvent.new(:id => 1, :x => 1, :y => 3, :name => "Item", :pages => [page], :active_page => page)
      PokeAccess::Caches.reset_all
      [Loc.item_ball?(ev), Loc.target_name(ev)]
    end
    named = t(:loc_object_named, :name => PokeAccess::Data.item_id(:POTION)[1])
    assert_equal [[true, named], [true, named], [true, t(:loc_object)]], said[0, 3]
    said[3, 2].each { |ball, name| assert_equal [false, true], [ball, name != named] }
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  def text(line); TestCmd.new(101, [line]); end

  # An unseen event under the engine's name for a hidden item, with these pages, the first one live.
  def place(id, *lists)
    pages = lists.each_with_index.map do |list, i|
      TestPage.new(:trigger => 0, :sprite => "", :list => list + [TestCmd.new(0, [])],
                   :condition => i == 0 ? {} : { :self_switch_valid => true, :self_switch_ch => "A" })
    end
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => id, :y => 3, :name => "HiddenItem", :pages => pages, :active_page => pages[0])
  end

  def hidden(*ids)
    World.next_frame
    ids.map { |id| Loc.hidden?($game_map.events[id]) ? true : false }
  end
end
