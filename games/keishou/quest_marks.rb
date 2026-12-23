# Event Indicators in Keishou's release (000_Settings.rb, 001_Script.rb), older than plugins/event_indicators.rb's: the
# marker it floats over an event whose active page carries an "Event Indicator" comment, said after the event's name by
# the locator while it shows: the Day Care's egg and the quest markers, each kind of quest by the colour the game's sign
# in Yosei Woods explains (orange for the main ones, blue for those the story also asks for, green for the optional ones).
module PokeAccess
  module KeishouQuestMarks
    # What each kind of quest marker ends its type with, and its words.
    KINDS = [[/main\z/, :ks_quest_main], [/supp\z/, :ks_quest_supp], [/opt\z/, :ks_quest_opt]]

    # The marker showing over one of the map's own events, as words, or nil; the map's spriteset holds one per event id.
    def self.mark(ev)
      eid = PokeAccess::Locator.event_id_of(ev)
      return nil unless eid && ($game_map.events[eid] rescue nil).equal?(ev)
      sprites = ($scene.spriteset((ev.map_id rescue 0)).event_indicator_sprites rescue nil)
      s = sprites.is_a?(Array) ? sprites[eid] : nil
      return nil if s.nil? || (s.disposed? rescue true) || !(s.visible rescue false)
      word((s.type rescue nil).to_s)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The words for a marker's type, or nil for one that names nothing.
    def self.word(type)
      return PokeAccess::I18n.t(:evind_egg) if type == "egg"
      return nil unless type =~ /\Aquest/i && type !~ /\Aquestion/i
      kind = KINDS.find { |re, _key| type =~ re }
      PokeAccess::I18n.t(kind ? kind[1] : :evind_quest)
    end
  end
end

PokeAccess::Locator.register_rule(:mark) { |t| PokeAccess::KeishouQuestMarks.mark(t) }
