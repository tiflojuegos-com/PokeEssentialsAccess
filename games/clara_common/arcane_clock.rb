# The arcane clock (ItemsM), a ring of gem pictures with no text: entries are [picture, label, function], the picture
# blank while the gem is missing. The focused gem is said as the selector moves, by its label, which names its picture; a
# blank slot shows nothing of which gem goes there, so it is only said empty. The first one is queued, and the one said
# again after a message.
module PokeAccess
  module ClaraClock
    # An entry as the ring shows it: the gem's label, or that its slot is empty.
    def self.entry_text(item)
      item[0].to_s.empty? ? PokeAccess::I18n.t(:clara_gem_empty) : PokeAccess.clean(item[1].to_s)
    end

    # Keeps the focused entry for the info key.
    def self.publish(line)
      PokeAccess::Info.set_info(:text, line, line)
    end

    # Says the entry under the selector when it changes.
    def self.focus(menu)
      items = PokeAccess.ivar(menu, :@items)
      idx = PokeAccess.ivar(menu, :@selected_item)
      return unless items.is_a?(Array) && idx.is_a?(Integer) && items[idx].is_a?(Array)
      PokeAccess::Cursor.announce(menu, :clara_clock, idx, true, false) do
        line = PokeAccess::Verbosity.list_entry(entry_text(items[idx]), idx + 1, items.length)
        publish(line)
        line
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("clara_common") do
  after("ItemsM", :redrawSelector, :optional => true) { |menu, _r, _a| PokeAccess::ClaraClock.focus(menu) }
  around("ItemsM", :pbUpdate, :optional => true) do |menu, nxt, _a|
    PokeAccess::MenuReturn.over(lambda { PokeAccess::Cursor.again(menu, :clara_clock) }) { nxt.call }
  end
  clear_info_on("ItemsM", :pbEndScene)
end
