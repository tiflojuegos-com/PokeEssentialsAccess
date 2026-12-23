# Bilbao Gym (map 168): three walls of smoke, each with two touch tiles before it that push the player back. The lever
# at (28, 53) clears the first (switch 226), the one at (6, 36) the second (227), and the third needs both levers of
# the north room, (6, 10) and (13, 10), switches 228 and 229. Twelve Ferroseed go round and round on fixed paths, a tile
# every 5 frames against the player's 8, and send whoever they touch back to the start of their stretch. Mariví's badge
# is switch 230.
# With the puzzle assist the routes keep off the Ferroseed's paths while there is another way, and what is left is
# crossed from stations, tiles no Ferroseed walks on: each part of the gym lists the station to go to, or the lever it holds;
# stood on one, the crossing is said, then "now" when a step taken on it gets the player across untouched. Worked out,
# lever by lever, over the gym's own passability and the Ferroseed's paths.
module PokeAccess
  module IberiaBilbaoGym
    MAP = 168
    BADGE = 230
    # The levers, in the order the gym lets the player get to them, and the switch each turns on.
    LEVERS = [29, 30, 31, 32]
    SWITCHES = [226, 227, 228, 229]
    FERROSEED = (8..19).to_a
    # The gym's parts the Ferroseed's paths cut off from each other, [x0, x1, y0, y1]: the south hall's, the middle hall's and
    # the north room's; out of them, the floor that joins the three (nil).
    PARTS = { :south_west => [11, 18, 52, 54], :south_mid => [22, 24, 51, 54], :south_east => [26, 28, 51, 53],
              :mid_east => [11, 24, 35, 38], :mid => [10, 10, 35, 36], :mid_west => [6, 9, 35, 38],
              :north_nook => [6, 7, 16, 16], :north_low => [6, 7, 13, 13], :north_west => [5, 8, 10, 11],
              :north_mid => [12, 13, 13, 15], :north_lever => [12, 12, 10, 10], :north_east => [13, 14, 10, 10],
              :leader => [16, 34, 3, 16] }
    # Stations as [part, x, y, the crossing as [direction, tiles] legs, the seconds its start may be late by]: out of the
    # south hall once its lever is pulled, out of the middle one once its is, and north from the floor that joins them.
    SOUTH = [[:south_east, 26, 51, [[4, 2]], 0.3], [:south_mid, 23, 54, [[4, 5]], 0.4], [:south_west, 18, 53, [[8, 2]], 0.6]]
    MIDDLE = [[:mid_west, 8, 36, [[6, 2]], 0.6], [:mid, 10, 36, [[6, 2]], 0.6], [:mid_east, 21, 35, [[8, 2]], 0.3],
              [nil, 9, 20, [[8, 1], [4, 3], [8, 3]], 0.3]]
    # Through the north room, from its south to its middle.
    NORTH = [[:north_nook, 6, 16, [[4, 1], [8, 3], [6, 1]], 0.6], [:north_low, 7, 13, [[8, 1], [6, 5], [2, 1]], 0.6],
             [:north_west, 7, 11, [[2, 1], [6, 5], [2, 1]], 0.6]]
    # By how many levers are pulled (stage), the station of each part.
    STATIONS = [
      [[nil, 18, 51, [[2, 2]], 0.6], [:south_west, 18, 53, [[6, 5]], 0.4], [:south_mid, 24, 51, [[6, 2]], 0.3]],
      [[nil, 21, 33, [[2, 2]], 0.3], [:mid_east, 12, 37, [[4, 4]], 0.6], [:mid, 10, 36, [[4, 2]], 0.6]].concat(SOUTH),
      [[:north_nook, 6, 16, [[4, 1], [8, 5]], 0.6], [:north_low, 6, 13, [[8, 2]], 0.6],
       [:north_mid, 12, 13, [[8, 1], [4, 4], [8, 1]], 0.4], [:north_lever, 12, 10, [[2, 2], [4, 4], [8, 1]], 0.3],
       [:north_east, 14, 10, [[2, 2], [4, 6], [8, 1]], 0.3]].concat(SOUTH).concat(MIDDLE),
      [[:north_mid, 12, 13, [[8, 3]], 0.3]].concat(SOUTH).concat(MIDDLE).concat(NORTH),
      [[:north_lever, 12, 10, [[2, 3]], 0.3], [:north_east, 14, 10, [[2, 4], [4, 1]], 0.3],
       [:north_mid, 13, 15, [[6, 3]], 0.3]].concat(SOUTH).concat(MIDDLE).concat(NORTH)
    ]
    # Stage => the parts that hold the lever pulled next, with no crossing left.
    REACHED = [[:south_east], [:mid_west], [:north_west], [:north_lever, :north_east]]
    # Seconds from "now" to the soonest key press, and frames each turn of a crossing may add.
    REACTION = 0.2
    TURN = 6
    # The move speeds of the player running and walking.
    RUN = 4.6
    WALK = 4.0
    # Frames kept clear of a Ferroseed on each side of its stay on a tile.
    MARGIN = 1
    # Above this frame rate (the turbo) no crossing leaves time to react.
    FASTEST = 60
    # Move route command => the step it takes.
    STEPS = { 1 => [0, 1], 2 => [-1, 0], 3 => [1, 0], 4 => [0, -1] }
    # What a route pays for a tile of a Ferroseed's path, in presses.
    COST = 25

    # How many levers are pulled, in their order.
    def self.stage
      SWITCHES.index { |sw| !$game_switches[sw] } || SWITCHES.length
    end

    # The part of the gym the player is in, nil on the floor that joins them.
    def self.part
      x = $game_player.x
      y = $game_player.y
      hit = PARTS.find { |_k, (x0, x1, y0, y1)| x >= x0 && x <= x1 && y >= y0 && y <= y1 }
      hit && hit[0]
    end

    # True for one of the gym's Ferroseed.
    def self.ferroseed?(ev)
      $game_map && $game_map.map_id == MAP && FERROSEED.include?(ev.id)
    end

    # True for a tile of some Ferroseed's path.
    def self.patrolled?(x, y)
      paths[[x, y]] ? true : false
    end

    # The tiles of every Ferroseed's path => the events that walk it, read once from their pages' routes.
    def self.paths
      @paths ||= begin
        out = {}
        FERROSEED.each do |id|
          ev = PokeAccess.ivar($game_map.events[id], :@event)
          next unless ev
          x = ev.x
          y = ev.y
          (out[[x, y]] ||= []).push(id)
          ev.pages[0].move_route.list.each do |c|
            next unless STEPS[c.code]
            x += STEPS[c.code][0]
            y += STEPS[c.code][1]
            (out[[x, y]] ||= []).push(id)
          end
        end
        out
      end
    end

    # The station the player stands still on with the assist, or nil.
    def self.station
      return nil unless $game_map && $game_map.map_id == MAP && PokeAccess::Puzzles.assist?
      return nil if $game_switches[BADGE] || !PokeAccess::IberiaCue.standing?
      x = $game_player.x
      y = $game_player.y
      STATIONS[stage].find { |s| s[1] == x && s[2] == y }
    end

    # One frame: on coming onto a station, its crossing; then "now" each time a start gets the player across, said again
    # only after a moment that did not.
    def self.tick
      here = station
      return @here = nil unless here
      return arrive(here) unless @here.equal?(here)
      return if PokeAccess::IberiaCue.rate > FASTEST
      ready = clear?(here)
      return @armed = true unless ready
      return unless @armed && PokeAccess::IberiaCue.quiet?
      @armed = false
      PokeAccess::IberiaCue.go
    end

    # Says a station's crossing as the player comes onto it, or that the turbo leaves no time for it.
    def self.arrive(here)
      @here = here
      @armed = true
      fast = PokeAccess::IberiaCue.rate > FASTEST
      way = PokeAccess::Routes::Text.steps(here[3].map { |d, n| [d] * n }.flatten)
      PokeAccess.speak(PokeAccess::I18n.t(fast ? :ib_bilbao_turbo : :ib_bilbao_wait, :way => way), false)
    end

    # True when a crossing started any time from REACTION on, within the seconds a station gives, meets no Ferroseed.
    def self.clear?(here)
      tiles = crossed(here)
      last = tiles.map { |t| t[3] }.max
      ids = tiles.map { |x, y, _a, _b| paths[[x, y]] || [] }.flatten.uniq
      ids.all? do |id|
        ev = $game_map.events[id]
        ev.nil? || stays(ev, last + MARGIN).none? do |sx, sy, from, to|
          tiles.any? { |x, y, a, b| x == sx && y == sy && from <= b + MARGIN && to > a - MARGIN }
        end
      end
    end

    # The tiles of a crossing as [x, y, the soonest frame the player steps onto it, the latest they step off it].
    def self.crossed(here)
      cue = PokeAccess::IberiaCue
      first = (REACTION * cue.rate).round + cue::PRESS
      late = first + (here[4] * cue.rate).round
      x = here[1]
      y = here[2]
      out = []
      here[3].each_with_index do |(d, n), leg|
        n.times do |i|
          x += PokeAccess::DIR_DELTA[d][0]
          y += PokeAccess::DIR_DELTA[d][1]
          k = out.length
          turns = i == n - 1 && leg < here[3].length - 1 ? leg + 1 : leg
          out.push([x, y, first + k * cue.tile_frames(RUN), late + (k + 1) * cue.tile_frames(WALK) + turns * TURN])
        end
      end
      out
    end

    # Where a Ferroseed will stand from now to horizon, as [x, y, from, to] in frames: its tile until its next step, then each
    # step's; the engine starts a step the frame after the last one lands, and takes one more as the route begins again.
    def self.stays(ev, horizon)
      list = PokeAccess.ivar(ev, :@move_route).list
      i = PokeAccess.ivar_i(ev, :@move_route_index)
      tile = PokeAccess::IberiaCue.tile_frames(PokeAccess.ivar(ev, :@move_speed).to_f)
      x = ev.x
      y = ev.y
      left = [(ev.real_x - x * PokeAccess::IberiaCue::TILE).abs, (ev.real_y - y * PokeAccess::IberiaCue::TILE).abs].max
      t = (left * tile / PokeAccess::IberiaCue::TILE).ceil
      since = 0
      out = []
      while t <= horizon
        step = STEPS[list[i] && list[i].code]
        if step
          out.push([x, y, since, t])
          x += step[0]
          y += step[1]
          since = t
          t += tile + 1
          i += 1
        else
          t += 1
          i = 0
        end
      end
      out.push([x, y, since, t])
    end

    # Forgets the station (a test).
    def self.reset
      @here = nil
      @paths = nil
    end

    PokeAccess::Frame.each_pulse { PokeAccess::IberiaBilbaoGym.tick } unless @pulsing
    @pulsing = true
  end
