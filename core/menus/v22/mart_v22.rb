module PokeAccess
  # v22 marts: the buy list's line for the focused item (UI::MartVisuals) and, selling (UI::BagSellVisuals), the price
  # box beside the bag ("Price each: $200", or that the item cannot be sold), said queued behind the bag's line.
  module MartV22
    # Says the price box's text, queued, once per line read and box text unless again is set; nothing while the box is
    # hidden (the close row).
    # param again true right after a line that interrupted the price said before it
    def self.say_sell_price(vis, again = false)
      win = PokeAccess.sprite(vis, :unit_price_window)
      t = (win && (win.visible rescue false)) ? PokeAccess.clean((win.text rescue "").to_s) : ""
      key = [PokeAccess.ivar(vis, :@access_v22_key), t]
      return if t.empty? || (!again && key == PokeAccess.ivar(vis, :@access_sell_price))
      vis.instance_variable_set(:@access_sell_price, key)
      PokeAccess.speak(t, false)
    end

    # A buy list row: the item with the stock's buy_price_string, which carries the unit, or the quit row.
    def self.buy_line(vis)
      id = (vis.item rescue nil)
      return PokeAccess::I18n.t(:pc_cancel) unless id
      data = (GameData::Item.get(id) rescue nil)
      name = data ? (data.display_name rescue (data.name rescue id).to_s) : id.to_s
      PokeAccess::Info.set_info(:item, id) if data
      price = ((vis.instance_variable_get(:@stock).buy_price_string(id)) rescue nil)
      price ? PokeAccess::I18n.t(:mart_item, :name => name, :price => price) : name
    end
  end
end

# v22 Poke Mart buy list (UI::MartVisuals, and the BP shop that inherits it): the focused item on each cursor move and
# on opening, whose initialize never calls the cursor callback (the build run unguarded so its hooks speak). Selling's
# item line comes from the bag's readers, which UI::BagSellVisuals reuses; its price box is read below.
PokeAccess::V22.on_nav("UI::MartVisuals") { |vis| PokeAccess::MartV22.buy_line(vis) }
PokeAccess::Hooks.after_hook("UI::MartVisuals", :initialize, :optional => true, :hook_container => true) do |vis, _r, _a|
  PokeAccess::V22.say_entry(vis, PokeAccess::MartV22.buy_line(vis))
end if PokeAccess::Engine.has?("UI::MartVisuals")

# The price box repainted: after the bag's cursor callback, for the row whose line it read; on opening, before any
# line, the pocket and the focused row's line first, interrupting, as the bag says them on opening. Inside set_pocket
# the reentrancy guard skips it, and the pocket change below says the price.
PokeAccess::Hooks.after_hook("UI::BagSellVisuals", :refresh_unit_price_window, :optional => true) do |vis, _r, _a|
  read = PokeAccess.ivar(vis, :@access_v22_key)
  PokeAccess::BagV22.say_pocket(vis) if read.nil?
  PokeAccess::MartV22.say_sell_price(vis) if read.nil? || read[0] == (vis.index rescue nil)
end if PokeAccess::Engine.has?("UI::BagSellVisuals")

# A pocket change: the price behind the pocket and item line the bag's set_pocket hook has just said. Bound on the
# subclass after bag_v22 wraps UI::BagVisuals#set_pocket, so this wrapper runs that one first.
PokeAccess::Hooks.after_hook("UI::BagSellVisuals", :set_pocket, :optional => true) do |vis, _r, _a|
  PokeAccess::MartV22.say_sell_price(vis, true)
end if PokeAccess::Engine.has?("UI::BagSellVisuals")
