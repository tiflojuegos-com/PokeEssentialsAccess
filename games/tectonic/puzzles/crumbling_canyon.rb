# Crumbling Canyon (maps 368 to 373) and Stone Nest above it (219), Regirock's and Celebi's way (TimeTravel.rb). Each map
# holds the present on its left and the past on its right, from column SPLIT on. A time teleporter (no graphic, a
# glitter only under what stands on it) moves the player to its pair in the other time, as many columns away. A boulder
# left on a teleporter in the past travels along, and one marked timelinked, moved in the past, takes its twin of the
# present as far from its place when the player comes back, out of the hole it filled too. Leaving a map puts its
# boulders back, but not the holes nor what fell into them. The time the player stands in is told as it changes, by the
# side of the map; the teleporters, which the routes cross with the assist, and the links are the answer. Stone Nest's
# two, and those that lead back to it, are as unseen but take the player to another map: the same nest in the past (374)
# and Latent Grove (372), its future.
#
# Stone Nest, B2-A (371) and the near hole of B3 (370) take a boulder of the present each. B2-B (369) is filled in the
# past, its own boulder worn away by then. B3's far hole takes the past's boulder, carried to the present on a
# teleporter. B2-C (373) has three holes and one boulder: each time, the hole is filled, crossed, and the gate past it
# opened from its far side, for good; then the past's twin is taken to where the present's comes out beside the next
# hole. The routes plan the pushes and pulls of each leg.
module PokeAccess
  module TecCanyon
    SPLIT = { 368 => 34, 369 => 32, 370 => 32, 371 => 32, 373 => 47 }
    STEP = /\btimeTravelToEvent\((\d+)\)/
    # A teleporter that leads to another map, and the time each map it leads to is in, by the key of its name; the
    # present's for any other.
    FAR_STEP = /\bfakeTimeTravelToEvent\(\s*\d+\s*,\s*(\d+)/
    FAR_TIMES = { 372 => :tec_canyon_to_future, 374 => :tec_canyon_to_past }
    # The holes a boulder of the present fills, in the order they are met: map => [boulder, hole, x, y] each.
    HOLES = { 219 => [[9, 8, 18, 12], [7, 6, 24, 13]], 371 => [[3, 5, 15, 20]] }
    B1 = 368
    B1_TOP = [19, 30, 8, 19]
    B1_GATE = 2
    # B2-B's boulder of the past and the stop halfway to its hole.
    B2B = 369
    PIT_ROCK = 3
    PIT_STOP = [57, 13]
    B3 = 370
    PAST_ROCK = 6
    CARRY_PAD = [54, 16]
    # B2-C: its boulder and its twin of the past, the two teleporters of the west, the stops the twin is taken by, near
    # enough for a route to plan each leg at once, and, from west to east, each gate's opener with the hole before it,
    # where the hole is and the stop the twin is left on for the boulder to come out beside it.
    B2C = 373
    ROCK = 6
    TWIN = 19
    TO_PAST = 16
    TO_PRESENT = 17
    STOPS = [[66, 14], [69, 14], [72, 10], [76, 11], [78, 16]]
    GATES = [[8, 3, [20, 14], 0], [11, 4, [26, 10], 2], [14, 5, [32, 16], 4]]
    # The first column of B2-C's lands past each hole, and the row its south room begins on, which the last land's
    # teleporter reaches through a room of the past, on the way to the door down to B3.
    LANDS = [21, 27, 33]
    SOUTH = 20
    PAST_ROOM = 83
    FROM_EAST = 21
    ROOM_TO_SOUTH = 25
    SOUTH_DOOR = 1
    # The one-way gates' openers and the facing each opens from: map => { event => facing }.
    OPENERS = { 368 => { 2 => 8 }, 371 => { 7 => 6 }, 373 => { 8 => 4, 11 => 4, 14 => 4 } }

    # True while the player stands in the past half of the map.
    def self.past?
      split = SPLIT[$game_map.map_id]
      split ? $game_player.x >= split : false
    end

    # A self switch of an event of this map.
    def self.on?(id, letter = "A")
      $game_self_switches[[$game_map.map_id, id, letter]] ? true : false
    end

    # True while the puzzle assist is on and an event of this map is not done.
    def self.due?(id)
      PokeAccess::Puzzles.assist? && !on?(id)
    end

    # True once the player has been to a map.
    def self.visited?(map)
      $PokemonGlobal.visitedMaps[map] ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Where an event of this map stands, or nil.
    def self.at(id)
      ev = $game_map.events[id]
      ev ? [ev.x, ev.y] : nil
    end

    # True once B3's boulder of the past stands in the present.
    def self.carried?
      spot = at(PAST_ROCK)
      !spot.nil? && spot[0] < SPLIT[B3]
    end

    # The tracked boulder of a leg, to its goal tile.
    def self.rock(id, x, y, label)
      { :event => id, :label => :tec_canyon_rock, :goal => [x, y, x, y], :goal_label => label }
    end

    # The hint of a leg: how the boulder gets there, or what to do when no push or pull takes it any more.
    def self.leg(id, x, y, hint, stuck)
      ev = $game_map.events[id]
      way = ev ? PokeAccess::Routes::Planner.carry(ev, [x, y, x, y]) : nil
      way && way.kind == :none ? stuck : hint
    end

    # The hint that leads to a teleporter, or to step off it and back where the player already stands on it.
    def self.onto(id, hint)
      at(id) == [$game_player.x, $game_player.y] ? :tec_canyon_step_hint : hint
    end

    # The first group a pattern takes from the scripts of an event's live page, as a number, or nil.
    def self.told(ev, pattern)
      list = PokeAccess.ivar(ev, :@list) || []
      id = list.map { |c| c.parameters[0].to_s[pattern, 1] }.compact[0]
      id && id.to_i
    end

    # A time teleporter's name, by the time it leads to.
    def self.teleporter_label(ev)
      far = told(ev, FAR_STEP)
      return FAR_TIMES[far] || :tec_canyon_to_present if far
      split = SPLIT[$game_map.map_id]
      split && ev.x >= split ? :tec_canyon_to_present : :tec_canyon_to_past
    end

    # What stepping on a time teleporter does, as the routes read a touch event: its pair's tile, or a way out of the
    # map, with the assist, and unseen without it; nil for any other event.
    def self.step(ev)
      return nil unless ev.name.to_s =~ /timeteleporter/
      pair = $game_map.events[told(ev, STEP)]
      return nil unless pair || told(ev, FAR_STEP)
      return :unseen unless PokeAccess::Puzzles.assist?
      pair ? [:warp, pair.x, pair.y] : [:exit]
    end

    # The facings a one-way gate's opener answers the action button from, or nil for any other event.
    def self.sides_of(ev)
      way = (OPENERS[$game_map.map_id] || {})[ev.id]
      way && [way]
    end

    # How many of B2-C's holes lie west of a column.
    def self.land(x); LANDS.select { |from| x >= from }.length; end

    # The land of B2-C the player can walk to in the present, from the west: past each gate open or hole filled.
    def self.farthest
      n = land($game_player.x)
      n += 1 while n < GATES.length && (on?(GATES[n][0]) || on?(GATES[n][1]))
      n
    end

    # The stop the twin goes to next on its way to stop goal.
    def self.next_stop(goal)
      x = at(TWIN)[0]
      return (0..goal).find { |k| STOPS[k][0] > x } if x < STOPS[goal][0]
      x == STOPS[goal][0] ? goal : (goal...STOPS.length).select { |k| STOPS[k][0] < x }.last
    end

    # What to do next in B2-C, as [what, which gate]: :open the gate from its far side, :fill its hole, :go to the past
    # or :back to the present, :place the twin of the past on the stop given or :nudge it, or, past them all, on to the
    # :south and :leave.
    def self.b2c_step
      shut = (0...GATES.length).select { |n| !on?(GATES[n][0]) }
      return b2c_past(shut) if past?
      return [:leave, nil] if $game_player.y >= SOUTH && $game_player.x >= LANDS[2]
      reached = shut.select { |n| n < farthest }
      return [:open, reached.last] unless reached.empty?
      return [:south, nil] if shut.empty?
      beside = !on?(ROCK) && land(at(ROCK)[0]) == shut[0]
      [beside ? :fill : :go, shut[0]]
    end

    # The step of B2-C in the past: out of the room by the east to the south; in the west's, the twin's with a gate shut.
    def self.b2c_past(shut)
      return [:room_south, nil] if $game_player.x >= PAST_ROOM
      return [:back, nil] if shut.empty? || on?(GATES[shut[0]][1])
      return [:place, next_stop(GATES[shut[0]][3])] unless at(TWIN) == STOPS[GATES[shut[0]][3]]
      moved = ($PokemonGlobal.timeModifiedEvents || []).include?(TWIN)
      [moved ? :back : :nudge, shut[0]]
    end

    # True while the puzzle assist is on, B3 not yet seen and what to do next in B2-C is this.
    def self.b2c?(what, gate = nil)
      PokeAccess::Puzzles.assist? && !visited?(B3) && b2c_step == [what, gate]
    end
  end
end

PokeAccess::Routes::Effects.touch_source { |ev| PokeAccess::TecCanyon.step(ev) }

PokeAccess::Game.define("tectonic") do
  cy = PokeAccess::TecCanyon
  leave = :tec_canyon_reset_hint
  fill = lambda do |id, x, y, stuck|
    { :quiet => true, :track => cy.rock(id, x, y, :tec_canyon_hole),
      :hint => lambda { cy.leg(id, x, y, :tec_canyon_fill_hint, stuck) } }
  end
  stop = lambda do |id, x, y|
    { :quiet => true, :track => cy.rock(id, x, y, :tec_canyon_spot),
      :hint => lambda { cy.leg(id, x, y, :tec_canyon_spot_hint, :tec_canyon_past_reset_hint) } }
  end
  teleport = lambda { |id, hint| { :quiet => true, :hint => lambda { cy.onto(id, hint) }, :hidden => right_way(id) } }

  cy::HOLES.each do |map, holes|
    mechanic(:state, map, :part => :rocks) do
      auto
      holes.each { |rock, hole, x, y| phase lambda { cy.due?(hole) && !cy.past? }, fill.call(rock, x, y, leave) }
      solved { holes.all? { |_rock, hole, _x, _y| cy.on?(hole) } }
    end
  end
  mechanic(:state, cy::B1, :part => :rocks) do
    auto
    phase lambda { cy.due?(cy::B1_GATE) && at(*cy::B1_TOP).call }, teleport.call(4, :tec_canyon_go_past_hint)
    phase lambda { cy.due?(cy::B1_GATE) && at(36, 62, 9, 22).call }, teleport.call(7, :tec_canyon_other_side_hint)
    solved { cy.on?(cy::B1_GATE) }
  end
  mechanic(:state, cy::B2B, :part => :rocks) do
    auto
    phase lambda { cy.due?(1) && !cy.past? }, teleport.call(6, :tec_canyon_go_past_hint)
    phase lambda { cy.due?(1) && cy.on?(2) }, teleport.call(7, :tec_canyon_return_hint)
    phase lambda { cy.due?(1) && cy.at(cy::PIT_ROCK)[1] > cy::PIT_STOP[1] }, stop.call(cy::PIT_ROCK, *cy::PIT_STOP)
    phase lambda { cy.due?(1) }, fill.call(cy::PIT_ROCK, 46, 11, :tec_canyon_past_reset_hint)
    solved { cy.on?(1) }
  end
  mechanic(:state, cy::B3, :part => :rocks) do
    x, y = cy::CARRY_PAD
    auto
    phase lambda { cy.due?(8) && !cy.on?(7) && !cy.past? }, fill.call(5, 14, 15, leave)
    phase lambda { cy.due?(8) && !cy.carried? && !cy.past? }, teleport.call(4, :tec_canyon_go_past_hint)
    phase lambda { cy.due?(8) && cy.at(cy::PAST_ROCK) == cy::CARRY_PAD }, teleport.call(1, :tec_canyon_go_back_hint)
    phase lambda { cy.due?(8) && !cy.carried? && cy.past? }, :quiet => true,
          :track => cy.rock(cy::PAST_ROCK, x, y, :tec_canyon_to_present),
          :hint => lambda { cy.leg(cy::PAST_ROCK, x, y, :tec_canyon_carry_hint, :tec_canyon_past_reset_hint) }
    phase lambda { cy.due?(8) && cy.past? }, teleport.call(1, :tec_canyon_return_hint)
    phase lambda { cy.due?(8) }, fill.call(cy::PAST_ROCK, 14, 14, leave)
    solved { cy.on?(8) }
  end
  mechanic(:state, cy::B2C, :part => :rocks) do
    auto
    cy::STOPS.each_with_index { |(x, y), n| phase lambda { cy.b2c?(:place, n) }, stop.call(cy::TWIN, x, y) }
    cy::GATES.each_with_index do |(opener, _hole, (x, y), _stop), n|
      phase lambda { cy.b2c?(:open, n) }, teleport.call(opener, :tec_canyon_gate_hint)
      phase lambda { cy.b2c?(:fill, n) }, fill.call(cy::ROCK, x, y, :tec_canyon_replace_hint)
      phase lambda { cy.b2c?(:go, n) }, teleport.call(cy::TO_PAST, :tec_canyon_go_twin_hint)
      phase lambda { cy.b2c?(:nudge, n) }, :quiet => true, :hint => :tec_canyon_nudge_hint
      phase lambda { cy.b2c?(:back, n) }, teleport.call(cy::TO_PRESENT, :tec_canyon_return_hint)
    end
    phase lambda { cy.b2c?(:back) }, teleport.call(cy::TO_PRESENT, :tec_canyon_return_hint)
    phase lambda { cy.b2c?(:south) }, teleport.call(cy::FROM_EAST, :tec_canyon_go_past_hint)
    phase lambda { cy.b2c?(:room_south) }, teleport.call(cy::ROOM_TO_SOUTH, :tec_canyon_other_side_hint)
    phase lambda { cy.b2c?(:leave) }, teleport.call(cy::SOUTH_DOOR, :tec_canyon_exit_hint)
    solved { cy.visited?(cy::B3) }
  end
  mechanic(:state, cy::SPLIT.keys) do
    auto
    name(/timeteleporter/, lambda { |ev| cy.teleporter_label(ev) }, :assist => true)
    name(/boulderhole/, :tec_canyon_hole)
    phase lambda { cy.past? }, :title => :tec_canyon_past
    phase lambda { true }, :title => :tec_canyon_present
    active { cy.past? }
  end
  mechanic(:state, cy::FAR_TIMES.keys.push(219), :part => :teleporters) do
    auto
    name(/timeteleporterfake/, lambda { |ev| cy.teleporter_label(ev) }, :assist => true)
  end
  act_sides { |ev| cy.sides_of(ev) }
  cy::OPENERS.each do |map, openers|
    mechanic(:state, map, :part => :gates) do
      auto
      name openers.keys, :tec_one_way_gate, :when => lambda { |ev| !cy.on?(ev.id) }
      hide(/One way gate/)
    end
  end
end
