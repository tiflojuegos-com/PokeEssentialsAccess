# Route 222 (map 630) of Fire Ash and Platinum Dawn: three lines nobody sees take the player to Spear Pillar on the cry of
# the lakes' Pokemon, until what waits there is over. The locator leaves them out, and the routes go over them as over
# plain ground: the player meets them as anyone would.
module PokeAccess
  module FireAshRoute222
    MAP = 630
    LINES = [35, 37, 42]

    # Whether an event is one of the lines while it still takes the player away.
    def self.line?(ev)
      $game_map.map_id == MAP && LINES.include?(ev.id) && ev.character_name.to_s.empty? &&
        PokeAccess::Locator.transfer_event?(ev)
    end
  end
end

PokeAccess::Routes::Effects.touch_source { |ev| PokeAccess::FireAshRoute222.line?(ev) ? :unseen : nil }

PokeAccess::Game.define("fireash_common") do
  event_hidden { |ev| PokeAccess::FireAshRoute222.line?(ev) }
end
