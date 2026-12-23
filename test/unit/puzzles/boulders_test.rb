# A room of boulders pushed a tile at a time (core/puzzles/boulders.rb, boulder_search.rb and boulder_floor.rb): over every
# state of small drawn rooms, what it answers is what a plain search from that state finds, and its next push, made over and
# over, gets there. O is a boulder, G the goal, @ the way out, where the player comes in, x a rock to break.
class BouldersTest < PokeAccessTest
  STEP = { 8 => [0, -1], 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0] }
  SEARCH = PokeAccess::Puzzles::BoulderSearch
  ROOM = ["########",
          "#@.O...#",
          "#..O.O.#",
          "#.O.#.G#",
          "########"]
  LEDGE = ["########",
           "#@..O..#",
           "#.O..O.#",
           "##LL####",
           "#..G...#",
           "########"]

  test "every state of a room is told for what it is, with its next push and the pushes that would shut it" do
    [ROOM, LEDGE].each do |rows|
      draw(rows)
      told = Hash.new(0)
      states.each_key do |state|
        lay(state)
        want = verdict(state)
        a = @room.answer
        assert_equal want[0], a.state, state.inspect
        assert_equal want[1], !a.push.nil?, "a push left to make: #{state.inspect}"
        assert_equal doomed(state), @room.fatal.map { |push| [push.at, push.dir] }.sort, state.inspect unless a.state == :lost
        told[want] += 1
      end
      assert_equal [:goal, :lost, :out], told.keys.map { |kind, _left| kind }.uniq.sort, told.inspect if rows.equal?(ROOM)
    end
  end

  # Its page's route waits for the step, so it goes on as soon as the other is out of its way.
  test "a boulder left pressed against another is taken to roll after it, in every state and with each it can be left in" do
    [ROOM, LEDGE].each do |rows|
      draw(rows)
      first = states.keys
      first.each { |state| presses(state).each { |held| spread([state[0], state[1], held]) } }
      reckon
      (@states.keys - first).each do |state|
        lay(state)
        a = @room.answer
        assert_equal verdict(state), [a.state, !a.push.nil?], state.inspect
        assert_equal doomed(state), @room.fatal.map { |push| [push.at, push.dir] }.sort, state.inspect unless a.state == :lost
        next unless a.push
        after = @states[state][[a.push.at, a.push.dir]]
        refute_nil after, "a push that can be made: #{state.inspect}"
        assert_equal a.state, verdict(after)[0], state.inspect
      end
    end
  end

  test "a boulder pressed against a wall, or whose page gives the step up, is as any other" do
    draw(ROOM)
    @room.answer
    plain = @room.instance_variable_get(:@now)[2]
    press([3, 1], 8)
    @room.answer
    assert_equal plain, @room.instance_variable_get(:@now)[2]
    press([3, 1], 2)
    @room.answer
    refute_equal plain, @room.instance_variable_get(:@now)[2]
    press([3, 1], 2, true)
    @room.answer
    assert_equal plain, @room.instance_variable_get(:@now)[2]
  end

  test "asked frame by frame, a state is worked out a slice at a time and comes out as it does at once" do
    draw(ROOM)
    states
    @room.answer
    slices = Hash.new(0)
    @states.each_key do |state|
      lay(state)
      whole = room(:goal => @goal, :out => @out)
      told = [whole.answer.to_a, whole.fatal.map(&:to_a)]
      @room = room(:goal => @goal, :out => @out)
      frames = 0
      frames += 1 until @room.ready?
      with_looks(20) do
        (frames += 1) && World.next_frame until (answer = @room.answer(false))
        (frames += 1) && World.next_frame until (fatal = @room.fatal(false))
        assert_equal told, [answer.to_a, fatal.map(&:to_a)], state.inspect
      end
      slices[frames > 10] += 1
    end
    assert_operator slices[true], :>, 0
    lay(@states.keys[0])
    @room = room(:goal => @goal, :out => @out)
    with_looks(20) do
      nil until @room.ready?
      looked = Array.new(3) { @room.answer(false) || @room.instance_variable_get(:@search).looked }
      assert_equal [looked[0]] * 3, looked, "once a frame, however many times it is asked"
    end
  end

  test "the way out is told in place of the goal only once that has been looked for further, unless it is known shut" do
    draw(ROOM)
    @room.answer
    asked = []
    found = { 40000 => :unsure, SEARCH::FULL => [1, 2, 3] }
    search.define_singleton_method(:plan) do |goal, _rocks, _from, _broken, led = SEARCH::LED, _all = 0|
      asked.push([goal, led])
      goal == :out ? :there : found[led]
    end
    assert_equal [:goal, [1, 2, 3]], search.judge(:goal, :out, :either, [], 0, 0)
    assert_equal [[:goal, SEARCH::LED], [:out, SEARCH::LED], [:goal, SEARCH::FULL]], asked
    found[SEARCH::FULL] = :unsure
    assert_equal [:out, :there], search.judge(:goal, :out, :either, [], 0, 0)
    asked.clear
    found[SEARCH::LED] = :none
    assert_equal [:out, :there], search.judge(:goal, :out, :either, [], 0, 0)
    assert_equal 2, asked.length
  end

  test "its pushes, made one after another from any state, end at the goal or at the way out" do
    draw(ROOM)
    states.keys.each_with_index do |state, i|
      next unless i % 5 == 0
      lay(state)
      kind = @room.answer.state
      made = 0
      while (push = @room.answer.push)
        assert_equal kind, @room.answer.state
        push.n.times { |k| shove([push.at[0] + STEP[push.dir][0] * k, push.at[1] + STEP[push.dir][1] * k], push.dir) }
        assert_operator (made += 1), :<, 40, state.inspect
      end
    end
  end

  test "a boulder goes to its tile alone, or with the others pushed out of its way where that is asked for" do
    draw(["########",
          "#@.....#",
          "#.OO..G#",
          "###.####",
          "########"])
    goal = [[[6, 2], nil]]
    assert_nil @room.toward(1, goal), "the other bars it, and stays"
    made = []
    while (push = @room.toward(1, goal, false)) != :there
      made.push([push.id, push.dir, push.n])
      push.n.times { |k| shove([push.at[0] + STEP[push.dir][0] * k, push.at[1] + STEP[push.dir][1] * k], push.dir) }
      assert_operator made.length, :<, 5, made.inspect
    end
    assert_equal [[2, 2, 1], [1, 6, 4]], made
  end

  test "a tile off the floor has no push that leads to it" do
    draw(ROOM)
    assert_nil @room.passing([40, 40], false)
    assert_nil @room.opening([40, 40])
    assert_nil @room.toward(1, [[[40, 40], nil]])
    at = [$game_map.events[1].x, $game_map.events[1].y]
    assert_equal [:there, nil], [[at, nil], [at, [40, 40]]].map { |one| @room.toward(1, [one]) }, "nor from one off it"
  end

  test "each state is worked out once, and again only when something else on the map moves" do
    draw(ROOM)
    @room.answer
    @room.fatal
    looked = search.looked
    stand([1, 2])
    @room.answer
    assert_operator search.looked - looked, :<, 200, "a step within the same ground"
    was = search
    ev = World.event(:id => 50, :x => 6, :y => 1, :sprite => "npc")
    ev.through = false
    World.next_frame
    @room.answer
    refute_same was, search
  end

  test "a rock to break is asked for before any push, and nothing is pushed onto it whole" do
    corridor = ["#########", "#@.x.O..#", "######.##", "######G##", "#########"]
    draw(corridor, :breaks => true)
    assert_equal [:goal, [3, 1]], [@room.answer.state, @room.answer.obstacle]
    $game_map.events[@broken.keys[0]].through = true
    World.next_frame
    assert_nil @room.answer.obstacle
    assert_equal [[5, 1], 6, 2], @room.answer.push.to_a.values_at(1, 3, 4)
    draw(corridor)
    assert_equal [:out, nil], @room.answer.to_a[0, 2], "one nobody breaks stays a wall"
    draw(["########", "#@.Ox.G#", "########"], :breaks => true)
    assert_equal [:out, nil], @room.answer.to_a[0, 2], "nor is a boulder pushed onto one"
  end

  test "a walk ends on a tile that leads out of the room, never goes on past it" do
    draw(["#######", "#.@.G.#", "#######"])
    boulder(9, [5, 1])
    World.event(:id => 60, :x => 3, :y => 1, :kind => :door)
    World.next_frame
    assert_equal :lost, room(:goal => [[4, 1]], :out => [[5, 1]]).answer.state
    assert_equal [:goal, nil], room(:goal => [[3, 1]], :out => []).answer.to_a[0, 2]
  end

  test "a floor is read by slices while nothing asks for an answer now, and judged from its entry with the player out of it" do
    draw(["####################", "#@.................#", "#..O...............#", "#.................G#", "####################"])
    assert_nil @room.answer(false)
    frames = (1..20).find { @room.answer(false) }
    assert_equal 3, frames, "the 54 tiles, 16 at a time"
    boxed = room(:goal => [[18, 3]], :out => [[5, 1]], :box => [3, 18, 1, 3], :entry => [5, 1])
    assert_equal :goal, boxed.answer.state
    assert_nil room(:goal => [[18, 3]], :box => [3, 18, 1, 3]).answer, "with none, only from inside"
  end

  test "tiles are covered with the fewest boulders asked for, some left alone, and what would spoil that is told" do
    draw(["#######", "#@....#", "#.O.O.#", "#.....#", "#######"])
    tiles = [[4, 3], [5, 2]]
    push = @room.covering([[4, 3]], 1)
    assert_equal [[4, 2], 2, 1], [push.at, push.dir, push.n]
    assert_equal [2, 2], @room.covering([[4, 3]], 1, [id_at([4, 2])]).at
    refute_nil @room.covering(tiles, 2)
    assert_nil @room.covering([[4, 3], [5, 3], [3, 3]], 3), "with two boulders"
    states
    far = distances { |rocks, _from| (tiles - rocks).empty? }
    @states.each_key do |state|
      lay(state)
      bad = @states[state].reject { |_push, after| far[after] }.keys.sort
      assert_equal bad, @room.spoiling(tiles, 2).map { |push| [push.at, push.dir] }.sort, state.inspect
      assert_equal far[state].nil?, @room.covering(tiles, 2).nil?, state.inspect
    end
  end

  test "the ground past a ledge is not taken for the one below it, which it takes in as well" do
    draw(["########", "#......#", "#......#", "#......#", "###O#L##", "#@.....#", "#......#", "########"])
    @room = room(:under => lambda { [[[3, 6]], @boulders] }, :out => [])
    assert_equal [:goal, [3, 4], 8, 2], [@room.answer.state] + @room.answer.push.to_a.values_at(1, 3, 4)
    2.times { |i| shove([3, 4 - i], 8) }
    assert_equal [:goal, [3, 2], 2, 4], [@room.answer.state] + @room.answer.push.to_a.values_at(1, 3, 4)
  end

  test "a goal of boulders on tiles is told as one to walk to, in every state, with the pushes that would leave neither" do
    draw(ROOM)
    tiles = [[1, 3], [6, 1]]
    @room = room(:under => lambda { [tiles, @boulders] }, :out => @out)
    states
    @far[0] = distances { |rocks, _from| (tiles - rocks).empty? }
    told = Hash.new(0)
    @states.each_key do |state|
      lay(state)
      a = @room.answer
      assert_equal verdict(state), [a.state, !a.push.nil?], state.inspect
      assert_equal doomed(state), @room.fatal.map { |push| [push.at, push.dir] }.sort, state.inspect unless a.state == :lost
      told[a.state] += 1
    end
    assert_equal [:goal, :lost, :out], told.keys.sort, told.inspect
  end

  test "only the boulders that count do for such a goal, and it is another once they or the tiles are others" do
    draw(["########", "#@.....#", "#..O.O.#", "#......#", "########"])
    far, near = id_at([3, 2]), id_at([5, 2])
    left = [[[6, 2]], [far]]
    @room = room(:under => lambda { left }, :out => [])
    20.times do
      push = @room.answer.push or break
      push.n.times { |k| shove([push.at[0] + STEP[push.dir][0] * k, push.at[1] + STEP[push.dir][1] * k], push.dir) }
    end
    assert_equal far, id_at([6, 2]), "the one that counts, though the other is nearer"
    lay([[[3, 2], [5, 2]], [1, 1]])
    left = [[[1, 1]], [near]]
    stand([1, 2])
    push = @room.answer.push
    assert_equal [:goal, near], [@room.answer.state, push.id]
    left = [[[7, 2]], [near]]
    stand([1, 3])
    assert_equal :lost, @room.answer.state, "a wall"
    left = nil
    stand([1, 2])
    assert_equal :lost, @room.answer.state, "nothing to put under one, nor a way out"
  end

  test "a way known beforehand gives the next push of its states with no search, unless it cannot be made" do
    draw(["########", "#@.....#", "#..O...#", "#......#", "########"])
    way = [[3, 2, 6], [4, 2, 6], [5, 2, 8]]
    @room.answer
    now = @room.instance_variable_get(:@now)
    next_of = lambda do |made|
      goal = SEARCH::Cover.new(floor, {}, {}, [floor.at(5, 1)], 1, [], [0])
      dirs = PokeAccess::Puzzles::BoulderFloor::DIRS.map { |dir| dir[2] }
      search.teach(goal, now[0], 0, made.map { |x, y, d| [0, floor.at(x, y), dirs.index(d)] })
      search.plan(goal, now[0], now[1], 0, 0)
    end
    assert_equal [floor.at(3, 2), 3, 2], next_of.call(way)
    assert_equal :unsure, next_of.call([way[0], way[2]]), "a boulder not where the way has it"
    assert_equal :unsure, next_of.call(way[0, 2]), "one that stops short"
  end

  test "a state worked out before is taken up again only in its turn, so a push already made is not asked to be undone" do
    draw(["##########", "#@.O.....#", "#........#", "#....O...#", "##########"])
    first = id_at([3, 1])
    @room = room(:under => lambda { [[[8, 1]], [first]] }, :out => @out)
    assert_equal [3, 1], @room.answer.push.at
    shove([5, 3], 6)
    assert_equal [[3, 1], 6, 5], [@room.answer.push.at, @room.answer.push.dir, @room.answer.push.n]
  end

  test "a push that may shut the room is told apart from one that does, as far as the search goes" do
    draw(ROOM)
    bad = states.keys.find { |state| verdict(state)[0] != :lost && !doomed(state).empty? }
    lay(bad)
    assert_equal [[true], false], [@room.fatal.map { |push| push.sure }.uniq, @room.doubt?]
    def search.spoilt(*_a); :unsure; end
    lay(@states.keys.find { |state| verdict(state)[0] == :goal && state != bad && !@states[state].empty? })
    assert_equal [false], @room.fatal.map { |push| push.sure }.uniq
    def search.plan(*_a); :unsure; end
    assert_nil @room.opening([6, 1])
    assert_equal [true, false], [@room.doubt?, @room.doubt?]
  end

  test "a search stopped short tells nothing, and one given more goes on from there" do
    draw(ROOM)
    @room.answer
    now = @room.instance_variable_get(:@now)
    goal = SEARCH::Walk.new([floor.at(6, 3)])
    assert_equal :unsure, search.plan(goal, now[0], now[1], 0, 10)
    assert_equal :unsure, search.plan(goal, now[0], now[1], 0, 10)
    assert_kind_of Array, search.plan(goal, now[0], now[1], 0)
    assert_kind_of Array, search.plan(goal, now[0], now[1], 0, 10), "kept"
  end

  test "a way told with the room is known without a search, and one that cannot be made, or leads elsewhere, is not kept" do
    draw(ROOM)
    way = []
    while (push = @room.answer.push)
      dx, dy = STEP[push.dir]
      push.n.times do |k|
        way.push([push.id, push.at[0] + dx * k, push.at[1] + dy * k, push.dir])
        shove(way.last[1, 2], push.dir)
      end
    end
    [[way, true], [way[0..-2], false], [way.reverse, false]].each do |steps, kept|
      draw(ROOM)
      @room = room(:out => @out, :goal => @goal, :way => steps)
      told = nil
      SEARCH.send(:alias_method, :searched, :search)
      SEARCH.send(:define_method, :search) { |goal, *_a| (told ||= goal.known.length) && :unsure }
      begin
        answer = @room.answer
      ensure
        SEARCH.send(:alias_method, :search, :searched)
        SEARCH.send(:remove_method, :searched)
      end
      first = answer.push && [answer.push.id, *answer.push.at, answer.push.dir]
      assert_equal kept ? [:goal, way[0], nil] : [:out, nil, 0], [answer.state, first, told]
    end
  end

  test "a floor with no end is no room" do
    draw(["#" * 90] + ["#" + "." * 88 + "#"] * 60 + ["#" * 90])
    boulder(9, [5, 5])
    stand([1, 1])
    World.next_frame
    assert_nil room(:goal => [[80, 50]]).answer
  end

  private

  def draw(rows, opts = {})
    World.clear_events
    $game_map.clear_ledges
    $game_map.load_grid(rows.map { |row| row.tr("O@GxL", ".") })
    at = Hash.new { |h, k| h[k] = [] }
    rows.each_with_index { |row, y| row.each_char.with_index { |c, x| at[c].push([x, y]) } }
    at["L"].each { |x, y| $game_map.place_ledge(x, y, 2) }
    @open = at.values_at(".", "O", "@", "G", "x").flatten(1).map { |xy| [xy, true] }.to_h
    @ledges = at["L"].map { |xy| [xy, true] }.to_h
    @goal, @out = at["G"], at["@"]
    @boulders = (1..at["O"].length).to_a
    @boulders.zip(at["O"]) { |id, xy| boulder(id, xy) }
    @broken = at["x"].each_with_index.map { |xy, i| [100 + i, xy] }.to_h
    @broken.each { |id, xy| rock(id, xy) }
    stand(at["@"][0] || [1, 1])
    World.next_frame
    @room = room({ :goal => @goal, :out => @out }.merge(opts))
  end

  def room(opts); PokeAccess::Puzzles::Boulders.new(opts); end
  def search; @room.answer && @room.instance_variable_get(:@search); end
  def floor; @room.instance_variable_get(:@floor); end

  def boulder(id, xy)
    list = [2, 4, 6, 8].map do |d|
      step = Struct.new(:code, :parameters).new({ 2 => 1, 4 => 2, 6 => 3, 8 => 4 }[d], [])
      [TestCmd.new(111, [6, -1, d], 0), TestCmd.new(209, [0, TestMoveRoute.new([step])], 1), TestCmd.new(412, [], 0)]
    end.flatten
    place(id, xy, "boulder", TestPage.new(:trigger => 1, :sprite => "object_boulder", :list => list))
  end

  def rock(id, xy)
    place(id, xy, "rock", TestPage.new(:sprite => "object_rock", :list => [TestCmd.new(355, ["pbRockSmash"])]))
  end

  def place(id, xy, name, page)
    ev = TestGameEvent.new(:id => id, :x => xy[0], :y => xy[1], :name => name, :pages => [page])
    ev.through = false
    $game_map.events[id] = ev
  end

  def stand(xy); $game_player.x, $game_player.y = xy; end
  def id_at(xy); @boulders.find { |id| [$game_map.events[id].x, $game_map.events[id].y] == xy }; end

  # Puts the room in a state, [the boulders' tiles, the player's].
  def lay(state)
    @boulders.zip(state[0]) do |id, xy|
      ev = $game_map.events[id]
      ev.x, ev.y = xy
      ev.instance_variable_set(:@move_route_forcing, false)
    end
    (state[2] || []).each { |at, d| press(at, d) }
    stand(state[1])
    World.next_frame
  end

  # Leaves a boulder as the game does once pushed against something: its route still at the step it could not take.
  def press(at, d, skippable = false)
    ev = $game_map.events[id_at(at)]
    route = Struct.new(:skippable, :list).new(skippable, [TestMoveCmd.new(d / 2), TestMoveCmd.new(0)])
    { :@move_route_forcing => true, :@move_route => route, :@move_route_index => 0 }.each do |name, value|
      ev.instance_variable_set(name, value)
    end
  end

  def with_looks(tiles)
    kind = PokeAccess::Puzzles::Boulders
    was = kind::LOOKS
    kind.send(:remove_const, :LOOKS)
    kind.const_set(:LOOKS, tiles)
    yield
  ensure
    kind.send(:remove_const, :LOOKS)
    kind.const_set(:LOOKS, was)
  end

  def shove(at, d)
    id = id_at(at)
    stand([at[0] - STEP[d][0], at[1] - STEP[d][1]])
    $game_map.events[id].x += STEP[d][0]
    $game_map.events[id].y += STEP[d][1]
    World.next_frame
  end

  # ---- the plain search ----

  def ground(rocks, from)
    seen = { from => true }
    todo = [from]
    while (x, y = todo.pop)
      STEP.each do |d, (dx, dy)|
        to = [x + dx, y + dy]
        next if rocks.include?(to)
        if @ledges[to]
          next unless d == 2
          to = [x, y + 2]
        end
        next if seen[to] || rocks.include?(to) || !@open[to]
        seen[to] = true
        todo.push(to)
      end
    end
    seen
  end

  # A state's pushes, as {[boulder's tile, way] => the state after}.
  def pushes(state)
    rocks, from, held = state
    seen = ground(rocks, from)
    rocks.product(STEP.to_a).each_with_object({}) do |((x, y), (d, (dx, dy))), out|
      to = [x + dx, y + dy]
      next if !seen[[x - dx, y - dy]] || rocks.include?(to) || !(@open[to] || (@ledges[to] && d == 2)) || @ledges[[x, y]]
      after = rocks.map { |xy| xy == [x, y] ? to : xy }
      after, left = roll_after(after, (held || []).reject { |at, _way| at == [x, y] }, [x, y])
      out[[[x, y], d]] = [after.sort, ground(after, [x - dx, y - dy]).keys.min].concat(left.empty? ? [] : [left])
    end
  end

  # The boulders once those left pressed against a tile now empty have gone onto it, and those still pressed.
  def roll_after(rocks, held, empty)
    while (one = held.find { |(x, y), d| [x + STEP[d][0], y + STEP[d][1]] == empty })
      held = held.reject { |other| other.equal?(one) }
      rocks = rocks.map { |xy| xy == one[0] ? empty : xy }
      empty = one[0]
    end
    [rocks, held]
  end

  # The ways one or two boulders of a state can be left pressed against another, no two against the same.
  def presses(state)
    rocks, from = state
    seen = ground(rocks, from)
    one = rocks.product(STEP.to_a).select do |(x, y), (_d, (dx, dy))|
      seen[[x - dx, y - dy]] && rocks.include?([x + dx, y + dy]) && !@ledges[[x, y]]
    end
    two = one.combination(2).reject { |(a, (_, da)), (b, (_, db))| a == b || (0..1).all? { |i| a[i] + da[i] == b[i] + db[i] } }
    one.map { |press| [press] }.concat(two).map { |list| list.map { |at, (d, _step)| [at, d] } }
  end

  # Every state the room gets to => its pushes.
  def states
    first = [@boulders.map { |id| [$game_map.events[id].x, $game_map.events[id].y] }.sort, [$game_player.x, $game_player.y]]
    first[1] = ground(*first).keys.min
    @states = {}
    spread(first)
    reckon
    @states
  end

  # Adds a state and those it leads to.
  def spread(first)
    todo = [first]
    while (state = todo.pop)
      next if @states[state]
      @states[state] = pushes(state)
      todo.concat(@states[state].values)
    end
  end

  # How far each state is from the goal and from the way out.
  def reckon
    @far = [@goal, @out].map { |ends| distances { |rocks, from| (seen = ground(rocks, from)) && ends.any? { |xy| seen[xy] } } }
  end

  # Each state => the fewest pushes from it to one the block takes.
  def distances
    before = Hash.new { |h, k| h[k] = [] }
    @states.each { |state, list| list.each_value { |after| before[after].push(state) } }
    far = {}
    todo = @states.keys.select { |state| yield(*state) }
    todo.each { |state| far[state] = 0 }
    while (state = todo.shift)
      before[state].each do |was|
        next if far[was]
        far[was] = far[state] + 1
        todo.push(was)
      end
    end
    far
  end

  # What a state is, and whether pushes are left to make toward it.
  def verdict(state)
    kind = @far[0][state] ? 0 : (@far[1][state] ? 1 : nil)
    kind ? [[:goal, :out][kind], @far[kind][state] > 0] : [:lost, false]
  end

  # The pushes of a state that leave neither end in reach.
  def doomed(state)
    @states[state].reject { |_push, after| @far.any? { |far| far[after] } }.keys.sort
  end
end
