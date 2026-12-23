module PokeAccess
  # The items on the ground that turn out to be a wild Pokemon, drawn as the real ones of their map. Naming the item of the
  # real ones would tell them apart, so on a map with a false one all of that look are an object; with the puzzle assist
  # the real ones say their item and the false one its Pokemon.
  module Locator
    # The sheets that draw an item ball by their own name, all alike to the eye whatever each file is called.
    ITEM_LOOK_RE = /\Aobjeto\z|(?:object|item).*ball/i

    # What an item drawn like a false one is said as, or the false one itself; nil for any other event. A chest says
    # whether it is closed, as the real ones do, and what it is to the assist.
    def self.doubtful_item(ev)
      sheet = ev.character_name.to_s
      return nil if sheet.empty?
      hidden = false_item(ev)
      chest = sheet =~ CHEST_WORDS_RE
      return nil unless chest ? hidden && PokeAccess::Puzzles.assist? : doubtful_look?(sheet)
      return nil unless hidden || (hands_silently?(PokeAccess.ivar(ev, :@list)) && !told_otherwise?(ev))
      look = PokeAccess::I18n.t(chest ? :loc_chest : :loc_object)
      return look unless PokeAccess::Puzzles.assist?
      hidden ? PokeAccess::I18n.t(:loc_false_item, :look => look, :name => hidden) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The wild Pokemon an event's live page fights with no item in it, or nil; one that speaks first only where it wears what
    # an item does, as it speaks once touched, and asks nothing (a starter's ball is chosen before a fight). None for a
    # puzzle's piece or what a field move clears, which say what they are.
    def self.false_item(ev)
      verdict(ev, :false_item) do
        list = PokeAccess.ivar(ev, :@list)
        fights = list.is_a?(Array) && !hands_silently?(list)
        found = fights ? script_call_find(ev, [list]) { |s| wild_call_species(s) } : nil
        hides = found && (silent_fight?(ev, list) || (dressed_as_item?(ev) && list.none? { |c| (c.code rescue 0) == 102 }))
        hides && !told_otherwise?(ev) ? found : nil
      end
    end

    # Whether a page's wild fight comes before any word of it.
    def self.silent_fight?(ev, list)
      !script_call_find(ev, [before_words(list)]) { |s| wild_call_species(s) }.nil?
    end

    # Whether an event's sheet is an item ball's, or one a silent item of the map wears.
    def self.dressed_as_item?(ev)
      sheet = ev.character_name.to_s
      return false if sheet.empty? || sheet =~ CHEST_WORDS_RE
      return true if sheet =~ ITEM_LOOK_RE
      (($game_map.events.values rescue nil) || []).any? { |other| other && !other.equal?(ev) && item_look?(other, sheet) }
    end

    # Whether a map's puzzle names an event, or a field move clears it.
    def self.told_otherwise?(ev)
      PokeAccess::Puzzles.piece_name(ev) || fieldmove_label(ev) ? true : false
    end

    # Whether a page's commands hand over an item with no word before it.
    def self.hands_silently?(list)
      list.is_a?(Array) && script_calls(before_words(list)).any? { |s| s =~ ITEM_GIFT_ID_RE } ? true : false
    end

    # Whether a sheet looks like that of a false item of this map: the same, or both an item ball's.
    def self.doubtful_look?(sheet)
      worn = false_looks
      worn.include?(sheet) || (sheet =~ ITEM_LOOK_RE && worn.any? { |other| other =~ ITEM_LOOK_RE }) ? true : false
    end

    # The sheets the false items of this map wear now, those that draw an item: by their name, or as its real ones wear
    # them. Not a chest's nor one that draws a Pokemon. Kept while no page of the map turns.
    def self.false_looks
      PokeAccess::World::Events.sync
      key = [($game_map.map_id rescue nil), PokeAccess::World::Events.turns]
      return @false_looks[1] if @false_looks && @false_looks[0] == key
      evs = (($game_map.events.values rescue nil) || []).compact
      fakes, rest = evs.partition { |ev| false_item(ev) }
      worn = fakes.map { |ev| ev.character_name.to_s }.uniq
      worn = worn.reject { |sheet| sheet.empty? || sheet =~ CHEST_WORDS_RE || drawn_species(sheet) }
      worn = worn.select { |sheet| sheet =~ ITEM_LOOK_RE || rest.any? { |ev| item_look?(ev, sheet) } }
      @false_looks = [key, worn]
      worn
    end

    # Whether some page of an event is a silent item drawn with a sheet.
    def self.item_look?(ev, sheet)
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      Array(pages).any? { |page| (page.graphic.character_name rescue nil).to_s == sheet && hands_silently?((page.list rescue nil)) }
    end
  end
end

PokeAccess::Caches.register(:false_looks) { PokeAccess::Locator.instance_variable_set(:@false_looks, nil) }
