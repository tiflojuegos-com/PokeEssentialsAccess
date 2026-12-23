module PokeAccess
  # The icon both Infinite Fusion games float over a character's head, which only its drawing tells: the game's own
  # (QuestIcons.rb), a move to teach, a trade, a quest or something to say, the last two down once talked to; or an event
  # of the "symbols" sheet standing a tile above, said with who stands below and not listed.
  module IFNpcIcons
    # The event's flag of each icon and its words, the one drawn where a character has two first.
    ICONS = [[:@show_tutor_icon, :if_icon_tutor], [:@show_trade_icon, :if_icon_trade], [:@show_quest_icon, :if_icon_quest],
             [:@show_dialog_icon, :if_icon_dialog]]
    BUBBLE_SHEET = "symbols"
    # The words of each icon of that sheet, by its row and column; Kanto's draws the first alone.
    BUBBLES = {
      [2, 0] => :if_icon_dialog, [2, 1] => :if_icon_quest, [2, 2] => :if_icon_trade, [2, 3] => :if_icon_tutor,
      [4, 0] => :if_icon_egg, [4, 1] => :if_icon_clothes, [4, 2] => :if_icon_hair, [4, 3] => :if_icon_hat,
      [6, 0] => :if_icon_hm, [6, 1] => :if_icon_magma, [6, 2] => :if_icon_aqua
    }

    # The words of the icon over ev, or nil with none.
    def self.words(ev)
      hit = ICONS.find { |flag, _key| PokeAccess.ivar(ev, flag) }
      hit ? PokeAccess::I18n.t(hit[1]) : nil
    end

    # True for an event of the "symbols" sheet.
    def self.bubble?(ev)
      ev.character_name.to_s == BUBBLE_SHEET
    end

    # The words of the "symbols" event drawn a tile above ev, or nil.
    def self.bubble_words(ev)
      return nil if ev.nil? || $game_map.nil?
      over = $game_map.events.values.find do |o|
        bubble?(o) && o.x == ev.x && o.y == ev.y - 1 && PokeAccess::Locator.shown?(o)
      end
      key = over && BUBBLES[[over.direction, (over.pattern rescue 0).to_i]]
      key ? PokeAccess::I18n.t(key) : nil
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  name_mark { |ev| PokeAccess::IFNpcIcons.words(ev) }
  name_mark { |ev| PokeAccess::IFNpcIcons.bubble_words(ev) }
  event_hidden { |ev| PokeAccess::IFNpcIcons.bubble?(ev) }
end
