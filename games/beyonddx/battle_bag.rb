module PokeAccess
  # Beyond DX's battle bag, the Elite Battle System's NewBattleBag (0213_EliteBattle_3.rb), which sorts the whole bag by
  # kind into four pockets: the four pocket buttons, the last-used item and back, a pocket's item grid under its name
  # and page, and the use/don't-use confirmation with the item's description. The buttons are one picture
  # (battleBagChoices) naming the kind each holds, which a pocket's header does not always repeat: the fourth, battle
  # items, heads its list with pbPocketNames[7], Key Items in this game's list.
  module BeyondBattleBag
    # What the buttons' picture names, in button order: the kinds drawPocket fills them with.
    BUTTONS = [:bdx_bag_medicine, :bdx_bag_balls, :bdx_bag_berries, :bdx_bag_battle]

    # Width of one box in the confirmation's selection frame, whose source x starts two boxes in.
    CONFIRM_BOX = 466

    # Forgets what the bag last said, so its opening reads the focused button again.
    def self.opened(bag)
      PokeAccess::Cursor.reset(bag, :bdx_bag)
      PokeAccess::Cursor.reset(bag, :bdx_bag_page)
    end

    # Says the bag's focused entry once per change; silent while a chosen item waits for its confirmation.
    def self.update(bag)
      return if PokeAccess.ivar(bag, :@ret)
      if PokeAccess.ivar(bag, :@selPocket).to_i == 0
        PokeAccess::Cursor.reset(bag, :bdx_bag_page)
        idx = PokeAccess.ivar(bag, :@index)
        PokeAccess::Cursor.announce(bag, :bdx_bag, "m#{idx}") { main_text(bag, idx) }
      else
        pocket(bag)
      end
    end

    # A main-screen button: a pocket by the kind its picture names, the last-used item with its name, or back; also the info
    # key's.
    def self.main_text(bag, idx)
      last = PokeAccess.ivar(bag, :@lastUsed)
      text = case idx
             when 0, 1, 2, 3 then PokeAccess::I18n.t(BUTTONS[idx])
             when 4 then "#{PokeAccess::I18n.t(:bb_last)}, #{PBItems.getName(last)}"
             when 5 then PokeAccess::I18n.t(:bb_back)
             end
      idx == 4 && last.to_i > 0 ? PokeAccess::Info.set_info(:item, last) : PokeAccess::Info.set_info(:text, text)
      text
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Inside a pocket: the focused item or back, headed by the pocket name and page when the page changes.
    def self.pocket(bag)
      back = PokeAccess.ivar(bag, :@back)
      item = PokeAccess.ivar(bag, :@item).to_i
      key = back ? "back" : "i#{PokeAccess.ivar(bag, :@selPocket)}-#{item}"
      PokeAccess::Cursor.announce(bag, :bdx_bag, key) do
        [header(bag, item), (back ? PokeAccess::Menus.close_row(:bb_back) : entry(bag, item))].compact.join(". ")
      end
    end

    # The pocket name and page the header paints (six items a page), when that page was not the last one said.
    def self.header(bag, item)
      page = item / 6
      return nil unless PokeAccess::Cursor.changed?(bag, :bdx_bag_page, "#{PokeAccess.ivar(bag, :@selPocket)}-#{page}")
      "#{PokeAccess.ivar(bag, :@pname)}, #{page + 1}/#{PokeAccess.ivar(bag, :@pages)}"
    end

    # A pocket slot as its button paints it, the item's name and "x" with the quantity; also the info key's item.
    def self.entry(bag, item)
      e = (PokeAccess.ivar(bag, :@pocket) || [])[item]
      return nil unless e
      PokeAccess::Info.set_info(:item, e[0])
      "#{PBItems.getName(e[0])}, x#{e[1]}"
    end

    # Runs the use/don't-use confirmation: the item's description first, then the box poll finds focused.
    def self.confirm(bag)
      ret = PokeAccess.ivar(bag, :@ret)
      desc = (pbGetMessage(PokeAccess.const_at("MessageTypes::ItemDescriptions"), ret) rescue nil)
      PokeAccess.speak(PokeAccess.clean(desc.to_s), true) if desc && !desc.to_s.empty?
      @confirm = bag
      yield
    ensure
      @confirm = nil
      PokeAccess::Cursor.reset(bag, :bdx_bag_confirm)
      PokeAccess::Cursor.reset(bag, :bdx_bag)
    end

    # Each frame of a confirmation: says the box its selection frame sits on (use or don't use), the first queued.
    def self.poll
      bag = @confirm
      return unless bag
      sel = PokeAccess.sprite(bag, "sel")
      idx = sel ? sel.src_rect.x / CONFIRM_BOX - 2 : nil
      return unless idx == 0 || idx == 1
      PokeAccess::Cursor.announce(bag, :bdx_bag_confirm, idx, true, false) do
        PokeAccess::I18n.t(idx == 0 ? :bdx_bag_use : :bdx_bag_dont_use)
      end
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  before("NewBattleBag", :show) { |bag, _a| PokeAccess::BeyondBattleBag.opened(bag) }
  after("NewBattleBag", :update, :hook_container => true) { |bag, _r, _a| PokeAccess::BeyondBattleBag.update(bag) }
  around("NewBattleBag", :useItem?) { |bag, nxt, _a| PokeAccess::BeyondBattleBag.confirm(bag) { nxt.call } }
  poll_each_frame { PokeAccess::BeyondBattleBag.poll }
end
