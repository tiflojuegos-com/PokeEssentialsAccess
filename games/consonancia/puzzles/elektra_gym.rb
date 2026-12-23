# Elektra City's gym (maps 278 to 280): three rooms of gears with walkways, where a button at the heart of some gears,
# stepped on, turns every gear of the room a quarter (switches 138 to 140, 141 to 143 and 144 to 146: the highest on is
# the level, 0 to 3, back to 0 after 3; in the last room the two lower buttons turn it two quarters). A walkway arm can be
# crossed while its gear leaves it in line. Lectro waits past the third room; his badge is switch 9. The assist follows
# POLICY: per room and level, boxes of the tiles walkable together and the best move from there, worked out by a search
# over tile and level from each room's entrance (:evN steps on button N, :again_evN steps off it and back, :exit goes on).
# Its tiles are all those a button can be got to from; from the rest, the ground by the way in of a room come back to with
# its gears turned (a defeat, a teleport), the assist sends out by that door, which sets the room's gears back.
module PokeAccess
  module CNElektra
    LEVELS = { 278 => [138, 139, 140], 279 => [141, 142, 143], 280 => [144, 145, 146] }
    BUTTONS = { 278 => [2, 3], 279 => [1, 2, 3], 280 => [1, 2, 3, 4] }
    EXITS = { 278 => 32, 279 => 60, 280 => 127 }
    WAYS_IN = { 278 => 1, 279 => 12, 280 => 21 }
    BADGE = 9
    POLICY = {
      278 => {
        0 => [
          [[5, 5, 9, 9], :again_ev2],
          [[17, 17, 9, 9], :again_ev3],
          [[4, 4, 9, 9], :ev2],
          [[5, 5, 10, 10], :ev2],
          [[8, 16, 9, 17], [17, 20, 11, 13], :ev3],
          [[17, 17, 8, 8], :ev3]
        ],
        1 => [
          [[5, 5, 9, 9], :again_ev2],
          [[5, 5, 10, 10], :ev2],
          [[6, 12, 9, 17], [13, 20, 10, 16], :ev2],
          [[17, 17, 9, 9], :ev2],
          [[13, 16, 9, 9], :ev3]
        ],
        2 => [
          [[17, 17, 9, 9], :again_ev3],
          [[5, 5, 8, 8], :ev2],
          [[8, 20, 10, 17], :ev3],
          [[18, 18, 9, 9], :ev3],
          [[5, 5, 9, 9], :exit],
          [[6, 13, 4, 9], :exit]
        ],
        3 => [
          [[5, 5, 9, 9], :again_ev2],
          [[17, 17, 9, 9], :again_ev3],
          [[4, 4, 9, 9], :ev2],
          [[5, 5, 8, 8], :ev2],
          [[17, 17, 8, 8], :ev3],
          [[18, 18, 9, 9], :ev3]
        ]
      },
      279 => {
        0 => [
          [[15, 15, 13, 13], :again_ev1],
          [[9, 9, 13, 13], :again_ev2],
          [[9, 9, 19, 19], :again_ev3],
          [[16, 16, 13, 13], :ev1],
          [[8, 8, 13, 13], :ev2],
          [[9, 9, 14, 17], :ev2],
          [[17, 21, 13, 26], [3, 8, 19, 27], [10, 16, 19, 28], [9, 9, 20, 27], :ev3]
        ],
        1 => [
          [[9, 9, 13, 13], :again_ev2],
          [[9, 9, 19, 19], :again_ev3],
          [[9, 9, 14, 17], :ev2],
          [[10, 13, 13, 13], :ev2],
          [[8, 8, 19, 19], :ev3],
          [[3, 21, 3, 12], [3, 7, 13, 26], [16, 21, 13, 26], [10, 15, 14, 28], [8, 9, 21, 27], :exit],
          [[15, 15, 13, 13], :exit]
        ],
        2 => [
          [[15, 15, 13, 13], :again_ev1],
          [[9, 9, 19, 19], :again_ev3],
          [[9, 9, 13, 13], :ev1],
          [[10, 14, 13, 13], :ev1],
          [[3, 12, 8, 12], [3, 5, 13, 14], :ev2],
          [[9, 9, 15, 18], :ev3]
        ],
        3 => [
          [[15, 15, 13, 13], :again_ev1],
          [[9, 9, 13, 13], :again_ev2],
          [[15, 15, 12, 12], :ev1],
          [[3, 7, 8, 26], [8, 12, 8, 12], [10, 17, 15, 28], [8, 9, 21, 27], :ev2],
          [[8, 8, 13, 13], :ev2],
          [[9, 9, 19, 19], :ev2]
        ]
      },
      280 => {
        0 => [
          [[9, 9, 11, 11], :again_ev1],
          [[21, 21, 17, 17], :again_ev2],
          [[21, 21, 27, 27], :again_ev4],
          [[3, 7, 6, 32], [8, 9, 7, 10], [8, 10, 28, 31], :ev1],
          [[8, 8, 11, 11], :ev1],
          [[9, 9, 12, 15], :ev1],
          [[9, 9, 27, 27], :ev1],
          [[21, 21, 13, 16], :ev2],
          [[21, 21, 18, 18], :ev2],
          [[22, 22, 17, 17], :ev2],
          [[8, 8, 27, 27], :ev3],
          [[21, 21, 26, 26], :ev4],
          [[22, 22, 27, 27], :ev4],
          [[23, 27, 25, 32], [14, 20, 26, 33], [21, 22, 29, 32], :ev4]
        ],
        1 => [
          [[9, 9, 11, 11], :again_ev1],
          [[21, 21, 17, 17], :again_ev2],
          [[8, 8, 11, 11], :ev1],
          [[8, 9, 12, 17], :ev1],
          [[10, 13, 11, 11], :ev1],
          [[11, 20, 13, 17], :ev2],
          [[21, 21, 18, 18], :ev2],
          [[22, 22, 17, 17], :ev2],
          [[3, 8, 25, 32], [9, 10, 28, 31], :ev3],
          [[9, 9, 27, 27], :ev4],
          [[10, 20, 26, 27], :ev4],
          [[21, 21, 26, 26], :ev4],
          [[21, 21, 27, 27], :exit],
          [[23, 27, 4, 32], [13, 22, 7, 10], [14, 16, 6, 6], [15, 21, 11, 12], [21, 21, 13, 15], [14, 22, 28, 33], :exit]
        ],
        2 => [
          [[21, 21, 17, 17], :again_ev2],
          [[9, 9, 27, 27], :again_ev3],
          [[3, 8, 6, 32], [9, 9, 7, 10], [9, 10, 29, 31], :ev1],
          [[10, 13, 11, 11], :ev1],
          [[9, 9, 11, 11], :ev2],
          [[15, 22, 11, 16], [9, 15, 12, 18], :ev2],
          [[17, 20, 17, 17], :ev2],
          [[21, 21, 18, 18], :ev2],
          [[9, 9, 26, 26], :ev3],
          [[21, 21, 27, 27], :ev3],
          [[23, 27, 25, 32], [11, 16, 26, 33], [10, 10, 27, 27], [17, 22, 28, 32], :ev3],
          [[17, 20, 27, 27], :ev4],
          [[22, 22, 27, 27], :ev4]
        ],
        3 => [
          [[9, 9, 11, 11], :again_ev1],
          [[9, 9, 27, 27], :again_ev3],
          [[21, 21, 27, 27], :again_ev4],
          [[3, 7, 6, 16], [8, 9, 7, 10], :ev1],
          [[8, 8, 11, 11], :ev1],
          [[10, 15, 11, 15], :ev1],
          [[9, 20, 17, 18], :ev2],
          [[22, 22, 17, 17], :ev2],
          [[8, 8, 27, 27], :ev3],
          [[9, 9, 26, 26], :ev3],
          [[21, 21, 17, 17], :ev4],
          [[21, 21, 26, 26], :ev4],
          [[22, 22, 27, 27], :ev4],
          [[23, 27, 4, 32], [21, 22, 7, 16], [11, 20, 27, 33], [21, 22, 28, 32], :ev4]
        ]
      }
    }

    # The room's level: the place of its highest switch on, 0 with none.
    def self.level(map)
      out = 0
      LEVELS[map].each_with_index { |id, i| out = i + 1 if $game_switches[id] }
      out
    end

    # The best move from the player's tile at the room's level, as POLICY names it; "reset" off every box.
    def self.move(map)
      x = $game_player.x
      y = $game_player.y
      (POLICY[map][level(map)] || []).each do |entry|
        boxes = entry[0..-2]
        return entry[-1].to_s if boxes.any? { |b| x >= b[0] && x <= b[1] && y >= b[2] && y <= b[3] }
      end
      "reset"
    end

    # True while the assist is on, Lectro is not beaten and the best move from here is move.
    def self.now?(map, move)
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE] && move(map) == move
    end

    # The assist's line to step on button id, by where it lies from the player; nil while it is not on the map.
    def self.press_hint(id)
      ev = $game_map.events[id]
      return nil unless ev
      [:cons_gear_press, { :place => PokeAccess::Puzzles.offset_phrase(ev.x - $game_player.x, ev.y - $game_player.y) }]
    end
  end
