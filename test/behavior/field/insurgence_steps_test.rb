require File.join(Harness::ROOT, "test", "support", "insurgence_room")

# Insurgence's rooms whose answer is a chain of steps (games/insurgence/puzzles/steps.rb and the rooms that use it): the
# hint's own words, in the six languages, are taken as a player would and done over the game's tiles
# (test/fixtures/insurgence_rooms.txt), with the boulders and the statues where they stand, up to the goal.
class InsurgenceStepsTest < PokeAccessTest
  Room = InsurgenceRoom

  LANGUAGES = %w[es en fr de pl pt]
  SWITCHES = [148, 149, 378, 379, 380, 381, 479, 529, 567, 611, 623, 624]
  # Pushes onto a tile closed to a walk (an event's, a hole) or further than the next one, as the boulder's page has them.
  FAR = { [280, [14, 14], 8] => [14, 13], [281, [42, 10], 2] => [42, 13], [281, [40, 24], 6] => [42, 24],
          [454, [38, 31], 6] => [39, 31] }

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "the plans of a single boulder take it where its room needs it" do
    single(280, 1, [12, 16], [14, 13])
    single(454, 65, [17, 26], [39, 31])
    single(360, 2, [24, 62], [29, 42]) { $game_self_switches[[360, 2, "A"]] = true }
    single(281, 1, [42, 9], [42, 24]) { $game_switches[149] = true }
  end

  test "a chain of swaps brings the statue to its tile, and a statue left elsewhere is told with the way to start again" do
    [[508, 1, [18, 42], [33, 17], :ins_u1_mantle_statue_again],
     [751, 17, [17, 40], [25, 34], :ins_push_reload]].each do |map, id, at, goal, again|
      LANGUAGES.each do |code|
        enter(map, at, code)
        $game_switches[624] = true
        from = tile_of(id)
        obey(info_key)
        assert_equal goal, tile_of(id), "#{map} #{code}"
        move(id, [from[0] - 1, from[1]])
        assert_includes info_key, "#{t(:ins_swap_lost)}. #{t(again)}"
      end
    end
  end

  test "the next step's own tile is listed with the assist, for its route" do
    enter(454, [17, 26], "en")
    assert_includes spots, [20, 15, t(:ins_push_spot)]
    PokeAccess::Config.puzzle_assist = false
    refute_includes spots, [20, 15, t(:ins_push_spot)]
    enter(508, [18, 42], "en")
    assert_equal [[36, 24, t(:ins_swap_spot)]], spots
  end

  test "Broadcast Tower: the rock, the statue and the two times in their order" do
    enter(662, [33, 89], "en")
    place({}, 26 => [50, 65])
    assert_equal t(:ins_o2_bt_present), info_key
    enter(663, [60, 79], "en")
    place({}, 26 => [50, 65])
    assert_equal t(:ins_o2_bt_past), info_key
    $game_switches[567] = true
    assert_equal [[52, 69]], said_swaps(info_key)
    move(26, [52, 69])
    assert_equal t(:ins_o2_bt_back), info_key
    enter(662, [60, 79], "en")
    $game_switches[567] = true
    place({}, 26 => [52, 69])
    assert_equal [[52, 74]], said_swaps(info_key)
    move(26, [52, 74])
    assert_equal t(:ins_o2_bt_latios), info_key
  end

  test "Safari Zone: each time says its own next step, and the boulder off its way how to bring it back" do
    enter(360, [24, 62], "en")
    assert_equal t(:ins_safari_hint), info_key
    $game_self_switches[[360, 2, "A"]] = true
    move(2, [25, 63])
    assert_equal "#{t(:ins_push_lost)}. #{t(:ins_safari_again)}", info_key
    $game_switches[379] = true
    assert_equal t(:ins_safari_placed), info_key
    enter(361, [21, 51], "en")
    assert_equal t(:ins_safari_early), info_key
    $game_switches[379] = true
    assert_equal t(:ins_safari_past), info_key
    $game_self_switches[[361, 5, "A"]] = true
    assert_equal t(:ins_safari_push), info_key
    $game_switches[380] = true
    assert_equal t(:ins_safari_back), info_key
    enter(360, [21, 51], "en")
    $game_switches[380] = true
    assert_equal t(:ins_safari_jump), info_key
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end
  def mechanics; PokeAccess::World::Mechanics; end
  def info_key; PokeAccess::Info.map_text; end

  # Onto a map at a tile, with nothing on it and the assist on, in a language.
  def enter(map, at, code)
    self.class.declared ||= begin
      Harness.load_puzzles("insurgence")
      all = mechanics.instance_variable_get(:@defs)
      [280, 281, 360, 361, 454, 508, 662, 663, 751].map { |m| [m, all[m]] }
    end
    self.class.declared.each { |m, d| mechanics.instance_variable_get(:@defs)[m] = d }
    PokeAccess::Config.language = code
    PokeAccess::Config.puzzle_assist = true
    SWITCHES.each { |i| $game_switches[i] = false }
    $game_self_switches = {}
    $game_map.map_id = map
    @room = Room.all.key?(map) ? Room.new(map) : nil
    had = @room ? @room.things : {}
    place(had[:boulders] || {}, had[:statue] || {})
    stand(at)
    PokeAccess::Caches.reset_all
    mechanics.forget
    PokeAccess::Puzzles::Auto.forget
  end

  def place(boulders, statues = {})
    World.clear_events
    @boulders = boulders.keys
    @statues = statues.keys
    { "boulder" => boulders, "HeartSwap_S" => statues }.each do |name, list|
      list.each { |id, (x, y)| World.event(:id => id, :x => x, :y => y, :name => name, :sprite => "object") }
    end
    World.next_frame
  end

  def stand(at); $game_player.x, $game_player.y = at; end
  def here; [$game_player.x, $game_player.y]; end
  def tile_of(id); (ev = $game_map.events[id]) && [ev.x, ev.y]; end

  def move(id, to)
    $game_map.events[id].x, $game_map.events[id].y = to
    World.next_frame
  end

  def shut
    closed = {}
    @boulders.each { |id| closed[tile_of(id)] = true }
    @statues.each { |id| closed[tile_of(id)] = true }
    closed
  end

  def reached; @room.reach(here, shut); end

  # Pushes the boulder on a tile once, walked to from where the player stands; the tile it goes to.
  def push(from, d)
    id = @boulders.find { |i| tile_of(i) == from }
    assert id, "a boulder at #{from.inspect}"
    dx, dy = Room::STEP[d]
    side = [from[0] - dx, from[1] - dy]
    assert reached[side], "#{side.inspect} is reached to push #{from.inspect}"
    to = FAR[[$game_map.map_id, from, d]] || @room.step(from[0], from[1], d)
    assert to && !shut[to], "the boulder at #{from.inspect} moves to #{to.inspect}"
    stand(side)
    move(id, to)
    to
  end

  # Does what a hint says, in its order.
  def obey(text)
    said(:ins_push_plan, text).each do |part|
      said = match(:ins_push_rock, part)
      at = [said[:x].to_i, said[:y].to_i]
      ways(said[:way]).each do |n, d|
        while n > 0
          was = at
          at = push(at, d)
          n -= (at[0] - was[0]).abs + (at[1] - was[1]).abs
        end
      end
    end
    said_swaps(text).each { |tile| swap(tile) }
  end

  # Heart Swap from a tile: the player and the statue, within seven tiles each way, trade places.
  def swap(tile)
    assert reached[tile], "#{tile.inspect} is reached to swap"
    id = @statues[0]
    was = tile_of(id)
    assert [(was[0] - tile[0]).abs, (was[1] - tile[1]).abs].max < 8, "the statue at #{was.inspect} is near #{tile.inspect}"
    stand(was)
    move(id, tile)
  end

  # The parts of a listing the hint has, by its template in the language: [] without it.
  def said(key, text)
    before, after = t(key, :list => "\0").split("\0", -1)
    return [] unless text.to_s.include?(before)
    text.split(before, 2)[1].split(". ")[0].chomp(after).split("; ")
  end

  def said_swaps(text)
    said(:ins_swap_plan, text).map { |part| match(:ins_swap_tile, part) }.map { |m| [m[:x].to_i, m[:y].to_i] }
  end

  def match(key, part)
    names = PokeAccess::I18n.table(PokeAccess::I18n.lang)[key.to_s].scan(/%\{(\w+)\}/).flatten
    filled = t(key, names.map { |n| [n.to_sym, "<#{n}>"] }.to_h)
    found = Regexp.new("\\A" + Regexp.escape(filled).gsub(/<(\w+)>/) { "(?<#{$1}>.+?)" } + "\\z").match(part)
    found && names.map { |n| [n.to_sym, found[n]] }.to_h
  end

  # A way in words as [[tiles, facing], ...].
  def ways(text)
    facing = { t(:dir_down) => 2, t(:dir_left) => 4, t(:dir_right) => 6, t(:dir_up) => 8 }
    text.split(", ").map { |leg| leg.split(" ", 2) }.map { |n, d| [n.to_i, facing.fetch(d)] }
  end

  # One boulder's plan, in each language: from its first tile, the hint done to the letter leaves it on its goal; the
  # block sets what the room asks for first.
  def single(map, id, at, goal)
    LANGUAGES.each do |code|
      enter(map, at, code)
      yield if block_given?
      obey(info_key)
      assert_equal goal, tile_of(id), "#{map} #{code}"
    end
  end

  def spots
    PokeAccess::Puzzles.category_targets.select { |tg| tg.is_a?(PokeAccess::Locator::SurfaceTarget) }.map { |tg| [tg.x, tg.y, tg.name] }
  end
end
