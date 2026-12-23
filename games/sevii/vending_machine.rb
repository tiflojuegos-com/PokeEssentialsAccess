# Sevii's vending machine (the B2W2 mart script's VendingMachineScene): its help window's messages and questions as
# shown, its money window from opening to close, the count in the bag after the quantity's first amount, and its row
# again as each of them gives the list the keys back.
PokeAccess::Game.define("sevii") do
  [:pbDisplay, :pbDisplayPaused, :pbConfirm].each do |meth|
    before("VendingMachineScene", meth) { |_s, args| PokeAccess.say_screen_message(args) }
  end
  info_window("VendingMachineScene", "moneywindow", :mart_money, PokeAccess::Shops::MART_LIFECYCLE)
  before("VendingMachineScene", :pbChooseBuyItem) { |scene, _a| PokeAccess::Shops.row_again(scene) }
  around("VendingMachineScene", :pbChooseNumber) do |scene, nxt, _a|
    PokeAccess::Shops.prompt_open(scene)
    begin
      nxt.call
    ensure
      PokeAccess::Shops.prompt_close
    end
  end
end
