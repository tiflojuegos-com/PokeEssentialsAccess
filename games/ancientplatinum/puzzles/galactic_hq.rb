# Team Galactic's headquarters in Veilstone (maps 256 to 263): floors of rooms joined by stairs and by pairs of hidden
# teleport panels, some of them dead ends, and doors that open with the Galactic Key (switch 160) and the action
# button. The front door (map 256, from the city's event 7) opens once Lake Acuity is over (switch 159), and its way
# climbs and falls between maps 257, 258 and 259 to the key, on map 257. The way to Cyrus (map 261, switch 161 once
# beaten) starts in the warehouse (map 258, the city's events 8 and 9) behind a door the key opens, and the HQ holds no
# way between the two halves: the player walks out through the city. Saturn, on map 263 past Cyrus's room, ends it
# (switch 162). Every door is drawn alike, so the ones the key opens are told apart with the assist alone.
module PokeAccess
  module APGalacticHQ
    CITY = 183
    OPEN = 159
    KEY = 160
    CYRUS = 161
    SATURN = 162
    # Each map's rooms as [boxes, ways to the key, to Cyrus, to Saturn]: the boxes cover the room's tiles and no other
    # room's (nil for a map taken whole), the tiles of a door the key opens with the room it opens into, and each way
    # lists the events that leave the room toward that goal by the fewest steps, worked out of the maps' rooms and
    # transfers, a transfer or a door the key opens a step each, the door before the event past it. A room the goal
    # stands in, or one not stood in on the way to it, has none; out of every box the goal's hint alone.
    ROOMS = {
      CITY => [[nil, [7], [8, 9], [8, 9]]],
      256 => [[nil, [2], [3], [3]]],
      257 => [[[[7, 17, 4, 9], [60, 84, 4, 12], [2, 10, 10, 16], [40, 76, 12, 16], [2, 46, 17, 20]], [3], [4], [4]],
              [[[20, 57, 4, 9], [15, 36, 10, 12]], [14], [1, 4], [1, 4]]],
      258 => [[[[10, 30, 3, 9]], [11], [11], [11]],
              [[[2, 7, 4, 9]], [10], [7], [7]],
              [[[33, 37, 4, 9]], [6], [5], [5]],
              [[[40, 53, 4, 9]], [4], [12], [12]],
              [[[2, 15, 12, 18], [29, 37, 14, 18], [2, 37, 19, 22]], [13, 14], [1, 8], [1, 8]],
              [[[18, 26, 13, 16], [23, 24, 17, 18]], [], [8], [8]],
              [[[42, 48, 14, 17], [40, 47, 18, 22]], [15], [15], [15]],
              [[[49, 53, 14, 20], [48, 53, 18, 22]], [3], [3], [3]]],
      259 => [[[[42, 53, 1, 6]], [], [12], [12]],
              [[[2, 15, 2, 6]], [6], [13], [13]],
              [[[18, 27, 2, 6]], [14], [14], [14]],
              [[[30, 39, 2, 17], [8, 47, 11, 19], [22, 47, 20, 22]], [], [9], [9]],
              [[[2, 5, 11, 15]], [], [4], [4]],
              [[[50, 53, 11, 22]], [], [2], [2]],
              [[[2, 19, 20, 22]], [], [8], [8]]],
      260 => [[[[2, 18, 2, 8], [2, 4, 9, 19], [2, 30, 20, 22], [28, 29, 18, 19]], [10], [10], [10]],
              [[[21, 53, 2, 7], [16, 23, 8, 15]], [], [2], [2]],
              [[[7, 13, 9, 15]], [], [8], [8]],
              [[[26, 39, 9, 17]], [], [1, 10], [1, 10]],
              [[[40, 53, 10, 22]], [], [7], [7]],
              [[[33, 39, 20, 22]], [], [5], [5]]],
      261 => [[[[2, 23, 4, 11], [9, 10, 12, 13]], [], [], [2]],
              [[[2, 15, 14, 17]], [], [4], [4, 2]],
              [[[18, 23, 14, 17]], [1], [1], [1]]],
      262 => [[nil, [], [1], [2]]],
      263 => [[nil, [], [5], []]]
    }
    HINTS = [:ap_hq_key_hint, :ap_hq_way_hint, :ap_hq_saturn_hint]
    LOCKED = { 257 => [1], 258 => [1], 260 => [1], 261 => [4] }
    CLOSED = { 256 => [1], 261 => [8] }
    PANELS = [258, 259, 260, 261]

    # The goal now, as an index into a room's ways: 0 the key, 1 Cyrus, 2 Saturn; nil before the front door opens and
    # once Saturn is beaten.
    def self.goal
      s = $game_switches
      return nil if s[SATURN]
      return 2 if s[CYRUS]
      return 1 if s[KEY]
      s[OPEN] ? 0 : nil
    end

    # True while the puzzle assist is on and the goal is index i.
    def self.toward?(i)
      PokeAccess::Puzzles.assist? && goal == i
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  hq = PokeAccess::APGalacticHQ
  hq::ROOMS.each do |map, rooms|
    mechanic(:state, map) do
      auto
      (hq::LOCKED[map] || []).each do |id|
        name id, lambda { |_ev| PokeAccess::Puzzles.assist? ? :ap_hq_locked_door : :ap_closed_door }
      end
      (hq::CLOSED[map] || []).each { |id| name id, :ap_closed_door }
      rooms.each do |boxes, *ways|
        inside = boxes ? boxes.map { |box| at(*box) } : []
        ways.each_with_index do |events, i|
          opts = { :quiet => true, :hint => hq::HINTS[i] }
          opts[:hidden] = right_way(*events) unless events.empty?
          phase lambda { hq.toward?(i) && (inside.empty? || inside.any? { |test| test.call }) }, opts
        end
      end
      hq::HINTS.each_with_index { |hint, i| phase lambda { hq.toward?(i) }, :quiet => true, :hint => hint }
      arrival_hint :ap_hq_rule, :once => true if hq::PANELS.include?(map)
      solved(nil, :quiet => true) { $game_switches[hq::SATURN] }
    end
  end
end
