# Cirta's gym (map 307): five floor plates (switches 377 to 381) change where the fourteen stops of the Mudsdale lead,
# the lever of event 53 turns them off, and two swords (events 10 and 36) open the platforms to the leader. A ride takes
# its Mudsdale along and leaves it where it ends, and one with no Mudsdale beside its stop, or with another in its way,
# can hang the game: the Mudsdale that should come cannot take its next step and the event waits for it for ever. Leaving
# the gym takes them all home and keeps the plates. The assist plans the rides to the second sword and back from where the
# player, the plates and the Mudsdale are, by safe rides alone, and warns on a stop whose ride is not. Once both swords are
# taken (switches 382 and 383) the plates say no more of their rule on arriving.
module PokeAccess
  module AfricanusCirta
    MAP = 307
    SWORD = 383
    HORSES = [11, 17, 18, 33]
    HOME = [[8, 29], [2, 22], [12, 20], [20, 10]]
    # The ledges the rides join, as boxes [x0, x1, y0, y1]; the rest is the ground.
    LEDGES = { :w => [9, 11, 19, 21], :x => [19, 20, 19, 21], :b => [1, 2, 23, 25], :c => [1, 4, 10, 12], :d => [17, 19, 8, 9],
               :e => [12, 14, 8, 9], :f => [17, 20, 28, 30], :g => [8, 9, 10, 11], :j => [27, 28, 8, 9], :l => [27, 28, 25, 29] }
    # The ledges with a way in from the ground, over the tile where a Mudsdale waits while none is on it, with a plate on or
    # nil.
    GATES = [[:w, [8, 20], nil], [:w, [12, 20], nil], [:x, [18, 20], nil], [:b, [2, 22], nil], [:f, [18, 27], 377],
             [:l, [26, 28], 380]]
    # Each plate's event, ledge and name, by its switch.
    PLATES = { 377 => [25, :x, :af_plate_blue], 378 => [29, :f, :af_plate_green], 379 => [21, :c, :af_plate_yellow],
               380 => [31, :j, :af_plate_cyan], 381 => [30, :l, :af_plate_pink] }
    # Each stop, in reading order: its event, where it is, the way to face, its Mudsdale and that one's tile, and its
    # rides, as [plate on or nil, the way the Mudsdale goes, where the player lands], the last that holds.
    STOPS = {
      1 => [39, :e, :dir_s, 18, [13, 12], [[381, ">vvvvvvvvvvvvvvvvvv<<^", :ground]]],
      2 => [38, :d, :dir_s, 18, [18, 12], [[379, ">vv<vvvvvv", :x]]],
      3 => [34, :d, :dir_e, 33, [20, 10], [[nil, ">>>>>>v", :j]]],
      4 => [35, :j, :dir_o, 33, [26, 11], [[nil, "v<<<<<<^^", :d], [380, "vvvvvvvvvvvvvvvvv", :l]]],
      5 => [40, :g, :dir_o, 11, [7, 13], [[379, "vvvvvvvvvvvvvvv>v", :ground]]],
      6 => [32, :c, :dir_s, 17, [2, 15], [[nil, ">vvvv>>>>>v", :w]]],
      7 => [23, :w, :dir_o, 17, [8, 20], [[nil, "v<<<<<v<", :b], [378, "v<<<<<<<^^^^^^>", :c]]],
      8 => [19, :w, :dir_e, 18, [12, 20], [[nil, "^>>>>>>v", :x], [379, "^>>>>^^^^^^^>>", :d], [381, "^^^^^^^^>", :e]]],
      9 => [22, :x, :dir_o, 18, [18, 20], [[nil, "v<<<<<<^", :w], [377, "vvvvv>vv<", :f]]],
      10 => [16, :b, :dir_n, 17, [2, 22], [[nil, "<^^^>>>>>>>v", :w]]],
      11 => [24, :b, :dir_s, 11, [2, 28], [[nil, ">>>>>>v", :ground]]],
      12 => [26, :f, :dir_n, 18, [18, 27], [[377, "<<^^^^^^^>>", :x]]],
      13 => [20, :l, :dir_o, 33, [26, 28], [[380, "v<<^^^^^^^^^^^^^^^^^<<<<^^", :d]]],
      14 => [12, :ground, :dir_o, 11, [8, 29], [[nil, "v<<<<<<<^^>", :b], [379, "v<<<^^^^^^^^^^^^^^^^^^>>v", :g]]]
    }
    WAYS = { "v" => [0, 1], "<" => [-1, 0], ">" => [1, 0], "^" => [0, -1] }

    # The plates on, as their switches.
    def self.plates_on
      PLATES.keys.sort.select { |s| $game_switches[s] }
    end

    # The tiles the four Mudsdale stand on.
    def self.horse_tiles
      HORSES.map { |id| ev = $game_map.events[id]; ev ? [ev.x, ev.y] : nil }
    end

    # The ledge the player stands on, or :ground.
    def self.place
      x, y = $game_player.x, $game_player.y
      LEDGES.keys.find { |k| b = LEDGES[k]; x.between?(b[0], b[1]) && y.between?(b[2], b[3]) } || :ground
    end

    # Whether the Mudsdale of a stop is beside it.
    def self.ready?(stop, tiles)
      tiles[HORSES.index(stop[3])] == stop[4]
    end

    # The ride a stop gives with some plates on, or nil.
    def self.ride(stop, on)
      stop[5].select { |s, _way, _ledge| s.nil? || on.include?(s) }.last
    end

    # The tiles a Mudsdale goes over from one, along a way.
    def self.path(from, way)
      @paths ||= {}
      @paths[[from, way]] ||= begin
        at = from
        way.split(//).map { |c| at = [at[0] + WAYS[c][0], at[1] + WAYS[c][1]] }
      end
    end

    # Whether a stop's Mudsdale is beside it and no other stands on its way: any other ride can hang the game.
    def self.safe?(stop, on, tiles)
      ready?(stop, tiles) && path(stop[4], ride(stop, on)[1]).none? { |tile| tiles.include?(tile) }
    end

    # A stop's name, which says when its Mudsdale is somewhere else or another is in its way.
    def self.stop_label(ev)
      n = STOPS.keys.find { |k| STOPS[k][0] == ev.id }
      on = plates_on
      tiles = horse_tiles
      key = :af_stop_empty unless ready?(STOPS[n], tiles)
      key ||= :af_stop_cut if ride(STOPS[n], on) && !safe?(STOPS[n], on, tiles)
      [key || :af_stop, { :n => n }]
    end

    # Whether the player stands on a stop whose ride, with the plates on, can hang the game.
    def self.risky?
      stop = STOPS.values.find { |s| ev = $game_map.events[s[0]]; ev && ev.x == $game_player.x && ev.y == $game_player.y }
      on = plates_on
      stop && ride(stop, on) && !safe?(stop, on, horse_tiles) ? true : false
    end

    # Where the player can walk to from a place: with a way out, the ground and every ledge open to it.
    def self.afoot(from, on, tiles)
      open = GATES.select { |_ledge, tile, s| !tiles.include?(tile) && (s.nil? || on.include?(s)) }.map { |g| g[0] }
      from == :ground || open.include?(from) ? open.uniq.push(:ground) : [from]
    end

    # What can be done from a state [place, plates on, tiles of the Mudsdale], as [step, state after].
    def self.moves(state)
      from, on, tiles = state
      near = afoot(from, on, tiles)
      out = []
      PLATES.each do |switch, plate|
        next unless near.include?(plate[1])
        after = on.include?(switch) ? on.reject { |s| s == switch } : on.dup.push(switch).sort
        out.push([[:plate, switch, !on.include?(switch)], [plate[1], after, tiles]])
      end
      STOPS.each do |n, stop|
        way = near.include?(stop[1]) && ride(stop, on)
        next unless way && safe?(stop, on, tiles)
        moved = tiles.dup
        moved[HORSES.index(stop[3])] = path(stop[4], way[1]).last
        out.push([[:ride, n], [way[2], on, moved]])
      end
      return out unless near.include?(:ground)
      out.push([[:lever], [:ground, [], tiles]]) unless on.empty?
      out.push([[:leave], [:ground, on, HOME]]) unless tiles == HOME
      out
    end

    # The shortest way from a state to a place, as its steps; nil with none.
    def self.plan(state, goal)
      before = { state => nil }
      queue = [state]
      until queue.empty?
        now = queue.shift
        return steps_to(before, now) if afoot(now[0], now[1], now[2]).include?(goal)
        moves(now).each do |step, after|
          next if before.key?(after)
          before[after] = [now, step]
          queue.push(after)
        end
      end
      nil
    end

    # The steps that led to a state, first to last.
    def self.steps_to(before, state)
      out = []
      while before[state]
        out.unshift(before[state][1])
        state = before[state][0]
      end
      out
    end

    # What to do from here up to the next plate, the lever, the way out or the sword, once that is taken the ground; nil
    # with no safe way.
    def self.steps
      steps = plan([place, plates_on, horse_tiles], $game_switches[SWORD] ? :ground : :e)
      stop = steps && steps.index { |s| s[0] != :ride }
      stop ? steps[0..stop] : steps
    end

    # With the assist: those steps, or with no safe way, that only an earlier save helps: nothing in the gym sends the
    # Mudsdale home but leaving it, and saving keeps them where they are.
    def self.hint
      list = steps
      return PokeAccess::I18n.t(:af_cirta_stuck) unless list
      said = list.map { |s| step_text(s) }
      said.push(PokeAccess::I18n.t(:af_cirta_sword)) if !$game_switches[SWORD] && list.all? { |s| s[0] == :ride }
      said.empty? ? "" : PokeAccess::I18n.t(:af_cirta_steps, :steps => said.join("; "))
    end

    # One step as it is said.
    def self.step_text(step)
      kind, which, lit = step
      case kind
      when :ride
        side = STOPS[which][2]
        PokeAccess::I18n.t(:af_cirta_ride, :n => which, :dir => PokeAccess::I18n.t(side))
      when :plate
        plate = PLATES[which][2]
        PokeAccess::I18n.t(lit ? :af_cirta_plate_on : :af_cirta_plate_off, :plate => PokeAccess::I18n.t(plate))
      else PokeAccess::I18n.t(kind == :lever ? :af_cirta_lever : :af_cirta_leave)
      end
    end
  end
end

PokeAccess::Game.define("africanus") do
  cirta = PokeAccess::AfricanusCirta
  # None, odd and even, so that each plate and the lever open another phase and its hint is said.
  counts = [lambda { |n| n == 0 }, lambda { |n| n % 2 == 1 }, lambda { |n| n > 0 && n % 2 == 0 }]
  mechanic(:state, cirta::MAP, :part => :plates) do
    auto
    cirta::PLATES.each do |switch, plate|
      name plate[0], plate[2], :assist => true
      watch :switch => switch, :label => plate[2], :on => :af_plate_on, :off => :af_plate_off
    end
    name cirta::STOPS.values.map { |s| s[0] }, lambda { |ev| cirta.stop_label(ev) }, :assist => true
    avoid cirta::PLATES.values.map { |plate| plate[0] }
    name 53, :af_mudsdale_lever
    name cirta::HORSES, :af_mudsdale
    arrival_hint :af_cirta_rule
    solved { $game_switches[382] && $game_switches[383] }
    counts.each do |test|
      phase(lambda { !$game_switches[383] && test.call(cirta.plates_on.length) }, :hint => lambda { cirta.hint })
    end
    phase(lambda { $game_switches[383] && cirta.place != :ground }, :hint => lambda { cirta.hint })
  end

  mechanic(:state, cirta::MAP, :part => :stops) do
    auto
    phase(lambda { PokeAccess::Puzzles.assist? && cirta.risky? }, :title => :af_cirta_risky, :entry_title => true)
  end

  mechanic(:state, cirta::MAP, :part => :swords) do
    auto
    name [10, 36], :af_sword
    on_use 58, [:af_mosaic, { :name => "Aerodactyl" }]
    on_use 59, [:af_mosaic, { :name => "Ho-Oh" }]
    count :af_mosaics, :switches => [374, 375]
    watch :switch => 376, :say => :af_sword_appeared
    solved(nil) { $game_switches[382] && $game_switches[383] }
  end
end
