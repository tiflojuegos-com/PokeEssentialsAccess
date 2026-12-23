# The diagonal stairs of both games ("stairs"): while the player stands on one, left or right carries them on along the
# slope with Through on, whatever the tiles say. Held as they arrive, the core reads it off the page they touch; let go,
# the event waits on its next page for either key, so a way that sets off from a stair, or climbs onto it from above or
# below, leaves it so too.
module PokeAccess
  module SolarStairs
    # The test that opens a stair's pages: whether the player stands on it.
    ON_IT = /events\[@event_id\]\.y - \$game_player\.y\)\.abs == 0/
    @stairs = {}

    # The stairs of the map by tile, kept until the events change.
    def self.stairs
      key = [$game_map.map_id, PokeAccess::World::Events.gen]
      return @stairs if @key == key
      @key = key
      @stairs = {}
      $game_map.events.each_value { |ev| @stairs[[ev.x, ev.y]] = ev if stair?(ev) }
      @stairs
    end

    # Whether an event is a stair: its live page moves the player by the keys while they stand on it.
    def self.stair?(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? { |c| c.code == 111 && c.parameters[0] == 12 && c.parameters[1].to_s =~ ON_IT }
    end

    # Where the stair on (x,y) carries a player who presses toward d, a walk of one press, or nil for a key it leaves
    # alone.
    def self.ride(x, y, d)
      way = PokeAccess::EventPages.outcome(stairs[[x, y]], d, [x, y])
      way && way.pressed && way.move ? [x + way.move[0], y + way.move[1], 1] : nil
    end
  end
end

PokeAccess::Game.define("solar_common") do
  stairs = PokeAccess::SolarStairs
  terrain_exit(:tiles => lambda { |x, y| stairs.stairs.key?([x, y]) }) { |x, y, dir| stairs.ride(x, y, dir[2]) }
end
