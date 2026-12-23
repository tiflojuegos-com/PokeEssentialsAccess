require File.join(Harness::ROOT, "test", "support", "insurgence_room")
require File.join(Harness::ROOT, "test", "support", "rock_words")

# Insurgence's rooms of rolling boulders whose hint goes by where they stand (games/rocks_common/puzzles/rocks.rb and
# perfection_base.rb): a player who does only what the hint says, taken from its own words, over the game's tiles
# (InsurgenceRoom), from the way in and from boulders pushed at random, and each kind of state told for what it is.
class InsurgenceRocksTest < PokeAccessTest
  include RockWords

  LANGUAGES = %w[es en fr de pl pt]
  STEP = InsurgenceRoom::STEP
  # Each room => [its fixture, the tile the player comes in on, the tiles its goal is met on, those of its way out].
  ROOMS = { 530 => [530, [46, 40], [[37, 39]], [[46, 40]]],
            510 => [510, [47, 27], [[73, 6]], [[47, 27], [47, 28], [47, 29]]],
            515 => [510, [47, 27], [[73, 6]], [[47, 27], [47, 28], [47, 29]]],
            646 => [646, [12, 16], [[12, 22]], [[12, 16], [21, 16]]],
            647 => [647, [11, 22], [[20, 15]], [[11, 22]]],
            648 => [648, [21, 14], [[11, 21]], [[21, 14]]],
            649 => [649, [13, 21], [[16, 12], [17, 12]], [[13, 21]]],
            765 => [765, [26, 47], [[30, 21], [29, 20], [31, 20], [30, 19]], [[25, 51], [26, 51], [27, 51]]],
            641 => [641, [14, 42], [[53, 11]], [[16, 42]]] }
  # The rocks of No Man's Land already broken in some of the states below.
  BROKEN = [47, 38]
  # A colour of the Perfection Base => [its tiles, how many it needs, its pillars].
  BASE = { 551 => [[[35, 23], [35, 18], [42, 23]], 2, [[38, 21], [38, 20]]],
           552 => [[[45, 13]], 1, [[49, 12], [49, 11]]],
           553 => [[[31, 6], [32, 14], [42, 11]], 3, [[45, 10], [45, 11]]],
           554 => [[[36, 50], [34, 51]], 2, [[39, 40], [39, 45], [39, 44], [39, 39]]] }
  STEPS = [:ins_rocks_break, :ins_rocks_push_out, :ins_rocks_push, :ins_swap_out, :ins_swap_next]
  ENDS = { 530 => [:ins_nml_nugget, :ins_nml_again], 510 => [:ins_u1_mantle_rocks_open, :ins_u1_mantle_rocks_again],
           515 => [:ins_u1_mantle_rocks_open, :ins_u1_mantle_rocks_again],
           646 => [:ins_o2_tower_open, :ins_o2_tower_again], 647 => [:ins_o2_tower_open, :ins_o2_tower_again],
           648 => [:ins_o2_tower_open, :ins_o2_tower_again], 649 => [:ins_o2_tower_open, :ins_o2_tower_again],
           765 => [:ins_u2_slither_open, :ins_u2_slither_again], 641 => [:ins_o1_pb_done, :ins_o1_pb_again] }

  class << self
    attr_accessor :declared
  end

  def setup
    super
    escape_to([])
    @was = $game_self_switches
  end

  def escape_to(point); $PokemonGlobal.define_singleton_method(:escapePoint) { point }; end

  def teardown
    $PokemonGlobal.singleton_class.send(:remove_method, :escapePoint)
    $game_self_switches = @was
    super
  end

  ROOMS.each_key do |map|
    test "map #{map}: from the way in, the hint alone leads to the goal, in every language" do
      LANGUAGES.each do |code|
        enter(map, code)
        assert_equal :goal, follow, "#{map} #{code}"
      end
    end

    test "map #{map}: from boulders pushed at random the hint leads to the goal or, with none found, out of the room" do
      rng = Random.new(map)
      (map == 641 ? 3 : 8).times do
        enter(map, "en")
        done = scramble(rng, 4 + rng.rand(20))
        assert_includes [:goal, :out, :shut], follow, "#{map} after #{done.inspect}"
      end
    end
  end

  test "with no way to the goal the hint says so and how to start again, the way out open for real" do
    [[530, [46, 40], [107, 112], [[50, 38], [53, 40]], []],
     [647, [13, 23], [7, 19, 23, 20], [[11, 23], [12, 20], [15, 21], [18, 22]], []],
     [648, [22, 15], [28, 27, 22], [[20, 20], [14, 16], [11, 16]], []],
     [510, [67, 29], [35, 3, 25, 26, 29], [[67, 31], [71, 24], [69, 19], [71, 19], [73, 20]], []]].each do |state|
      LANGUAGES.each do |code|
        stand_so(code, *state)
        assert_equal "#{t(:ins_rocks_away)}. #{label(ENDS[state[0]][1])}", info_key.split(caution)[0].chomp(". ")
        assert_equal :out, follow
      end
    end
  end

  test "with the way out shut too the hint gives, one at a time, the pushes that open it" do
    [[530, [51, 40], [107, 106, 109, 112], [[47, 38], [50, 40], [52, 38], [54, 40]], [BROKEN]],
     [510, [73, 15], [35, 3, 25, 26, 29, 28, 33, 31, 15, 9],
      [[66, 23], [67, 23], [69, 19], [70, 20], [68, 17], [71, 19], [73, 20], [73, 19], [71, 14], [73, 14]], []]].each do |state|
      LANGUAGES.each do |code|
        stand_so(code, *state)
        refute reached_any?(ROOMS[state[0]][3]), "the way out is shut"
        assert_includes info_key, t(:ins_rocks_away)
        assert_equal :ins_rocks_push_out, step_of(info_key)[0]
        assert_equal :out, follow
      end
    end
  end

  test "with neither in reach the hint says that only an earlier save helps, and what else the game lets out by" do
    state = [647, [20, 18], [7, 18, 20, 26, 27, 29, 4],
             [[12, 20], [15, 21], [18, 23], [18, 21], [19, 17], [21, 18], [20, 16]], []]
    LANGUAGES.each do |code|
      stand_so(code, *state)
      assert_equal "#{t(:ins_rocks_shut)}. #{t(:ins_rocks_save)}", info_key
    end
    assert_nil closure_way, "no push leads to the stairs up nor down"
    escape_to([645, 1, 1, 2])
    assert_equal "#{t(:ins_rocks_shut)}. #{t(:ins_rocks_dig)}", info_key
    assert_equal [], spots
  end

  test "a push that would shut the room is told before it is made, and no other" do
    [[530, [51, 40], [106, 109, 112], [[50, 40], [50, 38], [54, 40]], [BROKEN], [[[50, 40], 4]]],
     [647, [19, 19], [7, 23, 20, 27], [[10, 20], [15, 21], [18, 23], [19, 17]], [], [[[21, 19], 8]]]].each do |state|
      LANGUAGES.each do |code|
        stand_so(code, *state[0, 5])
        assert_equal state[5], warned(info_key), "#{state[0]} #{code}"
      end
      start = snapshot
      pushes.each do |at, d|
        restore(start)
        push(at, d)
        shut = step_of(info_key)[0] == :shut
        assert_equal state[5].include?([at, d]), shut, "#{state[0]}: #{at.inspect} toward #{d}"
      end
    end
  end

  test "the way lost and the push to fear are said by themselves as they come, and the next step only on the key" do
    stand_so("en", 530, [51, 40], [106, 109, 112], [[50, 40], [50, 38], [54, 40]], [BROKEN])
    frames
    assert_equal 1, said.count { |said| said.include?(caution) }
    SpeakCapture.clear
    frames
    assert_equal [], said
    push([50, 40], 4)
    frames
    assert_equal ["#{t(:ins_rocks_shut)}. #{t(:ins_rocks_save)}"], said
  end

  test "No Man's Land has nothing to say below the ledge, nor once the nugget is taken" do
    enter(530, "en")
    refute_equal "", info_key
    stand([46, 45])
    World.next_frame
    assert_equal ["", []], [info_key, spots]
    stand([46, 40])
    $game_self_switches[[530, 115, "A"]] = true
    World.next_frame
    assert_equal ["", []], [info_key, spots]
  end

  test "without the assist nothing of the boulders is worked out nor said" do
    enter(530, "en")
    PokeAccess::Config.puzzle_assist = false
    frames
    refute_includes info_key.to_s, "boulder"
    assert_equal [[], []], [said, spots]
  end

  test "Perfection Base: once the statue holds the green pillars, moving a yellow boulder is warned of, and the pushes that lose it" do
    enter(641, "en")
    follow
    assert_includes info_key, t(:ins_o1_pb_keep)
    refute_includes info_key, caution
    push([42, 11], 8)
    assert_includes warned(info_key), [[31, 6], 8]
    assert_equal :goal, follow, "put back from there"
    push([31, 6], 8)
    assert_equal "#{t(:ins_rocks_shut)}. #{t(:ins_rocks_save)}", said_step
  end

  test "Perfection Base: asked between the pushes of a boulder that bars the corridor on its way up, the hint goes on with them" do
    enter(641, "en")
    barred = 0
    150.times do
      kind, at, ways = step_of(info_key)
      break if kind == :goal
      next swap(at) if kind == :ins_swap_next
      assert_equal :ins_rocks_push, kind, "#{info_key} from #{here.inspect}"
      push(at, ways[1])
      barred += 1 if @boulders.any? { |id| [[38, 19], [38, 20], [38, 21], [38, 22]].include?(tile_of(id)) }
    end
    assert_operator barred, :>, 2
    assert_includes info_key, t(:ins_o1_pb_done)
  end

  test "Perfection Base: its floors are read while the player walks, some tiles a frame, and the key finds them read" do
    enter(641, "en")
    base = PokeAccess::InsurgenceBase
    floors = lambda { base.instance_variable_get(:@rooms).values.map { |room| room.instance_variable_get(:@floor) } }
    read = lambda { floors.call.compact.map { |floor| floor.instance_variable_get(:@read) }.inject(0) { |a, b| a + b } }
    World.next_frame
    PokeAccess::Puzzles.tick
    assert_operator read.call, :<=, 3 * PokeAccess::Puzzles::Boulders::SLICE
    assert_equal [t(:ins_o1_pb_rule)], said
    2.times { frames }
    assert_equal [:ins_rocks_push, 2], [step_of(said.last)[0], said.length], "the next step, once they are read"
    was = floors.call
    refute_equal "", info_key
    floors.call.zip(was) { |now, before| assert_same before, now }
  end

  private

  def said; SpeakCapture.log.map { |text, _cut| text }; end
  def t(*args); PokeAccess::I18n.t(*args); end
  def mechanics; PokeAccess::World::Mechanics; end

  # The info key's line, without the room's rule, which closes it.
  def info_key
    [:ins_o2_tower_rocks, :ins_o1_pb_rule].inject(PokeAccess::Puzzles.info_line.to_s) { |line, key| line.chomp(". #{t(key)}") }
  end

  def caution; t(:ins_rocks_fatal, :x => "\0", :y => "", :way => "").split("\0")[0]; end

  # A room's own label, with the tile it takes in the tower.
  def label(key)
    at = ROOMS[@id][key == :ins_o2_tower_again ? 3 : 2][0]
    t(key, :x => at[0], :y => at[1])
  end

  # The hint without what the Perfection Base counts before it.
  def said_step; info_key[/#{Regexp.escape(t(:ins_rocks_shut))}.*\z/]; end

  # Onto a map as the game loads it, with the assist on, in a language.
  def enter(map, code)
    self.class.declared ||= begin
      Harness.load_puzzles("insurgence")
      all = mechanics.instance_variable_get(:@defs)
      ROOMS.keys.map { |m| [m, all[m]] }
    end
    self.class.declared.each { |m, d| mechanics.instance_variable_get(:@defs)[m] = d }
    PokeAccess::Config.language = code
    PokeAccess::Config.puzzle_assist = true
    BASE.each_key { |i| $game_switches[i] = false }
    $game_self_switches = {}
    @id = map
    @room = InsurgenceRoom.new(ROOMS[map][0])
    @room.lay($game_map)
    $game_map.map_id = map
    @boulders, @rocks, @statues = InsurgenceRoom::LIFTED.map { |kind| @room.things[kind].keys }
    place
    stand(ROOMS[map][1])
    PokeAccess::Caches.reset_all
    mechanics.forget
    PokeAccess::Puzzles::Auto.forget
    World.next_frame
    SpeakCapture.clear
  end

  # A room with some boulders on other tiles and some rocks broken.
  def stand_so(code, map, at, ids, tiles, broken)
    enter(map, code)
    ids.zip(tiles) { |id, tile| $game_map.events[id].x, $game_map.events[id].y = tile }
    broken.each { |tile| $game_map.events[@rocks.find { |id| tile_of(id) == tile }].through = true }
    stand(at)
    World.next_frame
  end

  def place
    World.clear_events
    push = TestPage.new(:trigger => 1, :sprite => "object_boulder", :list => rolling_page)
    @boulders.each { |id| lay(id, @room.things[:boulders][id], "boulder", push) }
    smash = TestPage.new(:sprite => "object_rock", :list => [TestCmd.new(355, ["pbRockSmash"])])
    @rocks.each { |id| lay(id, @room.things[:rocks][id], "Rock_Smash", smash) }
    @statues.each { |id| lay(id, @room.things[:statue][id], "HeartSwap_S", TestPage.new(:sprite => "manaphy_statue")) }
    @room.things[:doors].each do |i, at|
      lay(900 + i, at, "Exit", TestPage.new(:trigger => 1, :sprite => "", :list => [TestCmd.new(201, [0, 1, 1, 1])]))
    end
    return unless @id == 641
    BASE.each { |switch, (_t, _n, tiles)| tiles.each_with_index { |at, i| lay(switch * 10 + i, at, "pillar", TestPage.new(:sprite => "pillar")) } }
  end

  # The page of a rolling boulder: a step the way the player faces.
  def rolling_page
    [2, 4, 6, 8].map do |d|
      step = Struct.new(:code, :parameters).new({ 2 => 1, 4 => 2, 6 => 3, 8 => 4 }[d], [])
      route = Struct.new(:list, :repeat, :skippable).new([step], false, false)
      [TestCmd.new(111, [6, -1, d], 0), TestCmd.new(209, [0, route], 1), TestCmd.new(0, [], 1), TestCmd.new(412, [], 0)]
    end.flatten
  end

  def lay(id, at, name, page)
    ev = TestGameEvent.new(:id => id, :x => at[0], :y => at[1], :name => name, :pages => [page])
    ev.through = false
    $game_map.events[id] = ev
  end

  def stand(at); $game_player.x, $game_player.y = at; end
  def here; [$game_player.x, $game_player.y]; end
  def tile_of(id); (ev = $game_map.events[id]) && [ev.x, ev.y]; end

  # Moves a piece, and the colours of the Perfection Base go by what stands on their tiles, as its parallel event has them.
  def move(id, to)
    $game_map.events[id].x, $game_map.events[id].y = to
    settle
  end

  def settle
    if @id == 641
      on = (@boulders | @statues).map { |i| tile_of(i) }
      BASE.each do |switch, (tiles, need, pillars)|
        $game_switches[switch] = (tiles & on).length >= need
        pillars.each_index { |i| $game_map.events[switch * 10 + i].through = $game_switches[switch] }
      end
    end
    World.next_frame
  end

  def shut
    closed = {}
    (@boulders | @statues).each { |id| closed[tile_of(id)] = true }
    @rocks.each { |id| closed[tile_of(id)] = true unless $game_map.events[id].through }
    BASE.each { |switch, (_t, _n, tiles)| tiles.each { |at| closed[at] = true } unless $game_switches[switch] } if @id == 641
    closed
  end

  def reached; @room.reach(here, shut); end
  def reached_any?(tiles); seen = reached; tiles.any? { |at| seen[at] }; end

  # The tile a boulder on a tile rolls to toward d, nil where it does not.
  def roll(at, d)
    to = [at[0] + STEP[d][0], at[1] + STEP[d][1]]
    @room.open?(at[0], at[1], d) && !shut[to] && !@room.things[:doors].value?(to) ? to : nil
  end

  # Every push the player can make, as [boulder's tile, way].
  def pushes
    seen = reached
    doors = @room.things[:doors].values
    @boulders.map { |id| tile_of(id) }.product(STEP.keys).select do |at, d|
      side = [at[0] - STEP[d][0], at[1] - STEP[d][1]]
      seen[side] && (side == here || !doors.include?(side)) && roll(at, d)
    end
  end

  def push(at, d)
    assert_includes pushes, [at, d], "#{@id}: the boulder at #{at.inspect} is pushed toward #{d}"
    id = @boulders.find { |i| tile_of(i) == at }
    to = roll(at, d)
    stand([at[0] - STEP[d][0], at[1] - STEP[d][1]])
    move(id, to)
    to
  end

  # Pushes picked at random, in the forest none from past the ledge out of the field.
  def scramble(rng, times)
    (0...times).map do
      list = pushes.reject { |at, d| @id == 765 && at[1] - STEP[d][1] >= 50 }
      next if list.empty?
      push(*list[rng.rand(list.length)])
    end
  end

  # Does what the hint says, a step at a time, to its end: :goal and :out reached for real, or :shut.
  def follow
    150.times do
      kind, at, ways = step_of(info_key)
      case kind
      when :goal, :out
        assert reached_any?(ROOMS[@id][kind == :goal ? 2 : 3]), "#{@id}: #{info_key} from #{here.inspect}"
        return kind
      when :shut then return kind
      when :ins_rocks_break then break_rock(at)
      when :ins_swap_next, :ins_swap_out then swap(at)
      else
        n, d = ways
        n.times { at = push(at, d) }
      end
    end
    :endless
  end

  # What the hint asks for, by its own words: [its key, the tile, [pushes, way]], or how it ends.
  def step_of(text)
    STEPS.each do |key|
      said = match(key, text)
      next unless said
      return [key, [said[:x].to_i, said[:y].to_i], said[:way] && way_of(said[:way])]
    end
    return [:goal] if text.include?(label(ENDS[@id][0]))
    return [:out] if text.include?(label(ENDS[@id][1]))
    assert_includes text, t(:ins_rocks_shut), "#{@id} from #{here.inspect}"
    [:shut]
  end

  # The pushes the hint warns of, as [boulder's tile, way].
  def warned(text)
    all = []
    while (said = match(:ins_rocks_fatal, text))
      all.push([[said[:x].to_i, said[:y].to_i], way_of(said[:way])[1]])
      text = text.sub(caution, "")
    end
    all
  end

  def break_rock(tile)
    seen = reached
    assert STEP.values.any? { |dx, dy| seen[[tile[0] - dx, tile[1] - dy]] }, "the rock at #{tile.inspect} is reached"
    $game_map.events[@rocks.find { |i| tile_of(i) == tile }].through = true
    World.next_frame
  end

  # Heart Swap from a tile: the player and the statue, within seven tiles each way, trade places.
  def swap(tile)
    assert reached[tile], "#{tile.inspect} is reached to swap"
    was = tile_of(@statues[0])
    assert [(was[0] - tile[0]).abs, (was[1] - tile[1]).abs].max < 8, "the statue at #{was.inspect} is near #{tile.inspect}"
    stand(was)
    move(@statues[0], tile)
  end

  def snapshot; [here, $game_map.events.values.map { |ev| [ev, ev.x, ev.y, ev.through] }]; end

  def restore(was)
    stand(was[0])
    was[1].each { |ev, x, y, through| ev.x, ev.y, ev.through = x, y, through }
    settle
  end

  # The first state any pushes lead to with the goal or the way out in reach, or nil once all are seen.
  def closure_way
    start = snapshot
    todo = [start]
    seen = {}
    while (state = todo.pop)
      restore(state)
      key = [@boulders.map { |id| tile_of(id) }.sort, reached.keys.min]
      next if seen[key]
      seen[key] = true
      return state if reached_any?(ROOMS[@id][2] | ROOMS[@id][3])
      pushes.each do |at, d|
        restore(state)
        push(at, d)
        todo.push(snapshot)
      end
    end
    restore(start)
    nil
  end

  # Map frames enough for the floor to be read and every push looked into.
  def frames
    60.times do
      World.next_frame
      PokeAccess::Puzzles.tick
    end
  end

  def spots
    places = [t(:ins_push_spot), t(:ins_swap_spot)]
    PokeAccess::Puzzles.category_targets.select { |tg| places.include?(tg.name) }.map { |tg| [tg.x, tg.y] }
  end
end
