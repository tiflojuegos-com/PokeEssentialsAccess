# Alik's palace (maps 517 to 520): its last door, event 16 of map 517 at (22, 8), stays shut until the eight villain
# leaders are sent back to their world (variable 126, raised by one at each win). Each waits in a room of map 519,
# behind a door of map 518 that asks before it opens, and fights as the player steps into the room (its touch event,
# spent once he is beaten). With the assist, the count, the doors of the rooms still held and their rooms' entries, then
# the last door.
module PokeAccess
  module CNAlik
    ALL = 8
    # Each door of map 518 => the leader of map 519 behind it.
    ROOMS = { 17 => 9, 18 => 13, 19 => 17, 20 => 22, 21 => 27, 22 => 32, 23 => 36, 24 => 40 }
    # The touch events across the rooms' entries on map 519 that start the leaders' battles.
    ENTRIES = [12, 16, 21, 26, 31, 35, 39, 43]
    LAST_DOOR = [517, 16]

    # The leaders sent back, at most the eight.
    def self.beaten
      [$game_variables[126].to_i, ALL].min
    end

    # True while the leader of map 519 has not been sent back.
    def self.held?(leader)
      !$game_self_switches[[519, leader, "A"]]
    end

    # True while the assist is on and the last door is not open; with all, once every leader is back.
    def self.open?(all)
      return false unless PokeAccess::Puzzles.assist? && !$game_self_switches[[LAST_DOOR[0], LAST_DOOR[1], "A"]]
      all ? beaten >= ALL : beaten < ALL
    end
  end
end

PokeAccess::Game.define("consonancia") do
  al = PokeAccess::CNAlik
  [517, 518, 519].each do |map|
    mechanic(:state, map) do
      auto
      count :cons_alik_leaders, :value => lambda { al.beaten }, :of => al::ALL, :assist => true
      if map == 518
        name al::ROOMS.keys, :puzzle_right_way, :assist => true,
                                                :when => lambda { |ev| al.open?(false) && al.held?(al::ROOMS[ev.id]) }
      end
      way = map == 519 ? { :hidden => right_way(*al::ENTRIES) } : {}
      phase lambda { al.open?(false) }, { :quiet => true, :hint => :cons_alik_hint }.merge!(way)
      last = map == al::LAST_DOOR[0] ? { :hidden => right_way(al::LAST_DOOR[1]) } : {}
      phase lambda { al.open?(true) }, { :quiet => true, :hint => :cons_alik_door_hint }.merge!(last)
      solved(nil, :quiet => true) { $game_self_switches[[al::LAST_DOOR[0], al::LAST_DOOR[1], "A"]] }
    end
  end
end
