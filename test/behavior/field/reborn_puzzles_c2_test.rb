# Pokemon Reborn's puzzles of part C2 (games/reborn/puzzles/): Victory Road's logic blocks, minecarts and levers, gem
# rooms (crystals, Decidueye's arrow, the Amethyst orb), Labradorra's chest and the Glass Workstation's floor. Without the
# assist, what the screen shows; with it, the way.
class RebornPuzzlesC2Test < PokeAccessTest
  include PuzzleMapHelpers

  SWITCHES = [1098, 1102, 1158, 1160, 1218, 2226]
  VARS = [501, 503, 520, 521, 613]

  def setup
    super
    keyed
    Harness.load_puzzles("reborn")
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    PokeAccess::RebornVrGemRooms.forget
    unkeyed
    super
  end

  test "A logic block says its gem, quality and value as the game reads them, and the assist where it goes" do
    on_map(789, 15, 16)
    %w[SIZE: Miniscule Small Medium Large].each_with_index { |w, k| place(42 + k, 16 + k, 10, "EV0#{42 + k}", "\"#{w}\"") }
    ruby = place(5, 16, 12, "Tuner R-1")
    amethyst = place(17, 16, 15, "Tuner P-1")
    assert_equal "{rbc2_logic_block gem={rbc2_gem_ruby} quality=SIZE: value={rbc2_logic_none}}",
                 PokeAccess::Puzzles.piece_name(ruby)
    ruby.x = 17
    assert_equal "{rbc2_logic_block gem={rbc2_gem_ruby} quality=SIZE: value=Miniscule}", PokeAccess::Puzzles.piece_name(ruby)
    assert_equal "{rbc2_logic_block gem={rbc2_gem_amethyst} quality=SIZE: value={rbc2_logic_none}}",
                 PokeAccess::Puzzles.piece_name(amethyst)
    refute_includes info_key, "rbc2_logic_count"
    PokeAccess::Config.puzzle_assist = true
    name = "{rbc2_logic_block gem={rbc2_gem_ruby} quality=SIZE: value=Miniscule}"
    assert_equal "{rbc2_logic_push_right count=2 name=#{name} value=Medium}", PokeAccess::Puzzles.piece_name(ruby)
    ruby.x = 19
    assert_equal "{rbc2_logic_placed name={rbc2_logic_block gem={rbc2_gem_ruby} quality=SIZE: value=Medium}}",
                 PokeAccess::Puzzles.piece_name(ruby)
    goal = PokeAccess::RebornVrLogic::BOARDS.find { |b| b[0] == 789 }[3]
    assert_equal 1, PokeAccess::RebornVrLogic.placed(goal)
    amethyst.x = 20
    assert_equal 2, PokeAccess::RebornVrLogic.placed(goal)
  end

  test "Bennett's logic board tells its goals and its count, only while his quest waits on it" do
    on_map(785, 27, 76)
    ["HARDNESS:", "5", "6", "7", "8"].each_with_index { |w, k| place(117 + k, 34 + k, 73, "EV#{117 + k}", "\"#{w}\"") }
    ruby = place(88, 34, 75, "2Tuner R-2")
    $game_switches[1102] = true
    PokeAccess::Config.puzzle_assist = true
    refute_includes info_key, "rbc2_logic_hint", "nobody works it yet"
    $game_variables[613] = 4
    World.next_frame
    assert_includes info_key, "{rbc2_logic_hint}"
    name = "{rbc2_logic_block gem={rbc2_gem_ruby} quality=HARDNESS: value={rbc2_logic_none}}"
    assert_equal "{rbc2_logic_push_right count=3 name=#{name} value=7}", PokeAccess::Puzzles.piece_name(ruby)
    $game_variables[613] = 5
    World.next_frame
    refute_includes info_key, "rbc2_logic_hint"
  end

  test "the right choice of Bennett's board sets his quest on, and only once every block is in place" do
    on_map(785, 26, 75)
    map, gate, checker, goal = PokeAccess::RebornVrLogic::BOARDS.last
    assert_equal 785, map
    goal.each { |id, x| place(id, x, 90 + id, "Tuner") }
    menu = [TestCmd.new(102, [["See Clues", "Check Solution"], 0], 0), TestCmd.new(402, [0, "See Clues"], 0),
            TestCmd.new(101, ["That's all."], 1), TestCmd.new(402, [1, "Check Solution"], 0),
            TestCmd.new(122, [613, 613, 0, 0, 5], 1), TestCmd.new(404, [], 0), TestCmd.new(0, [], 0)]
    place(checker, 25, 75, "Bennett")
    int = $game_system.map_interpreter
    int.instance_variable_set(:@event_id, checker)
    chosen = lambda { PokeAccess::Puzzles::Answers.right_option(int, menu, 0) }
    $game_variables[613] = 4
    PokeAccess::Config.puzzle_assist = true
    assert_equal({ :var => 613, :value => 5 }, PokeAccess::RebornVrLogic.solving(gate, goal))
    World.next_frame
    assert_equal "Check Solution", chosen.call
    $game_map.events[87].x += 1
    assert_nil PokeAccess::RebornVrLogic.solving(gate, goal)
    assert_nil chosen.call
  end

  test "a cart whose page turns its own self switch on is followed down that branch, off the map" do
    on_map(784, 95, 62)
    ride = TestPage.new(:trigger => 4, :sprite => "minecart1", :condition => { :self_switch_valid => true, :self_switch_ch => "A" },
                        :list => [
                          TestCmd.new(355, ["hookBeforeMineCart"]),
                          TestCmd.new(123, ["B", 1]),
                          TestCmd.new(209, [-1, moves(12)]),
                          TestCmd.new(209, [-1, moves(4, 4)]),
                          TestCmd.new(123, ["B", 0]),
                          TestCmd.new(111, [2, "B", 0], 0),
                          TestCmd.new(201, [0, 786, 121, 43, 0, 0], 1),
                          TestCmd.new(412, [], 0),
                          TestCmd.new(0, [])
                        ])
    use = TestPage.new(:trigger => 0, :sprite => "minecart1", :list => [TestCmd.new(123, ["A", 0]), TestCmd.new(0, [])])
    cart = TestGameEvent.new(:id => 132, :x => 95, :y => 61, :name => "Cart4", :pages => [use, ride], :active_page => use)
    $game_map.events[132] = cart
    World.next_frame
    PokeAccess::Config.puzzle_assist = true
    assert_equal "{rbc2_cart_away name={rbc2_cart}}", PokeAccess::Puzzles.piece_name(cart)
  end

  test "A minecart is named by its load, and the assist says where it would go with the levers as they stand" do
    on_map(790, 61, 46)
    cart = place_cart(41, 58, 52)
    assert_equal "{rbc2_cart}", PokeAccess::Puzzles.piece_name(cart)
    PokeAccess::Config.puzzle_assist = true
    assert_equal "{rbc2_cart_takes name={rbc2_cart} where=3 {dir_left}, 2 {dir_up}}", PokeAccess::Puzzles.piece_name(cart)
    $game_switches[1160] = true
    assert_equal "{rbc2_cart_takes name={rbc2_cart} where=4 {dir_right}, 3 {dir_up}}", PokeAccess::Puzzles.piece_name(cart)
    $game_variables[503] = 1
    assert_equal "{rbc2_cart_takes name={rbc2_cart} where=1 {dir_down}}", PokeAccess::Puzzles.piece_name(cart)
    $game_variables[503] = 2
    assert_equal "{rbc2_cart_still name={rbc2_cart}}", PokeAccess::Puzzles.piece_name(cart)
    cart.character_name = "minecart3"
    assert_equal "{rbc2_cart_still name={rbc2_cart_blast}}", PokeAccess::Puzzles.piece_name(cart)
  end

  test "A lever says whether its switch is on" do
    on_map(790, 56, 41)
    off = TestPage.new(:trigger => 0, :list => [TestCmd.new(121, [1160, 1160, 0]), TestCmd.new(0, [])])
    on = TestPage.new(:trigger => 0, :condition => { :switch1_valid => true, :switch1_id => 1160 },
                      :list => [TestCmd.new(121, [1160, 1160, 1]), TestCmd.new(0, [])])
    lever = TestGameEvent.new(:id => 33, :x => 57, :y => 41, :name => "EV033", :pages => [off, on], :active_page => off)
    $game_map.events[33] = lever
    World.next_frame
    assert_equal "{rbc2_lever_off}", PokeAccess::Puzzles.piece_name(lever)
    $game_switches[1160] = true
    assert_equal "{rbc2_lever_on}", PokeAccess::Puzzles.piece_name(lever)
  end

  test "A key crystal says once its switch is on" do
    on_map(804, 43, 63)
    crystal = place(27, 43, 62, "EV027")
    assert_equal "{rbc2_crystal}", PokeAccess::Puzzles.piece_name(crystal)
    $game_switches[1218] = true
    assert_equal "{rbc2_crystal_on}", PokeAccess::Puzzles.piece_name(crystal)
  end

  test "Decidueye's arrow is said once a shot as it falls down the player's column" do
    rooms = PokeAccess::RebornVrGemRooms
    on_map(805, 30, 40)
    arrow = place(102, 0, 1, "Arrow")
    assert_empty spoken { rooms.tick }
    arrow.x = 31
    arrow.y = 22
    assert_empty spoken { rooms.tick }
    arrow.x = 30
    assert_equal ["{rbc2_emerald_arrow}"], spoken { rooms.tick }
    arrow.y = 30
    assert_empty spoken { rooms.tick }
    arrow.x = 0
    arrow.y = 1
    rooms.tick
    arrow.x = 30
    arrow.y = 22
    assert_equal ["{rbc2_emerald_arrow}"], spoken { rooms.tick }
    arrow.x = 0
    arrow.y = 1
    rooms.tick
    PokeAccess::Config.puzzle_assist = true
    arrow.x = 30
    arrow.y = 22
    assert_equal ["{rbc2_emerald_arrow}. {rb3_dodge_column}"], spoken { rooms.tick }, "the dodge, with the assist alone"
  end

  test "The Amethyst Room lists the flashing crystal and counts the broken ones up to five" do
    on_map(806, 30, 30)
    $game_variables[520] = 3
    World.next_frame
    assert_includes listed, [35, 32, "{rbc2_amethyst_crystal}"]
    assert_includes info_key, "rbc2_amethyst_count"
    $game_variables[520] = 5
    World.next_frame
    assert_includes listed, [26, 47, "{rbc2_amethyst_crystal}"]
    assert_equal 2, PokeAccess::RebornVrGemRooms.broken
    $game_variables[520] = 9
    assert_equal 5, PokeAccess::RebornVrGemRooms.broken
    World.next_frame
    refute(listed.any? { |t| t[2] == "{rbc2_amethyst_crystal}" })
  end

  test "with the assist, the orb is waited for where its own steps take it over the crystal, from any side" do
    rooms = PokeAccess::RebornVrGemRooms
    on_map(806, 30, 30)
    gardevoir = place(35, 20, 27, "Gardevoir Event", "", "pkmn_gardevoir")
    orb = place(37, 0, 1, "GameShadow-below", "", "shadow4")
    $game_variables[520] = 3
    World.next_frame
    refute(listed.any? { |t| t[2] == "{rbn_orb_stand}" })
    PokeAccess::Config.puzzle_assist = true
    World.next_frame
    assert_includes listed, [36, 33, "{rbn_orb_stand}"], "from Gardevoir's side while the orb has yet to set out"
    assert_includes info_key, "{rbc2_amethyst_hint x=36 y=33}"
    gardevoir.x = 60
    assert_equal [34, 33], rooms.orb_stand
    [-9, -4, -1, 0, 1, 5].each do |dx|
      [-7, -3, -1, 0, 2, 8].each do |dy|
        next if dx.abs + dy.abs < 2
        orb.x = 35 + dx
        orb.y = 33 + dy
        assert_includes orb_path([35 + dx, 32 + dy], rooms.orb_stand), [35, 32], "from #{dx}, #{dy}"
      end
    end
    $game_variables[520] = 8
    assert_nil rooms.orb_hint
  end

  # The tiles the orb goes over to reach the player at a tile, by the Controller's rule: down or up while that distance is
  # the longer one, else sideways.
  def orb_path(from, to)
    x, y = from
    out = [from]
    until [x, y] == to
      h = to[0] - x
      v = to[1] - y
      v.abs > h.abs ? y += v <=> 0 : x += h <=> 0
      out.push([x, y])
    end
    out
  end

  test "Labradorra's foes are named by species, and the assist says which is nearest the chest" do
    on_map(779, 26, 50)
    blaziken = place(78, 25, 70, "5-Blaziken", "text", "pkmn_blaziken")
    knight = place(88, 30, 45, "4-KnightA", "text", "trchar148")
    assert_equal "Blaziken", PokeAccess::Puzzles.piece_name(blaziken)
    assert_equal "{rbc2_labradorra_knight}", PokeAccess::Puzzles.piece_name(knight)
    refute_includes info_key, "rbc2_labradorra_nearest"
    PokeAccess::Config.puzzle_assist = true
    line = "{rbc2_labradorra_nearest n=5 name={rbc2_labradorra_knight} where=4 {dir_right}, 5 {dir_up}}"
    assert_includes info_key, line
    $game_switches[1098] = true
    refute_includes info_key, "rbc2_labradorra_nearest"
  end

  test "The Glass Workstation's floor is named until Rock Smash breaks it into a hole" do
    on_map(732, 58, 28)
    glass = place(52, 58, 27, "Glass")
    assert_equal "{rbc2_glass_floor}", PokeAccess::Puzzles.piece_name(glass)
    $game_self_switches[[732, 52, "A"]] = true
    assert_equal "{rbc2_glass_hole}", PokeAccess::Puzzles.piece_name(glass)
  end

  private

  # Makes I18n.t answer each key and its values as "{key name=value ...}", so what the puzzles say is compared by its
  # keys and values rather than by the text of a language.
  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :rbc2_kept_t, :t)
    i18n.send(:define_method, :t) do |key, vars = nil|
      parts = [key.to_s] + (vars || {}).map { |k, v| "#{k}=#{v}" }.sort
      "{#{parts.join(' ')}}"
    end
  end

  # Gives I18n.t back its own body.
  def unkeyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :t, :rbc2_kept_t)
    i18n.send(:remove_method, :rbc2_kept_t)
  end

  def place(id, x, y, name, text = "text", sprite = "")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(101, [text]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  # A cart shaped as map 790's fourth: from station 0 up three with the player, then left three to station 1 with lever
  # 1160 off or right three to station 2 with it on; past the branches the player jumps out, down at station 1 (read as
  # the page has just set it), ahead elsewhere.
  def place_cart(id, x, y)
    use = TestPage.new(:trigger => 0, :sprite => "minecart1", :list => [TestCmd.new(123, ["A", 0]), TestCmd.new(0, [])])
    ride = TestPage.new(:trigger => 4, :sprite => "minecart1", :condition => { :self_switch_valid => true, :self_switch_ch => "A" },
                        :list => [
                          TestCmd.new(355, ["hookBeforeMineCart"]),
                          TestCmd.new(209, [-1, moves(12)]),
                          TestCmd.new(111, [1, 503, 0, 0, 0], 0),
                          TestCmd.new(209, [0, moves(4, 4, 4)], 1),
                          TestCmd.new(209, [-1, moves(4, 4, 4)], 1),
                          TestCmd.new(111, [0, 1160, 0], 1),
                          TestCmd.new(209, [0, moves(3, 3, 3)], 2),
                          TestCmd.new(209, [-1, moves(3, 3, 3)], 2),
                          TestCmd.new(122, [503, 503, 0, 0, 2], 2),
                          TestCmd.new(411, [], 1),
                          TestCmd.new(209, [0, moves(2, 2, 2)], 2),
                          TestCmd.new(209, [-1, moves(2, 2, 2)], 2),
                          TestCmd.new(122, [503, 503, 0, 0, 1], 2),
                          TestCmd.new(412, [], 1),
                          TestCmd.new(411, [], 0),
                          TestCmd.new(412, [], 0),
                          TestCmd.new(111, [1, 503, 0, 1, 0], 0),
                          TestCmd.new(209, [-1, moves(16, 12)], 1),
                          TestCmd.new(411, [], 0),
                          TestCmd.new(209, [-1, moves(12)], 1),
                          TestCmd.new(412, [], 0),
                          TestCmd.new(0, [])
                        ])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "Cart3", :pages => [use, ride], :active_page => use)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  def moves(*codes)
    TestMoveRoute.new(codes.map { |c| TestMoveCmd.new(c) } + [TestMoveCmd.new(0)])
  end

  def spoken
    SpeakCapture.clear
    yield
    SpeakCapture.lines
  end

  def info_key
    PokeAccess::Info.map_text.to_s
  end

  def listed
    PokeAccess::Puzzles.category_targets.select { |tg| tg.is_a?(PokeAccess::Locator::SurfaceTarget) }
                       .map { |tg| [tg.x, tg.y, tg.name] }
  end
end
