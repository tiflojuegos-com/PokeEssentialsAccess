# The mart and the Battle Point shop: rows say name and price, and the two windows beside the list (the focused
# item's count in the bag, what there is to spend) are watched; the info key reads the item's description.
module PokeAccess
  module Shops
    # The mart's openers and closers, named after the mode (it has no pbStartScene).
    MART_LIFECYCLE = { :open => [:pbStartBuyScene, :pbStartSellScene], :close => [:pbEndBuyScene, :pbEndSellScene] }

    # A Battle Point shop row (also emerald's Battle Point Mart): the @stock item named and priced through @adapter,
    # passing @useBP as the price's third argument where the window keeps one.
    def self.row(win, i)
      stock = win.instance_variable_get(:@stock)
      return nil unless stock.is_a?(Array)
      return PokeAccess::Menus.close_row(:pc_cancel) if i >= stock.length
      item = stock[i]
      return nil unless item
      ad = win.instance_variable_get(:@adapter)
      (PokeAccess::Info.note_item_desc(item, ad.getDescription(item)) rescue nil) if ad && ad.respond_to?(:getDescription)
      name = (ad.getDisplayName(item) rescue nil) if ad
      name = (PokeAccess::Data.item_name(item) || item.to_s) if name.nil? || name.to_s.empty?
      if ad
        use_bp = win.instance_variable_get(:@useBP)
        price = use_bp.nil? ? (ad.getDisplayPrice(item) rescue nil) : (ad.getDisplayPrice(item, false, use_bp) rescue nil)
      end
      row = (price && !price.to_s.empty?) ? "#{name}, #{price}" : name
      PokeAccess::Info.set_info(:item, item, row)
      row
    end

    # A shop's list as its choosing loop is entered again, back from a notice, a question or a quantity with the cursor
    # where it was: its row is due again (Menus.list_again). For each scene with a loop of its own.
    def self.row_again(scene)
      PokeAccess::Menus.list_again(PokeAccess.sprite(scene, "itemwindow"))
    end

    # A shop scene's own notices and questions, drawn over its list.
    PROMPTS = [:pbConfirm, :pbDisplay, :pbDisplayPaused]

    # Keeps on both info keys what a shop scene waits on: each notice and question, and the quantity prompt with its
    # amount and total. The focused row comes back after. Saying them is ScreenMessages', or the shop's own reader's.
    def self.hold_prompts(cname)
      PROMPTS.each do |meth|
        PokeAccess::Hooks.around_hook(cname, meth, :optional => true) do |_scene, nxt, args|
          PokeAccess::Info.while_shown(prompt_line(args)) { nxt.call }
        end
      end
      PokeAccess::Hooks.around_hook(cname, :pbChooseNumber, :optional => true) do |scene, nxt, args|
        prompt_open(scene, prompt_line(args))
        begin
          PokeAccess::Info.while_shown(@question) { nxt.call }
        ensure
          prompt_close
        end
      end
    end

    # The line a prompt method is given to draw, or nil where it is given none.
    def self.prompt_line(args)
      args[0].is_a?(String) ? PokeAccess.dialogue_text(args[0]) : nil
    end

    # Watches a quantity prompt from its opening to prompt_close, for the amounts and the count in the bag it writes.
    # param question the line it asks, already cleaned
    def self.prompt_open(scene, question = nil)
      @prompt = scene
      @question = question
      @count = nil
    end

    # A quantity prompt's amount and total as they change, for the info keys: with its question, and Ctrl+T with the
    # count in the bag too.
    def self.prompt_amount(amount)
      return unless @prompt
      line = PokeAccess.sentences([@question, amount])
      PokeAccess::Info.set_info(:text, line, line)
      PokeAccess::Info.add_to_row(@count, :mart_bag)
    end

    # Stops watching, dropping a count in the bag that no amount followed.
    def self.prompt_close
      @prompt = @question = @count = nil
      PokeAccess::NumberEntry.aside = nil
    end

    # A window's new text while the prompt runs: the first one of a window the prompt made itself (the question is in
    # one of the scene's sprites), shown and not the amount, is the count in the bag ("In Bag: 5", only when buying),
    # said after the amount.
    def self.prompt_text(win, raw)
      scene = @prompt
      return if scene.nil? || @count || !(win.visible rescue true)
      sprites = PokeAccess.ivar(scene, :@sprites)
      return if sprites.is_a?(Hash) && sprites.values.any? { |s| s.equal?(win) }
      t = PokeAccess.clean(raw.to_s.gsub(PokeAccess::NumberEntry::LAYOUT, " "))
      return if t.empty? || PokeAccess::NumberEntry.line(raw)
      @count = t
      PokeAccess::Info.add_to_row(t, :mart_bag)
      PokeAccess::NumberEntry.aside = t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# Global rather than per profile: an extractor for a class the running game lacks is never reached.
PokeAccess::Menus.def_extractor("Window_BattlePointShop") do |win, i|
  PokeAccess::Shops.row(win, i)
end

# The bag box is hidden on the Cancel row rather than cleared, so it is read only while shown.
PokeAccess::InfoWindow.watch("BattlePointShop_Scene", "qtywindow", :bp_shop_bag, :reading => [:shop_item, :medium])
PokeAccess::InfoWindow.watch("BattlePointShop_Scene", "battlepointwindow", :bp_shop_points)
PokeAccess::Hooks.clear_info_on("BattlePointShop_Scene", :pbEndScene)
PokeAccess::Hooks.before_hook("BattlePointShop_Scene", :pbChooseItem, :optional => true) do |scene, _a|
  PokeAccess::Shops.row_again(scene)
end

PokeAccess::Engine.scene_classes("PokemonMartScene", "PokemonMart_Scene", "BattlePointShop_Scene").each do |cls|
  PokeAccess::Shops.hold_prompts(cls)
end

# qtywindow exists only in the modern layout, hence optional; the money window everywhere. Up to v19 the count in the
# bag is instead a window of the quantity prompt's own (Shops.prompt_text).
PokeAccess::Engine.scene_classes("PokemonMartScene", "PokemonMart_Scene").each do |cls|
  PokeAccess::InfoWindow.watch(cls, "qtywindow", :mart_bag,
                               PokeAccess::Shops::MART_LIFECYCLE.dup.merge!(:optional => true, :reading => [:shop_item, :medium]))
  PokeAccess::InfoWindow.watch(cls, "moneywindow", :mart_money, PokeAccess::Shops::MART_LIFECYCLE)
  PokeAccess::Hooks.before_hook(cls, :pbChooseBuyItem, :optional => true) do |scene, _a|
    PokeAccess::Shops.row_again(scene)
  end
end
PokeAccess::Hooks.after_hook("Window_AdvancedTextPokemon", :text=, :optional => true) do |w, _r, args|
  PokeAccess::Shops.prompt_text(w, args[0])
end
PokeAccess::Engine.scene_classes("PokemonMartScene", "PokemonMart_Scene").each do |cls|
  [:pbEndBuyScene, :pbEndSellScene].each { |meth| PokeAccess::Hooks.clear_info_on(cls, meth) }
end
