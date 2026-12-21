# This Gym of Mine's puzzles (games/thisgymofmine/puzzles/) on the shipped profile over events shaped like the game's: the
# riddle signs and the rocks of the Cavern of Knowledge, Lillith's two questions and the silent man of Miser Marsh. Without
# the puzzle assist what is heard is what the screen shows; the answers come with it.
class ThisgymofminePuzzlesTest < PokeAccessTest
  SWITCHES = [112, 146, 147]
  VARS = [28, 29, 30]

  def setup
    super
    keyed
    Harness.load_puzzles("thisgymofmine")
    @at = [$game_player.x, $game_player.y]
    @map = $game_map.map_id
    @selfs = $game_self_switches
  end

  def teardown
    World.clear_events
    SWITCHES.each { |s| $game_switches[s] = false }
    VARS.each { |v| $game_variables[v] = 0 }
    $game_self_switches = @selfs
    $game_player.x, $game_player.y = @at
    $game_map.map_id = @map
    PokeAccess::Config.puzzle_assist = false
    PokeAccess::World::Mechanics.forget
    PokeAccess::Caches.reset_all
    PokeAccess.take_tail
    unkeyed
    super
  end

  test "the cavern names each riddle sign until it is answered, and the rocks that shut the way to Lillith" do
    on_map(48, 49, 15)
    sign = riddle(4, 49, 14, %w[340 251 288], 1)
    rock = place(2, 6, 30, [], 557)
    frame
    assert_equal "{tgom_cavern_riddle}", PokeAccess::Puzzles.piece_name(sign)
    assert_equal "{tgom_cavern_rock}", PokeAccess::Puzzles.piece_name(rock)
    assert_includes listed, [49, 14, "{tgom_cavern_riddle}"]
    $game_self_switches[[48, 4, "A"]] = true
    refute_includes listed, [49, 14, "{tgom_cavern_riddle}"], "an answered sign is gone"
  end

  test "the right option of a riddle is the one that adds to the count, said with the assist" do
    on_map(48, 49, 15)
    list = riddle_list(%w[Nightmare Toxic Speed\ Boost], 1)
    riddle(7, 32, 26, %w[Nightmare Toxic Speed\ Boost], 1)
    assert_equal "Toxic", right_option(7, list)
    wrong = place(8, 46, 25, list)
    assert_nil right_option(wrong.id, list), "the ball beside them asks nothing of the cavern's"
  end

  test "the count of riddles answered and the way out are said with the assist alone" do
    on_map(48, 49, 15)
    frame
    $game_variables[28] = 1
    refute(frame.any? { |l| l.include?("tgom_cavern_riddles") }, "no count without the assist")
    refute_includes info_key, "tgom_cavern_riddles"
    refute_includes info_key, "{tgom_cavern_hint}"
    PokeAccess::Config.puzzle_assist = true
    $game_variables[28] = 2
    assert_includes frame, "{puzzle_progress label={tgom_cavern_riddles} n=2 of=10}"
    assert_includes info_key, "{tgom_cavern_hint}"
    $game_variables[28] = 10
    frame
    assert_nil PokeAccess::Puzzles.info_line, "all ten answered: nothing left to tell"
  end

  test "Lillith's questions say, with the assist alone, what the number picks and the three gifts of the number chosen" do
    on_map(77, 2, 4)
    place(1, 2, 3, [TestCmd.new(0, [])], 0, "NPC 04")
    assert_nil reach(1, "First, choose a number. Any from 1 to 8."), "nothing without the assist"
    PokeAccess::Config.puzzle_assist = true
    assert_equal "{tgom_lillith_number}", reach(1, "First, choose a number. Any from 1 to 8.")
    assert_nil reach(1, "What is the most comfortable to you?"), "no number yet, no gifts"
    $game_variables[29] = 8
    assert_equal gifts([[:SCORBUNNY, :PLAYROUGH], [:SOBBLE, :EARTHPOWER], [:GROOKEY, :FIREBLAST]]),
                 reach(1, "What is the most comfortable to you?")
    $game_variables[29] = 3
    assert_equal gifts([[:TORCHIC, :EXTREMESPEED], [:MUDKIP, :SLUDGEWAVE], [:TREECKO, :STONEEDGE]]),
                 reach(1, "What is the most comfortable to you?")
    PokeAccess::Config.puzzle_assist = false
    assert_nil reach(1, "What is the most comfortable to you?")
  end

  test "Lillith's gifts cover the eight numbers, three each" do
    gifts = PokeAccess::TgomLillith::GIFTS
    assert_equal (1..8).to_a, gifts.keys.sort
    assert(gifts.values.all? { |row| row.length == 3 })
    assert_equal [:CHARMANDER, :WILDCHARGE], gifts[1][0]
    assert_equal [:BULBASAUR, :QUIVERDANCE], gifts[1][2]
  end

  test "the man of Miser Marsh is named by what is seen, listed once he is to be checked, and the cave is told as it opens" do
    on_map(88, 20, 42)
    man = place(23, 20, 41, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])], 0, "NPC 12")
    frame
    assert_equal "{tgom_marsh_man}", PokeAccess::Puzzles.piece_name(man)
    refute_includes listed, [20, 41, "{tgom_marsh_man}"]
    $game_switches[112] = true
    $game_switches[147] = true
    assert_includes listed, [20, 41, "{tgom_marsh_man}"]
    refute_includes info_key, "{tgom_marsh_hint}"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{tgom_marsh_hint}"
    PokeAccess::Config.puzzle_assist = false
    frame
    $game_switches[146] = true
    assert_includes frame, "{tgom_marsh_open}"
    refute_includes frame, "{tgom_marsh_open}", "said once"
    on_map(88, 20, 42)
    $game_switches[146] = true
    frame
    refute_includes frame, "{tgom_marsh_open}", "not on coming back with the cave open"
  end

  private

  # Makes I18n.t answer each key and its values as "{key name=value ...}", so what the puzzles say is compared by its
  # keys and values rather than by the text of a language.
  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :tgom_kept_t, :t)
    i18n.send(:define_method, :t) do |key, vars = nil|
      parts = [key.to_s] + (vars || {}).map { |k, v| "#{k}=#{v}" }.sort
      "{#{parts.join(' ')}}"
    end
  end

  # Gives I18n.t back its own body.
  def unkeyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :t, :tgom_kept_t)
    i18n.send(:remove_method, :tgom_kept_t)
  end

  def on_map(map, x, y)
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    $game_self_switches = {}
    SWITCHES.each { |s| $game_switches[s] = false }
    VARS.each { |v| $game_variables[v] = 0 }
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  def place(id, x, y, list, tile = 0, sprite = "")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => list)
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => format("EV%03d", id), :pages => [page],
                           :active_page => page, :tile_id => tile)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  # A riddle sign's page: the question, then a menu whose right option adds 1 to variable 28 and turns on self switch A.
  def riddle_list(options, right)
    list = [TestCmd.new(101, ["A riddle"]), TestCmd.new(102, [options + ["I don't know..."], 4])]
    (options + ["I don't know..."]).each_with_index do |option, i|
      list.push(TestCmd.new(402, [i, option]))
      list.push(TestCmd.new(122, [28, 28, 1, 0, 1], 1), TestCmd.new(123, ["A", 0], 1)) if i == right
      list.push(TestCmd.new(0, [], 1))
    end
    list.push(TestCmd.new(404, []), TestCmd.new(0, []))
  end

  def riddle(id, x, y, options, right)
    place(id, x, y, riddle_list(options, right), 447)
  end

  def right_option(id, list)
    int = $game_system.map_interpreter
    int.instance_variable_set(:@event_id, id)
    PokeAccess::Puzzles::Answers.right_option(int, list, 1)
  end

  # What Lillith's page says right after a Show Text of these words, or nil.
  def reach(id, text)
    PokeAccess.take_tail
    PokeAccess::Puzzles::Reach.forget
    int = Object.new
    { :@list => [TestCmd.new(101, [text]), TestCmd.new(0, [])], :@index => 0, :@event_id => id }.each do |k, v|
      int.instance_variable_set(k, v)
    end
    PokeAccess::Puzzles::Reach.before_text(int)
    PokeAccess.take_tail
  end

  def gifts(row)
    list = row.map do |species, move|
      "{tgom_lillith_gift move=#{PokeAccess::Data.move_name(move)} species=#{PokeAccess::Data.species_name(species)}}"
    end
    "{tgom_lillith_gifts list=#{list.join(', ')}}"
  end

  def frame
    SpeakCapture.clear
    World.next_frame
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  def info_key
    PokeAccess::Info.map_text.to_s
  end

  def listed
    PokeAccess::Puzzles.category_targets.map do |tg|
      name = tg.is_a?(PokeAccess::Locator::SurfaceTarget) ? tg.name : PokeAccess::Locator.target_name(tg)
      [tg.x, tg.y, name]
    end
  end
end
