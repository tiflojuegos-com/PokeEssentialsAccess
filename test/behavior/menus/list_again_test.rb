# A list that takes the keys again with its cursor where it was, after what was chosen from it (Menus.list_again): its row
# is said again, queued, unless nothing was said since it was read. The bag, the marts and the Purify Chamber's sets.
class ListAgainTest < PokeAccessTest
  # The game's list scenes, cut to their list's loop: a call of it is one frame here.
  class ListScene
    attr_reader :list

    def initialize(name, rows)
      @list = Window_DrawableCommand.new(rows)
      @list.active = false
      @sprites = { name => @list }
    end

    def browse
      @list.active = true
      @list.update
      @list.active = false
      @list.index
    end
  end

  Mart = Class.new(ListScene) { def pbChooseBuyItem; browse; end }
  Points = Class.new(ListScene) { def pbChooseItem; browse; end }
  Bag = Class.new(ListScene) { def pbChooseItem(_lock = false); browse; end }
  Chamber = Class.new(ListScene) { def pbChooseSet; browse; end }

  LISTS = [["core/menus/shops.rb", :PokemonMartScene, Mart, "itemwindow", :pbChooseBuyItem],
           ["games/emerald/battle_point_mart.rb", :PokemonMart_Scene_BattlePoints, Mart, "itemwindow", :pbChooseBuyItem],
           ["core/menus/shops.rb", :BattlePointShop_Scene, Points, "itemwindow", :pbChooseItem],
           ["games/sevii/vending_machine.rb", :VendingMachineScene, Mart, "itemwindow", :pbChooseBuyItem],
           ["games/vitro/creature_mart.rb", :PokemonCreaturesMart_Scene, Mart, "itemwindow", :pbChooseBuyItem],
           ["games/infinitefusion_common/shop_actions.rb", :ClothesShopView, Mart, "itemwindow", :pbChooseBuyItem],
           ["plugins/secret_bases.rb", :SecretBaseMart_Scene, Mart, "itemwindow", :pbChooseBuyItem],
           ["core/menus/menus.rb", :PokemonBag_Scene, Bag, "itemwindow", :pbChooseItem],
           ["core/menus/menus.rb", :PokemonBag_Scene, Bag, "itemlist", :pbChooseItem],
           ["core/menus/purify_chamber.rb", :PurifyChamberScene, Chamber, "setwindow", :pbChooseSet]]

  test "each list says its row as it opens, and again, queued, once what was chosen from it is over" do
    each_list do |scene, loop_of, what|
      assert_equal [["Repel", false]], said { scene.send(loop_of) }, "#{what}, opening"
      PokeAccess.speak("How many?", true)
      assert_equal [["Repel", false]], said { scene.send(loop_of) }, "#{what}, back on it"
    end
  end

  test "a list says a row it left changed as it is now, once" do
    each_list do |scene, loop_of, what|
      scene.send(loop_of)
      PokeAccess.speak("Done.", true)
      scene.list.commands[0] = "Ether"
      assert_equal [["Ether", false]], said { scene.send(loop_of) }, what
    end
  end

  test "a row still the last thing said is not repeated" do
    each_list do |scene, loop_of, what|
      next if loop_of == :pbChooseSet
      scene.send(loop_of)
      assert_equal [], said { scene.send(loop_of) }, what
    end
  end

  private

  # Runs the block with each list's scene under its reader, its loop's name and which it is.
  def each_list
    LISTS.each do |file, cname, cls, window, loop_of|
      fresh = Class.new(cls)
      with_files(file, :named => { cname => fresh }) do
        SpeakCapture.clear
        yield fresh.new(window, ["Repel", "Potion"]), loop_of, "#{cname} (#{window})"
      end
    end
  end

  def said
    SpeakCapture.clear
    yield
    SpeakCapture.log.dup
  end
end
