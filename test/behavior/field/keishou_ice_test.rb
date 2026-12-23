# Yukino's first and final challenges (games/keishou/puzzles/temple_challenges.rb) played over the map's own ice by its hint: the guide
# to the tile it says, slid press by press, then its pushes, until the switch, from the way in, from where a mistake leaves
# the player and after a restart. On the gen-6 pass, whose map stub takes a grid.
class KeishouIceTest < PokeAccessTest
  MAP = 275
  ICE = 12
  # The tiles from (24, 34): X shut, i ice, o floor.
  ROWS = %w[
    XXXXXXXXXXXXoooXXXXXXXXXXXXX
    XXXXiiiiiiiXiiiiiXiiiiiXXXXX
    XXXiiiiXiiiiiiiiiiiiiiiiXXXX
    XXXiiiiiiiiiiiXiiiiiiiiiXXXX
    XXiiiiiiiiXiXiiiiiXiiiiiiXXX
    XiioooiiiiiiiiiiiiiiioooiiiX
    XiiooiiiiiiiiiiiiiiiiiooiiiX
    XiiooiiiiiiiiiiiiiiiioooiiiX
    XiioooiiiiiiiiiiiiiiioooiiiX
    XiiiiiiiiiiiiiiiiiiiiiiiiiiX
    XiiiiiiiiiiiiXiiiiiiiiiiiiiX
    XiiiiiiiiiiiiiiiiiiiiiiiiiiX
    XiiiiiiiiiiiiiiiiiiiiooooiiX
    XiiiiiiiiiiiiiiiiiiiiioooiiX
    XiiiiiiiiiiiiiiiiiXiiiiooiiX
    XiiiiiiiXiiiiiiiiiiiiioooiiX
    XiiiiiiiiiiiiiiiiiiiiiiiiiiX
    XiiiioiiiiooiioiiiiiioiiiiiX
    XiiiooioooooiioooiioooiiiiiX
    XiiiooiiooooiioooiioooiiiiiX
    XiiiiiiiooooiioooiioooiiiXiX
    XiiXiiiiiiiiiiiiiiiiiiiXiiiX
    XiiiiiiiiiiiioiiiiiiiiiiiiiX
    XiiiiiiiiiiiiiiiiiiiiiiiiiiX
  ].freeze
  ORIGIN = [24, 34].freeze
  # The first course from (13, 18), and its plates.
  FIRST = %w[
    iiiiiiiiiiiiXiiiX
    iiiiiXiiXiiiiiXiX
    iioiiiiiiXiiioiiX
    iiiXiiiiiiiiiiiiX
    iiiiiiiiiXiiiXiiX
    XiiXiiiiiiiiiiiXX
    iiiiiiiXiiiiiiiio
    iiXiiiiXXiiiiiiio
    iiiiiiiXXiiiiiiio
    iiiiiiiiiXiiiiiiX
    iiiiiiiiiiiiiiiiX
    iXiiiiiiiiiiiiXiX
    iioiXiiiiiiiioiiX
    iiiiiiXiiiiiiiiiX
    iiiiiiiiiiiXiiiiX
  ].freeze
  FIRST_ORIGIN = [13, 18].freeze
  PLATES = [[15, 20], [26, 20], [15, 30], [26, 30]].freeze
  ROCKS = { 36 => [28, 40], 37 => [46, 40], 38 => [33, 52], 39 => [34, 53], 40 => [39, 53], 41 => [47, 48] }.freeze
  STONES = { 34 => [37, 39], 35 => [37, 49] }.freeze
  ARROWS = { [31, 52] => 4, [29, 51] => 8, [29, 42] => 6, [29, 39] => 6, [45, 39] => 4, [45, 41] => 4, [45, 42] => 4,
             [45, 46] => 4, [46, 47] => 4, [46, 49] => 4, [34, 51] => 8, [35, 51] => 8, [38, 51] => 8, [45, 51] => 8,
             [40, 53] => 6, [43, 53] => 6 }.freeze
  SWITCH = [37, 56].freeze
  STEPS = { 2 => 1, 4 => 2, 6 => 3, 8 => 4 }.freeze

  def setup
    super
    @was = $game_self_switches
  end

  def teardown
    $game_self_switches = @was
    super
  end

  test "the hint gets to the switch from every tile of the way in" do
    [36, 37, 38].each { |x| assert_equal SWITCH, follow([x, 34]) }
  end

  test "it gets there from where the wrong presses leave the player, a deflector slid back from among them" do
    [[25, 42], [28, 41], [50, 57], [25, 57], [47, 41]].each { |at| assert_equal SWITCH, follow(at) }
  end

  test "with a boulder in the lane it says to restart at the top, and the guide gets there" do
    play([39, 52], 40 => [38, 53])
    assert_includes info_key, t(:ks_o_ice_final_off)
    ride([37, 34])
    assert_equal SWITCH, follow([37, 34])
  end

  test "it goes on from a boulder pushed part of its way" do
    play([39, 54], 40 => [39, 55])
    assert_includes info_key, t(:ks_push_leg, :x => 39, :y => 54, :n => 2, :dir => t(:dir_down))
    assert_equal SWITCH, obey
  end

  test "the keys of the first course press its four plates" do
    play([29, 24], {}, FIRST, FIRST_ORIGIN)
    $game_self_switches = {}
    words = { t(:dir_down) => 2, t(:dir_left) => 4, t(:dir_right) => 6, t(:dir_up) => 8 }
    line = t(:ks_o_ice_first_hint, :keys => "KEYS")
    said = info_key[/#{Regexp.escape(line).sub("KEYS", "(.+?)")}/, 1]
    pressed = said.split(", ").map do |word|
      press(words[word])
      me
    end
    assert_equal PLATES.sort, (pressed & PLATES).sort
  end

  private

  def follow(at)
    play(at)
    obey
  end

  # Does what the info key says, the first thing first, and returns where the player ends.
  def obey
    8.times do
      return me if me == SWITCH
      said = info_key
      refute_includes said, t(:ks_o_ice_final_off)
      legs = (1..4).map { |n| [n, 57 - n] }.select { |n, y| said.include?(t(:ks_push_leg, :x => 39, :y => y - 1, :n => n, :dir => t(:dir_down))) }
      if legs.empty?
        assert_includes said, t(:ks_o_ice_final_slide)
        ride([39, 56])
        press(4)
      else
        n, y = legs[0]
        ride([39, y - 1])
        n.times { |k| shove(k) }
      end
    end
    me
  end

  def shove(k)
    rock = $game_map.events[40]
    assert_equal [rock.x, rock.y - 1], me, "push #{k + 1}"
    rock.y += 1
    stand([rock.x, rock.y - 1])
  end

  # Takes the guide's way to a tile, press by press.
  def ride(at)
    6.times do
      return if me == at
      plan = PokeAccess::Routes::Planner.plan(at[0], at[1], true)
      assert_equal :walk, plan.kind, "no way to #{at.inspect} from #{me.inspect}"
      plan.route.each { |d| press(d) }
    end
    assert_equal at, me
  end

  # One key press: the step, the slide over the ice and the deflectors it stops on.
  def press(dir)
    at = open_from(me, dir) or return
    8.times do
      while tile(at) == "i" && (to = open_from(at, dir))
        at = to
      end
      dir = ARROWS[at]
      break unless dir && (to = open_from(at, dir))
      at = to
    end
    stand(at)
  end

  # The tile one step that way, or nil when it is shut.
  def open_from(at, dir)
    dx, dy = PokeAccess::DIR_DELTA[dir]
    to = [at[0] + dx, at[1] + dy]
    solid = (ROCKS.keys + STONES.keys).any? { |id| [$game_map.events[id].x, $game_map.events[id].y] == to }
    tile(to) == "X" || solid ? nil : to
  end

  def tile(at)
    x = at[0] - @origin[0]; y = at[1] - @origin[1]
    on = x >= 0 && y >= 0 && y < @rows.length && x < @rows[y].length
    on ? @rows[y][x, 1] : "X"
  end

  def me; [$game_player.x, $game_player.y]; end

  def stand(at)
    $game_player.x, $game_player.y = at
    World.next_frame
  end

  # The challenge under way, the player and the boulders given on their tiles and the others on their first ones.
  def play(at, moved = {}, rows = ROWS, origin = ORIGIN)
    @rows = rows
    @origin = origin
    declare
    World.clear_events
    $game_map.map_id = MAP
    $game_self_switches = { [MAP, 33, "A"] => true }
    pad = "#" * origin[0]
    $game_map.load_grid(["#"] * origin[1] + rows.map { |row| pad + row.tr("Xio", "#..") })
    rows.each_with_index do |row, y|
      row.split("").each_with_index { |c, x| $game_map.set_terrain(origin[0] + x, origin[1] + y, ICE) if c == "i" }
    end
    ROCKS.merge(moved).each { |id, (x, y)| solid(id, x, y, "StrengthBoulder", "pbPushThisBoulder") }
    STONES.each { |id, (x, y)| solid(id, x, y, "Dirt", nil) }
    ARROWS.each_with_index do |((x, y), dir), i|
      World.touch(:id => 60 + i, :x => x, :y => y, :list => [World.move_player([STEPS[dir], 0])]).through = true
    end
    stand(at)
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  def solid(id, x, y, name, script)
    list = script ? [TestCmd.new(355, [script])] : []
    page = TestPage.new(:trigger => 1, :sprite => "Object boulder", :list => list + [TestCmd.new(0, [])])
    $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page])
    $game_map.events[id].blocking = true
  end

  class << self
    attr_accessor :declared
  end

  # Declares the map's puzzles, loading the profile's files once per process.
  def declare
    self.class.declared ||= begin
      Harness.load_puzzles("keishou")
      mechanics.instance_variable_get(:@defs)[MAP]
    end
    mechanics.instance_variable_get(:@defs)[MAP] = self.class.declared
  end

  def info_key; PokeAccess::Info.map_text; end

  def t(*args); PokeAccess::I18n.t(*args); end

  def mechanics; PokeAccess::World::Mechanics; end
end
