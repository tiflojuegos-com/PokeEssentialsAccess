# The shops with a scene of their own (Shops.hold_prompts): each notice, question and quantity is on both info keys while
# the shop waits on it, and the focused row comes back after.
class ShopPromptsTest < PokeAccessTest
  # A shop's scene as far as its prompts go, each handed the block that looks while it waits.
  class Shop
    def pbDisplay(msg, _brief = false); yield; msg; end
    def pbDisplayPaused(msg); yield; msg; end
    def pbConfirm(_msg); yield; true; end
    def pbChooseNumber(_helptext, _item, _maximum); yield; 3; end
  end

  SHOPS = [["games/emerald/battle_point_mart.rb", :PokemonMart_Scene_BattlePoints],
           ["games/uranium/berry_mart.rb", :PokemonBerryMartScene],
           ["games/darkhorizon/cp_moves.rb", :BattlePointShop_Moves_Scene],
           ["plugins/secret_bases.rb", :SecretBaseMart_Scene],
           ["plugins/secret_bases.rb", :SecretBaseMartParedSuelo_Scene]]

  test "what each shop waits on is on both info keys, and its row comes back" do
    SHOPS.each do |file, cname|
      fresh = Class.new(Shop)
      with_files(file, :named => { cname => fresh }) do
        PokeAccess::Info.set_info(:text, "Potion", "Potion, 300")
        shop = fresh.new
        { :pbDisplay => [], :pbDisplayPaused => [], :pbConfirm => [], :pbChooseNumber => [1, 9] }.each do |meth, rest|
          shop.send(meth, "Anything else?", *rest) { assert_equal ["Anything else?"] * 2, keys, "#{cname}##{meth}" }
          assert_equal ["Potion", "Potion, 300"], keys, "#{cname} after #{meth}"
        end
      end
    end
  end

  private

  def keys; [PokeAccess::Info.info_text, PokeAccess::Info.row_text]; end
end
