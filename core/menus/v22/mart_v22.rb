module PokeAccess
  # v22 marts: the buy list's line for the focused item and its count in the bag (UI::MartVisuals), the money box of
  # both screens and, selling (UI::BagSellVisuals), the price box beside the bag ("Price each: $200", or that the item
  # cannot be sold), said queued behind the bag's line.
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
      PokeAccess::V22.heard(vis)
    end

    # Says the money box beside the list ("Money: $3000"), queued, as the screen opens and when a deal changes it.
    def self.say_money(vis)
      t = PokeAccess.clean((PokeAccess.sprite(vis, :money_window).text rescue "").to_s)
      return if t.empty? || !PokeAccess::Cursor.changed?(vis, :sell_money, t)
      PokeAccess.speak(t, false)
      PokeAccess::V22.heard(vis)
    end

    # A buy list row: the item with the stock's buy_price_string, which carries the unit, then from medium what the box
    # beside the list says of it in the bag ("In Bag: 3"); or the quit row.
    def self.buy_line(vis)
      id = (vis.item rescue nil)
      return PokeAccess::Menus.close_row(:pc_cancel) unless id
      data = (GameData::Item.get(id) rescue nil)
      name = data ? (data.display_name rescue (data.name rescue id).to_s) : id.to_s
      price = ((vis.instance_variable_get(:@stock).buy_price_string(id)) rescue nil)
      row = price ? PokeAccess::I18n.t(:mart_item, :name => name, :price => price) : name
      count = (PokeAccess.sprite(vis, :bag_quantity_window).text rescue "").to_s
      count = PokeAccess.clean(count.gsub(PokeAccess::NumberEntry::LAYOUT, " "))
      parts = [[row, :brief], [count, :medium]]
      PokeAccess::Info.set_info(:item, id, PokeAccess::Verbosity.full_line(parts, ". ")) if data
      PokeAccess::Verbosity.line(:shop_item, parts, ". ")
    end

    # The list taking the keys again: the focused row, queued, unless it is still the last thing said; after a deal its
    # count changed, or the item left the list.
    def self.buy_looped(vis)
      line = buy_line(vis)
      return if line.to_s.empty? || PokeAccess::V22.still_heard?(vis, line)
      PokeAccess::V22.mark_entry(vis, line)
      PokeAccess.speak(line, false, :menu)
      PokeAccess::V22.heard(vis)
    end
  end
end

# v22 Poke Mart buy list (UI::MartVisuals, and the BP shop that inherits it): the focused item on each cursor move, on
# opening, whose initialize never calls the cursor callback (the build run unguarded so its hooks speak), then the
# money, and on going back to the list from a deal or a refusal. Selling's item line comes from the bag's readers,
# which UI::BagSellVisuals reuses; its price box is read below.
PokeAccess::V22.on_nav("UI::MartVisuals") { |vis| PokeAccess::MartV22.buy_line(vis) }
if PokeAccess::Engine.has?("UI::MartVisuals")
  PokeAccess::Hooks.after_hook("UI::MartVisuals", :initialize, :optional => true,
                                                               :hook_container => true) do |vis, _r, _a|
    PokeAccess::V22.say_entry(vis, PokeAccess::MartV22.buy_line(vis))
    PokeAccess::MartV22.say_money(vis)
  end
  PokeAccess::Hooks.before_hook("UI::MartVisuals", :navigate, :optional => true) do |vis, _a|
    PokeAccess::MartV22.buy_looped(vis)
  end
end

# The price box repainted: after the bag's cursor callback, for the row whose line it read; on opening, before any
# line, the pocket and the focused row's line first, interrupting, as the bag says them on opening. Inside set_pocket
# the reentrancy guard skips it, and the pocket change below says the price; a row a sale emptied has its price said
# with its own line, as the bag's loop starts again.
PokeAccess::Hooks.after_hook("UI::BagSellVisuals", :refresh_unit_price_window, :optional => true) do |vis, _r, _a|
  read = PokeAccess.ivar(vis, :@access_v22_key)
  PokeAccess::BagV22.say_pocket(vis) if read.nil?
  PokeAccess::MartV22.say_sell_price(vis) if read.nil? || read == [(vis.index rescue nil), PokeAccess::BagV22.item_line(vis)]
end if PokeAccess::Engine.has?("UI::BagSellVisuals")

# A pocket change: the price behind the pocket and item line the bag's set_pocket hook has just said. Bound on the
# subclass after bag_v22 wraps UI::BagVisuals#set_pocket, so this wrapper runs that one first.
PokeAccess::Hooks.after_hook("UI::BagSellVisuals", :set_pocket, :optional => true) do |vis, _r, _a|
  PokeAccess::MartV22.say_sell_price(vis, true)
end if PokeAccess::Engine.has?("UI::BagSellVisuals")

# The money box, painted by every refresh; the buy list's first, while it is built, waits for its first row.
["UI::BagSellVisuals", "UI::MartVisuals"].each do |cn|
  PokeAccess::Hooks.after_hook(cn, :refresh, :optional => true, :hook_container => true) do |vis, _r, _a|
    PokeAccess::MartV22.say_money(vis) if cn == "UI::BagSellVisuals" || PokeAccess.ivar(vis, :@access_v22_key)
  end if PokeAccess::Engine.has?(cn)
end
