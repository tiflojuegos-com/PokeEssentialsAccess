# Event Indicators (its current release): the marker it floats over an event whose active page carries an "Event
# Indicator" comment, said after the event's name by the locator while it shows. The quest markers are named, those that
# draw the emblem of a type's master ("questgrassmaster", Decades) by the type, and the rematch one (Hero Legacy).
module PokeAccess
  module EventIndicators
    # The words for a marker type: the type of a master's emblem, unknown for one that draws question marks; a quest for
    # one drawn with the plugin's quest graphics ("quest", "questsimple"...); a trainer to fight again for "rematch";
    # nil for any other.
    def self.type_words(type)
      t = type.to_s
      return PokeAccess::I18n.t(:phone_rematch) if t =~ /\Arematch\z/i
      if t =~ /\Aquest(\w+)master\z/i
        name = (PokeAccess::Data.type_name($1.upcase.to_sym) rescue nil)
        return PokeAccess::I18n.t(:evind_type_emblem, :type => name || PokeAccess::I18n.t(:evind_type_unknown))
      end
      (t =~ /\Aquest/i && t !~ /\Aquestion/i) ? PokeAccess::I18n.t(:evind_quest) : nil
    end

    # The marker showing over one of the map's own events, as words: nil when it has none, it is hidden or disposed,
    # its type has no words, or the target is no map event. The markers live in the map's spriteset, one per
    # event id.
    def self.mark(ev)
      eid = PokeAccess::Locator.event_id_of(ev)
      return nil unless eid && ($game_map.events[eid] rescue nil).equal?(ev)
      set = ($scene.spriteset((ev.map_id rescue 0)) rescue nil)
      sprites = (set.event_indicator_sprites rescue nil)
      return nil unless sprites.is_a?(Array)
      s = sprites[eid]
      return nil if s.nil? || (s.disposed? rescue true) || !(s.visible rescue false)
      type_words((s.type rescue nil))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Locator.register_rule(:mark) { |t| PokeAccess::EventIndicators.mark(t) }