end

PokeAccess::Routes::Effects.touch_source { |ev| PokeAccess::IberiaBilbaoGym.ferroseed?(ev) ? :unseen : nil }

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaBilbaoGym
  paths = { :maps => [gym::MAP], :tiles => lambda { |x, y| gym.patrolled?(x, y) }, :assist => true }
  tile_cost(paths) { |_x, _y| gym::COST }

  mechanic(:state, gym::MAP) do
    auto
    name gym::LEVERS, :loc_lever
    obstacle(/\Ahumo\z/i, :label => :ib_bilbao_smoke)
    obstacle(/\A597\z/, :moving => true)
    sent_back :ib_bilbao_ferroseed, :events => gym::FERROSEED
    count :ib_bilbao_levers, :switches => gym::SWITCHES, :assist => true
    gym::STATIONS.each_with_index do |rows, stage|
      rows.each do |part, x, y, _way, _late|
        phase lambda { PokeAccess::Puzzles.assist? && gym.stage == stage && gym.part == part }, :quiet => true,
              :hint => :ib_bilbao_hint, :spots => [{ :at => [x, y], :label => :ib_bilbao_station, :onto => true }]
      end
      (gym::REACHED[stage] || []).each do |part|
        phase lambda { PokeAccess::Puzzles.assist? && gym.stage == stage && gym.part == part }, :quiet => true,
              :hint => :ib_bilbao_hint, :hidden => right_way(gym::LEVERS[stage])
      end
    end
    arrival_hint :ib_bilbao_rule
    solved { $game_switches[gym::BADGE] }
  end
end
