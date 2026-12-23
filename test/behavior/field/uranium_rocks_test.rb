require File.join(Harness::ROOT, "test", "support", "insurgence_room")
require File.join(Harness::ROOT, "test", "support", "rock_words")
require File.join(Harness::ROOT, "test", "support", "slow_answers")

# Uranium's rooms of boulders whose hint goes by where they stand (games/uranium/puzzles/snowbank_gym.rb, zeta_plant.rb and,
# with holes to fill, victory_road.rb and dream_mountain.rb): a player who does only what the hint says, taken from its own
# words, over the game's tiles, from the way in, from every first push, from boulders pushed at random and from those that
# shut the way back.
class UraniumRocksTest < PokeAccessTest
  include RockWords
  include SlowAnswers

  # A room of test/fixtures/uranium_rooms.txt.
  class Room < InsurgenceRoom
    def self.file; "uranium_rooms.txt"; end
  end

  STEP = InsurgenceRoom::STEP
  # Each room => [the tile the player comes in on, the tiles its goal is met on, those of its way out, what is said at each].
  ROOMS = {
    137 => [[12, 65], (9..13).map { |x| [x, 52] }, [[12, 65], [13, 64], [14, 65]], :ura_pz_snow_rocks_open,
            :ura_pz_snow_rocks_again],
    190 => [[24, 36], [[24, 14]], [[24, 36]], :ura_po_zeta_patio_open, :ura_po_zeta_patio_again],
    192 => [[4, 41], [[3, 22]], [[4, 42]], :ura_po_zeta_west_open, :ura_po_zeta_west_again]
  }
  # Each room with holes to fill, by its fixture => [its map, the self switches on by then, variable 30, the tile the
  # player comes in on, the way out and what is said there, what each hole takes and, last, the holes that are no use].
  HOLES = {
    1841 => [184, [], 0, [19, 50], [[19, 49]], [:ura_po_vr_again, { :x => 19, :y => 49 }], { 34 => [1, 2], 35 => [1, 2] }, []],
    1842 => [184, [1, 2, 34, 35], 0, [17, 82], [[17, 81]], [:ura_po_vr_again, { :x => 17, :y => 81 }],
             { 38 => [7, 8], 39 => [7, 8] }, []],
    1843 => [184, [1, 2, 7, 8, 34, 35, 38, 39], 0, [58, 56], [[58, 56]], [:ura_po_vr_again, { :x => 51, :y => 56 }],
             { 36 => [5], 37 => [6] }, []],
    841 => [84, [], 16, [18, 77], (16..19).map { |x| [x, 72] }, [:ura_po_dm_slime_again, {}], { 19 => [17, 100] }, []],
    842 => [84, [], 20, [57, 41], [[58, 40]], [:ura_po_dm_hint_again, {}], { 51 => [49, 50], 52 => [49, 50] }, [52]]
  }
  BALL = 21
  # Snowbank with the player about to shut both ways, and the push that does it.
  EDGE = [[13, 60], { 17 => [5, 59], 19 => [17, 60], 21 => [10, 60] }, [[10, 60], 4]]

  def setup
    super
    @map_was = $PokemonMap
    $PokemonMap = Struct.new(:strengthUsed).new(true)
  end

  def teardown
    $PokemonMap = @map_was
    super
  end

  ROOMS.each_key do |map|
    test "map #{map}: from the way in the hint alone leads to the goal, in every language" do
      %w[es en fr de pl pt].each do |code|
        enter(map, code)
        assert_equal :goal, follow, "#{map} #{code}"
      end
    end

    test "map #{map}: from boulders pushed at random the hint leads to the goal or, with none found, to the way out" do
      rng = Random.new(map)
      ends = (0...12).map do
        enter(map)
        done = scramble(rng, 1 + rng.rand(14))
        [follow, done]
      end
      assert_empty ends.reject { |how, _done| [:goal, :out].include?(how) }
      assert_includes ends.map { |how, _done| how }, :out unless map == 192
    end
  end

  test "map 192: from every first push the hint opens the way, or gives the way out where there is none" do
    enter(192)
    firsts = pushes
    ends = firsts.map do |at, d|
      enter(192)
      push(at, d)
      follow
    end
    assert_empty ends - [:goal, :out]
    assert_operator ends.count(:goal), :>, 0
  end

  HOLES.each_key do |id|
    test "room #{id}: from the way in the hint alone fills the holes, in every language" do
      %w[es en fr de pl pt].each do |code|
        enter_holes(id, code)
        assert_equal :filled, fill, "#{id} #{code}"
      end
    end

    test "room #{id}: from every first push and from random ones the hint fills the holes or leads to the way out" do
      enter_holes(id)
      firsts = pushes
      ends = firsts.map do |at, d|
        enter_holes(id)
        push(at, d)
        [fill, at, d]
      end
      rng = Random.new(id)
      5.times do
        enter_holes(id)
        done = scramble(rng, 2 + rng.rand(10))
        ends.push([fill, done])
      end
      assert_empty ends.reject { |how, *_done| [:filled, :out].include?(how) }
      assert_operator ends.count { |how, *_done| how == :filled }, :>=, firsts.length / 2
    end
  end

  test "Strength, which every map turns off, is asked for before the push until it is in use" do
    (ROOMS.keys + HOLES.keys).each do |id|
      HOLES[id] ? enter_holes(id) : enter(id)
      refute_includes info_key, t(:ins_rocks_strength)
      $PokemonMap.strengthUsed = false
      assert_operator info_key.index(t(:ins_rocks_strength)), :<, info_key.index(match_text(:ins_rocks_push)), id
      $PokemonMap.strengthUsed = true
    end
  end

  test "a hint is said once though the answer takes some frames to come after each push, and nothing while it does" do
    slowly do
      (ROOMS.keys + HOLES.keys).each do |id|
        HOLES[id] ? come_in(id) { enter_holes(id) } : come_in(id) { enter(id) }
        at, (n, d) = match(:ins_rocks_push, info_key).values_at(:x, :y).map(&:to_i), way_of(match(:ins_rocks_push, info_key)[:way])
        SpeakCapture.clear
        n.times do
          at = push(at, d)
          frames(250)
        end
        assert_equal [], said.grep(/#{caution}|#{t(:ins_rocks_away)}/), id
      end
      come_in(137) { enter(137) }
      stand_so(*EDGE[0, 2])
      SpeakCapture.clear
      frames(250)
      assert_equal 1, said.length, said.inspect
      assert_equal [EDGE[2]], warned(said[0])
      SpeakCapture.clear
      push(*EDGE[2])
      frames(250)
      assert_equal ["#{t(:ins_rocks_shut)}. #{t(:ins_rocks_save)}"], said
    end
  end

  test "a boulder left on the other one's hole is pushed off it, and a hole beside the player still takes one" do
    { [[62, 53], [59, 48]] => [58, 56], [[60, 47], [59, 47]] => [60, 49], [[60, 48], [59, 48]] => [58, 56] }.each do |(five, six), at|
      enter_holes(1843)
      stand_so(at, 5 => five, 6 => six)
      near_holes
      World.next_frame
      assert_equal :filled, first_filled, "from #{five.inspect} and #{six.inspect}"
    end
  end

  test "outside a bridge's room the hint is that of the first bridge left, and next to a hole still that of the room" do
    enter_holes(1841)
    away = info_key
    stand([90, 10])
    World.next_frame
    assert_equal away, info_key
    assert_includes away, t(:puzzle_progress, :label => t(:ura_po_vr_west), :n => 0, :of => 2)
    stand([31, 53])
    near_holes
    World.next_frame
    assert_equal match(:ins_rocks_push, away), match(:ins_rocks_push, info_key)
  end

  test "with the holes filled, the badge won or the mission done nothing is said of the boulders, nor a push listed" do
    enter_holes(1843)
    assert_equal :filled, fill
    frames
    assert_equal ["", []], [info_key, listed]
    [[-> { enter(137) }, 113], [-> { enter_holes(842) }, 139], [-> { enter_holes(841) }, 139]].each do |coming_in, over|
      coming_in.call
      assert_includes listed, t(:ins_push_spot)
      $game_switches[over] = true
      frames
      assert_equal ["", false], [info_key, listed.include?(t(:ins_push_spot))], over
    end
  end

  test "with the assist off no room of boulders is searched, and nothing of what to push is said or listed" do
    looked = 0
    search = PokeAccess::Puzzles::BoulderSearch
    search.send(:alias_method, :searched, :search)
    search.send(:define_method, :search) { |*a| (looked += 1) && searched(*a) }
    [true, false].each do |assist|
      looked = 0
      (ROOMS.keys + HOLES.keys).each do |id|
        HOLES[id] ? enter_holes(id, "es", assist) : enter(id, "es", assist)
        assert_equal assist, !match(:ins_rocks_push, info_key).nil?, id
        assert_equal assist, listed.include?(t(:ins_push_spot)), id
      end
      assert_equal assist, looked > 0
    end
  ensure
    search.send(:alias_method, :search, :searched)
    search.send(:remove_method, :searched)
  end

  test "the push that shuts Snowbank's trial is told before it is made, and after it that only an earlier save is left" do
    enter(137)
    stand_so(*EDGE[0, 2])
    assert_equal [EDGE[2]], warned(info_key)
    pushes.each do |at, d|
      stand_so(*EDGE[0, 2])
      push(at, d)
      assert_equal [at, d] == EDGE[2], step_of(info_key) == [:shut], "#{at.inspect} toward #{d}"
    end
    stand_so(*EDGE[0, 2])
    push(*EDGE[2])
    assert_includes info_key, t(:ins_rocks_save)
    refute(reached_any?(ROOMS[137][1] + ROOMS[137][2]))
  end

  test "Snowbank says what the trial is on coming in, and without the assist nothing of what to push" do
    enter(137)
    PokeAccess::Config.puzzle_assist = false
    stand([40, 40])
    frames
    stand([12, 65])
    frames
    assert_equal [t(:ura_pz_snow_rocks_title)], said
    assert_equal t(:ura_pz_snow_rocks_title), info_key
    PokeAccess::Config.puzzle_assist = true
    frames
    assert_equal [:ins_rocks_push, [5, 62], [3, 8]], step_of(said.last)
  end

  test "the yard's ball: the hint gives the push that opens the way to it until it is taken, wherever its boulders are" do
    rng = Random.new(3)
    8.times do |i|
      enter(190)
      scramble(rng, i)
      20.times do
        said = match(:ura_po_zeta_patio_ball, info_key)
        break unless said
        n, d = way_of(said[:way])
        at = [said[:x].to_i, said[:y].to_i]
        n.times { at = push(at, d) }
      end
      open = reached[[30, 20]]
      assert_equal !open, info_key.include?(t(:ura_po_zeta_patio_ball_shut)), info_key
      assert open || i > 0
    end
    enter(190)
    $game_self_switches[[190, BALL, "A"]] = true
    World.next_frame
    assert_nil match(:ura_po_zeta_patio_ball, info_key)
  end

  private

  def said; SpeakCapture.log.map { |text, _cut| text }; end
  def t(*args); PokeAccess::I18n.t(*args); end
  def info_key; PokeAccess::Puzzles.info_line.to_s; end

  # How the line of a push begins.
  def match_text(key); t(key, :x => "\0", :y => "", :way => "").split("\0")[0]; end

  def caution; Regexp.escape(match_text(:ins_rocks_fatal)); end

  # Comes into a room as the block does and hears what it says by itself: its push, once.
  def come_in(id)
    yield
    PokeAccess::World::Mechanics.forget
    SpeakCapture.clear
    frames(250)
    assert_equal 1, said.count { |line| match(:ins_rocks_push, line) }, "#{id}: #{said.inspect}"
  end

  def listed; PokeAccess::Puzzles.category_targets.map { |target| target.name }; end

  # Onto a map as the game loads it, its boulders where they start.
  def enter(map, code = "es", assist = true)
    @holes = {}
    load_room(map, map, code, assist, ROOMS[map][0])
  end

  def enter_holes(id, code = "es", assist = true)
    map, on, step, at, _out, _again, @holes, _pits = HOLES[id]
    load_room(id, map, code, assist, at, on.map { |event| [[map, event, "A"], true] }.to_h, step)
  end

  def load_room(id, map, code, assist, at, on = {}, step = 0)
    Harness.load_puzzles("uranium")
    PokeAccess::Config.language = code
    PokeAccess::Config.puzzle_assist = assist
    $game_self_switches = on
    $game_switches[113] = $game_switches[139] = false
    $game_variables[126] = 4
    $game_variables[30] = step
    @id = id
    @room = Room.new(id)
    @room.lay($game_map)
    $game_map.map_id = map
    place
    stand(at)
    near_holes
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    frames
    SpeakCapture.clear
  end

  def place
    World.clear_events
    @boulders = @room.things[:boulders].keys
    rolls = [TestCmd.new(111, [12, "pbPushThisBoulder"], 0), TestCmd.new(412, [], 0)]
    push = TestPage.new(:trigger => 1, :sprite => "HGSS_267", :list => rolls)
    @room.things[:boulders].each { |id, at| lay(id, at, "Boulder", push) }
    thing = TestPage.new(:sprite => "thing", :list => [TestCmd.new(101, ["..."])])
    @room.things[:statue].each { |id, at| lay(id, at, "thing", thing) }
    @holes.each_key { |id| lay(id, @room.things[:rocks][id], "hole", TestPage.new(:trigger => 4, :sprite => "hole")) }
  end

  def lay(id, at, name, page)
    ev = TestGameEvent.new(:id => id, :x => at[0], :y => at[1], :name => name, :pages => [page])
    ev.through = false
    $game_map.events[id] = ev
  end

  def stand(at); $game_player.x, $game_player.y = at; end
  def tile_of(id); [$game_map.events[id].x, $game_map.events[id].y]; end

  # The room with some boulders on other tiles than where they start.
  def stand_so(at, moved)
    @room.things[:boulders].merge(moved).each { |id, tile| $game_map.events[id].x, $game_map.events[id].y = tile }
    stand(at)
    World.next_frame
  end

  # Every open hole lets a boulder in, and the player no nearer than a tile, as its own page has it.
  def near_holes
    open_holes.each do |id|
      ev = $game_map.events[id]
      ev.through = [(ev.x - $game_player.x).abs, (ev.y - $game_player.y).abs].max >= 2
    end
  end

  def open_holes; @holes.keys.reject { |id| $game_self_switches[[$game_map.map_id, id, "A"]] }; end

  # A boulder on an open hole that takes it falls in: both are done with.
  def settle(id)
    hole = open_holes.find { |one| tile_of(one) == tile_of(id) && @holes[one].include?(id) }
    if hole
      [id, hole].each { |event| $game_self_switches[[$game_map.map_id, event, "A"]] = true }
      $game_map.events.delete(id)
      $game_map.events[hole].through = true
      $game_map.events[hole].character_name = ""
      @boulders = @boulders.reject { |one| one == id }
    end
    near_holes
    World.next_frame
    hole
  end

  def blocks; (@boulders + @room.things[:statue].keys).map { |id| [tile_of(id), true] }.to_h; end
  def shut; blocks.merge(open_holes.map { |id| [tile_of(id), true] }.to_h); end
  def reached; @room.reach([$game_player.x, $game_player.y], shut); end
  def reached_any?(tiles); seen = reached; tiles.any? { |at| seen[at] }; end

  # Every push the player can make, as [boulder's tile, way].
  def pushes
    seen = reached
    taken = blocks
    @boulders.map { |id| tile_of(id) }.product(STEP.keys).select do |at, d|
      dx, dy = STEP[d]
      seen[[at[0] - dx, at[1] - dy]] && @room.open?(at[0], at[1], d) && !taken[[at[0] + dx, at[1] + dy]]
    end
  end

  def push(at, d)
    assert_includes pushes, [at, d], "#{@id}: the boulder at #{at.inspect} is pushed toward #{d}"
    dx, dy = STEP[d]
    ev = $game_map.events[@boulders.find { |id| tile_of(id) == at }]
    stand([at[0] - dx, at[1] - dy])
    ev.x, ev.y = at[0] + dx, at[1] + dy
    settle(ev.id)
    [ev.x, ev.y]
  end

  def scramble(rng, times)
    (0...times).map do
      list = pushes
      push(*list[rng.rand(list.length)]) unless list.empty?
    end
  end

  # Does what the hint says, push by push, to its end: :goal and :out reached for real, or :shut.
  def follow
    60.times do
      key, at, (n, d) = step_of(info_key)
      return key if key == :shut
      if [:goal, :out].include?(key)
        assert reached_any?(ROOMS[@id][key == :goal ? 1 : 2]), "#{@id}: #{info_key}"
        return key
      end
      n.times { at = push(at, d) }
    end
    :endless
  end

  # As follow, in a room of holes: :filled once those of use are, :out by its door or :shut.
  def fill
    _map, _on, _step, _at, out, again, _holes, pits = HOLES[@id]
    60.times do
      return :filled if (open_holes - pits).empty?
      text = info_key
      said = [:ins_rocks_push_out, :ins_rocks_push].map { |key| match(key, text) }.compact[0]
      if said.nil?
        return :shut if text.include?(t(:ins_rocks_shut))
        assert_includes text, t(*again)
        assert reached_any?(out), "#{@id}: #{text}"
        return :out
      end
      at = [said[:x].to_i, said[:y].to_i]
      n, d = way_of(said[:way])
      n.times { at = push(at, d) }
    end
    :endless
  end

  # Does what the hint says until a hole is filled: :filled, or what it said in place of a push.
  def first_filled
    left = open_holes.length
    60.times do
      said = [:ins_rocks_push_out, :ins_rocks_push].map { |key| match(key, info_key) }.compact[0]
      return info_key unless said
      at = [said[:x].to_i, said[:y].to_i]
      n, d = way_of(said[:way])
      n.times do
        at = push(at, d)
        return :filled if open_holes.length < left
      end
    end
    :endless
  end

  # What the hint asks for, by its own words: [its key, the boulder's tile, [pushes, way]], or how it ends.
  def step_of(text)
    [:ins_rocks_push_out, :ins_rocks_push].each do |key|
      said = match(key, text)
      return [key, [said[:x].to_i, said[:y].to_i], way_of(said[:way])] if said
    end
    return [:goal] if text.include?(t(ROOMS[@id][3]))
    return [:out] if text.include?(t(ROOMS[@id][4]))
    assert_includes text, t(:ins_rocks_shut)
    [:shut]
  end

  # The pushes the hint warns of, as [boulder's tile, way].
  def warned(text)
    told = text.split(". ").map { |line| match(:ins_rocks_fatal, line) }.compact
    told.map { |said| [[said[:x].to_i, said[:y].to_i], way_of(said[:way])[1]] }
  end

  # Map frames enough for the floor to be read and every push looked into; some more where the answers come late.
  def frames(count = 40)
    count.times do
      World.next_frame
      PokeAccess::Puzzles.tick
    end
  end
end
