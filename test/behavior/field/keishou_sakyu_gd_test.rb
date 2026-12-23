# Jikan Ruins and Sakyu Temple (games/keishou/puzzles/sakyu_valley.rb): the gems and pads named without the assist, and
# whose boulder the assist speaks of; keishou_pushes_gd_test.rb does what it says. Gamedata pass.
class KeishouSakyuGdTest < PokeAccessTest
  MAPS = [139, 143]
  VARS = [59, 60, 61, 62, 63, 65]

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

  test "Jikan names its gems and brown pad, and leads its boulders with the assist alone, silent once both are done" do
    on_map(139, 9, 16)
    { 1 => [7, 21], 3 => [8, 21], 6 => [21, 9], 7 => [21, 19], 10 => [15, 5], 11 => [20, 6] }.each { |id, (x, y)| boulder(id, x, y) }
    gem(12, 24, 10)
    gem(13, 21, 13)
    gem(14, 23, 21)
    assert_equal [t(:ks_o_brown_pad), t(:ks_o_blue_gem), t(:ks_o_blue_gem), t(:ks_o_cyan_gem)],
                 names_at([[5, 14], [21, 13], [23, 21], [24, 10]])
    refute_includes info_key.to_s, t(:ks_o_jikan_first_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ks_o_jikan_first_hint)
    $game_self_switches[[139, 20, "A"]] = true
    assert_includes info_key, t(:ks_o_jikan_second_hint)
    $game_self_switches[[139, 8, "A"]] = true
    %w[first second].each { |k| refute_includes info_key.to_s, t("ks_o_jikan_#{k}_hint".to_sym) }
  end

  test "Sakyu Temple names its gems, plates and pads, and the assist speaks of the corner under way or the nearest" do
    ev = temple
    assert_equal [t(:ks_o_cyan_gem), t(:ks_o_silver_plate), t(:ks_o_brown_pad), t(:ks_o_dark_pad), t(:ks_o_blue_gem)],
                 names_at([[4, 20], [9, 29], [11, 9], [13, 20], [18, 12]])
    refute_includes info_key.to_s, t(:ks_o_temple_sw_hint)
    PokeAccess::Config.puzzle_assist = true
    { [10, 27] => :sw, [28, 10] => :ne, [8, 10] => :nw, [28, 26] => :se, [46, 28] => :sw, [70, 8] => :ne }.each do |(x, y), corner|
      $game_player.x = x; $game_player.y = y
      assert_includes info_key, t("ks_o_temple_#{corner}_hint".to_sym)
    end
    $game_player.x = 8; $game_player.y = 27
    at(ev[9], 20, 13)
    assert_includes info_key, t(:ks_o_temple_ne_hint)
    refute_includes info_key, t(:ks_o_temple_sw_hint)
    $game_self_switches[[143, 35, "A"]] = true
    assert_includes info_key, t(:ks_o_temple_sw_hint)
    save_at(30, 18, 143)
    assert_includes info_key, t(:ks_o_temple_se_hint)
    assert_includes info_key, t(:ks_o_temple_se_revert)
    $game_player.x = 28; $game_player.y = 20
    refute_includes info_key, t(:ks_o_temple_se_revert)
    [14, 30, 10].each { |id| $game_self_switches[[143, id, "A"]] = true }
    refute_includes info_key.to_s, t(:ks_o_temple_se_hint)
  end

  private

  # Moves event ev to (x, y).
  def at(ev, x, y)
    ev.x = x
    ev.y = y
  end

  # The temple's rocks, gems and plates on map 143, the player at its entrance; the rocks by id.
  def temple
    on_map(143, 18, 18)
    rocks = { 9 => [20, 16], 13 => [60, 16], 17 => [5, 14], 18 => [45, 14], 24 => [8, 21], 25 => [48, 21],
              33 => [26, 22], 2 => [66, 22], 34 => [21, 30], 1 => [61, 30] }
    ev = {}
    rocks.each { |id, (x, y)| ev[id] = boulder(id, x, y) }
    [[23, 4, 20], [15, 18, 12], [31, 11, 22], [32, 30, 19]].each { |id, x, y| gem(id, x, y) }
    [[5, 9, 29], [12, 49, 29]].each { |id, x, y| silent(id, x, y) }
    ev
  end

  # The spoken text of an i18n key.
  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("keishou")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on (x, y) of map with nothing placed, the assist off and the mechanics forgotten.
  def on_map(map, x, y)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    $game_self_switches = {}
    VARS.each { |i| $game_variables[i] = 0 }
    $game_switches[71] = false
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # The timestamp of the blue gems saved on (x, y) of map, as their menu stores it.
  def save_at(x, y, map)
    $game_switches[71] = true
    $game_variables[59] = x
    $game_variables[60] = y
    $game_variables[61] = map
  end

  # Puts an event on the map and lets a frame pass.
  def put(ev)
    $game_map.events[ev.id] = ev
    World.next_frame
    ev
  end

  # A Strength boulder.
  def boulder(id, x, y)
    page = TestPage.new(:trigger => 1, :sprite => "Object boulder", :list => [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0, [])])
    put(TestGameEvent.new(:id => id, :x => x, :y => y, :name => "StrengthBoulder", :pages => [page]))
  end

  # A gem as the ruins draw it: a tile on an event whose page says something.
  def gem(id, x, y)
    page = TestPage.new(:trigger => 0, :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    put(TestGameEvent.new(:id => id, :x => x, :y => y, :name => "EV#{id}", :tile_id => 484, :pages => [page]))
  end

  # An event with no graphic and a page that says something, as the silver plates are.
  def silent(id, x, y)
    page = TestPage.new(:trigger => 0, :sprite => "", :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    put(TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page]))
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name as the locator says it], sorted.
  def listed
    PokeAccess::Puzzles.category_targets.map do |tg|
      name = tg.is_a?(PokeAccess::Locator::SurfaceTarget) ? tg.name : PokeAccess::Locator.target_name(tg)
      [tg.x, tg.y, name]
    end.sort_by { |x, y, _n| [x, y] }
  end

  # The names the puzzles category gives the tiles, in the order asked.
  def names_at(tiles)
    rows = listed
    tiles.map { |x, y| (rows.find { |rx, ry, _n| rx == x && ry == y } || [])[2] }
  end
end
