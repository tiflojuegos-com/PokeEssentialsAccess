# Pokemon Reborn's puzzle of the remate I (games/reborn/puzzles/glass_blocks.rb): the psychic glass blocks of the Glass
# Workstation's main floor (map 732), planned with both partners from the blocks' variables and Glaceon's channels.
class RebornRemateITest < PokeAccessTest
  include PuzzleMapHelpers

  SWITCHES = [410, 946, 947, 953, 957, 958, 964, 965]
  VARS = [391, 404, 405, 406, 407] + (396..403).to_a + (408..421).to_a

  def setup
    super
    keyed
    Harness.load_puzzles("reborn")
    @selfs = $game_self_switches
    @bags = [$bag, $PokemonBag]
  end

  def teardown
    $game_self_switches = @selfs
    $bag, $PokemonBag = @bags
    unkeyed
    super
  end

  test "A partner is told to be left on a tile and fetched from where it waits, with both spots listed" do
    story(20, 31, 408 => 1)
    glaceon_waits(24, 28)
    assert_includes info_key, "{rbri_leave where="
    assert_includes listed, [18, 30, "{rbri_spot_leave who={rbri_espeon}}"]
    walk(18, 30)
    assert_includes info_key, "{rbri_leave_here who={rbri_espeon}}"
    $game_switches[947] = false
    espeon_waits(18, 30)
    walk(18, 31)
    assert_includes info_key, "{rbri_fetch where="
    assert_includes info_key, "who={rbb_glass_glaceon}}"
    assert_includes listed, [24, 28, "{rbri_spot_partner who={rbb_glass_glaceon}}"]
  end

  test "With block 1 up, Glaceon freezes channel 397 and Espeon moves block 10 left to the glass floor" do
    story(48, 36, 408 => 0)
    espeon_waits(16, 30)
    $game_switches[947] = false
    $game_switches[946] = true
    refresh
    assert_includes info_key, "{rbri_step_freeze_here face={toward_up} left=2}"
    assert_equal :rbb_glass_channel_next, PokeAccess::RebornGlassPaths.channel_label(397)
    $game_variables[397] = 60
    walk(47, 30)
    assert_includes info_key, "{rbri_leave where="
    assert_includes info_key, "who={rbb_glass_glaceon}}"
    $game_switches[946] = false
    $game_switches[947] = true
    glaceon_waits(16, 31)
    refresh
    assert_includes info_key, "{rbrc_glass_step_here dir={dir_left} face={toward_up} left=1 n=10}"
    $game_variables[417] = 1
    walk(48, 30)
    assert_includes info_key, "{rbri_goal_glass where="
  end

  test "The blocks moved are listed with their way, and the assist alone gives the plan" do
    story(20, 31, 408 => 1, 409 => 1, 410 => 1)
    PokeAccess::Config.puzzle_assist = false
    glaceon_waits(16, 30)
    refresh
    refute_includes info_key, "rbri_fetch"
    refute_includes info_key, "rbrc_glass_step"
    assert_includes info_key, "{rbri_glass_rule}"
    moved = "{rbri_glass_moved_item dir={toward_down} n=1}, {rbri_glass_moved_item dir={toward_up} n=2}, " \
            "{rbri_glass_moved_item dir={toward_down} n=3}"
    assert_includes info_key, "{rbri_glass_moved_list list=#{moved}}"
    refute_includes info_key, "rbrc_glass_home"
    PokeAccess::Config.puzzle_assist = true
    refresh
    assert_includes info_key, "{rbrc_glass_step_here dir={dir_up} face={toward_right}", "blocks 2 and 3 are in no way"
  end

  test "After the reader, the doors' plan starts with block 11 back up, and the blocks are told by name and place" do
    story(43, 25, 408 => 1, 416 => 1, 417 => 2, 418 => 1, 420 => 1, 421 => 1)
    $game_variables[397] = 60
    $game_variables[403] = 60
    $game_switches[957] = true
    $game_switches[958] = true
    glaceon_waits(41, 22)
    ev = place(146, 46, 29, "GB10CoreA", "text", "glass5")
    piece = place(148, 47, 29, "GB10B", "text", "")
    assert_includes info_key, "{rbrc_glass_step_here dir={dir_up} face={toward_right} left=4 n=11}"
    gb = PokeAccess::RebornGlassBlocks
    assert_equal "{rbrc_glass_block n=10}", gb.label(ev)
    assert_equal "{rbrc_glass_block n=10}", gb.label(piece)
    assert_equal "{rbrc_glass_wait}", gb.use_line(ev)
    $game_variables[391] = 47
    refresh
    assert_nil gb.phase
  end

  test "From the room block 7 shuts, the way is out by its door and in by a lift" do
    reader(43, 46, 414 => 1, 417 => 1)
    glaceon_waits(67, 27)
    assert_includes info_key, "{rbri_glass_out}"
    assert_includes listed, [43, 48, "{rbri_spot_out}"]
  end

  private

  def reader(x, y, blocks)
    story(x, y, blocks)
    $game_variables[397] = 60
    $game_switches[957] = true
    card = Object.new
    card.define_singleton_method(:pbQuantity) { |item| item == :METEORCARD ? 1 : 0 }
    card.define_singleton_method(:quantity) { |item| item == :METEORCARD ? 1 : 0 }
    $bag = card
    $PokemonBag = card
    refresh
  end

  def story(x, y, blocks)
    on_map(732, x, y)
    $game_variables[391] = 23
    [396, 398, 399, 400].each { |v| $game_variables[v] = 60 }
    blocks.each { |v, n| $game_variables[v] = n }
    $game_switches[410] = true
    $game_switches[947] = true
    PokeAccess::Config.puzzle_assist = true
    refresh
  end

  def glaceon_waits(x, y)
    $game_variables[404] = x
    $game_variables[405] = y
    refresh
  end

  def espeon_waits(x, y)
    $game_variables[406] = x
    $game_variables[407] = y
  end

  def walk(x, y)
    $game_player.x = x
    $game_player.y = y
    refresh
  end

  def refresh
    PokeAccess::Caches.reset_all
    World.next_frame
  end

  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :rbri_kept_t, :t)
    i18n.send(:define_method, :t) do |key, vars = nil|
      parts = [key.to_s] + (vars || {}).map { |k, v| "#{k}=#{v}" }.sort
      "{#{parts.join(' ')}}"
    end
  end

  # Gives I18n.t back its own body.
  def unkeyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :t, :rbri_kept_t)
    i18n.send(:remove_method, :rbri_kept_t)
  end

  def place(id, x, y, name, text = "text", sprite = "")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(101, [text]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  def info_key
    PokeAccess::Info.map_text.to_s
  end

  def listed
    PokeAccess::Puzzles.category_targets.select { |tg| tg.is_a?(PokeAccess::Locator::SurfaceTarget) }
                       .map { |tg| [tg.x, tg.y, tg.name] }
  end
end
