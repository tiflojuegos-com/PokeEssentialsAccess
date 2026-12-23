# Platinum Dawn's contest halls: the crowd in the stands, up to eighty people and Pokemon who say nothing, stays out of
# the locator and the sonar, so what is left are the contestants, the counters and the judges. Those who sit at the table
# before the stage say nothing either, and the one of the performance round wears the name of Essentials' reader of
# footprints: all are said as judges, as that one calls himself.
module PokeAccess
  module PlatinumDawnContests
    # The halls' maps: Celestic, Hearthome, Chocovine, Sandalstraw, Lilypad, Daybreak, Floaroma, Solaceon, Jubilife and
    # Lake Valor's festival with its stages.
    HALLS = [180, 214, 320, 487, 488, 489, 536, 556, 969, 490, 560, 568, 591, 993, 994]
    # The editor name the judge of the performance round keeps from Essentials' example.
    PERFORMANCE_JUDGE = "Dr Footstep"

    # :judge or :crowd for a hall's event with that part in the show, nil for any other (part_uncached), kept per page.
    def self.part(ev)
      return nil unless HALLS.include?($game_map.map_id)
      PokeAccess::Locator.verdict(ev, :pd_hall_part) { part_uncached(ev) }
    end

    # The uncached part: of the people with nothing to do (FireAshCrowds.idle_person?), a judge has the table in front.
    def self.part_uncached(ev)
      return :judge if ev.name.to_s == PERFORMANCE_JUDGE
      return nil unless PokeAccess::FireAshCrowds.idle_person?(ev)
      $game_map.counter?(ev.x, ev.y + 1) ? :judge : :crowd
    end
  end
end

PokeAccess::Game.define("platinumdawn") do
  event_hidden { |ev| PokeAccess::PlatinumDawnContests.part(ev) == :crowd }
  event_name { |ev| PokeAccess::PlatinumDawnContests.part(ev) == :judge ? PokeAccess::I18n.t(:pd_contest_judge) : nil }
end
