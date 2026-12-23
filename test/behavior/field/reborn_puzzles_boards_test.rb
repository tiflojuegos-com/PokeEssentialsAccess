# Pokemon Reborn's boards, columns and crystals (games/reborn/puzzles/): the New World Helix, the Distorted Space, the
# Chrysolia Deepwoods' raised platforms, the Ametrine Core and the railnet's switches. Without the assist, what the screen
# shows; with it, the way, each plan played out by the rules the maps' events follow.
class RebornPuzzlesBoardsTest < PokeAccessTest
  def setup
    super
    keyed
    Harness.load_puzzles("reborn")
  end

  def teardown
    unkeyed
    super
  end

  test "a Helix crystal is said by the colour it is drawn in, and the plan leaves the nine changed" do
    helix = PokeAccess::RebornHelix
    on_map(887, 84, 70)
    $game_variables[664] = 3
    $game_switches[1841] = $game_switches[1849] = true
    corner = place(173, 82, 63, "WCrystal1")
    middle = place(177, 84, 65, "WCrystal5")
    assert_equal "{rbn_hx_black col=1 row=1}", PokeAccess::Puzzles.piece_name(corner)
    assert_equal "{rbn_hx_white col=2 row=2}", PokeAccess::Puzzles.piece_name(middle)
    assert_includes info_key, "{rbn_hx_board_light"
    refute_includes info_key, "rbn_hx_plan"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{rbn_hx_plan"
    [:light, :dark].each do |board|
      $game_switches[1834] = $game_switches[1835] = true
      first = helix::BOARDS[board][1]
      helix.plan(board).dup.each do |use|
        helix.changes(use).each { |i| $game_switches[first + i] = !$game_switches[first + i] }
      end
      assert_equal [true] * 9, helix.state(board), board.to_s
      assert_equal [], helix.plan(board)
    end
    assert_includes info_key, "{rbn_hx_other}"
  end

  test "each Helix board's plan is kept while it stands, whichever board is asked in between" do
    helix = PokeAccess::RebornHelix
    on_map(887, 84, 70)
    $game_switches[1841] = true
    light, dark = [:light, :dark].map { |board| helix.plan(board) }
    assert_same light, helix.plan(:light)
    assert_same dark, helix.plan(:dark)
    $game_switches[1842] = true
    refute_same light, helix.plan(:light), "a crystal used has it worked out again"
  end

  test "a Helix crystal changes the ones its event changes" do
    helix = PokeAccess::RebornHelix
    assert_equal [0, 1, 3], helix.changes(0)
    assert_equal [1, 3, 4, 5, 7], helix.changes(4)
    assert_equal [5, 7, 8], helix.changes(8)
  end

  test "the Distorted Space's plan takes the centre from black to white, and off it the door starts the columns over" do
    towers = PokeAccess::RebornDistorted
    on_map(890, 53, 27)
    $game_variables[651] = 8
    columns([-2] * 5, [0] * 5, [2] * 5)
    assert_includes info_key, "{rbn_di_columns"
    refute_includes info_key, "rbn_di_use"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{rbn_di_use_centre left=13}"
    towers::PLAN.each { |move| columns(*towers.after(towers.columns, move)) }
    assert_equal [-2, -1, 0, 1, 2], towers.column(towers::CENTRE)
    columns([-2] * 5, [1] * 5, [2] * 5)
    assert_includes info_key, "{rbn_di_restart}"
    $game_variables[651] = 10
    refute_includes info_key, "rbn_di_"
  end

  test "the Distorted Space's plaques are named on each of its maps" do
    [[890, 253, 249], [891, 249, 253]].each do |map, plaque, other|
      on_map(map, 53, 27)
      assert_equal "{rbn_di_plaque}", PokeAccess::Puzzles.piece_name(place(plaque, 45, 25, "EV#{plaque}"))
      assert_nil PokeAccess::Puzzles.piece_name(place(other, 46, 133, "EV#{other}"))
    end
  end

  test "the columns are said once the event that repainted them is over" do
    on_map(890, 53, 27)
    $game_variables[651] = 8
    columns([-2] * 5, [0] * 5, [2] * 5)
    PokeAccess::RebornDistorted.say_change
    assert_equal [], frame { PokeAccess::RebornDistorted.say_change }
    columns([-2] * 5, [1] * 5, [2] * 5)
    assert_includes frame { PokeAccess::RebornDistorted.say_change }.join(" "), "{rbn_di_columns"
  end

  test "each Deepwoods pillar says whether its platform is raised, and the crossing asks for the six" do
    on_map(840, 88, 45)
    $game_variables[588] = 18
    pillar = place(112, 87, 44, "EV112")
    platform = place(105, 87, 37, "smallplat3-bottom", "cracks1")
    assert_equal "{rbn_di_pillar_down n=3}", PokeAccess::Puzzles.piece_name(pillar)
    assert_equal "{rbn_di_platform_down n=3}", PokeAccess::Puzzles.piece_name(platform)
    $game_switches[1388] = true
    assert_equal "{rbn_di_platform_up n=3}", PokeAccess::Puzzles.piece_name(platform)
    refute_includes info_key, "rbn_di_platform_hint"
    PokeAccess::Config.puzzle_assist = true
    assert_equal "{rbn_di_pillar_switch_up n=3}", PokeAccess::Puzzles.piece_name(pillar)
    assert_includes info_key, "{rbn_di_platform_hint}"
    (1386..1391).each { |s| $game_switches[s] = true }
    refute_includes info_key, "rbn_di_platform_hint"
  end

  test "an Ametrine Core crystal goes by its colour, and what it changed is said with the nearest place" do
    on_map(870, 123, 41)
    $game_variables[631] = 4
    crystal = place(29, 123, 40, "EV029")
    gone = TestPage.new(:trigger => 0, :condition => { :switch1_valid => true, :switch1_id => 1694 })
    [[37, 122, 38], [40, 30, 38]].each do |id, x, y|
      rock = TestPage.new(:trigger => 0, :sprite => "cracks2")
      $game_map.events[id] = TestGameEvent.new(:id => id, :x => x, :y => y, :name => "EV#{id}", :pages => [rock, gone],
                                               :active_page => rock)
    end
    frame
    assert_equal "{rbn_he_red}", PokeAccess::Puzzles.piece_name(crystal)
    refute_includes info_key, "rbn_he_hint"
    $game_switches[1694] = true
    assert_includes frame.join(" "), "{rbn_he_red_done where=1 {dir_left}, 3 {dir_up}}"
    assert_equal "{rbn_he_red_used}", PokeAccess::Puzzles.piece_name(crystal)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{rbn_he_hint blue=7 red=3}"
    $game_variables[631] = 5
    refute_includes info_key, "rbn_he_"
  end

  test "each switch of the railnet's trains goes by its number" do
    on_map(PokeAccess::RebornRailnet::MAP, 5, 5)
    ids = PokeAccess::RebornRailnet::LEVERS.map { |lv| lv[0] }
    levers = [0, 11].map { |k| place(ids[k], 6 + k, 6, "L#{k + 1}", "lever") }
    assert_equal ["{rbf_rail_lever n=1}", "{rbf_rail_lever n=12}"], levers.map { |ev| PokeAccess::Puzzles.piece_name(ev) }
  end

  private

  # Makes I18n.t answer each key and its values as "{key name=value ...}", so what the puzzles say is compared by its
  # keys and values rather than by the text of a language.
  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :rbn_kept_t, :t)
    i18n.send(:define_method, :t) do |key, vars = nil|
      parts = [key.to_s] + (vars || {}).map { |k, v| "#{k}=#{v}" }.sort
      "{#{parts.join(' ')}}"
    end
  end

  # Gives I18n.t back its own body.
  def unkeyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :t, :rbn_kept_t)
    i18n.send(:remove_method, :rbn_kept_t)
  end

  # Sets the three columns, each from its bottom plate up.
  def columns(left, centre, right)
    [left, centre, right].each_with_index do |plates, c|
      plates.each_with_index { |shade, i| $game_variables[676 + c * 5 + i] = shade }
    end
  end

  def on_map(id, x, y)
    $game_map.map_id = id
    $game_player.x = x
    $game_player.y = y
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  def place(id, x, y, name, sprite = "")
    page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(101, ["text"]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    PokeAccess::World::Mechanics.forget
    World.next_frame
    ev
  end

  def frame
    SpeakCapture.clear
    yield if block_given?
    World.next_frame
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  def info_key
    PokeAccess::Info.map_text.to_s
  end
end
