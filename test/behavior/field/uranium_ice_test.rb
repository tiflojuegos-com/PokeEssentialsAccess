require File.join(Harness::ROOT, "test", "support", "insurgence_room")

# The rooms of ice of Uranium's Forgotten Span (games/uranium/puzzles/forgotten_span.rb and ice_walk.rb) over the game's own
# tiles: what is said of them with no help, and a player who does only what the assist says, taken from its own words, from
# the way in and from states half way, to the block that gives way or to the fall that starts over.
class UraniumIceTest < PokeAccessTest
  # A room of test/fixtures/uranium_rooms.txt.
  class Room < InsurgenceRoom
    def self.file; "uranium_rooms.txt"; end
  end

  MAP = 246
  STEP = InsurgenceRoom::STEP
  # Each room => its fixture, the block, where the player comes in, where a fall ends and the way back up from there, the
  # switch the block turns on, what the count has to be by then and the tile that counts twice.
  ROOMS = {
    :large => { :id => 2461, :block => 68, :in => [50, 34], :fall => [17, 65], :up => [13, 66], :done => 145, :count => 55, :twice => 54 },
    :small => { :id => 2462, :block => 184, :in => [69, 12], :fall => [34, 34], :up => [34, 41], :done => 287, :count => 11 }
  }
  LANGS = %w[es en fr de pl pt]

  def setup
    super
    @common_was = $data_common_events
  end

  def teardown
    $data_common_events = @common_was
    super
  end

  ROOMS.each_key do |name|
    test "the #{name} room: from the way in what the assist says leads over every tile once to the block, in every language" do
      LANGS.each do |code|
        enter(name, code)
        assert_equal :open, follow, "#{name} #{code}"
        assert_equal @room.things[:ice].length, broken.length
      end
    end

    test "the #{name} room: from states half way the assist leads to the block, or to the fall and from there to the block" do
      rng = Random.new(3)
      ends = (0...14).map do |i|
        enter(name)
        i.even? ? stray(rng) : wander(rng)
        how = follow
        next how unless how == :lost
        assert_includes info_key, t(:ura_pp_ice_back, :x => ROOMS[name][:up][0], :y => ROOMS[name][:up][1])
        climb
        assert_equal :open, follow, "#{name}, after a fall"
        how
      end
      assert_equal [:lost, :open], ends.uniq.sort
    end

    test "the #{name} room: the guide to the block takes the same walk, tile by tile" do
      enter(name)
      200.times do
        plan = PokeAccess::Locator.route_plan($game_map.events[ROOMS[name][:block]])
        assert_equal :walk, plan.kind
        break if plan.route.empty?
        assert_equal :on, step(plan.route[0])
      end
      assert_equal :open, use(toward_block)
      enter(name)
      step(heard_dirs[0])
      $game_variables[33] = 0
      World.next_frame
      assert_equal :none, PokeAccess::Locator.route_plan($game_map.events[ROOMS[name][:block]]).kind
    end

    test "the #{name} room: with no help its rule is said once on coming in, and the count and each side's tile on the key" do
      enter(name, "es", false)
      PokeAccess::World::Mechanics.forget
      away
      SpeakCapture.clear
      come_in
      assert_equal 1, said.count(t(:ura_pp_ice_room)), said.inspect
      away
      come_in
      assert_equal 1, said.count(t(:ura_pp_ice_room))
      entry = @room.things[:ice].values.find { |tile| side_of(tile) }
      dir = side_of(entry)
      step_onto(entry)
      line = info_key
      assert_includes line, t(:puzzle_progress, :label => t(:ura_pp_ice_count), :n => 1, :of => @room.things[:ice].length)
      assert_includes line, t(:ura_pp_ice_is_whole)
      refute_includes line, ": #{t(:ura_pp_ice_is_broken)}"
      go_back(dir)
      assert_includes info_key, "#{t(PokeAccess::Puzzles::SIDES.find { |x, y, _| [x, y] == STEP[dir] }[2])}: #{t(:ura_pp_ice_is_broken)}"
      [:ura_pp_ice_next, :ura_pp_ice_enter, :ura_pp_ice_lost].each { |key| assert_nil heard(key, info_key) }
    end

    test "the #{name} room: whole tiles are listed in it alone, a broken one is called so and no way out" do
      enter(name, "es", false)
      ice = @room.things[:ice]
      assert_equal ice.length, listed(t(:ura_pp_ice_name)).length
      door = ice.values.find { |tile| side_of(tile) }
      step_onto(door)
      ev = $game_map.events[ice.key(door)]
      assert_equal t(:ura_pp_ice_broken), PokeAccess::Puzzles.piece_name(ev)
      assert_equal t(:ura_pp_ice_name), PokeAccess::Puzzles.piece_name($game_map.events[ice.keys.find { |id| id != ev.id }])
      assert_equal [ice.length - 1, true], [listed(t(:ura_pp_ice_name)).length, PokeAccess::Puzzles.hidden_event?(ev)]
      stand([5, 5])
      frames
      assert_empty listed(t(:ura_pp_ice_name))
    end

    test "the #{name} room: a fall is told, and the block's own way down once it gave way" do
      enter(name)
      assert_equal :open, follow
      assert_includes info_key, t(:ura_pp_ice_below)
      refute_includes info_key, t(:ura_pp_ice_room)
      here = tile
      dir = STEP.keys.find { |d| @room.things[:ice].value?(ahead(d)) && @room.open?(here[0], here[1], d) }
      assert_equal :fell, step(dir)
      PokeAccess::Puzzles::Auto.instance_variable_set(:@last_used, @room.things[:ice].key([here[0] + STEP[dir][0], here[1] + STEP[dir][1]]))
      assert_equal t(:ura_pp_ice_fell), PokeAccess::Puzzles.sent_back_line([here[0], here[1], MAP], ROOMS[name][:fall], :teleport)
    end
  end

  test "back up from the large room's fall, nothing is said of the ice until the way there has mended it" do
    enter(:large)
    [[52, 32], [52, 33], [53, 33]].each_with_index { |at, i| i == 0 ? step_onto(at) : step(STEP.keys.find { |d| ahead(d) == at }) }
    fall
    frames
    SpeakCapture.clear
    stand([42, 33])
    frames
    assert_includes info_key, t(:ura_pp_ice_ahead, :x => 51, :y => 32)
    $game_self_switches = {}
    @room.things[:ice].each { |id, at| lay_ice(id, at) }
    frames
    $game_variables[33] = 0
    [[42, 31], [45, 31]].each { |at| stand(at) && frames }
    assert_equal [], said
    assert heard(:ura_pp_ice_enter, info_key)
  end

  test "from outside the room the guide to the block leads to where the ice begins, never over it" do
    enter(:large)
    stand([50, 38])
    room = PokeAccess::UraniumIceRoom
    near = room.instance_method(:near?)
    room.send(:define_method, :near?) { false }
    plan = PokeAccess::Locator.route_plan($game_map.events[68])
    assert_equal [:walk, [51, 32]], [plan.kind, plan.route.inject(tile) { |at, dir| ahead(dir, at) }]
  ensure
    room.send(:define_method, :near?, near) if near
  end

  test "a walk over the plain floor keeps off the ice, whole or broken" do
    enter(:large, "es", false)
    ice = @room.things[:ice].values
    (32..38).map { |y| [[51, y], [54, 39]] }.map { |pair| [pair, pair.reverse] }.flatten(1).each do |from, to|
      stand(from)
      route = PokeAccess::Routes::Planner.plan(to[0], to[1], true).route
      walked = route.inject([tile]) { |tiles, dir| tiles + [ahead(dir, tiles.last)] }
      assert_equal [to, []], [walked.last, walked & ice], "from #{from}"
    end
  end

  test "as a step spoils the walk the assist says so by itself, once" do
    enter(:small)
    stand([70, 11])
    SpeakCapture.clear
    [8, 8, 6].each { |dir| step(dir) }
    frames
    assert_equal 1, said.count { |line| line.include?(t(:ura_pp_ice_lost)) }, said.inspect
  end

  test "the line that the walk is spoilt comes after the tile's own reading, as the game times a step, and nothing cuts it" do
    enter(:small)
    stand([70, 11])
    frames
    SpeakCapture.clear
    told = lambda { SpeakCapture.log.index { |line, _cuts| line.include?(t(:ura_pp_ice_lost)) } }
    [8, 8, 6].each { |dir| slow_step(dir) unless told.call }
    log = SpeakCapture.log.dup
    refute_nil told.call, log.inspect
    assert_empty log[(told.call + 1)..-1].select { |_line, cuts| cuts }, "after it, on the same step"
    refute_includes log[told.call][0], t(:ura_pp_ice_room), "the rule does not bury it"
    SpeakCapture.clear
    slow_step(6)
    assert_nil told.call, "said once"
  end

  test "with the game's count started over and tiles still broken, the ice has to be started over too" do
    enter(:large)
    3.times { step(heard_dirs[0]) }
    assert heard(:ura_pp_ice_next, info_key)
    $game_variables[33] = 0
    World.next_frame
    assert_includes info_key, t(:ura_pp_ice_lost)
  end

  test "the room of rocks counts those smashed and tells whole ice from broken" do
    load_room(2463, "es", false, [51, 16])
    assert_includes said, t(:ura_pp_ice_rule)
    assert_equal @room.things[:ice].length, listed(t(:ura_pp_ice_name)).length
    SpeakCapture.clear
    $game_self_switches[[MAP, 83, "A"]] = true
    World.next_frame
    frames
    assert_equal [t(:puzzle_progress, :label => t(:ura_pp_ice_rocks), :n => 1, :of => 6)], said
    step_onto([51, 14], [51, 15])
    stand([51, 15])
    assert_includes info_key, "#{t(:side_up)}: #{t(:ura_pp_ice_is_broken)}"
  end

  test "the room of rocks: from the way in what the assist says smashes the six and leads back to the item, in every language" do
    LANGS.each do |code|
      enter_rocks(code)
      assert_includes info_key, t(:ura_pp_ice_rocks_goal), code
      assert_equal :prize, smash_all, code
      assert_equal [6, true], [smashed.length, @room.reach(tile, {})[[51, 16]]], code
    end
  end

  test "the room of rocks: from walks begun at random the assist leads to the item, and says there is no way only where none is" do
    rng = Random.new(5)
    ends = (0...60).map do
      enter_rocks
      stand([50, 15])
      (1 + rng.rand(26)).times do
        ways = STEP.keys.select { |d| whole?(ahead(d)) }
        break if ways.empty?
        step(ways[rng.rand(ways.length)])
        STEP.keys.each { |d| smash(d) } if rng.rand(3) > 0
      end
      how = smash_all
      refute errand?, "#{tile.inspect} #{smashed.inspect}" if how == :lost
      how
    end
    assert_equal [:lost, :prize], ends.uniq.sort
    assert_operator ends.count(:prize), :>=, 5
  end

  test "the room of rocks: the guide to another rock than the next stops beside that one and says to smash it, on or off the ice" do
    enter_rocks
    order = []
    until smashed.length == 6
      plans = whole_rocks.map { |id| [id, PokeAccess::Locator.route_plan($game_map.events[id])] }
      now = plans.select { |_id, plan| plan.kind == :walk }.map { |id, _plan| id }
      assert_equal 1, now.length, plans.map { |id, plan| [id, plan.kind] }.inspect
      order.push(now[0])
      plans.reject { |id, _plan| now.include?(id) }.each do |id, plan|
        assert_equal [:assisted, $game_map.events[now[0]], plans.assoc(now[0])[1].route.to_a], [plan.kind, plan.gate[:ev], plan.route.to_a], id.to_s
        assert_includes PokeAccess::Routes::Text.line(plan, tile), t(:loc_rock_smash)
      end
      r = heard_rock(info_key)
      r ? smash(r) : heard_dirs.each { |dir| assert_equal :on, step(dir) }
    end
    assert_equal 6, order.uniq.length
  end

  test "the room of rocks: the guide to the next rock takes the same walk to the last" do
    enter_rocks
    order = []
    60.times do
      break if smashed.length == 6
      dirs = [2, 4, 6, 8].select { |d| rock_at(ahead(d)) }
      if dirs.empty?
        plans = whole_rocks.map { |id| [id, PokeAccess::Locator.route_plan($game_map.events[id])] }
        id, plan = plans.find { |_id, one| one.kind == :walk }
        order.push(id)
        plan.route.each { |dir| @room.things[:ice].value?(ahead(dir)) ? assert_equal(:on, step(dir)) : stand(ahead(dir)) }
      else
        dirs.each { |d| smash(d) }
      end
    end
    assert_equal [6, 6], [smashed.length, order.uniq.length]
  end

  test "the room of rocks: with no help nothing of the walk is said, and with the item taken nothing at all" do
    enter_rocks("es", false)
    [:ura_pp_ice_rocks_goal, :ura_pp_ice_rocks_lost].each { |key| refute_includes info_key, t(key) }
    assert_nil heard(:ura_pp_ice_enter, info_key)
    enter_rocks
    assert heard(:ura_pp_ice_enter, info_key)
    $game_self_switches[[MAP, 150, "B"]] = true
    frames
    assert_nil heard(:ura_pp_ice_enter, info_key)
  end

  test "outside, on the hill, the ice is named whole or broken and its rule said once the cave can be reached" do
    [11, 12].each do |story|
      Harness.load_puzzles("uranium")
      $game_variables[131] = story
      World.clear_events
      $game_self_switches = {}
      $game_map.map_id = 245
      PokeAccess::Puzzles.instance_variable_set(:@told, nil)
      PokeAccess::World::Mechanics.forget
      SpeakCapture.clear
      frames
      assert_equal story == 12, said.include?(t(:ura_pp_ice_rule))
    end
    lay_ice(17, [36, 23])
    assert_equal t(:ura_pp_ice_name), PokeAccess::Puzzles.piece_name($game_map.events[17])
    $game_self_switches[[245, 17, "B"]] = true
    assert_equal t(:ura_pp_ice_broken), PokeAccess::Puzzles.piece_name($game_map.events[17])
    assert_empty listed(t(:ura_pp_ice_name))
  end

  test "the walk over the ice takes every tile once, and says there is none only where none is" do
    Harness.load_puzzles("uranium")
    rng = Random.new(8)
    found = (0...400).map do
      tiles = [0, 1, 2, 3].product([0, 1, 2]).select { rng.rand(5) > 0 }.map { |at| [at, true] }.to_h
      doors = tiles.select { |(x, _y), _| x == 0 }
      goals = tiles.keys.select { rng.rand(4) == 0 }.map { |at| [at, true] }.to_h
      at = rng.rand(2) == 0 ? nil : tiles.keys[rng.rand([tiles.length, 1].max)]
      tiles.delete(at)
      next if tiles.empty?
      order = PokeAccess::UraniumIceWalk.new(doors, goals).order(at, tiles)
      assert_equal tried(at, tiles.keys, doors, goals), !order.nil?, [at, tiles.keys, doors.keys, goals.keys].inspect
      assert walks?(at, order, tiles, doors, goals), order.inspect if order
      !order.nil?
    end
    assert_operator found.count(true), :>, 40
    assert_operator found.count(false), :>, 40
  end

  private

  def said; SpeakCapture.log.map { |text, _cut| text }; end
  def t(*args); PokeAccess::I18n.t(*args); end
  def info_key; PokeAccess::Puzzles.info_line.to_s; end
  def tile; [$game_player.x, $game_player.y]; end
  def stand(at); $game_player.x, $game_player.y = at; World.next_frame; end
  def ahead(dir, from = tile); [from[0] + STEP[dir][0], from[1] + STEP[dir][1]]; end
  def broken; @room.things[:ice].keys.select { |id| $game_self_switches[[MAP, id, "A"]] }; end
  def listed(name); PokeAccess::Puzzles.category_targets.map { |target| target.name }.select { |text| text.start_with?(name) }; end

  # A step as long as the game's own: the player's tile changes at once, the ice breaks once they are on it and is done
  # breaking some frames later.
  def slow_step(dir)
    to = ahead(dir)
    moving = true
    $game_player.define_singleton_method(:moving?) { moving }
    stand(to)
    frames(8)
    moving = false
    id = @room.things[:ice].key(to)
    $game_variables[33] += 1
    ["B", "A"].each do |letter|
      $game_self_switches[[MAP, id, letter]] = true
      lay_ice(id, to)
      frames(20)
    end
  ensure
    $game_player.singleton_class.send(:remove_method, :moving?)
  end

  # Into the room of the rocks, each one's page as the game has it: whole, then smashed and still in the way.
  def enter_rocks(code = "es", assist = true)
    @name = nil
    load_room(2463, code, assist, [51, 16])
    $data_common_events = { 33 => Struct.new(:list).new([TestCmd.new(111, [12, "Kernel.pbRockSmash"]), TestCmd.new(0, [])]) }
    smashes = [TestCmd.new(117, [33]), TestCmd.new(0, [])]
    @room.things[:statue].each { |id, at| lay(id, at, "Rock", [TestPage.new(:sprite => "fk107-rocksmash", :list => smashes)]) }
    lay(150, [51, 16], "item", [TestPage.new(:sprite => "", :list => [TestCmd.new(0, [])])])
    PokeAccess::World::Mechanics.forget
    frames
  end

  def smashed; @room.things[:statue].keys.select { |id| $game_self_switches[[MAP, id, "A"]] }; end
  def whole_rocks; @room.things[:statue].keys - smashed; end
  def rock_at(at); whole_rocks.find { |id| @room.things[:statue][id] == at }; end

  def smash(dir)
    id = rock_at(ahead(dir))
    return unless id
    $game_self_switches[[MAP, id, "A"]] = true
    World.next_frame
    frames(1)
  end

  # Does what the assist says to its end: :prize back on the plain floor with the six smashed, or :lost.
  def smash_all
    120.times do
      line = info_key
      return :lost if line.include?(t(:ura_pp_ice_rocks_lost))
      off = heard(:ura_pp_ice_off, line)
      stand(ahead(dirs_of(off[:way])[0])) if off
      if (last = heard_rock(line))
        smash(last)
      elsif heard(:ura_pp_ice_rocks_prize, line)
        return @room.things[:ice].value?(tile) ? :on_ice : :prize
      else
        heard_dirs.each { |dir| assert_equal :on, step(dir), line }
      end
    end
    :endless
  end

  # The way of the rock a line asks to smash, or nil.
  def heard_rock(line)
    STEP.keys.find { |d| line.include?(t(:ura_pp_ice_rock, :side => PokeAccess::Routes::Text.side(d))) }
  end

  # Whether some walk takes the player beside every rock left and back to the plain floor, by a search of the test's own.
  def errand?
    near = lambda { |at| STEP.keys.map { |d| ahead(d, at) } }
    floor = [[50, 15], [51, 15], [52, 15]]
    left = @room.things[:ice].values.select { |at| whole?(at) }
    asks = whole_rocks.map { |id| near.call(@room.things[:statue][id]) }
    tries = 0
    go = lambda do |at, open, rocks|
      rocks = rocks.reject { |tiles| tiles.include?(at) }
      return true if rocks.empty? && (near.call(at) & floor).any?
      raise "the test's own search is too long" if (tries += 1) > 200_000
      seen = { at => true }
      todo = [at]
      todo.each { |one| near.call(one).each { |to| next if seen[to] || !open.include?(to); seen[to] = true; todo.push(to) } }
      return false if rocks.any? { |tiles| tiles.none? { |tile| seen[tile] } } || todo.none? { |one| (near.call(one) & floor).any? }
      near.call(at).any? { |to| open.include?(to) && go.call(to, open - [to], rocks) }
    end
    return left.any? { |at| (near.call(at) & floor).any? && go.call(at, left - [at], asks) } if floor.include?(tile) || !@room.things[:ice].value?(tile)
    go.call(tile, left, asks)
  end

  def frames(count = 2)
    count.times do
      World.next_frame
      PokeAccess::Puzzles.tick
    end
  end

  def enter(name, code = "es", assist = true)
    @name = name
    load_room(ROOMS[name][:id], code, assist, ROOMS[name][:in])
  end

  def load_room(id, code, assist, at)
    Harness.load_puzzles("uranium")
    PokeAccess::Config.language = code
    PokeAccess::Config.puzzle_assist = assist
    [145, 287].each { |switch| $game_switches[switch] = false }
    $game_variables[33] = 0
    $game_self_switches = {}
    World.clear_events
    @room = Room.new(id)
    @room.lay($game_map)
    $game_map.map_id = MAP
    @room.things[:ice].each { |event, tile| lay_ice(event, tile) }
    block = TestPage.new(:sprite => "thwop", :list => [TestCmd.new(111, [1, 33, 0, 55, 0]), TestCmd.new(0, [])])
    @room.things[:statue].each { |event, tile| lay(event, tile, "evaluator", [block]) }
    stand(at)
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    SpeakCapture.clear
    frames
  end

  # A tile of the ice with the game's pages: whole, breaking and broken.
  def lay_ice(id, at)
    fall = [TestCmd.new(201, [0, MAP, 17, 65, 0, 0]), TestCmd.new(0, [])]
    lay(id, at, "Cracked Ice",
        [TestPage.new(:trigger => 1, :through => true, :sprite => "ice",
                      :list => [TestCmd.new(122, [33, 33, 1, 0, 1]), TestCmd.new(123, ["B", 0]), TestCmd.new(0, [])]),
         TestPage.new(:trigger => 4, :through => true, :sprite => "ice", :condition => { :self_switch_valid => true, :self_switch_ch => "B" },
                      :list => [TestCmd.new(123, ["A", 0]), TestCmd.new(0, [])]),
         TestPage.new(:trigger => 1, :through => true, :sprite => "ice", :direction => 8,
                      :condition => { :self_switch_valid => true, :self_switch_ch => "A" }, :list => fall)])
  end

  # An event on the page its self switches ask for.
  def lay(id, at, name, pages)
    page = pages.reverse.find { |one| !one.condition.self_switch_valid || $game_self_switches[[$game_map.map_id, id, one.condition.self_switch_ch]] }
    ev = TestGameEvent.new(:id => id, :x => at[0], :y => at[1], :name => name, :pages => pages, :active_page => page)
    ev.through = page.through
    $game_map.events[id] = ev
    World.next_frame
  end

  # One step, and what the tile does once it is over: :on, :fell through a broken one, or :shut.
  def step(dir)
    here = tile
    to = ahead(dir)
    return :shut unless @room.open?(here[0], here[1], dir) && !@room.things[:statue].value?(to) && @room.tile(*to).to_s.hex > 0
    stand(to)
    id = @room.things[:ice].key(to)
    return :on unless id
    if $game_self_switches[[MAP, id, "B"]]
      stand([ROOMS[@name][:fall][0], ROOMS[@name][:fall][1] + 2])
      return :fell
    end
    $game_variables[33] += 1
    ["B", "A"].each do |letter|
      $game_self_switches[[MAP, id, letter]] = true
      $game_variables[33] += 1 if letter == "A" && id == (ROOMS[@name] || {})[:twice]
      lay_ice(id, to)
      frames(1)
    end
    :on
  end

  # Uses what is in front toward dir: the block gives way with the count the game asks for.
  def use(dir)
    return :nothing unless ahead(dir) == @room.things[:statue][ROOMS[@name][:block]]
    return :sturdy unless $game_variables[33] == ROOMS[@name][:count]
    $game_switches[ROOMS[@name][:done]] = true
    World.next_frame
    :open
  end

  def toward_block; STEP.keys.find { |d| ahead(d) == @room.things[:statue][ROOMS[@name][:block]] }; end

  # Back up from a fall, as the way there mends the ice and starts the count over.
  def climb
    $game_self_switches = {}
    $game_variables[33] = 0
    @room.things[:ice].each { |id, at| lay_ice(id, at) }
    stand(ROOMS[@name][:in])
    frames
  end

  # What a line fills a text's holes with, by name, or nil where the text is not in it.
  def heard(key, line)
    names = PokeAccess::I18n.table(PokeAccess::I18n.lang)[key.to_s].scan(/%\{(\w+)\}/).flatten
    filled = Regexp.escape(t(key, names.map { |n| [n.to_sym, "<#{n}>"] }.to_h))
    found = Regexp.new(filled.gsub(/<(\w+)>/) { $1 == "way" ? "(?<way>[^.]+?)" : "(?<#{$1}>\\d+)" }).match(line)
    found && names.map { |n| [n.to_sym, found[n]] }.to_h
  end

  # A way in words, "6 left, 2 up" or "to the left", as the directions of its steps.
  def dirs_of(words)
    keys = [[:dir_down, 2], [:dir_left, 4], [:dir_right, 6], [:dir_up, 8]]
    one = STEP.keys.find { |d| PokeAccess::Routes::Text.toward(d) == words }
    return [one] if one
    words.split(", ").map do |run|
      n, way = run.split(" ", 2)
      [keys.find { |key, _d| t(key) == way }[1]] * n.to_i
    end.flatten
  end

  def heard_dirs
    said = heard(:ura_pp_ice_next, info_key)
    return dirs_of(said[:way]) if said
    said = heard(:ura_pp_ice_enter, info_key)
    walk_to([said[:x].to_i, said[:y].to_i])
    dirs_of(said[:way])
  end

  # Over the plain floor to a tile, never on the ice.
  def walk_to(to)
    shut = @room.things[:ice].invert.merge(@room.things[:statue].invert)
    assert @room.reach(tile, shut)[to], "no plain floor from #{tile.inspect} to #{to.inspect}"
    stand(to)
  end

  # Does what the assist says to its end: :open with the block used, or :lost, the player fallen through the ice as told.
  def follow
    120.times do
      line = info_key
      last = heard(:ura_pp_ice_block, line)
      return use(dirs_of(last[:way])[0]) if last
      if line.include?(t(:ura_pp_ice_lost))
        fall
        return :lost
      end
      off = heard(:ura_pp_ice_off, line)
      assert_equal :on, step(dirs_of(off[:way])[0]) if off
      heard_dirs.each { |dir| assert_equal :on, step(dir), line }
    end
    :endless
  end

  # Onto a broken tile, the nearest first.
  def fall
    300.times do
      dir = STEP.keys.find { |d| (id = @room.things[:ice].key(ahead(d))) && $game_self_switches[[MAP, id, "A"]] }
      return assert_equal(:fell, step(dir)) if dir
      stand(beside_broken)
    end
  end

  # The plain floor by a broken tile.
  def beside_broken
    broken.map { |id| @room.things[:ice][id] }.product(STEP.keys).map { |at, d| ahead(d, at) }
          .find { |at| @room.tile(*at).to_s.hex > 0 && !@room.things[:ice].value?(at) && !@room.things[:statue].value?(at) }
  end

  # The walk told for some steps, then one off it.
  def stray(rng)
    line = nil
    (1 + rng.rand(@room.things[:ice].length - 3)).times do
      off = heard(:ura_pp_ice_off, line = info_key)
      step(dirs_of(off[:way])[0]) if off
      dirs = heard_dirs
      step(dirs[0])
    end
    other = STEP.keys.select { |d| whole?(ahead(d)) }
    step(other[rng.rand(other.length)]) unless other.empty?
  end

  # Whole tiles at random, from the way in.
  def wander(rng)
    walk_to(@room.things[:ice].values.map { |at| STEP.keys.map { |d| ahead(d, at) } }.flatten(1).find { |at| at == ROOMS[@name][:in] || at == [51, 34] || at == [69, 11] })
    rng.rand(@room.things[:ice].length).times do
      ways = STEP.keys.select { |d| whole?(ahead(d)) }
      break if ways.empty?
      step(ways[rng.rand(ways.length)])
    end
  end

  def whole?(at)
    id = @room.things[:ice].key(at)
    id && !$game_self_switches[[MAP, id, "B"]]
  end

  # Out of the room and back in.
  def away
    stand([5, 5])
    frames
  end

  def come_in
    stand(ROOMS[@name][:in])
    frames
  end

  # The way onto a tile from the plain floor beside it, or nil.
  def side_of(at)
    STEP.keys.find do |d|
      from = [at[0] - STEP[d][0], at[1] - STEP[d][1]]
      @room.tile(*from).to_s.hex > 0 && @room.open?(from[0], from[1], d) && !@room.things[:ice].value?(from) && !@room.things[:statue].value?(from)
    end
  end

  def step_onto(at, from = nil)
    dir = side_of(at)
    stand(from || [at[0] - STEP[dir][0], at[1] - STEP[dir][1]])
    assert_equal :on, step(dir)
  end

  def go_back(dir); stand([tile[0] - STEP[dir][0], tile[1] - STEP[dir][1]]); end

  # Whether some order takes every tile, by trying them all.
  def tried(at, left, doors, goals)
    return at && goals[at] ? true : false if left.empty?
    ways = left.select { |to| (at && beside?(at, to)) || ((at.nil? || doors[at]) && doors[to]) }
    ways.any? { |to| tried(to, left.reject { |one| one == to }, doors, goals) }
  end

  def walks?(at, order, tiles, doors, goals)
    return false unless order.sort == tiles.keys.sort && goals[order.last]
    ([at] + order).each_cons(2).all? { |from, to| (from && beside?(from, to)) || ((from.nil? || doors[from]) && doors[to]) }
  end

  def beside?(a, b); (a[0] - b[0]).abs + (a[1] - b[1]).abs == 1; end
end
