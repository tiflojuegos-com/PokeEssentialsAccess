# Mt. Aoraki's rooms walked by doing what the assist says and nothing else (games/herolegacy/puzzles/aoraki_*.rb): the
# next pushes from the tile it lists, or the next cracked tile, over the rooms' own floor, from a first visit and from
# those that find ice broken before.
class HerolegacyAorakiWalkGdTest < PokeAccessTest
  # A floor as the game moves over it: '#' shut, '?' shut upwards, 'i' ice, ':' no boulder, '<', '>' and 'v' ledges hopped
  # that way, '.' open; solid holds what stands on it.
  class Floor
    DIRS = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
    LEDGES = { ">" => 6, "<" => 4, "v" => 2 }
    attr_accessor :solid, :stops

    def initialize(x0, y0, rows)
      @x0, @y0, @rows = x0, y0, rows
      @solid = {}
      @stops = {}
    end

    def at(x, y)
      row = y >= @y0 && x >= @x0 ? @rows[y - @y0] : nil
      (row && row[x - @x0]) || "#"
    end

    # One tile that way, two over a ledge, or nil.
    def hop(x, y, d)
      dx, dy = DIRS[d]
      nx, ny = x + dx, y + dy
      return nil if at(x, y) == "?" && d == 8 || at(nx, ny) == "?" && d == 2 || @solid[[nx, ny]]
      if LEDGES.key?(at(nx, ny))
        return nil unless LEDGES[at(nx, ny)] == d
        nx += dx
        ny += dy
        return nil if @solid[[nx, ny]]
      end
      at(nx, ny) == "#" ? nil : [nx, ny]
    end

    # A press that way: on over ice until something stops it.
    def press(x, y, d)
      spot = hop(x, y, d)
      while spot && at(*spot) == "i" && !@stops[spot] && (on = hop(spot[0], spot[1], d))
        spot = on
      end
      spot
    end

    # Every tile the player can stop on from (x, y) without stopping on one of stops, but for goal.
    def reach(x, y, goal = nil)
      seen = { [x, y] => true }
      line = [[x, y]]
      while (a = line.shift)
        DIRS.each_key do |d|
          b = press(a[0], a[1], d)
          next if b.nil? || seen[b] || (@stops[b] && b != goal)
          seen[b] = true
          line.push(b) unless b == goal
        end
      end
      seen
    end

    # Whether a boulder on (x, y) can be pushed that way.
    def push?(x, y, d)
      nx, ny = x + DIRS[d][0], y + DIRS[d][1]
      at(x, y) == "." && at(nx, ny) == "." && !@solid[[nx, ny]]
    end
  end

  # A boulder's own check of the next tile, as the engine makes it.
  module Pushable
    def passableStrict?(x, y, dir)
      dx, dy = Floor::DIRS[dir]
      $game_map.valid?(x + dx, y + dy) && !$game_map.blocking_event_at?(x + dx, y + dy)
    end
  end

  CHAMBER3 = %w[###################.############ ###..###...##.....###..##..#.### ###.............#......#iiiii.##
                ##?#......###?????###.....iii.## ##.?????#.##.#####.##..##.iii.## ##......#.###.###.###.#...iii.##
                ##.#.#.##.####...#####....iii.## #....#....####...####.iiiiiii.## #..#.#....#####.#####....iiii.##
                ?#.#.???#.#####.#####iii.iiii### ##.#....#.#####.#####i...iiii.## ##......#.#####.######.i.iiii.##
                ###.....#.#####.#####.....iii### #####.###..>.....<....i...iii.## ###........>.....<...ii...i#i.##
                ###ii......>.....<ii.#ii#....##? ##?#i.i.iiiiii..##ii..iiii#ii### ##.#...i.#iiii..##ii.iiiiiiii###
                ####i.iiii.iii..##iiiii#iiiii### ###.#........#..##.iiiiiiii#i### ###....##???##..####???????????#
                ###..#?#######....############## #????????###??#.#???############]
  # Ice blocks and spikes: tile, and the switch that takes each away (0 none).
  BLOCKS3 = [[19, 19, 151], [20, 20, 151], [19, 21, 155], [8, 9, 157], [10, 9, 157], [11, 15, 155], [12, 10, 152],
             [11, 6, 158], [11, 5, 158], [32, 8, 0], [33, 9, 0], [31, 12, 0], [34, 13, 0], [33, 7, 0], [28, 10, 0],
             [29, 10, 0], [30, 10, 160], [31, 10, 0], [31, 11, 160], [32, 16, 0], [28, 17, 0], [25, 21, 0], [27, 20, 161],
             [28, 22, 0], [25, 20, 161], [27, 13, 161], [31, 13, 160], [15, 16, 152], [32, 13, 159], [33, 13, 159],
             [10, 23, 155]]
  SPIKES3 = [[21, 15, 151], [21, 14, 152], [21, 13, 153], [21, 12, 154], [8, 13, 156], [29, 14, 160], [30, 14, 160],
             [31, 14, 160]]
  THINGS3 = [[21, 9], [9, 4], [9, 24], [34, 4], [23, 24]]
  ROCKS3 = { 3 => [21, 19], 13 => [16, 21], 23 => [8, 11], 31 => [15, 15], 24 => [24, 5], 49 => [33, 18], 51 => [26, 19],
             58 => [28, 13] }
  BROKEN3 = [155, 157, 158, 159, 161]

  CHAMBER2 = %w[##.iiiiii#iiiiiiiiiiiii#ii## ##iii...iiiiiiii#...i#iiii## ##ii.....ii######iiii###ii##
                ##ii.....#i.#...#iiii#.#ii## ###i##.#######..#iii####ii## ##ii##iiiiii....##iiiiiiii##
                ##i##iiiii#i##.#.iiii#ii#i## ##ii#i#iiiii##.#....iiiiii## ###i#i..iiii##.#....#iiiii##
                ##ii#iiiiii.##.####.#####.## ##..#i###.####..#.<.#.ii#.## #...#i#iiiii##....<ii.ii####
                ##.##.#....i#?....<ii.#ii### ##.#..#iii.##..#..<.iiiii### ##.#.##iii.i#.....#vvvvvv###
                ####.#iiii.i##...........### ####.#ii#i.ii######.######## ###:.#ii#i.#iiiii#..##.#####
                ######iiii.....ii...##..#### ####..iiiii#iiiii#......####]
  BLOCKS2 = [[20, 10, 167], [22, 20, 167], [25, 19, 167]]
  THINGS2 = [[11, 22], [33, 15], [21, 8], [19, 8], [12, 24]]
  MARKS2 = [[27, 14], [27, 21]]
  WAYS_OUT2 = [[14, 7], [25, 6], [29, 17], [15, 17], [23, 16], [10, 5], [31, 24], [9, 16]]
  ROCKS2 = { 4 => [13, 7], 8 => [26, 6], 32 => [29, 16], 25 => [27, 12], 28 => [22, 23], 18 => [21, 10] }

  ENTRANCE = %w[######.#### ####.....## ###......## ###........ ###......## ###.....#?# ###.....### #####...### #####......
                .###....... .###......# .###.....## .###.....## .###.....## .###.....## .####....##]
  BLOCKS1 = [[8, 52, 147], [7, 53, 147], [9, 53, 147], [8, 48, 148], [7, 47, 148], [9, 47, 148]]

  CHAMBER1 = %w[########################## #######...################ ###..##iii..############## ###i.ii.........##########
                ##..####..#?###i#..iii#### ##.i####..#.###.#???#i#### ##..###???..###.##..#i#### ##.i###.##.#......#.#....#
                ##.i...###.#.#....###....# ?##iii.###.#......#.#....# ###.##i####???#.#####....# #####.i...#####......#...#
                ##..#.i.....i...i###...... ##..#.i..#...###i##??#...# ?##.#.i.i..i.##.i.##.#...# ###.##i#.######.i...##...#
                ###.##.#.##...i.....##..:# ###....#....i.....###..##? ###iiii###???????###i.##.# ###....#.#########i..i####
                #??????##...i...iii.##?.## #######???????????????####]
  CRACKED = %w[34,23 33,23 33,22 32,22 29,27 29,28 30,28 30,27 31,27 32,27 32,26 31,26 30,26 30,25 28,25 28,26 28,27 28,28
               27,28 26,28 26,27 25,27 24,27 24,28 23,28 21,27 21,26 21,24 21,23 22,23 22,22 21,22 20,22 20,23 20,24 20,25
               22,25 23,25 25,25 25,24 24,24 23,24 23,23 24,23 26,23 27,23 28,21 28,20 29,20 30,20 30,19 30,18 29,18 29,19
               28,19 27,19 27,20 26,20 25,20 25,19 25,18 26,18 27,18 28,18 28,14 27,14 26,14 25,14 24,14 24,13 23,13 23,14
               22,14 22,15 22,16 21,16 21,15 21,14 20,14 17,14 17,13 16,13 16,15 15,15 15,16 15,17 16,17 15,18 15,19 17,19
               18,19 19,19 19,20 19,27 19,28 18,28 17,28 16,28 16,27 16,24 16,23 15,23 15,24]
  BLOCKS_ICE = { 6 => [30, 22], 10 => [21, 28], 8 => [28, 22], 7 => [28, 16], 5 => [16, 25] }

  def setup
    super
    Harness.load_puzzles("herolegacy")
    @was = $game_self_switches
    @size = [$game_map.width, $game_map.height]
    $game_map.width, $game_map.height = 70, 70
  end

  def teardown
    $game_self_switches = @was
    $game_map.width, $game_map.height = @size
    super
  end

  test "the entrance's boulders open both rows of ice" do
    enter(358, [8, 60], [[30, [10, 54]], [33, [7, 49]]])
    floor = lambda { floor_of(ENTRANCE, 2, 46, BLOCKS1, []) }
    follow(floor, {}, { 147 => 1, 148 => 32 })
    assert floor.call.reach($game_player.x, $game_player.y)[[8, 47]]
  end

  test "chamber 2's boulders all go down their holes, whatever fell on an earlier visit" do
    [[], [162], [163, 165], [167], [162, 163, 165, 167], [164, 166], [162, 163, 164, 165, 167]].each do |done|
      enter(361, [10, 16], ROCKS2, done)
      follow(lambda { floor_of(CHAMBER2, 8, 5, BLOCKS2, THINGS2, WAYS_OUT2) }, steps(361))
      assert_equal [], (162..167).reject { |sw| $game_switches[sw] }, "after #{done.inspect}"
    end
  end

  test "chamber 3's boulders lead to Frigometri, whichever ice an earlier visit left broken" do
    [[], [155], [155, 157], [155, 157, 158], [155, 157, 158, 159], BROKEN3, [159, 161], [158]].each do |done|
      enter(362, [21, 24], ROCKS3, done)
      floor = lambda { floor_of(CHAMBER3, 6, 3, BLOCKS3, THINGS3, [], SPIKES3) }
      follow(floor, steps(362))
      assert floor.call.reach($game_player.x, $game_player.y)[[21, 10]], "after #{done.inspect}"
    end
  end

  test "off its way a boulder keeps its line while pushes take it to its tile, and with none sends the player out and in" do
    enter(362, [21, 24], ROCKS3)
    at = { :x => 23, :y => 19, :gx => 21, :gy => 17 }
    $game_map.events[3].x = 23
    PokeAccess::Caches.reset_all
    assert_includes PokeAccess::Info.map_text, PokeAccess::I18n.t(:hl_boulder_to, at)
    refute_includes PokeAccess::Info.map_text, PokeAccess::I18n.t(:hl_boulder_lost, at)
    [[22, 19], [24, 19], [23, 18], [23, 20]].each_with_index do |(x, y), i|
      World.event(:id => 200 + i, :name => "wall", :sprite => "wall", :x => x, :y => y).blocking = true
    end
    PokeAccess::Caches.reset_all
    assert_includes PokeAccess::Info.map_text, PokeAccess::I18n.t(:hl_boulder_lost, at)
  end

  test "chamber 1's list crosses the cracked ice to the drop, by few tiles where the ice blocks are broken" do
    { [] => 100, [6, 10, 8, 7] => 44, [6, 10, 8, 7, 5] => 19 }.each do |broken, tiles|
      enter(360, [37, 23], {})
      chamber = PokeAccess::HeroLegacyIceChamber
      [:@sig, :@stepped, :@plan].each { |v| chamber.instance_variable_set(v, nil) }
      broken.each { |id| $game_self_switches[[360, id, "A"]] = true }
      assert_equal tiles, cross(chamber), "with #{broken.inspect} broken"
    end
  end

  private

  def steps(map)
    map == 361 ? PokeAccess::HeroLegacyHoleChamber::STEPS : PokeAccess::HeroLegacySwitchChamber::STEPS
  end

  def clear
    [(144..148), (151..167)].each { |r| r.each { |sw| $game_switches[sw] = false } }
    (68..72).each { |v| $game_variables[v] = 0 }
  end

  # Comes onto a map with the boulders at their starts and the switches earlier visits left on.
  def enter(map, at, rocks, done = [])
    World.clear_events
    clear
    $game_self_switches = {}
    done.each { |sw| $game_switches[sw] = true }
    $game_map.map_id = map
    rocks.each do |id, (x, y)|
      rock = World.touch(:id => id, :name => "StrengthBoulder", :sprite => "Object boulder", :x => x, :y => y,
                         :list => [TestCmd.new(355, ["pbPushThisBoulder"])])
      rock.blocking = true
      rock.extend(Pushable)
    end
    $game_player.x, $game_player.y = at
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
  end

  # The room's floor as things stand: the ice blocks not broken, the spikes up, what lies about and the boulders.
  def floor_of(rows, x0, y0, blocks, things, ways_out = [], spikes = [])
    f = Floor.new(x0, y0, rows)
    blocks.each { |x, y, sw| f.solid[[x, y]] = true unless sw > 0 && @broken[sw] }
    spikes.each { |x, y, sw| f.solid[[x, y]] = true unless $game_switches[sw] }
    things.each { |t| f.solid[t] = true }
    ways_out.each { |t| f.stops[t] = true }
    $game_map.events.each_value { |ev| f.solid[[ev.x, ev.y]] = true unless @fallen[ev.id] }
    f
  end

  # Does what the assist says until it has no more to say: walks to the tile it lists and makes the pushes it says.
  # param by_step the room's steps, whose switches the boulders turn; sent the switch => block of the entrance
  def follow(floor, by_step, sent = nil)
    @broken = {}
    @fallen = {}
    ((151..167).to_a).each { |sw| @broken[sw] = true if $game_switches[sw] }
    60.times do
      by_step.each { |ev, _g, sw| @fallen[ev] = true if sw < 167 && sw > 161 && $game_switches[sw] } if $game_map.map_id == 361
      PokeAccess::World::Mechanics.forget
      phase = live_phase
      return unless phase && phase[:track]
      spot = PokeAccess::Puzzles.spot_targets(phase[:spots])[0]
      hint = PokeAccess::Puzzles.label_of(phase[:hint])
      assert spot, "no tile to push from: #{hint}"
      from = [$game_player.x, $game_player.y]
      f = floor.call
      assert from == [spot.x, spot.y] || f.reach(from[0], from[1], [spot.x, spot.y])[[spot.x, spot.y]],
             "#{hint}: no way from #{from.inspect} to #{[spot.x, spot.y].inspect}"
      shove(floor, $game_map.events[phase[:track][:event]], spot, hint, by_step, sent)
    end
    flunk "the hints never end"
  end

  # The pushes the hint says first, from the tile it lists.
  def shove(floor, rock, spot, hint, by_step, sent)
    d = Floor::DIRS.keys.find { |k| [spot.x + Floor::DIRS[k][0], spot.y + Floor::DIRS[k][1]] == [rock.x, rock.y] }
    word = PokeAccess::I18n.t(PokeAccess::HeroLegacyBoulders::WORDS[d])
    n = hint[/#{Regexp.escape(PokeAccess::I18n.t(:hl_boulder_pushes, :runs => ""))}\s*(\d+) #{word}/, 1].to_i
    assert n > 0, "#{hint}: nothing to push #{word}"
    n.times do
      f = floor.call
      f.solid.delete([rock.x, rock.y])
      assert f.push?(rock.x, rock.y, d), "#{hint}: the boulder on #{[rock.x, rock.y].inspect} does not go #{word}"
      $game_player.x, $game_player.y = rock.x - Floor::DIRS[d][0], rock.y - Floor::DIRS[d][1]
      rock.x += Floor::DIRS[d][0]
      rock.y += Floor::DIRS[d][1]
      settle(by_step, rock, sent)
    end
    PokeAccess::Caches.reset_all
  end

  # What the room's parallel events do as a boulder lands: its tiles' switches, off again for the spikes once it leaves.
  def settle(by_step, rock, sent)
    if sent
      { 147 => [30, 12, 54], 148 => [33, 5, 49] }.each do |sw, (id, x, y)|
        next unless id == rock.id && [rock.x, rock.y] == [x, y]
        @broken[sw] = true
        $game_self_switches[[358, sent[sw], "A"]] = true
      end
    end
    by_step.each do |id, goal, sw|
      next unless id == rock.id
      on = [rock.x, rock.y] == goal
      $game_switches[sw] = false unless on || sw > 161 || BROKEN3.include?(sw)
      $game_switches[sw] = @broken[sw] = true if on
    end
  end

  # Steps on the tile the assist lists, one after another, until the drop; how many.
  def cross(chamber)
    at = {}
    CRACKED.each_with_index { |s, i| at[18 + i] = s.split(",").map { |v| v.to_i } }
    count = 0
    while (id = chamber.next_tile)
      floor = Floor.new(13, 11, CHAMBER1)
      BLOCKS_ICE.each { |ev, t| floor.solid[t] = true unless $game_self_switches[[360, ev, "A"]] }
      [[18, 22], [22, 12], [17, 30], [30, 15], [22, 31]].each { |t| floor.solid[t] = true }
      at.each_value { |t| floor.stops[t] = true }
      assert floor.reach($game_player.x, $game_player.y, at[id])[at[id]], "no clean way to #{at[id].inspect}"
      refute $game_self_switches[[360, id, "A"]], "#{at[id].inspect} stepped on twice"
      $game_self_switches[[360, id, "A"]] = true
      zone = chamber.zone_of(id)
      if zone
        z = chamber::ZONES[zone]
        $game_variables[z[2]] += 1
        $game_self_switches[[360, z[3], "A"]] = true if $game_variables[z[2]] == z[4]
      end
      $game_player.x, $game_player.y = at[id]
      count += 1
      return count if chamber::GOAL.include?(id)
    end
    flunk "the list ends before the drop"
  end

  def live_phase
    PokeAccess::World::Mechanics.instances.each do |inst|
      phase = PokeAccess::World::Mechanics::State.current_phase(inst.spec)
      return phase if phase
    end
    nil
  end
end
