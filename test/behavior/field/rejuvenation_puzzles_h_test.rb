# Rejuvenation's drawn floor plates and typed answers: the V.G.C.R.'s laboratory, Madelis' lasers, Cubi Maximus' slabs,
# Aquamarine Ruins, the buttons and books no event name tells, and what the entries several texts open take.
class RejuvenationPuzzlesHTest < PokeAccessTest
  include PuzzleMapHelpers

  include TypedEntries

  SWITCHES = [1134, 1317, 1318, 1319, 1320, 1558, 1559, 1560, 1561, 1783, 1923, 2092]
  VARS = [216, 396, 629, 685, 698, 419, 420, 616, 750, 911]

  # An interpreter running an event's list at a command.
  class Asking
    def initialize(list, index, id); @list, @index, @event_id = list, index, id; end
    def running?; true; end
  end

  def setup
    super
    keyed
    Harness.load_puzzles("rejuvenation")
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    unkeyed
    super
  end

  test "the V.G.C.R.'s lasers and plates are said by the colours drawn, a plate grey once stepped on" do
    on_map(153, 40, 60)
    laser = place(49, 46, 53, "Red Gate", 0, "object_madelisgate_1")
    plate = place(66, 55, 56, "EV066", 1)
    assert_equal ["{rjv_laser_blue}", "{rjv_plate_red_green}"], [laser, plate].map { |ev| PokeAccess::Puzzles.piece_name(ev) }
    $game_self_switches[[153, 66, "A"]] = true
    assert_equal "{rj_madelis_plate_grey}", PokeAccess::Puzzles.piece_name(plate)
  end

  test "Madelis' lasers are said by the colour drawn, whatever their editor name, in the lists and beside the player" do
    on_map(124, 13, 27)
    drawn = { 6 => "Red Gate 1", 5 => "Blue Gate 1", 74 => "Yellow Gate", 53 => "GrGateFinal", 65 => "Impass" }
    lasers = drawn.map { |id, name| place(id, id, 20, name, 0, "object_madelisgate") }
    colours = %w[red blue green yellow yellow].map { |c| "{rjv_laser_#{c}}" }
    assert_equal colours, lasers.map { |ev| PokeAccess::Puzzles.piece_name(ev) }
    $game_player.x, $game_player.y = 74, 21
    assert_includes frame, "{rjv_laser_green}, {side_up}"
  end

  test "the laboratory's order of plates opens each capsule's way, and is said with the assist alone and inside alone" do
    red, blue, green, yellow = 1558, 1559, 1560, 1561
    flips = { 35 => [red], 36 => [red, yellow], 43 => [blue], 51 => [red, blue, green], 61 => [red, yellow], 66 => [red, green] }
    lit = lambda { |ids| ids.map { |id| flips[id] }.flatten.group_by { |s| s }.select { |_s, all| all.length.odd? }.keys.sort }
    assert_equal [green, yellow], lit.call([36, 43, 36, 51, 61]), "red out, yellow lit, green lit"
    assert_equal [], lit.call([36, 43, 36, 51, 61, 61, 35, 35, 66])
    on_map(153, 40, 60)
    refute_includes info_key, "{rjv_lab_hint}"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{rjv_lab_hint}"
    $game_player.x = 10
    refute_includes info_key, "{rjv_lab_hint}"
  end

  test "Cubi Maximus tells which slabs are lit and how many, once Regirock is called" do
    on_map(135, 11, 22)
    slab = place(31, 9, 21, "EV031", 1)
    crystal = place(30, 11, 19, "EV030", 0, "object_darchlightcrystals")
    $game_variables[750] = 11
    refute_includes info_key, "rjv_slabs_lit"
    assert_nil PokeAccess::Puzzles.piece_name(crystal), "the crystal still stands on its slab"
    $game_variables[750] = 12
    assert_equal "{rjv_slab}", PokeAccess::Puzzles.piece_name(crystal)
    $game_variables[216] = 3
    assert_equal "{rjv_slab}", PokeAccess::Puzzles.piece_name(slab)
    assert_includes info_key, "rjv_slabs_lit"
    refute_includes info_key, "{rjv_slabs_hint}"
    $game_self_switches[[135, 31, "A"]] = true
    assert_equal "{rjv_slab_lit}", PokeAccess::Puzzles.piece_name(slab)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "{rjv_slabs_hint}"
  end

  test "Aquamarine Ruins lists the plates left to press and counts those down" do
    on_map(598, 13, 24)
    place(1, 13, 21, "EV001", 1)
    assert_includes listed, [13, 21, "{rjv_plate_orange}"]
    $game_variables[616] = 1
    assert_includes info_key, "rjv_plates_pressed"
    $game_self_switches[[598, 1, "A"]] = true
    PokeAccess::World::Mechanics.forget
    World.next_frame
    refute_includes listed, [13, 21, "{rjv_plate_orange}"]
  end

  test "buttons, books and cylinders drawn with a tile are listed until they are used" do
    on_map(667, 22, 50)
    place(31, 20, 50, "EV031", 1)
    assert_includes listed, [20, 50, "{rjv_button_red}"]
    $game_variables[911] = 19
    refute_includes listed, [20, 50, "{rjv_button_red}"]
    on_map(418, 60, 43)
    place(29, 60, 42, "5")
    assert_includes listed, [60, 42, "{rem_o_book}"]
    $game_self_switches[[418, 29, "A"]] = true
    refute_includes listed, [60, 42, "{rem_o_book}"]
    on_map(395, 8, 56)
    place(27, 8, 55, "EV027")
    assert_includes listed, [8, 55, "{rjv_cylinder}"]
  end

  test "the school's hollow walls and the cloaked thief are kept off the lists without the assist, and named with it" do
    on_map(160, 17, 25)
    $game_variables[685] = 27
    wall = place(34, 17, 24, "EV034")
    assert PokeAccess::Puzzles.hidden_event?(wall)
    assert_includes info_key, "rjv_holes"
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    refute PokeAccess::Puzzles.hidden_event?(wall)
    assert_includes listed, [17, 24, "{rjv_hollow_wall}"]
    on_map(94, 14, 149)
    thief = place(85, 14, 148, "EV085", 0, "trchar147_1")
    assert PokeAccess::Puzzles.hidden_event?(thief)
    $game_variables[698] = 1
    PokeAccess::Caches.reset_all
    World.next_frame
    refute PokeAccess::Puzzles.hidden_event?(thief)
  end

  test "the apartments' hidden keys are named with the assist alone, while they are there" do
    on_map(196, 37, 59)
    place(13, 37, 58, "EV013")
    refute_includes listed, [37, 58, "{rjv_hidden_key}"]
    PokeAccess::Config.puzzle_assist = true
    PokeAccess::Caches.reset_all
    assert_includes listed, [37, 58, "{rjv_hidden_key}"]
    $game_variables[629] = 1
    refute_includes listed, [37, 58, "{rjv_hidden_key}"]
  end

  test "the quiz shows' right option is the one that marks the answer, and the library's the one that ends the quiz" do
    marks = lambda { |v| [TestCmd.new(122, [1, 1, 0, 0, v], 1)] }
    on_map(339, 67, 42)
    assert_equal "Rule 43", option(95, ["Rule 6", "Rule 34", "Rule 43", "Rule 22"], [0, 0, 1, 0].map { |v| marks.call(v) })
    on_map(336, 61, 66)
    assert_equal "Bug", option(80, %w[Rock Grass Bug], [0, 0, 1].map { |v| marks.call(v) })
    assert_nil option(80, %w[Yes Maybe], [1, 1].map { |v| marks.call(v) }), "any of them does"
    on_map(204, 30, 44)
    assert_equal "Goldenleaf Area", option(61, ["Goldenleaf Area", "Gearen Area"], [[TestCmd.new(123, ["A", 0], 1)], []])
  end

  test "a question that comes back until it is answered right gives its answer after it, with the assist alone" do
    list = [TestCmd.new(101, ["HENRY: So what were your findings?"]), TestCmd.new(102, [["The Library is intact. ", "What?"], 0]), TestCmd.new(0, [])]
    ask = lambda do
      place(23, 20, 20, "Henry")
      PokeAccess::Puzzles::Reach.forget
      PokeAccess::Puzzles::Reach.before_text(Asking.new(list, 0, 23))
      PokeAccess.take_tail
    end
    on_map(304, 20, 21)
    assert_equal "", ask.call.to_s
    PokeAccess::Config.puzzle_assist = true
    assert_equal "{puzzle_answer a=The Library is intact.}", ask.call
  end

  test "an entry several texts open is answered with what its event takes, with the assist alone" do
    vitus = entry_screen("$Execute").concat(compared("$Execute", "AELITA", "REN", "MARIANETTE", "MELIA", "ERIN", "ME"))
    assert_equal [], heard_on(639, 64, vitus, false)
    assert_equal ["Respuesta: MARIANETTE, MELIA, ERIN, ME"], heard_on(639, 64, vitus)
    assert_equal ["Respuesta: MARIANETTE, MELIA, ERIN, CRESCENT, NARCISSA, GEARA, ME"],
                 heard_on(639, 64, vitus) { $game_variables[396], $game_switches[1134], $game_switches[1783] = 10, true, true }
    assert_equal ["Respuesta: NIM"], heard_on(285, 54, entry_screen("$NimName").concat(compared("$NimName", "NIM", "NYMIERA", "STORM 9")))
    meant = entry_screen("$MRenegade").concat(compared("$MRenegade", "M2", "AMBER"))
    assert_equal ["Respuesta: M2"], heard_on(622, 20, meant)
  end

  test "Eizen's three questions are answered each with its own, though the pages take a wrong word for each too" do
    asked = [%w[AKORA\ SHORE EVERGREEN], %w[SUMMER WINTER], %w[EAST NORTH]]
    list = asked.map { |words| entry_screen("$AronyaQ").concat(compared("$AronyaQ", *words)) }.flatten
    assert_equal ["Respuesta: AKORA SHORE", "Respuesta: SUMMER", "Respuesta: EAST"], heard_on(433, 10, list)
  end

  test "Volcanion's terminal says the executive's id as it asks for it" do
    list = [TestCmd.new(102, [["SHUT DOWN", "TRANSFER", "FEED"], 0])].concat(entry_screen("$Volcshut", "Enter Executive ID"))
    assert_equal ["Respuesta: XE089321"], heard_on(153, 30, list.concat(compared("$Volcshut", "XE089321")))
  end

  private

  # What is heard, in the mod's own words, as a page of event id opens its text entries on a map, once the block sets it.
  def heard_on(map, id, list, assist = true)
    on_map(map, 20, 21)
    place(id, 20, 20, "EV%03d" % id)
    yield if block_given?
    PokeAccess::Config.puzzle_assist = assist
    unkeyed
    heard(list, id)
  ensure
    keyed
  end

  # Makes I18n.t answer each key and its values as "{key name=value ...}", so what the puzzles say is compared by its
  # keys and values rather than by the text of a language.
  def keyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :rjv_kept_t, :t)
    i18n.send(:define_method, :t) do |key, vars = nil|
      parts = [key.to_s] + (vars || {}).map { |k, v| "#{k}=#{v}" }.sort
      "{#{parts.join(' ')}}"
    end
  end

  # Gives I18n.t back its own body.
  def unkeyed
    i18n = PokeAccess::I18n.singleton_class
    i18n.send(:alias_method, :t, :rjv_kept_t)
    i18n.send(:remove_method, :rjv_kept_t)
  end

  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  # The option right_choice picks of a menu on event id, its page made of the options and each one's commands.
  def option(id, options, branches)
    list = [TestCmd.new(102, [options, 2], 0)]
    branches.each_with_index { |cmds, i| list.push(TestCmd.new(402, [i, options[i]], 0)).concat(cmds).push(TestCmd.new(0, [], 1)) }
    place(id, 20, 20, "EV%03d" % id)
    PokeAccess::Puzzles::Answers.right_option(Asking.new(list.push(TestCmd.new(404, [], 0)), 0, id), list, 0)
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

  def listed
    PokeAccess::Puzzles.category_targets.select { |tg| tg.is_a?(PokeAccess::Locator::SurfaceTarget) }
                       .map { |tg| [tg.x, tg.y, tg.name] }
  end
end
