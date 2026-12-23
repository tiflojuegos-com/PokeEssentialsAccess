# Pokemon Reborn's Water Grid garbage, walked by the hint alone: a player who does only what each line says, over the
# rooms' own passability (test/fixtures/reborn_water_rooms.txt), gets to the door or the key, from the state the story
# leaves and from those a wrong push does.
class RebornGarbageTest < PokeAccessTest
  # Three rooms of the Water Grid as walked: two floors with the water low, and the high room with its floating piles.
  class Room
    DIRS = { :down => [0, 1, 0], :left => [-1, 0, 1], :right => [1, 0, 2], :up => [0, -1, 3] }

    # Per room: its maps low and high and their level's variable, where each pile starts, the pairs with their landings,
    # the ladders ([tile, direction, floor] => [tile, floor]), the fixed jumps, the turnstile, the computer's tile and the
    # tiles that raise or lower the water.
    ROOMS = {
      :nobs => { :maps => [470, 480], :var => 256, :piles => { 16 => [19, 11], 17 => [20, 11] },
                 :pairs => [[[16, 17], [[9, 10], [14, 10], [17, 10], [22, 10], [22, 11], [14, 11]]]],
                 :ladders => { [[13, 11], :left, 0] => [[12, 12], 1], [[21, 11], :left, 0] => [[20, 12], 1],
                               [[13, 12], :right, 1] => [[14, 11], 0], [[21, 12], :right, 1] => [[22, 11], 0] },
                 :jumps => [], :computer => [16, 10], :raise => [], :lower => [] },
      :lapis => { :maps => [468, 492], :var => 262,
                  :piles => { 16 => [18, 11], 17 => [20, 11], 18 => [17, 17], 19 => [20, 19], 20 => [15, 15],
                              21 => [14, 15], 22 => [9, 8], 23 => [10, 8] },
                  :pairs => [[[16, 17], [[15, 11], [15, 12]]], [[18, 19], [[15, 16], [15, 17]]],
                             [[20, 21], [[17, 14], [12, 14]]], [[22, 23], [[7, 6], [7, 7], [12, 7]]]],
                  :ladders => { [[6, 4], :right, 0] => [[7, 5], 1], [[18, 4], :right, 0] => [[19, 5], 1],
                                [[6, 5], :left, 1] => [[5, 4], 0], [[18, 5], :left, 1] => [[17, 4], 0],
                                [[11, 4], :left, 0] => [[10, 5], 1], [[23, 4], :left, 0] => [[22, 5], 1],
                                [[23, 5], :right, 1] => [[24, 4], 0], [[11, 5], :right, 1] => [[12, 4], 0],
                                [[17, 9], :down, 0] => [[17, 9], 1], [[17, 8], :up, 1] => [[17, 8], 0] },
                  :jumps => [[9, 17], [14, 8], [15, 8]], :turnstile => [[22, 24], :left, [20, 24]],
                  :computer => [15, 5], :raise => [], :lower => [] },
      :beryl => { :maps => [476, 496], :var => 264,
                  :piles => { 16 => [8, 11], 17 => [13, 15], 18 => [17, 23], 19 => [17, 21] },
                  :pairs => [[[16, 17], [[6, 14], [10, 14], [11, 11], [14, 11], [14, 12]]],
                             [[18, 19], [[13, 23], [16, 18], [15, 21], [15, 18], [16, 21]]]],
                  :ladders => { [[19, 12], :right, 0] => [[20, 13], 1], [[18, 15], :right, 0] => [[19, 16], 1],
                                [[11, 20], :right, 0] => [[12, 21], 1], [[19, 13], :left, 1] => [[18, 12], 0],
                                [[18, 16], :left, 1] => [[17, 15], 0], [[11, 21], :left, 1] => [[10, 20], 0] },
                  :jumps => [[16, 11], [16, 12], [11, 23]], :turnstile => [[28, 19], :left, [26, 19]],
                  :raise => [[13, 23], [16, 17], [14, 11], [14, 12]], :lower => [[10, 21], [9, 21], [17, 15]] }
    }

    # A closed Beryl computer has no tile here: the room it stands in is shut by then.
    attr_reader :high, :at, :floor, :piles

    def self.grids
      @grids ||= File.read(File.join(File.dirname(__FILE__), "../../fixtures/reborn_water_rooms.txt"))
                     .split(/^== /).drop(1).inject({}) do |all, part|
        name, *rows = part.split("\n")
        all.merge(name => rows.map { |row| row.split("").map { |c| c == "." ? 0 : c.hex } })
      end
    end

    def initialize(name, high, at, floor = 0)
      @name = name
      @room = ROOMS[name]
      @high = high
      @at = at
      @floor = floor
      @open = false
      reset
    end

    def reset; @piles = @room[:piles].dup; end
    def open; @open = true; end
    def put(id, tile); @piles[id] = tile; end

    # Puts the game's map, water and player where this walk stands.
    def show
      World.clear_events
      $game_map.map_id = @room[:maps][@high ? 1 : 0]
      $game_variables[@room[:var]] = @high ? 2 : 0
      $game_switches[410] = @floor == 1
      $game_player.x, $game_player.y = @at
      @piles.each do |id, (x, y)|
        $game_map.events[id] = World.event(:id => id, :x => x, :y => @high ? y - 1 : y, :name => "block")
      end
    end

    def grid(kind, tile)
      row = tile[0] < 0 || tile[1] < 0 ? nil : self.class.grids["#{@name} #{kind}"][tile[1]]
      (row && row[tile[0]]) || 0
    end

    def ground(tile)
      return grid("high", tile) if @high
      grid(@floor == 1 ? "down" : @open ? "open" : "up", tile)
    end

    def floating; @high ? @piles.values.map { |x, y| [x, y - 1] } : []; end

    # The tiles a pile's hop is taken over: halfway between a floating pile and its pair's other one or a landing.
    def hops
      return [] unless @high
      @room[:pairs].inject([]) do |all, (ids, landings)|
        two = ids.map { |id| [@piles[id][0], @piles[id][1] - 1] }
        all + two.inject([]) do |over, (x, y)|
          over + (landings + two).select { |a, b| [[2, 0], [0, 2]].include?([(a - x).abs, (b - y).abs]) }
                                 .map { |a, b| [(a + x) / 2, (b + y) / 2] }
        end
      end
    end

    # Where one press takes the player, as [tile, floor, hopped over garbage], or nil for a wall.
    def press(dir, from = @at, floor = @floor)
      was = @floor
      @floor = floor
      dx, dy, bit = DIRS[dir]
      to = [from[0] + dx, from[1] + dy]
      far = [from[0] + dx * 2, from[1] + dy * 2]
      afloat = floating
      stands = afloat.include?(far) || ground(far) > 0
      return [far, floor, true] if hops.include?(to) && !afloat.include?(to) && stands
      return (stands ? [far, floor, false] : nil) if @room[:jumps].include?(to) && floor == 0
      gate, way, past = @room[:turnstile]
      return [past, floor, false] if to == gate && dir == way
      if afloat.include?(to) || afloat.include?(from)
        ok = afloat.include?(to) && afloat.include?(from)
        ok ||= afloat.include?(to) && grid("on", from)[bit] == 1
        ok ||= afloat.include?(from) && grid("off", from)[bit] == 1
        return ok ? [to, floor, false] : nil
      end
      ladder = @high ? nil : @room[:ladders][[to, dir, floor]]
      return ladder + [false] if ladder
      return nil if ground(from)[bit] == 0 || (!@high && @piles.values.include?(to))
      [to, floor, false]
    ensure
      @floor = was
    end

    # Walks to a tile without any push, over garbage only when told so; true once there.
    def walk(goal, floor = nil, hopping = false)
      queue = [[@at, @floor]]
      seen = { queue[0] => true }
      until queue.empty?
        at, f = queue.shift
        if at == goal && (floor.nil? || floor == f)
          land(at, f)
          return true
        end
        next if switched?(at) && [at, f] != [@at, @floor]
        DIRS.keys.each do |dir|
          to, g, hopped = press(dir, at, f)
          next if to.nil? || (hopped && !hopping) || seen[[to, g]]
          seen[[to, g]] = true
          queue << [to, g]
        end
      end
      false
    end

    def switched?(at); !@room[@high ? :lower : :raise].index(at).nil? && @floor == 0; end

    def land(at, floor)
      moved = at != @at
      @at = at
      @floor = floor
      turn if moved && switched?(at)
    end

    def turn; @high = !@high; end

    # One told step: a press, or a hop, which is the same press until the player jumps.
    def step(dir, until_hop = false)
      4.times do
        to, floor, hopped = press(dir)
        return false if to.nil?
        land(to, floor)
        return true if hopped || !until_hop
      end
      false
    end

    # Pushes the pile at a tile as many times as told, walking round to its side each time.
    def push(tile, dir, times)
      times.times do
        id = @piles.keys.find { |k| @piles[k] == tile }
        dx, dy, bit = DIRS[dir]
        to = [tile[0] + dx, tile[1] + dy]
        return "no pile at #{tile.inspect}" unless id
        return "no way to push #{tile.inspect} #{dir}" unless !@high && walk([tile[0] - dx, tile[1] - dy], 1)
        return "#{tile.inspect} does not go #{dir}" if grid("pile", tile)[bit] == 0 || @piles.values.include?(to)
        @piles[id] = to
        tile = to
      end
      nil
    end
  end

  # What each line tells the player to do: a tile to walk to, a press, a hop, the computer, the switch, or going out by
  # the room's door and in again.
  STEPS = {
    :rbn_jw_raise => [[16, 10], :computer], :rbn_jw_high => [[22, 10], [:hop, :left], [:hop, :left], [16, 10], :computer],
    :rbn_jw_cross => [[14, 10], [:hop, :left], [:hop, :left], [5, 13]], :rbn_jw_lost => [[18, 20], :again],
    :rbn_la_raise => [[15, 5], :computer], :rbn_la_lost => [[10, 26], :again],
    :rbn_la_high => [[7, 7], [:hop, :right], [:hop, :right], [15, 5], :computer],
    :rbn_la_cross => [[15, 7], [:press, :down], [15, 12], [:press, :right], [:press, :down], [:hop, :down],
                      [:press, :down], [:press, :left]],
    :rbn_la_cross_west => [[10, 17], [:press, :left], [12, 14], [:hop, :right], [:hop, :right]],
    :rbn_la_switch => [[21, 13], :switch], :rbn_la_lower => [[:back, 15, 5], :computer], :rbn_la_key => [[23, 19]],
    :rbn_la_back => [[10, 26]],
    :rbn_be_cross => [[13, 23], [:hop, :right], [:hop, :up], [:hop, :up], [17, 15]], :rbn_be_raise => [[14, 12]],
    :rbn_be_lower => [[10, 21]], :rbn_be_lost => [[12, 26], :again], :rbn_be_out => [[4, 27]],
    :rbn_be_lost_north => [[16, 17], [15, 18], [:hop, :down], [:hop, :down], [:hop, :left], [12, 26], :again],
    :rbn_be_west => [[14, 11], [:press, :left], [:hop, :left], [10, 14], [:hop, :left], [:hop, :left], [4, 27]]
  }

  def setup
    super
    Harness.load_puzzles("reborn")
    PokeAccess::Config.puzzle_assist = true
  end

  # Does what the live line says; what went wrong, or nil.
  def obey(room)
    room.show
    line = PokeAccess::RebornWTC.hint
    if line.is_a?(String)
      x, y, n = line.scan(/\d+/).first(3).map { |d| d.to_i }
      words = PokeAccess::RebornGarbage::DIRS
      dir = words.keys.find { |k| line =~ /#{x}, #{y} #{PokeAccess::Routes::Text.toward(words[k])}/ }
      wrong = room.push([x, y], dir, n)
      return wrong && "#{line} (#{wrong})"
    end
    return "no steps for #{line.inspect}" unless STEPS[line]
    follow(room, line)
  end

  # Does a line's steps, but for those already behind where the player stands.
  def follow(room, line)
    steps = STEPS[line]
    skip = steps.index { |s| s == :computer }
    steps = steps[skip - 1..-1] if skip && room.walk(steps[skip - 1])
    steps.each do |s|
      done = case s
             when :computer then room.turn || true
             when :switch then $game_switches[556] = true && (room.open || true)
             when :again then room.reset || true
             else take(room, s)
             end
      return "#{line} at #{room.at.inspect}: #{s.inspect}" unless done
    end
    nil
  end

  def take(room, s)
    case s[0]
    when :press then room.step(s[1])
    when :hop then room.step(s[1], true)
    when :back then room.walk(s[1, 2], nil, true)
    else room.walk(s)
    end
  end

  # Obeys line after line until the player stands on the goal's tile.
  def arrives(room, goal, lines = 60)
    lines.times do
      return nil if room.at == goal
      wrong = obey(room)
      return wrong if wrong
    end
    "still at #{room.at.inspect}"
  end

  test "North Obsidia's west door is reached by the hint alone, from either water and with a pile wrongly pushed" do
    $game_variables[276] = 19
    [false, true].each { |high| assert_nil arrives(Room.new(:nobs, high, [18, 20]), [5, 13]) }
    [[[19, 14], [20, 14], [18, 15]], [[12, 14], [20, 12], [18, 15]], [[12, 14], [10, 15], [18, 15]],
     [[17, 16], [20, 12], [18, 15]], [[12, 11], [11, 13], [12, 16]]].each do |east, west, at|
      room = Room.new(:nobs, false, at, 1)
      room.put(16, east)
      room.put(17, west)
      assert_nil arrives(room, [5, 13]), "piles at #{east.inspect} and #{west.inspect}"
    end
    shut = Room.new(:nobs, false, [18, 12], 1)
    shut.put(16, [20, 12])
    shut.put(17, [20, 11])
    shut.show
    assert_equal :rbn_jw_shut, PokeAccess::RebornWTC.hint
  end

  test "Lapis's key is reached by the hint alone through its shutter, and the way back with it" do
    $game_variables[276] = 21
    starts = [[false, {}], [true, {}], [false, { 16 => [17, 12] }], [false, { 18 => [16, 18], 19 => [16, 19] }]]
    starts.each do |high, piles|
      $game_switches[556] = false
      $game_switches[565] = false
      room = Room.new(:lapis, high, [10, 26])
      piles.each { |id, tile| room.put(id, tile) }
      assert_nil arrives(room, [23, 19]), "from #{high ? "high" : "low"} water, #{piles.inspect}"
      $game_switches[565] = true
      assert_nil arrives(room, [10, 26])
    end
  end

  test "with Lapis's shutter closed its key cannot be walked to, whatever the water" do
    refute Room.new(:lapis, false, [10, 26]).walk([23, 19])
    refute Room.new(:lapis, true, [10, 26]).walk([23, 19], nil, true)
  end

  test "Beryl's west door is reached by the hint alone from the story's start and after a push too many" do
    $game_variables[276] = 22
    assert_nil arrives(Room.new(:beryl, false, [29, 19]), [4, 27])
    assert_nil arrives(Room.new(:beryl, true, [12, 26]), [4, 27])
    [[[15, 24], [16, 20], [14, 20]], [[16, 24], [14, 20], [13, 20]], [[16, 24], [15, 20], [14, 20]],
     [[15, 24], [14, 20], [15, 20]], [[14, 24], [17, 20], [17, 22]], [[17, 24], [12, 21], [14, 22]]].each do |low, up, at|
      room = Room.new(:beryl, false, at, 1)
      room.put(18, low)
      room.put(19, up)
      assert_nil arrives(room, [4, 27]), "piles at #{low.inspect} and #{up.inspect}, player at #{at.inspect}"
    end
  end

  test "Beryl's piles off their way in the north channel are pushed aside, and its west corridor only asks to go out" do
    $game_variables[276] = 22
    [[[12, 16], [12, 10], [8, 13]], [[9, 16], [10, 10], [9, 13]], [[16, 10], [8, 11], [8, 15]]].each do |one, other, at|
      room = Room.new(:beryl, false, at, 1)
      { 18 => [15, 24], 19 => [15, 20], 16 => one, 17 => other }.each { |id, tile| room.put(id, tile) }
      assert_nil arrives(room, [4, 27]), "piles at #{one.inspect} and #{other.inspect}"
    end
    [false, true].each do |high|
      Room.new(:beryl, high, [4, 26]).show
      assert_equal :rbn_be_out, PokeAccess::RebornWTC.hint
    end
  end

  test "the way to Jasper is told by where the player is and by Peridot's water" do
    told = lambda do |map, x, y, peridot|
      $game_map.map_id = map
      $game_player.x, $game_player.y = x, y
      $game_variables[259] = peridot
      PokeAccess::RebornWTC.hint
    end
    $game_variables[276] = 19
    assert_equal :rbn_jw_peridot, told.call(488, 13, 6, 2)
    assert_equal :rbn_jw_lower, told.call(490, 43, 26, 2)
    assert_equal :rbn_jw_opal, told.call(474, 23, 19, 0)
    assert_equal :rbn_jw_north, told.call(488, 13, 6, 0)
    assert_equal :rbn_jw_back, told.call(470, 18, 20, 2)
    assert_equal :rbn_jw_west, told.call(474, 43, 15, 0)
    assert_equal :rbn_jw_around, told.call(490, 43, 15, 2)
    assert_equal :rbn_jw_door, told.call(474, 6, 24, 0)
    assert_equal :rbb_wtc_h19, told.call(494, 38, 10, 0)
    $game_variables[276] = 21
    assert_equal :rbb_wtc_h21, told.call(475, 11, 10, 0)
    assert_equal :rbb_wtc_h21, told.call(474, 6, 24, 0)
    $game_switches[565] = true
    assert_equal :rbn_jw_west, told.call(474, 21, 4, 0)
    assert_equal :rbn_la_beryl, told.call(475, 38, 10, 0)
    assert_equal :rbn_la_control, told.call(476, 12, 26, 0)
  end
end
