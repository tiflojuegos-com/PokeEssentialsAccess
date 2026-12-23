# Alik's palace (maps 517 to 520): its last door, event 16 of map 517 at (22, 8), stays shut until the eight villain
# leaders are sent back to their world (variable 126, raised by one at each win). Two wait in each of the four wings of
# map 518, up a stair of map 517 each, in a room of map 519 behind a door that asks before it opens, and fight as the
# player steps into the room (its touch event, spent once he is beaten). With the assist, the count and, room by room, the
# way to the leaders still held, then to the last door.
module PokeAccess
  module CNAlik
    ALL = 8
    LAST_DOOR = [517, 16]
    # Per wing of map 518: its ground, the stair up to it, the stair back down and its two rooms, each as its door, its
    # leader of map 519, its ground there, the touch event that starts the battle and the door out.
    WINGS = [
      [[10, 25, 27, 33], 2, 1, [[17, 9, [8, 20, 32, 42], 12, 1], [18, 13, [31, 43, 32, 42], 16, 2]]],
      [[39, 54, 27, 33], 3, 2, [[19, 17, [53, 67, 31, 42], 21, 3], [20, 22, [76, 90, 32, 42], 26, 4]]],
      [[10, 24, 9, 17], 4, 3, [[21, 27, [7, 21, 8, 18], 31, 5], [22, 32, [31, 43, 8, 18], 35, 6]]],
      [[40, 54, 9, 17], 5, 4, [[23, 36, [54, 66, 8, 18], 39, 7], [24, 40, [76, 90, 8, 18], 43, 8]]]
    ]
    ROOMS = WINGS.map { |_box, _up, _down, rooms| rooms }.inject([]) { |all, rooms| all.concat(rooms) }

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

    # The way on from each room as the leaders stand: the stairs of the wings still held, or with all back the last
    # door; in a wing the doors still held, else its stair down; in a leader's room his entry, else the door out.
    def self.rows
      ups = WINGS.select { |w| w[3].any? { |r| held?(r[1]) } }.map { |w| w[1] }
      out = [[517, nil, ups.empty? ? [LAST_DOOR[1]] : ups]]
      WINGS.each do |box, _up, down, rooms|
        doors = rooms.select { |r| held?(r[1]) }.map { |r| r[0] }
        out.push([518, box, doors.empty? ? [down] : doors])
      end
      ROOMS.each { |_door, leader, box, entry, exit| out.push([519, box, [held?(leader) ? entry : exit]]) }
      out
    end

    # The events that go on from the player's room.
    def self.way
      open?(false) || open?(true) ? PokeAccess::CNWays.on(rows) : []
    end

    # Every event of a map that way may list.
    def self.events(map)
      return ROOMS.map { |r| [r[3], r[4]] }.flatten if map == 519
      return WINGS.map { |w| [w[2]].concat(w[3].map { |r| r[0] }) }.flatten if map == 518
      WINGS.map { |w| w[1] }.push(LAST_DOOR[1])
    end
  end
end

PokeAccess::Game.define("consonancia") do
  al = PokeAccess::CNAlik
  [517, 518, 519].each do |map|
    mechanic(:state, map) do
      auto
      count :cons_alik_leaders, :value => lambda { al.beaten }, :of => al::ALL, :assist => true
      al.events(map).each do |id|
        spot :event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { al.way.include?(id) }
      end
      phase lambda { al.open?(false) }, :quiet => true, :hint => lambda { PokeAccess::CNWays.hint(:cons_alik_hint) }
      phase lambda { al.open?(true) }, :quiet => true, :hint => lambda { PokeAccess::CNWays.hint(:cons_alik_door_hint) }
      solved(nil, :quiet => true) { $game_self_switches[[al::LAST_DOOR[0], al::LAST_DOOR[1], "A"]] }
    end
  end
end
