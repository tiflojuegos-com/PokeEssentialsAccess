# Dark Horizon's story puzzles (games/darkhorizon/puzzles/) on the shipped profile over events shaped like the game's: the
# dusty lever and the tile door of Obscura Lab, the Shadow Lab's card and codes, the Shadow Factory's key cards, the gem
# bases, the Phantom Path's reset, the box room and the teleporter room of Shadow HQ, Mirage Mansion's library and the stone
# tablet of Faraway Island. What is heard without the puzzle assist is the room and its state; what comes next is said and
# listed with it, the ways played whole in darkhorizon_hints_test.rb. Gamedata pass.
class DarkhorizonPuzzlesGdTest < PokeAccessTest
  MAPS = [83, 84, 95, 101, 103, 104, 105, 111, 112, 113, 115, 118, 150, 151, 152, 153, 160, 165]
  SWITCHES = [105, 119, 138, 139, 140, 141, 142, 143, 146, 171, 172, 177, 187, 215, 316, 344, 345]

  class FakeBag
    def initialize(items); @items = items; end

    def has?(item); @items.include?(item); end
  end

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
    @bag = $bag
  end

  def teardown
    $game_self_switches = @selfs
    $bag = @bag
    super
  end

  test "the dusty lever is named, the unpowered room says why the door stays shut and the assist adds the lever" do
    on_map(83)
    event(39, 11, 5, :sprite => "VisualsInteriorBig1")
    assert_equal [[11, 5, t(:dh_pz_lever)]], listed
    assert_equal t(:dh_pz_no_power), info_key
    refute_includes info_key, t(:dh_pz_lever_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal "#{t(:dh_pz_no_power)}. #{t(:dh_pz_lever_hint)}", info_key
    $game_switches[119] = true
    refute_includes info_key.to_s, t(:dh_pz_no_power)
  end

  test "the tile door says after its second message that the code is a tile puzzle, and the other doors say nothing" do
    on_map(84)
    event(48, 105, 5, :sprite => "DoorSpecial7")
    list = [TestCmd.new(101, ["The door is locked."]), TestCmd.new(101, ["A code seems to secure the door."]), TestCmd.new(0, [])]
    assert_nil read_text(list, 0, 48)
    assert_equal t(:dh_pz_tile_door), read_text(list, 1, 48)
  end

  test "the Shadow Lab says the card and codes held, names its doors by the code only with the assist and the paper while it gives one" do
    on_map(101)
    event(43, 68, 6, :sprite => "DoorSpecial4")
    assert_equal [[68, 6, t(:dh_pz_lab_door)]], listed
    assert_equal t(:dh_pz_lab_card, :card => t(:dh_pz_no)), info_key
    $game_switches[143] = true
    $game_switches[139] = true
    $game_switches[141] = true
    assert_equal t(:dh_pz_lab_card, :card => t(:dh_pz_yes)), info_key
    refute_includes info_key, "1, 3"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[68, 6, t(:dh_pz_lab_door_code, :n => 1)]], listed
    assert_includes info_key, t(:dh_pz_lab_info, :card => t(:dh_pz_yes), :codes => "1, 3")
    on_map(103)
    event(29, 75, 15, :sprite => "SupportChar3")
    assert_equal [[75, 15, t(:dh_pz_lab_paper)]], listed
    $game_switches[139] = true
    assert_equal [], listed
  end

  test "the Shadow Lab says with the assist what comes next before what is held, listing the door that leads there or the thing" do
    on_map(105)
    event(18, 34, 3, :sprite => "DoorSpecial4")
    event(19, 34, 14, :sprite => "ExitArrow")
    stand(34, 10)
    refute_includes info_key, t(:dh_pz_lab_h_card)
    PokeAccess::Config.puzzle_assist = true
    held = t(:dh_pz_lab_info, :card => t(:dh_pz_no), :codes => t(:dh_pz_none))
    assert_equal PokeAccess.sentences([coming(:dh_pz_lab_h_card), held]), info_key
    assert_equal [[34, 14]], right_way
    [143, 139, 146, 140, 141, 142].each { |i| $game_switches[i] = true }
    assert_includes info_key, coming(:dh_pz_lab_h_end)
    assert_equal [[34, 3]], right_way
    on_map(104)
    event(42, 68, 8, :trigger => 1)
    stand(66, 10)
    assert_equal [], listed
    PokeAccess::Config.puzzle_assist = true
    [143, 139, 146].each { |i| $game_switches[i] = true }
    assert_equal [[68, 8, t(:puzzle_right_way)], [68, 8, t(:dh_pz_lab_code2_spot)]].sort, listed.sort
    $game_switches[140] = true
    assert_equal [], listed
  end

  test "the factory's doors name their key card only with the assist, the card on the floor is listed and the info key says the cards held" do
    on_map(95)
    $bag = FakeBag.new([])
    [[37, 58, 7], [38, 43, 14], [39, 36, 14]].each { |id, x, y| event(id, x, y, :sprite => "DoorSpecial4") }
    assert_equal [[36, 14, t(:dh_pz_fac_door)], [43, 14, t(:dh_pz_fac_door)], [58, 7, t(:dh_pz_fac_door)]], listed
    assert_equal t(:dh_pz_fac_info, :list => t(:dh_pz_none)), info_key
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[36, 14, door(1)], [43, 14, door(1)], [58, 7, door(2)]], listed
    stand(50, 12)
    event(29, 48, 8, :sprite => "DoorSpecial4")
    assert_equal PokeAccess.sentences([coming(:dh_pz_fac_h1), t(:dh_pz_fac_info, :list => t(:dh_pz_none))]), info_key
    assert_equal [[48, 8]], right_way
    $bag = FakeBag.new([:KEY_FACTORY_1])
    assert_includes info_key, coming(:dh_pz_fac_h2)
    assert_equal [[43, 14]], right_way
    $bag = FakeBag.new([:KEY_FACTORY_1, :KEY_FACTORY_2])
    assert_includes info_key, coming(:dh_pz_fac_h_final)
    assert_equal [[58, 7]], right_way
  end

  test "the factory's info key and hint stop once the factory is done" do
    on_map(95)
    $bag = FakeBag.new([:KEY_FACTORY_2])
    event(37, 58, 7, :sprite => "DoorSpecial4")
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:dh_pz_fac_info, :list => "2")
    $game_switches[105] = true
    refute_includes PokeAccess::Info.map_text.to_s, t(:dh_pz_fac_info, :list => "2")
    assert_equal [[58, 7, door(2)]], listed
    assert_equal [], right_way
  end

  test "the gem bases are named, the count of gems set is said by its value and the assist says who has each missing gem" do
    on_map(111)
    event(18, 49, 6)
    event(19, 53, 6)
    assert_equal [[49, 6, t(:dh_pz_gem_base)], [53, 6, t(:dh_pz_gem_base)]], listed
    frame
    assert_equal [t(:puzzle_value, :label => t(:dh_pz_gems_placed), :v => 1)], frame { $game_variables[29] = 1 }
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[49, 6, t(:dh_pz_base_ruby)], [53, 6, t(:dh_pz_base_sapphire)]], listed
    stand(50, 9)
    event(17, 57, 9, :sprite => "DoorSpecial4")
    $game_switches[171] = true
    $bag = FakeBag.new([])
    assert_equal PokeAccess.sentences([coming(:dh_hq_nox), t(:puzzle_value, :label => t(:dh_pz_gems_placed), :v => 1)]), info_key
    assert_equal [[57, 9]], right_way
    $bag = FakeBag.new([:RUBY])
    assert_includes info_key, gem_held(:ruby)
    assert_equal [[49, 6]], right_way
    on_map(113)
    event(22, 34, 5)
    assert_equal [[34, 5, t(:dh_pz_gem_base)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[34, 5, t(:dh_pz_base_emerald)]], listed
    [18, 19].each { |id| $game_self_switches[[111, id, "A"]] = true }
    [171, 172, 177].each { |id| $game_switches[id] = true }
    stand(36, 9)
    event(17, 42, 8, :sprite => "DoorSpecial4")
    $bag = FakeBag.new([])
    assert_includes info_key, coming(:dh_hq_emerald)
    assert_equal [[42, 8]], right_way
    $bag = FakeBag.new([:EMERALD])
    assert_includes info_key, gem_held(:emerald)
    assert_equal [[34, 5]], right_way
  end

  test "the Phantom Path says a step off the path sent the player back, and its rule only once" do
    on_map(112)
    assert_equal [t(:dh_pz_phantom_fell)], jumped(8, 10, 9, 17)
    refute_includes jumped(8, 10, 9, 12), t(:dh_pz_phantom_fell)
    $game_switches[215] = true
    assert_equal [t(:dh_pz_phantom_fell)], jumped(8, 10, 9, 17), "with the path already walked once"
    falling { assert_equal [t(:dh_pz_phantom_fell)], jumped(8, 10, 9, 17), "with the fall's own move route still on" }
    $game_switches[215] = false
    assert_equal [], jumped(9, 12, 9, 13)
    PokeAccess::Config.verbosity = :full
    on_map(112)
    assert_equal [t(:dh_pz_phantom_rule)], frame
    on_map(112)
    assert_equal [], frame
    $game_switches[215] = true
    on_map(112)
    assert_equal [], frame
  end

  test "on the Phantom Path the info key says the presses left before the rule, and the rule and the usual line off it" do
    PokeAccess.const_set(:DHPhantomPath, Module.new) unless PokeAccess.const_defined?(:DHPhantomPath, false)
    info = PokeAccess::DHPhantomPath
    kept = info.respond_to?(:info) ? info.method(:info) : nil
    left = "Quedan 2 arriba"
    info.define_singleton_method(:info) { left }
    on_map(112)
    assert_equal "#{left}. #{t(:dh_pz_phantom_rule)}", PokeAccess::Info.map_text
    left = nil
    assert_equal "#{t(:dh_pz_phantom_rule)}. #{PokeAccess::Info.trainer_info}", PokeAccess::Info.map_text
  ensure
    kept ? info.define_singleton_method(:info, kept) : PokeAccess.send(:remove_const, :DHPhantomPath)
  end

  test "the box room says its rule on entering it, until the chest is opened" do
    on_map(115)
    stand(60, 8)
    frame
    stand(73, 7)
    assert_equal [t(:dh_pz_boxes_rule)], frame
    assert_equal t(:dh_pz_boxes_rule), info_key
    $game_self_switches[[115, 68, "A"]] = true
    assert_equal [], frame
    refute_includes info_key.to_s, t(:dh_pz_boxes_rule)
  end

  test "no route leaves a box of that room above row 8, where the game takes none, and other maps have no such rule" do
    declare_puzzles
    with_files("games/darkhorizon/field_moves.rb") do
      pattern, move, leaves = PokeAccess::Routes::Effects.instance_variable_get(:@push_rules).last
      assert_equal [true, nil], ["pbPushThisBoulder" =~ pattern ? true : false, move]
      rows = [115, 118].map do |map|
        on_map(map)
        (6..9).map { |y| leaves.call(73, y) }
      end
      assert_equal [[false, false, true, true], [true] * 4], rows
    end
  end

  test "the teleporter room says a floor tile moved the player, names the panel and the laser until it is off" do
    on_map(118)
    event(35, 18, 10)
    event(37, 13, 10)
    event(41, 12, 21, :trigger => 1)
    assert_equal [[13, 10, t(:dh_pz_laser)], [18, 10, t(:dh_pz_laser_panel)]], listed.reject { |r| r[0] == 12 }
    assert_equal t(:dh_pz_laser_on), info_key
    assert_equal t(:dh_pz_wallclock), teleported(41, [12, 21, 118], [26, 19, 118])
    assert_nil teleported(35, [12, 21, 118], [26, 19, 118])
    PokeAccess::Config.puzzle_assist = true
    $bag = FakeBag.new([])
    event(54, 5, 5, :sprite => "ObjectChest")
    stand(15, 20)
    assert_equal PokeAccess.sentences([coming(:dh_hq_nova), t(:dh_pz_laser_on)]), info_key
    assert_equal [[5, 5]], right_way
    $bag = FakeBag.new([:KEY_HQ_NOVA])
    assert_includes info_key, coming(:dh_hq_switch)
    assert_equal [[18, 10]], right_way
    $game_switches[172] = true
    refute_includes listed.map { |r| r[2] }, t(:dh_pz_laser)
  end

  test "the library counts the journal pages by value and lists them read or not; with the assist, only those unread" do
    on_map(151)
    event(15, 7, 10)
    event(19, 32, 5)
    assert_equal [[7, 10, t(:dh_pz_journal_page)]], listed
    frame
    assert_equal [t(:puzzle_value, :label => t(:dh_pz_journal_pages), :v => 1)], frame { $game_variables[31] = 1 }
    $game_self_switches[[151, 15, "A"]] = true
    assert_equal [[7, 10, t(:dh_pz_journal_page)]], listed
    $game_variables[31] = 4
    assert_equal [[7, 10, t(:dh_pz_journal_page)], [32, 5, t(:dh_pz_journal_page)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[32, 5]], listed.select { |r| r[2] == t(:dh_pz_journal_page) }.map { |r| r[0, 2] }
    on_map(152)
    event(23, 22, 5)
    event(24, 11, 4)
    assert_equal [[11, 4, t(:dh_pz_journal_page)], [22, 5, t(:dh_pz_journal_page)]], listed
    $game_self_switches[[152, 23, "A"]] = true
    assert_equal [[11, 4, t(:dh_pz_journal_page)], [22, 5, t(:dh_pz_journal_page)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[11, 4]], listed.select { |r| r[2] == t(:dh_pz_journal_page) }.map { |r| r[0, 2] }
    on_map(153)
    event(24, 9, 6)
    $game_self_switches[[153, 24, "A"]] = true
    assert_includes listed, [9, 6, t(:dh_pz_journal_page)]
    $game_switches[187] = true
    refute_includes listed, [9, 6, t(:dh_pz_journal_page)], "the door open, no page matters"
  end

  test "the mansion says with the assist the pages left and lists the door to one, and with all read the shelf" do
    on_map(150)
    { 5 => [5, 16], 9 => [19, 4], 6 => [25, 16] }.each { |id, (x, y)| event(id, x, y, :sprite => "Door") }
    stand(15, 15)
    PokeAccess::Config.puzzle_assist = true
    refute_includes info_key.to_s, t(:puzzle_right_way_hint)
    $game_switches[316] = true
    assert_equal PokeAccess.sentences([t(:dh_pz_pages_hint, :n => 5), t(:puzzle_right_way_hint), pages_read(0)]), info_key
    assert_equal [[5, 16]], right_way
    [[151, 15], [152, 23], [152, 24], [153, 24]].each { |m, e| $game_self_switches[[m, e, "A"]] = true }
    $game_variables[31] = 4
    assert_equal PokeAccess.sentences([t(:dh_pz_pages_hint, :n => 1), t(:puzzle_right_way_hint), pages_read(4)]), info_key
    assert_equal [[25, 16]], right_way
    $game_self_switches[[151, 19, "A"]] = true
    $game_variables[31] = 5
    assert_equal PokeAccess.sentences([coming(:dh_pz_book_hint), pages_read(5)]), info_key
    assert_equal [[19, 4]], right_way
  end

  test "the three bookshelves read alike, and with the assist only the answering one is named and the others left out" do
    on_map(153)
    event(3, 27, 6, :tile_id => 449)
    event(4, 28, 6, :tile_id => 449)
    event(5, 26, 6, :tile_id => 449)
    assert_equal [[26, 6, t(:dh_pz_shelf)], [27, 6, t(:dh_pz_shelf)], [28, 6, t(:dh_pz_shelf)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[27, 6, t(:dh_pz_shelf)]], listed
    [[153, 24], [151, 15], [151, 19], [152, 23], [152, 24]].each { |m, e| $game_self_switches[[m, e, "A"]] = true }
    assert_equal [[27, 6, t(:dh_pz_shelf_book)]], listed
  end

  test "the stone tablet is named, its map and the clearing say the sides in the info key and the hints come only with the assist" do
    on_map(165)
    event(4, 9, 6)
    assert_equal [[9, 6, t(:dh_pz_tablet)]], listed
    assert_equal side(:dh_pz_west, :dh_pz_side_left), info_key
    PokeAccess::Config.puzzle_assist = true
    stand(9, 9)
    assert_equal PokeAccess.sentences([coming(:dh_pz_faraway_h_west), side(:dh_pz_west, :dh_pz_side_left), t(:dh_pz_tablet_hint)]), info_key
    assert_equal [[9, 6]], right_way
    $game_switches[345] = true
    refute_includes info_key.to_s, t(:dh_pz_tablet_hint)
    on_map(160)
    { 4 => [8, 14], 5 => [16, 7], 7 => [23, 14] }.each { |id, (x, y)| event(id, x, y, :sprite => "Exitarrow") }
    stand(15, 12)
    assert_equal PokeAccess.sentences([side(:dh_pz_east, :dh_pz_side_left), side(:dh_pz_west, :dh_pz_side_left)]), info_key
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, coming(:dh_pz_faraway_h_east)
    assert_equal [[23, 14]], right_way
    $game_switches[344] = true
    assert_includes info_key, side(:dh_pz_east, :dh_pz_side_done)
    assert_includes info_key, coming(:dh_pz_faraway_h_west)
    assert_equal [[8, 14]], right_way
    $game_switches[345] = true
    assert_equal coming(:dh_pz_faraway_h_exit), info_key
    assert_equal [[16, 7]], right_way
    $game_switches[348] = true
    refute_includes info_key.to_s, t(:dh_pz_faraway_h_exit)
    assert_equal [], right_way
  end

  private

  # What comes next as the key says it, and where its step is listed.
  def coming(key); PokeAccess.sentences([t(key), t(:puzzle_right_way_hint)]); end

  def gem_held(gem); t(:dh_pz_gem_have, :gem => t("dh_pz_gem_#{gem}".to_sym)); end

  def pages_read(n); t(:puzzle_value, :label => t(:dh_pz_journal_pages), :v => n); end

  # The tiles listed as the right way.
  def right_way; listed.select { |_x, _y, name| name == t(:puzzle_right_way) }.map { |x, y, _name| [x, y] }; end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
  end

  def t(*args); PokeAccess::I18n.t(*args); end

  def mechanics; PokeAccess::World::Mechanics; end

  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("darkhorizon")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  def on_map(map)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    $game_self_switches = {}
    SWITCHES.each { |i| $game_switches[i] = false }
    [29, 31].each { |i| $game_variables[i] = 0 }
    $game_map.map_id = map
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  def event(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""), :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "EV#{id}", :tile_id => opts.fetch(:tile_id, 0), :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  def door(n); t(:dh_pz_fac_door_card, :n => n); end

  def side(label, state); "#{t(label)}: #{t(state)}"; end

  def jumped(x, y, tx, ty)
    $game_player.x = x
    $game_player.y = y
    PokeAccess::Locator.announce_internal_teleport
    SpeakCapture.clear
    $game_player.x = tx
    $game_player.y = ty
    PokeAccess::Locator.announce_internal_teleport
    SpeakCapture.log.map { |line, _interrupt| line }
  end

  # Runs the block while the player is under a move route of the game's, as resetPlayer's fall leaves them.
  def falling
    walking = $game_player
    $game_player = walking.dup
    $game_player.define_singleton_method(:move_route_forcing) { true }
    yield
  ensure
    $game_player = walking
  end

  def info_key; PokeAccess::Info.map_text; end

  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  def teleported(id, from, to)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar($game_map.events[id], :@list), id)
    PokeAccess::Puzzles.sent_back_line(from, to)
  end

  def read_text(list, i, id)
    int = Object.new
    { :@list => list, :@index => i, :@event_id => id, :@branch => { 0 => nil } }.each { |k, v| int.instance_variable_set(k, v) }
    PokeAccess::Puzzles::Reach.forget
    PokeAccess::Puzzles::Reach.before_text(int)
    PokeAccess.take_tail
  end

  def listed
    PokeAccess::Puzzles.category_targets.map do |tg|
      name = tg.is_a?(PokeAccess::Locator::SurfaceTarget) ? tg.name : PokeAccess::Locator.target_name(tg)
      [tg.x, tg.y, name]
    end.sort_by { |x, y, _n| [x, y] }
  end
end
