# The Grassy and Aquatic Bonding Dreams (games/keishou/puzzles/bonding_dreams.rb, water_escort.rb) done as their hints say:
# over the grass dream's own rooms, a player who walks to the first pad or plate named and presses the way named, from the
# start and from any room a wrong key throws to; and the escorted orb, moved by the game's own dice, led from where the hint
# says to wait. Gamedata pass.
class KeishouDreamsGdTest < PokeAccessTest
  # The grass dream from (7, 20): X shut, o open.
  ROWS = %w[
    XXXXXXXXXXXXXXXXXXXXoooXXXXXXXXXXX
    XXXXXXXXXXXXXXXXXXXXoooXXXXXXXXXXX
    XXXooooooXXXXooXXXXXooooXXXXoooooX
    XXXooooooXXXXoooXXXXooooXXXXoooooX
    XXXooooooXXXXoooXXXXoooXXXXooooooo
    XXXXXXXooXXXXoooXXXXoooXXXXooooXXo
    XXXXXXXoXXXXoooooXXXXXXXXXXooooXXX
    XXXXooXXXXXXoooXXXXXXXXXXXXoXXXXXX
    XXXXooXXXXXXoooXXooXXXXXXoXXXXXXXX
    XXXoooooXXXXooXXXXooXXXXXoXXXXXXXX
    XXXooooXXXXooooXXXooXXXXooooXXXXXX
    XXXooooXXXXoooooooooXXXXoooooooXXX
    XXXooooXXXXoooooooooXXXXoooooooXXX
    XXXooooXXXXoooooooooXXXXooXXXooXXX
    XXXXoooXXXXooXXoooooXXXXooXXXXXXXX
    XXXXXXXXXXXXXXXXXoooXXXXooXXXXXXXX
    XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
    XXXXXXXXXXXooXXXXXXXXXXXXXXooXXXXX
    XXXXXXXoXXXXoooXXXXXXXXXXXooooXXXX
    XXXoooooXXXXooooXXXXXXXXXoooooXXXX
    ooooooooXXXXoooooooooXXXXooooooXXX
    XXXoooooXXXXoooooooooXXXXoooooooXX
    XXXXXXXXXXXXXooooooooooXXXXoooooXX
    XXXXXXXXXXXXXXXXXXXXXooXXXXXXXXXXX
    XXXXXXXXXXXoXXXXXXXXXXXXXXXXXXXXXX
    XXXXXXXXXXXooXXXXXXXXXXXXXXXXXXXXX
    XXXXXXooooXoXXXXXXXXXXXXXXXXXXXXXX
    XXXXXoooooXoXXXXXXoooXXXXXXooooXXX
    XXXXooooooooXXXXXXoooooXXXXoooooXX
    XXXXoooooooooXXooooooooXXXXooooooX
    XXXXXooooooooXXXoooooooXXXXooXXXXX
    XXXXXXXooooooXXXXooooXXXXXXXXXXXXX
    XXXXXXXooooXXXXXXXXXoXXXXXXXXXXXXX
    XXXXXXXXoXXXXXXXXXXXXXXXXXXXoXXXXX
    XXXXXXXXXXXXXXXXXXXXXXXXXXXXoooooX
    XXXXXXXXXXXXXXXXXXXXXooXXooooooooX
    XXXXXXXXXXXooXXXXooXXooXXXXXoooooX
    XXXXXXXXXooooXXXXoooooooXXXXoooooo
    XXXXXXXooooooXXXXoooooooXXXXXXoooX
    XXXXXXXoooooooXXXXoXXoooXXXXXXoooX
    XXXXXXXXXXXoooXXXXXXXXXXXXXXXXXXXX
    XXXXXXXXXXXooooXXXXXXXXXXXXXXXXXXX
  ].freeze
  ORIGIN = [7, 20].freeze
  PADS = [[13, 40], [26, 41], [12, 33], [19, 32], [25, 34], [28, 49], [14, 23], [21, 24], [18, 50], [19, 57], [38, 55],
          [35, 48], [36, 32], [34, 25]].freeze
  PLATES = { [11, 23] => 23, [38, 23] => 24, [16, 58] => 25, [38, 58] => 26 }.freeze
  GATE = [[27, 21], [28, 21], [29, 21]].freeze
  WAYS = { :dir_down => 2, :dir_left => 4, :dir_right => 6, :dir_up => 8 }.freeze
  POOL_ENDS = { [22, 42] => [23, 46], [33, 26] => [28, 35] }.freeze

  def setup
    super
    @was = $game_self_switches
  end

  def teardown
    $game_self_switches = @was
    super
  end

  test "the grass dream's hint presses the four plates and gets to the way it opens" do
    dream(105)
    stand([8, 40])
    assert_includes info_key, t(:ks_o_grass_start)
    assert_includes info_key, t(:ks_o_grass_time)
    $game_switches[107] = true
    stand([10, 40])
    refute_includes info_key, t(:ks_o_grass_start)
    follow
  end

  test "it goes on from the room any key of any pad throws to, and says how those that lead to no plate are left" do
    PADS.product(WAYS.values).each do |pad, dir|
      to = thrown(pad, dir)
      next if tile(to) == "X"
      dream(105)
      $game_switches[107] = true
      $game_self_switches[[105, 2, "B"]] = true
      stand(to)
      refute_includes info_key, t(:ks_o_grass_time)
      back?(to) ? follow : assert_includes(info_key, t(:ks_o_grass_shut))
    end
  end

  test "with the way open, a room without pads tells of its exit, and nothing is said past the last room" do
    dream(105)
    $game_self_switches[[105, 3, "A"]] = true
    stand([26, 57])
    assert_includes info_key, t(:ks_o_grass_out)
    stand([28, 14])
    refute PokeAccess::Puzzles.active?
  end

  test "the orb led from where the hint says to wait goes through its three pools" do
    (1..4).each do |seed|
      dream(106)
      orb = World.touch(:id => 30, :x => 21, :y => 50, :sprite => "Object bubble")
      assert escorted?(orb, Random.new(seed)), "seed #{seed}: the orb never got past #{[orb.x, orb.y].inspect}"
    end
  end

  private

  # Does the first thing the info key asks, over and over, until the player walks past the gate.
  def follow
    40.times do
      said = info_key
      pads = PADS.product(WAYS.to_a).map do |(x, y), (way, dir)|
        [said.index(t(:ks_o_grass_pad, :x => x, :y => y, :dir => t(way))), [x, y], dir]
      end
      plates = PLATES.keys.map { |x, y| [said.index(t(:ks_o_grass_plate, :x => x, :y => y)), [x, y], nil] }
      at, spot, dir = pads.concat(plates).reject { |found| found[0].nil? }.min { |a, b| a[0] <=> b[0] }
      break unless at
      walk(spot)
      dir ? stand(thrown(spot, dir)) : press(spot)
    end
    assert_includes info_key, t(:ks_o_grass_end), "at #{me.inspect}"
    walk([28, 20])
  end

  def press(plate)
    $game_self_switches[[105, PLATES[plate], "A"]] = true
    $game_self_switches[[105, 3, "A"]] = PLATES.values.all? { |id| $game_self_switches[[105, id, "A"]] }
    World.next_frame
  end

  # Whether some keys of the pads lead from a tile to the first room, and so to every plate.
  def back?(from)
    seen = { from => true }
    todo = [from]
    until todo.empty?
      stand(todo.shift)
      return true if me[0] < 15 && me[1].between?(38, 41)
      near = floor
      PADS.select { |pad| near[pad] }.product(WAYS.values).each do |pad, dir|
        to = thrown(pad, dir)
        next if seen[to] || tile(to) == "X"
        seen[to] = true
        todo.push(to)
      end
    end
    false
  ensure
    stand(from)
  end

  # Walks to a tile over the dream's floor, off every pad but the one it goes to.
  def walk(to)
    assert floor(to)[to], "no way to #{to.inspect} from #{me.inspect}"
    stand(to)
  end

  # Every tile walked to from the player's, with to the pads that stop them but do not lead on.
  def floor(to = nil)
    seen = { me => true }
    todo = [me]
    until todo.empty?
      x, y = todo.shift
      PokeAccess::DIR_DELTA.values.each do |dx, dy|
        n = [x + dx, y + dy]
        next if seen[n] || tile(n) == "X" || (GATE.include?(n) && !$game_self_switches[[105, 3, "A"]])
        next if to && PADS.include?(n) && n != to
        seen[n] = true
        todo.push(n) unless PADS.include?(n)
      end
    end
    seen
  end

  def thrown(pad, dir)
    dx, dy = PokeAccess::DIR_DELTA[dir]
    [pad[0] + dx * 6, pad[1] + dy * 6]
  end

  def tile(at)
    x = at[0] - ORIGIN[0]; y = at[1] - ORIGIN[1]
    on = x >= 0 && y >= 0 && y < ROWS.length && x < ROWS[y].length
    on ? ROWS[y][x, 1] : "X"
  end

  # Moves the orb as the game does, four times in six toward the player, until the last pool's end or too many moves.
  def escorted?(orb, dice)
    dir = 2
    6000.times do
      wait_at = info_key[pattern(t(:ks_o_water_wait, :x => 987, :y => 965))]
      stand([$~[1].to_i, $~[2].to_i]) if wait_at
      roll = dice.rand(6)
      ways = roll < 4 ? toward(orb, dice) : [roll == 4 ? [2, 4, 6, 8][dice.rand(4)] : dir]
      dir = ways.find { |d| pool?(ahead(orb, d)) } || ways.last
      orb.x, orb.y = ahead(orb, dir) if pool?(ahead(orb, dir))
      return true if [orb.x, orb.y] == [10, 26]
      orb.x, orb.y = POOL_ENDS[[orb.x, orb.y]] || [orb.x, orb.y]
      World.next_frame
    end
    false
  end

  # The orb's two tries to near the player, the longer way first.
  def toward(orb, dice)
    dx = $game_player.x - orb.x; dy = $game_player.y - orb.y
    across = dx < 0 ? 4 : 6
    along = dy < 0 ? 8 : 2
    first = dx.abs == dy.abs ? dice.rand(2) == 0 : dx.abs > dy.abs
    ways = first ? [across, along] : [along, across]
    ways.reject { |d| d == (dx == 0 ? across : dy == 0 ? along : nil) }
  end

  def ahead(orb, dir)
    dx, dy = PokeAccess::DIR_DELTA[dir]
    [orb.x + dx, orb.y + dy]
  end

  # Whether a tile is of one of the pools the orb floats on.
  def pool?(at)
    PokeAccess::KeishouWaterEscort::POOLS.any? do |(x0, y0), _places, rows|
      x = at[0] - x0; y = at[1] - y0
      x >= 0 && y >= 0 && rows[y] && x < rows[y].length && rows[y][x, 1] != "."
    end
  end

  def pattern(line); Regexp.new(Regexp.escape(line).gsub(/9\d\d/, "(\\d+)")); end

  def me; [$game_player.x, $game_player.y]; end

  def stand(at)
    $game_player.x, $game_player.y = at
    World.next_frame
  end

  # A dream as the player enters it, with the assist on.
  def dream(map)
    declare
    World.clear_events
    $game_self_switches = {}
    $game_switches[107] = false
    $game_map.map_id = map
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  class << self
    attr_accessor :declared
  end

  # Declares the dreams' puzzles, loading the profile's files once per process.
  def declare
    self.class.declared ||= begin
      Harness.load_puzzles("keishou")
      all = mechanics.instance_variable_get(:@defs)
      [105, 106].map { |map| [map, all[map]] }
    end
    self.class.declared.each { |map, list| mechanics.instance_variable_get(:@defs)[map] = list }
  end

  def info_key; PokeAccess::Info.map_text.to_s; end

  def t(*args); PokeAccess::I18n.t(*args); end

  def mechanics; PokeAccess::World::Mechanics; end
end
