module PokeAccess
  # v22 bag (UI::BagVisuals): its list window is inactive, so items are read on the screen's cursor callback and
  # pocket changes on set_pocket.
  module BagV22
    # The focused bag entry: "Item ×qty" (or just the name for unstackable items), or the close label.
    def self.item_line(vis)
      id = (vis.item rescue nil)
      return PokeAccess::I18n.t(:mn_close_bag) unless id
      data = (GameData::Item.get(id) rescue nil)
      return id.to_s unless data
      PokeAccess::Info.set_info(:item, id)
      name = (data.display_name rescue (data.name rescue id).to_s)
      if (data.show_quantity? rescue false)
        qty = (vis.instance_variable_get(:@bag).quantity(id) rescue nil)
        return PokeAccess::I18n.t(:bag_item, :name => name, :qty => qty) if qty && qty > 0
      end
      name
    end

    # The current pocket's display name.
    def self.pocket_name(vis)
      p = (vis.pocket rescue nil)
      return nil unless p
      (GameData::BagPocket.get(p).name rescue p.to_s)
    end

    # Says the pocket and its focused item in one line, interrupting, and primes the cursor callback's dedup with
    # that item.
    def self.say_pocket(vis)
      line = item_line(vis)
      name = pocket_name(vis)
      parts = []
      parts.push(PokeAccess::I18n.t(:bag_pocket, :name => name)) if name && !name.to_s.empty?
      parts.push(line) if line && !line.to_s.empty?
      return if parts.empty?
      PokeAccess::V22.mark_entry(vis, line)
      PokeAccess.speak(parts.join(". "), true)
    end
  end
end

# Item navigation (fires in both the normal and choose-item loops).
PokeAccess::V22.on_nav("UI::BagVisuals") { |vis| PokeAccess::BagV22.item_line(vis) }

# A pocket change (set_pocket, which skips the nav callback), and the opening, whose initialize sets the pocket without
# set_pocket and never calls the nav callback: the pocket and its focused item. The opening is said as its first loop
# starts, past the filter a caller sets after building it (its set_pocket says the filtered pocket), and only if
# nothing has said them yet (the sell screen's price box does on its first paint).
if PokeAccess::Engine.has?("UI::BagVisuals")
  PokeAccess::Hooks.after_hook("UI::BagVisuals", :set_pocket) { |vis, _ret, _args| PokeAccess::BagV22.say_pocket(vis) }
  [:navigate, :navigate_choose_item].each do |loop_method|
    PokeAccess::Hooks.before_hook("UI::BagVisuals", loop_method, :optional => true) do |vis, _args|
      PokeAccess::BagV22.say_pocket(vis) if PokeAccess.ivar(vis, :@access_v22_key).nil?
    end
  end
end