end

PokeAccess::Game.define("consonancia") do
  gear = PokeAccess::CNElektra
  gear::LEVELS.each_key do |map|
    mechanic(:state, map) do
      name gear::BUTTONS[map], :cons_gear_button
      avoid gear::BUTTONS[map]
      on_use gear::BUTTONS[map], :cons_gears_turn
      gear::BUTTONS[map].each do |id|
        step_on = [{ :event => id, :label => :puzzle_right_way, :onto => true, :assist => true }]
        phase lambda { gear.now?(map, "ev#{id}") }, :quiet => true, :hint => lambda { gear.press_hint(id) },
                                                    :spots => step_on
        phase lambda { gear.now?(map, "again_ev#{id}") }, :quiet => true, :hint => :cons_gear_again
      end
      exit_hint = map == 280 ? :cons_gear_leader : :cons_gear_exit
      phase lambda { gear.now?(map, "exit") }, :quiet => true, :hint => exit_hint,
                                                :hidden => right_way(gear::EXITS[map])
      phase lambda { gear.now?(map, "reset") }, :quiet => true, :hint => :cons_gear_reset,
                                                 :hidden => right_way(gear::WAYS_IN[map])
      arrival_hint :cons_gears_rule, :once => true
      solved(nil, :quiet => true) { $game_switches[gear::BADGE] }
    end
  end
end
