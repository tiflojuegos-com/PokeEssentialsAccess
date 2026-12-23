# The crowds in the stands of Galar's stadiums and the Battle Dome: the people drawn around the field with nothing to say or
# do stay out of the locator and the sonar, so what is left are those the player came for.
module PokeAccess
  module FireAshCrowds
    # The maps of the stands: Wyndon, Stow-on-Side, Hammerlocke and Ballonlea, and the Battle Dome's stage.
    STANDS = [274, 972, 980, 636, 483]

    # Whether an event is one of the crowd of a map of STANDS.
    def self.spectator?(ev)
      STANDS.include?($game_map.map_id) && idle_person?(ev)
    end

    # Whether an event the editor left as "Person" has nothing to do on any of its pages, read off the name as written, as
    # own_name blanks one that wears a Pokemon's sheet; kept per page.
    def self.idle_person?(ev)
      return false unless ev.name.to_s == "Person"
      PokeAccess::Locator.verdict(ev, :idle_person) do
        PokeAccess::Locator.event_command_lists(ev).all? { |list| list.all? { |c| c.code == 0 } }
      end
    end
  end
end

PokeAccess::Game.define("fireash_common") do
  event_hidden { |ev| PokeAccess::FireAshCrowds.spectator?(ev) }
end
