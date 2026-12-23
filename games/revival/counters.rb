module PokeAccess
  # Revival's counters: the nurse or clerk a sighted player sees behind one does nothing, and an unseen event on the
  # counter in front of them answers for them ("Enfermera Joy", a mart's clerk). Both are named for who answers.
  module RevivalCounters
    # Who answers at a counter: for an event unseen on it (Locator.visible?), the speaker its text opens with, if any;
    # for one seen beside it that does nothing (Locator.interactable?), that speaker or the unseen event's own name; nil
    # for any other event.
    def self.name(ev)
      loc = PokeAccess::Locator
      return ($game_map.counter?(ev.x, ev.y) rescue false) ? loc.text_speaker(ev) : nil unless loc.visible?(ev)
      return nil if loc.interactable?(ev)
      partner = counter_partner(ev)
      partner ? loc.text_speaker(partner) || loc.target_name(partner) : nil
    end

    # The unseen event the action key starts on a counter tile beside ev ($game_map.counter?), or nil.
    def self.counter_partner(ev)
      PokeAccess::DIR_DELTA.each_value do |dx, dy|
        x = ev.x + dx
        y = ev.y + dy
        next unless ($game_map.counter?(x, y) rescue false)
        PokeAccess::World::Events.at(x, y).each do |r|
          next if r.ev.equal?(ev) || r.trigger != 0 || PokeAccess::World::Events.visible?(r)
          return r.ev if PokeAccess::Locator.interactable?(r.ev)
        end
      end
      nil
    end
  end
end

PokeAccess::Game.define("revival") do
  event_name { |ev| PokeAccess::RevivalCounters.name(ev) }
end
