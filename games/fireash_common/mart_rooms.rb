# The 41 marts of Fire Ash and Platinum Dawn share map 971, each with its exit to its own town, so no transfer within
# the map tells the locator they are apart. Hiding what lies in other rooms, only the player's own mart is listed.
module PokeAccess
  module MartRooms
    # The map, the size it is read for and the tiles each mart takes on it.
    MAP = 971
    SIZE = [210, 70]
    CELL = [19, 14]

    # Whether the player is on that map, laid out as it was read: its size, and the first mart's exit (event 2) in its
    # place and to its town.
    def self.here?
      map = $game_map
      return false unless map && map.map_id == MAP && [map.width, map.height] == SIZE
      way_out = map.events[2]
      return false unless way_out && [way_out.x, way_out.y] == [4, 8]
      PokeAccess::Locator.transfer_command_dest(way_out) == 43
    end

    # The mart a tile belongs to, as its column and row on the map.
    def self.at(x, y)
      [x / CELL[0], y / CELL[1]]
    end
  end
end

PokeAccess::Game.define("fireash_common") do
  override("PokeAccess::Locator", :filtered) do |locator, original, args|
    list = original.call
    next list unless [:room, :other_rooms].include?(PokeAccess::Config.hide_unreachable)
    next list if locator::SYNTHETIC.include?(args[1]) || !PokeAccess::MartRooms.here?
    own = PokeAccess::MartRooms.at($game_player.x, $game_player.y)
    list.select { |t| PokeAccess::MartRooms.at(t.x, t.y) == own }
  end
end
