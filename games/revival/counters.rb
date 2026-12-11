module PokeAccess
  # Revival's counters: the nurse or clerk a sighted player sees behind one does nothing, and an unseen event on the
  # counter in front of them answers for them ("Enfermera Joy", a mart's clerk). The one seen is named for it.
  module RevivalCounters
    # The name of the unseen event the player talks to on a counter beside ev, for ev seen (Locator.visible?) and doing
    # nothing (Locator.interactable?); nil for any other event.
    def self.name(ev)
      loc = PokeAccess::Locator
      return nil unless loc.visible?(ev) && !loc.interactable?(ev)
      partner = counter_partner(ev)
      partner ? loc.target_name(partner) : nil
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
