# Crestlight's house with the Big Nugget (map 37), which the burglar of the Pokemon Centre asks for (switch 815): the
# gentleman (event 3) turns right, down and left in his place, and searching a piece of furniture while he looks its way
# ends the visit. Each piece's page asks for the facing that sees it; the Nugget is in the plant tub (event 12).
module PokeAccess
  module SolarNugget
    MAP = 37
    MAN = 3
    @told = nil

    # The facing of the gentleman that sees the event searched, by its live page's own test, or nil for one he does not mind.
    def self.seen_from(ev)
      list = PokeAccess.ivar(ev, :@list)
      row = list.is_a?(Array) ? list.find { |c| c.code == 111 && c.parameters[0] == 6 && c.parameters[1] == MAN } : nil
      row && row.parameters[2]
    end

    # The event in front of the player, or nil.
    def self.ahead
      dx, dy = PokeAccess::DIR_DELTA[$game_player.direction] || [0, 0]
      x = $game_player.x + dx
      y = $game_player.y + dy
      ($game_map.events || {}).values.find { |ev| ev.x == x && ev.y == y && seen_from(ev) }
    end

    # Each frame in the house: whether the gentleman looks toward the furniture in front of the player, said as it is faced
    # and again whenever he turns to it or away.
    def self.poll
      return @told = nil unless ($game_map.map_id rescue 0) == MAP && $game_player
      ev = ahead
      man = $game_map.events[MAN]
      return @told = nil unless ev && man
      state = [ev.id, man.direction == seen_from(ev)]
      return if state == @told || (pbMapInterpreterRunning? rescue false)
      turned = @told && @told[0] == ev.id
      @told = state
      PokeAccess.speak(PokeAccess::I18n.t(state[1] ? :solar_nugget_seen : :solar_nugget_unseen), turned ? true : false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("solarlight") do
  hunting = lambda { $game_switches[815] && ![816, 817, 818].any? { |s| $game_switches[s] } }
  mechanic(:state, PokeAccess::SolarNugget::MAP) do
    phase hunting, :quiet => true, :hint => :solar_nugget_hint
    solved { $game_switches[818] }
  end
  map = PokeAccess::SolarNugget::MAP
  name_event(:solar_nugget_tub, :map => map, :event => 12, :sprite => "")
  name_event(:loc_sign_shelf, :map => map, :event => [4, 5], :sprite => "")
  name_event(:solar_nugget_furniture, :map => map, :event => 6..11, :sprite => "")

  # Searching one while the gentleman looks ends in the street, which made each a way out.
  override("PokeAccess::Locator", :transfer_event?) do |_mod, original, args|
    ($game_map.map_id rescue 0) == PokeAccess::SolarNugget::MAP && PokeAccess::SolarNugget.seen_from(args[0]) ? false : original.call
  end

  poll_each_frame { PokeAccess::SolarNugget.poll }
end
