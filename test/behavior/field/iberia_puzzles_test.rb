# Iberia's puzzles (games/iberia/puzzles/) on the shipped profile, over events shaped like the game's: the Diglett of
# Murcia, the bull run of Pamplona, the corner tiles of Seville, Valencia's Slugma, Barcelona's statues, the doors of
# Valladolid, the smoke of Bilbao, the walls of Merida, the questions of Lisbon, Santiago's dark path, the Alhambra's
# fountains, the Balearic and Galician caves, the Palmeral, the Leonese castle and the passwords and consoles of Team
# Talante's base and Hilario's lab. Without the puzzle assist the room and what shows are heard; with it, the hints,
# the counts, the way on, the right options and the timed step.
class IberiaPuzzlesTest < PokeAccessTest
  MAPS = [21, 35, 41, 42, 72, 75, 76, 90, 91, 100, 121, 122, 123, 144, 145, 147, 168, 186, 188, 211, 212, 220]
  SWITCHES = [33, 55, 78, 79, 80, 82, 83, 120, 121, 123, 125, 137, 155, 156, 157, 177, 212, 213, 214, 215, 226, 227, 228, 229,
              230, 248, 249, 282, 283, 284, 288, 301, 311]
  VARS = [35, 106]

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    PokeAccess::IberiaMurciaGym.reset
    PokeAccess::IberiaCue.reset
    $game_switches[PokeAccess::IberiaEncierro::RUN] = false
    PokeAccess::IberiaEncierro.tick
    super
  end

  test "Murcia names its Diglett and says the step's moment with the assist alone, one round's frames after it peeks out" do
    on_map(21, 2, 22)
    put(12, 3, 21, :sprite => "050")
    assert_equal [t(:ib_murcia_rule)], frame
    assert_equal [[3, 21, t(:ib_murcia_diglett)]], listed
    gym = PokeAccess::IberiaMurciaGym
    assert_equal [], pulses(gym, 3, 311), "nothing without the assist"
    trap_event = put(gym::TRAP_EVENTS[0], 3, 20, :sprite => "", :list => [TestCmd.new(201, [0, 21, 12, 27]), TestCmd.new(0, [])])
    assert PokeAccess::Locator.hidden?(trap_event), "no passage to the start in the lists"
    PokeAccess::Config.puzzle_assist = true
    gym.reset
    lead = gym.lead
    $game_switches[311] = false
    side = t(:puzzle_track_rel, :label => t(:ib_murcia_trap), :dist => "1 #{t(:dir_up)}")
    assert_equal [side], pulses(gym, 1, 311), "which side the step is on, on coming beside it"
    PokeAccess::IberiaCue.reset
    $game_switches[311] = true
    heard = pulses(gym, lead + gym::SLACK + 4, 311)
    assert_equal [t(:ib_go)], heard, "once a round"
    $game_switches[311] = false
    pulses(gym, 2, 311)
    $game_switches[311] = true
    gym.tick
    early = SpeakCapture.lines.dup
    assert_empty early.select { |l| l == t(:ib_go) }, "not as it peeks out" if lead > 0
    $game_player.x = 6
    gym.reset
    $game_switches[311] = false
    pulses(gym, 1, 311)
    $game_switches[311] = true
    assert_equal [], pulses(gym, gym::ROUND, 311), "nothing away from a trap tile"
    $game_switches[33] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Murcia ticks the nearest Diglett high as it peeks out and low as it hides, with no assist" do
    on_map(21, 2, 22)
    put(12, 3, 21, :sprite => "050")
    gym = PokeAccess::IberiaMurciaGym
    gym.reset
    ticks = gauges do
      gym.tick
      $game_switches[311] = true
      gym.tick
      gym.tick
      $game_switches[311] = false
      gym.tick
    end
    assert_equal [1.0, 0.0], ticks
    $game_player.y = 30
    assert_equal [], gauges { $game_switches[311] = true; gym.tick }, "nothing far from the hole"
  end

  test "Murcia times the step at the game's frame rate, and with the turbo says the hidden half is too short" do
    on_map(21, 2, 22)
    put(12, 3, 21, :sprite => "050")
    PokeAccess::Config.puzzle_assist = true
    gym = PokeAccess::IberiaMurciaGym
    at_rate(40) do
      assert_equal 3, gym.lead, "3 frames to turn, 8 walking, 1 to the check and 16 of reaction are checked mid-hidden at 40 fps"
      assert gym::OUT / 2.0 / 40 - gym::MARGIN >= 0
    end
    at_rate(130) do
      gym.reset
      heard = pulses(gym, 1, 311)
      $game_switches[311] = true
      heard += pulses(gym, gym::ROUND, 311)
      assert_equal [t(:ib_murcia_turbo)], heard.reject { |l| l == t(:puzzle_track_rel, :label => t(:ib_murcia_trap), :dist => "1 #{t(:dir_up)}") }
    end
  end

  test "The bull run lists its finish while it runs and says the nearest Tauros as it comes a band closer" do
    on_map(100, 10, 8)
    put(33, 10, 2, :sprite => "128", :trigger => 2)
    put(52, 4, 8, :trigger => 1, :list => [TestCmd.new(121, [137, 137, 1]), TestCmd.new(0, [])])
    run = PokeAccess::IberiaEncierro
    assert_empty listed
    $game_switches[137] = true
    assert_includes listed, [4, 8, t(:ib_encierro_finish)]
    SpeakCapture.clear
    run.tick
    @events[33].y = 4
    run.tick
    assert_equal [t(:ib_encierro_bull, :where => "4 #{t(:dir_up)}")], SpeakCapture.lines
    PokeAccess::Config.puzzle_assist = true
    SpeakCapture.clear
    @events[33].y = 6
    $game_player.x = 9
    run.tick
    assert_equal [leg(5, :dir_left)], SpeakCapture.lines
    SpeakCapture.clear
    @events[33].x = 9
    $game_player.x = 8
    run.tick
    @events[33].x = 8
    run.tick
    assert_equal [t(:ib_encierro_flee, :where => "2 #{t(:dir_up)}", :leg => leg(4, :dir_left))], SpeakCapture.lines
    $game_switches[137] = false
    run.tick
  end

  test "The bull run's first leg waits behind the call that starts it, and the next ones cut in" do
    on_map(100, 10, 8)
    put(52, 4, 8, :trigger => 1, :list => [TestCmd.new(121, [137, 137, 1]), TestCmd.new(0, [])])
    PokeAccess::Config.puzzle_assist = true
    run = PokeAccess::IberiaEncierro
    run.tick
    $game_switches[137] = true
    said = [[10, 8], [10, 7]].map do |x, y|
      SpeakCapture.clear
      $game_player.x, $game_player.y = x, y
      run.tick
      SpeakCapture.log.map { |_text, interrupt| interrupt }
    end
    $game_switches[137] = false
    run.tick
    assert_equal [[false], [true]], said
  end

  test "The bull run says each leg in the order its language writes one" do
    declare_puzzles
    with_entry("loc_leg", "%{dir}: %{n}") do
      assert_equal "#{t(:dir_up)}: 2", PokeAccess::IberiaEncierro.leg_text([8, 2])
    end
  end

  test "The bull run says its start with or without the assist, and its hint with the assist once it has started" do
    on_map(100, 50, 39)
    PokeAccess::Config.puzzle_assist = true
    frame
    refute_includes info_key.to_s, t(:ib_encierro_hint), "not before the start"
    $game_switches[137] = true
    assert_equal [t(:ib_encierro_start)], frame
    assert_includes info_key.to_s, t(:ib_encierro_hint)
    $game_switches[137] = false
    PokeAccess::Config.puzzle_assist = false
    frame
    $game_switches[137] = true
    assert_equal [t(:ib_encierro_start)], frame
    refute_includes info_key.to_s, t(:ib_encierro_hint)
  end

  test "Seville lists the corner tile that leads on from each room with the assist" do
    on_map(75, 17, 30)
    { 30 => [19, 26], 34 => [27, 28], 40 => [27, 9], 48 => [2, 9], 31 => [33, 31] }.each do |id, (x, y)|
      pad(id, x, y, 75, [x, y])
    end
    assert_equal [t(:ib_sevilla_rule)], frame
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    { [17, 30] => [[19, 26]], [30, 28] => [[27, 28]], [30, 6] => [[27, 9]], [5, 6] => [[2, 9]] }.each do |at, way|
      walk_to(*at)
      assert_equal way, right_way, "from #{at.inspect}"
    end
    $game_switches[78] = true
    walk_to(17, 30)
    assert_empty right_way
  end

  test "Valencia pushes its Slugma like a boulder and, with the assist, toward the unlit falla nearest it" do
    on_map(35, 12, 24)
    slugma = put(7, 11, 24, :sprite => "218", :trigger => 1, :list => slugma_page)
    assert_equal [2, 4, 6, 8], PokeAccess::Routes::Effects.self_push_dirs(slugma).sort
    gym = PokeAccess::IberiaValenciaGym
    assert_nil gym.next_falla, "in its pen"
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key.to_s, t(:ib_valencia_hint_lever)
    $game_switches[120] = true
    assert_equal 121, gym.next_falla[0]
    assert_includes info_key.to_s, t(:ib_valencia_hint_push)
    $game_switches[121] = true
    assert_equal 123, gym.next_falla[0], "the nearest one still unlit"
    $game_switches[123] = true
    $game_switches[125] = true
    assert_nil gym.next_falla
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Barcelona's statues let the info key go once both ways are open" do
    on_map(121, 20, 26)
    put(3, 13, 29, :sprite => "quagsirestatua")
    refute_nil PokeAccess::Puzzles.info_line
    $game_switches[156] = true
    refute_nil PokeAccess::Puzzles.info_line, "the four at the back are left"
    $game_switches[157] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Barcelona's assist follows the way round the back statues fewer turns away" do
    on_map(121, 20, 26)
    gym = PokeAccess::IberiaBarcelonaGym
    { 3 => [13, 29, 2], 4 => [30, 29, 2], 5 => [18, 19, 4], 6 => [18, 23, 2], 7 => [25, 23, 4], 8 => [25, 19, 6] }.each do |id, (x, y, d)|
      put(id, x, y, :sprite => "quagsirestatua").direction = d
    end
    back = gym.goals
    assert_equal 6, back[[13, 29]]
    assert_equal 2, back[[18, 19]], "a tie keeps the first way round"
    @events[5].direction = 6
    @events[6].direction = 8
    @events[8].direction = 2
    assert_equal({ [13, 29] => 6, [30, 29] => 4, [18, 19] => 6, [25, 19] => 2, [25, 23] => 4, [18, 23] => 8 }, gym.goals)
    spec = { :targets => lambda { gym.goals } }
    assert_equal 4, PokeAccess::Puzzles.statue_goal(spec, [25, 23])
    assert_equal 2, PokeAccess::Puzzles.statue_goal({ :targets => { [1, 1] => 2 } }, [1, 1])
    $game_switches[156] = true
    $game_switches[157] = true
    assert_empty gym.goals
  end

  test "Santiago names its guides and says the fall to the basement" do
    on_map(188, 16, 33)
    put(17, 16, 28, :sprite => "083")
    assert_equal [t(:ib_santiago_rule)], frame
    assert_equal [[16, 28, t(:ib_santiago_guide)]], listed
    gym = PokeAccess::IberiaSantiagoGym
    assert_equal t(:ib_santiago_fell), gym.fell([30, 20, 188], [6, 15, 189])
    assert_nil gym.fell([6, 21, 189], [6, 15, 189])
  end

  test "The Alhambra names a dry fountain while it is dry and counts the four with the assist" do
    on_map(41, 52, 10)
    put(16, 52, 8, :trigger => 1, :list => [TestCmd.new(122, [106, 106, 1, 0, 1]), TestCmd.new(121, [55, 55, 0])])
    assert_equal [[52, 8, t(:ib_alhambra_fountain)]], listed
    refute_includes info_key.to_s, t(:ib_alhambra_fountains)
    PokeAccess::Config.puzzle_assist = true
    $game_variables[106] = 1
    assert_includes info_key.to_s, t(:ib_alhambra_fountains)
    $game_switches[55] = true
    assert_empty listed
  end

  test "Team Talante's lasers and Hilario's keypad hint at what is missing as things stand" do
    on_map(72, 26, 13)
    $game_switches[79] = true
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key.to_s, t(:ib_talante_hint_cell)
    $game_switches[80] = true
    assert_includes info_key.to_s, t(:ib_talante_hint_panel)
    $game_switches[82] = true
    assert_includes info_key.to_s, t(:ib_talante_hint_open)
    PokeAccess::Config.puzzle_assist = false
    assert_nil PokeAccess::Puzzles.info_line, "nothing without the assist"
    PokeAccess::Config.puzzle_assist = true
    $game_switches[83] = true
    assert_nil PokeAccess::Puzzles.info_line, "over once in the last room"
    on_map(147, 22, 44)
    PokeAccess::Config.puzzle_assist = true
    $game_switches[213] = true
    assert_includes info_key.to_s, t(:ib_hilario_hint_upper)
    $game_switches[212] = true
    assert_includes info_key.to_s, t(:ib_hilario_hint_papers)
    $game_switches[215] = true
    assert_includes info_key.to_s, t(:ib_hilario_hint_keypad)
  end

  test "Hilario's papers and consoles say their right Yes with the assist alone, in the game's words" do
    on_map(144, 16, 54)
    put(21, 16, 53, :list => papers_page)
    frame
    assert_nil answered(21, papers_page, 2), "nothing without the assist"
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:puzzle_answer, :a => "Sí"), answered(21, papers_page, 2)
    on_map(145, 44, 33)
    { 11 => [44, 32, 212], 15 => [42, 5, 213] }.each { |id, (x, y, sw)| put(id, x, y, :list => console_page(sw)) }
    frame
    assert_nil answered(11, console_page(212), 0)
    PokeAccess::Config.puzzle_assist = true
    yes = t(:puzzle_answer, :a => "Sí")
    assert_equal [yes, yes], [answered(11, console_page(212), 0), answered(15, console_page(213), 0)]
  end

  test "Lisbon's questions say the option that lets the player on with the assist alone" do
    on_map(220, 5, 16)
    put(8, 5, 15, :trigger => 1, :list => question_page(288))
    frame
    assert_nil answered(8, question_page(288), 0)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:puzzle_answer, :a => "Cristiano"), answered(8, question_page(288), 0)
  end

  test "Valladolid says how its doors work and hints, with the assist alone, until the Monarchs are beaten" do
    on_map(123, 24, 36)
    pad(14, 23, 29, 123, [41, 22])
    pad(15, 26, 29, 123, [24, 22])
    assert_equal [t(:ib_valladolid_rule)], frame
    assert_empty listed
    refute_includes info_key.to_s, t(:ib_valladolid_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[23, 29, t(:ib_valladolid_trap_door)], [26, 29, t(:puzzle_right_way)]], listed
    assert_includes info_key.to_s, t(:ib_valladolid_hint)
    walk_to(41, 36)
    assert_includes info_key.to_s, t(:ib_valladolid_hint_both)
    $game_switches[177] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Bilbao names its levers, and counts the levers pulled and hints with the assist alone" do
    on_map(168, 28, 54)
    { 29 => [28, 53, 226], 30 => [6, 36, 227], 31 => [6, 10, 228], 32 => [13, 10, 229] }.each do |id, (x, y, sw)|
      put(id, x, y, :sprite => "palancas", :list => [TestCmd.new(121, [sw, sw, 0]), TestCmd.new(0, [])])
    end
    assert_equal [t(:ib_bilbao_rule)], frame
    assert_includes listed, [28, 53, t(:loc_lever)]
    assert_equal [], frame { $game_switches[226] = true }, "nothing without the assist"
    refute_includes info_key.to_s, t(:ib_bilbao_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [progress(:ib_bilbao_levers, 2, 4)], frame { $game_switches[227] = true }
    assert_includes info_key.to_s, t(:ib_bilbao_hint)
  end

  test "Merida names the foot and the top of each wall the same with or without the assist" do
    on_map(212, 6, 20)
    { 15 => [6, 14], 16 => [7, 14], 27 => [6, 17], 28 => [7, 17] }.each { |id, (x, y)| put(id, x, y) }
    walls = [[6, 14, t(:ib_merida_climb_down)], [6, 17, t(:ib_merida_climb_up)]]
    assert_equal walls, listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal walls, listed
  end

  test "The Balearic Cave names its sealed way while it stays shut, and counts the rocks used with the assist alone" do
    on_map(90, 22, 9)
    { 13 => [21, 5], 14 => [21, 6], 15 => [22, 7], 16 => [23, 7], 17 => [24, 6], 18 => [24, 5] }.each do |id, (x, y)|
      put(id, x, y, :tile_id => 7312)
    end
    sealed = listed.map { |_x, _y, n| n }.uniq
    assert_equal [t(:ib_balear_sealed)], sealed
    assert_equal [], frame { $game_variables[35] = 1 }, "nothing without the assist"
    refute_includes info_key.to_s, t(:ib_balear_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [progress(:ib_balear_rocks, 2, 4)], frame { $game_variables[35] = 2 }
    assert_includes info_key.to_s, t(:ib_balear_hint)
    $game_variables[35] = 4
    assert_empty listed
    on_map(91, 10, 10)
    PokeAccess::Config.puzzle_assist = true
    frame
    assert_equal [progress(:ib_balear_rocks, 3, 4)], frame { $game_variables[35] = 3 }, "in the other rooms of the cave"
  end

  test "The Galician Cave names its inscription and says the Pokemon it wants after its riddle with the assist alone" do
    on_map(186, 26, 6)
    put(8, 26, 5, :list => inscription_page)
    frame
    assert_empty listed
    assert_nil reached(8, inscription_page, 0), "nothing without the assist"
    PokeAccess::Config.puzzle_assist = true
    wants = PokeAccess::IberiaGallegaCave.hint
    assert_equal t(:ib_gallega_hint, :pokemon => PokeAccess::Data.species_name(:AMPHAROS)), wants
    assert_equal [[26, 5, t(:ib_gallega_spot)]], listed
    assert_equal wants, reached(8, inscription_page, 0)
    assert_includes info_key.to_s, wants
    $game_switches[249] = true
    put(2, 41, 33, :tile_id => 7255, :trigger => 1, :list => [TestCmd.new(201, [0, 186, 75, 37, 0, 0]), TestCmd.new(0, [])])
    assert_includes info_key.to_s, t(:ib_gallega_hint_hole)
    assert_includes listed, [41, 33, t(:puzzle_right_way)]
    $game_switches[248] = true
    assert_nil PokeAccess::Puzzles.info_line, "over once Raikou is come upon"
  end

  test "The Palmeral's hidden entrance stays out of the lists without the assist and is named with it" do
    on_map(76, 5, 33)
    door = put(14, 5, 32, :list => [TestCmd.new(201, [0, 77, 10, 11, 0, 0]), TestCmd.new(0, [])])
    frame
    assert PokeAccess::Puzzles.hidden_event?(door)
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    refute PokeAccess::Puzzles.hidden_event?(door)
    assert_equal [[5, 32, t(:ib_palmeral_entrance)]], listed
  end

  test "The Leonese Castle names its two stone panels with or without the assist" do
    on_map(211, 5, 4)
    put(8, 5, 3)
    put(9, 35, 14)
    panels = [[5, 3, t(:ib_leones_puzzle)], [35, 14, t(:ib_leones_puzzle)]]
    assert_equal panels, listed
    refute_includes info_key.to_s, t(:ib_leones_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_equal panels, listed
    assert_includes info_key.to_s, t(:ib_leones_hint)
    assert_equal [progress(:ib_leones_solved, 1, 2)], frame { $game_switches[282] = true }
    $game_switches[283] = true
    assert_includes info_key.to_s, t(:ib_leones_hint_door)
    $game_switches[284] = true
    assert_nil PokeAccess::Puzzles.info_line, "over once the Unown is found"
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # Declares the profile's puzzles on their maps, loading its files once.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("iberia")
      all = mechanics.instance_variable_get(:@defs)
      MAPS.map { |map| [map, all[map]] }
    end
    defs = mechanics.instance_variable_get(:@defs)
    self.class.declared.each { |map, list| defs[map] = list }
  end

  # Puts the player on map at (x, y) with nothing placed, every flag of these puzzles off and the assist off.
  def on_map(map, x, y)
    declare_puzzles
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    SWITCHES.each { |i| $game_switches[i] = false }
    VARS.each { |i| $game_variables[i] = 0 }
    $game_self_switches = {}
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    @events = {}
    PokeAccess::Puzzles.instance_variable_set(:@told, {})
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Moves the player to (x, y).
  def walk_to(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  # An event on the map with the trigger, graphic (a sheet, or a tile with :tile_id) and commands of opts.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :tile_id => opts.fetch(:tile_id, 0))
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A touch event that only transfers to the tile to of a map, as Seville's corner tiles.
  def pad(id, x, y, map, to)
    put(id, x, y, :trigger => 1, :list => [TestCmd.new(201, [0, map, to[0], to[1], 0, 0]), TestCmd.new(0, [])])
  end

  # A leg of the bull run as said: n tiles and the word for direction dir.
  def leg(n, dir); t(:loc_leg, :n => n, :dir => t(dir)); end

  # Runs the block with key written as text in the active language.
  def with_entry(key, text)
    table = PokeAccess::I18n.table(PokeAccess::I18n.lang)
    old = table[key]
    table[key] = text
    yield
  ensure
    table[key] = old if table
  end

  # "label: n of total", as a count is said.
  def progress(label, n, of); t(:puzzle_progress, :label => t(label), :n => n, :of => of); end

  # True when the routes on foot keep off (x, y).
  def keep_off?(x, y); PokeAccess::Routes::Controls.keep_off[PokeAccess::Routes.pkey(x, y)] ? true : false; end

  # An interpreter running event id's list at command i.
  def interpreter(id, list, i)
    int = Object.new
    { :@list => list, :@index => i, :@event_id => id }.each { |k, v| int.instance_variable_set(k, v) }
    int
  end

  # What is said after the Show Text at list[i] of event id as its menu opens.
  def answered(id, list, i)
    PokeAccess.take_tail
    PokeAccess::Puzzles::Answers.before_text(interpreter(id, list, i))
    PokeAccess.take_tail
  end

  # What is said after the Show Text at list[i] of event id is read.
  def reached(id, list, i)
    PokeAccess.take_tail
    PokeAccess::Puzzles::Reach.forget
    PokeAccess::Puzzles::Reach.before_text(interpreter(id, list, i))
    PokeAccess.take_tail
  end

  # The message commands of head, a menu of options after them and each option's commands one level in, as the game
  # builds it.
  def menu(head, options, bodies)
    list = head.map { |code, text| TestCmd.new(code, [text]) } + [TestCmd.new(102, [options, 0])]
    options.each_with_index do |o, i|
      list.push(TestCmd.new(402, [i, o]))
      bodies[i].each { |c| list.push(TestCmd.new(c.code, c.parameters, 1)) }
      list.push(TestCmd.new(0, [], 1))
    end
    list.push(TestCmd.new(404, []), TestCmd.new(0, []))
  end

  # The papers of Hilario's office (map 144, event 21): two messages, the second asking to note the name down.
  def papers_page
    @papers ||= menu([[101, "Mucho papeleo con operaciones matemáticas "], [401, "escritas."],
                      [101, "Ves un nombre que se repite varias veces en una "],
                      [401, "esquina, \"Alicia\". ¿Apuntar este nombre?"]], %w[Sí No],
                     [[TestCmd.new(101, ["Apuntas el nombre de \"Alicia\"."]), TestCmd.new(121, [215, 215, 0])], []])
  end

  # A console of map 145: Yes turns switch sw on and the lasers off.
  def console_page(sw)
    menu([[101, "Un interruptor, ¿quieres pulsarlo?"]], %w[Sí No],
         [[TestCmd.new(121, [sw, sw, 0]), TestCmd.new(101, ["Se han desactivado los láseres."])], []])
  end

  # A question of Lisbon's gym: the wrong answers jump the player back two tiles, Cristiano turns switch sw on.
  def question_page(sw)
    back = [TestCmd.new(101, ["¡NOOOOO! Respuesta incorrecta."]),
            TestCmd.new(209, [-1, TestMoveRoute.new([TestMoveCmd.new(14, [0, 2]), TestMoveCmd.new(0)])])]
    menu([[101, "<b>Pregunta para el aspirante:</b> ¿Cuál es el "], [401, "hombre más guapo del mundo?"]],
         %w[Brock Lectro Máximo Cristiano],
         [back, back, back, [TestCmd.new(101, ["¡SUUUUUU! Puedes pasar."]), TestCmd.new(121, [sw, sw, 0])]])
  end

  # The Galician Cave's inscription (map 186, event 8): the riddle, then a branch on the party's first Pokemon.
  def inscription_page
    @inscription ||= [TestCmd.new(101, ["\"Tú, que has llegado hasta el fin del mundo, "]),
                      TestCmd.new(401, ["muéstranos al Pokemon que porta la luz del "]), TestCmd.new(401, ["faro.\""]),
                      TestCmd.new(111, [12, "$Trainer.pokemonParty[0].species==PBSpecies::AMPHAROS"]),
                      TestCmd.new(121, [249, 249, 0], 1), TestCmd.new(0, [], 1), TestCmd.new(411, []),
                      TestCmd.new(0, [], 1), TestCmd.new(412, []), TestCmd.new(0, [])]
  end

  # The Slugma's page: a branch on each facing of the player steps it that way.
  def slugma_page
    list = []
    { 2 => 1, 4 => 2, 6 => 3, 8 => 4 }.each do |d, move|
      list.push(TestCmd.new(111, [6, -1, d]))
      list.push(TestCmd.new(209, [0, TestMoveRoute.new([TestMoveCmd.new(move), TestMoveCmd.new(0)])], 1))
      list.push(TestCmd.new(0, [], 1))
      list.push(TestCmd.new(412, []))
    end
    list.push(TestCmd.new(0, []))
  end

  # The fractions the Murcia tick played through Sound.gauge while the block ran.
  def gauges
    played = []
    original = PokeAccess::Sound.method(:gauge)
    PokeAccess::Sound.define_singleton_method(:gauge) { |f| played.push(f) }
    yield
    played
  ensure
    PokeAccess::Sound.define_singleton_method(:gauge, original)
  end

  # Runs the block with Graphics.frame_rate at rate.
  def at_rate(rate)
    original = Graphics.method(:frame_rate)
    Graphics.define_singleton_method(:frame_rate) { rate }
    yield
  ensure
    Graphics.define_singleton_method(:frame_rate, original)
  end

  # What n pulses of the Murcia cue say, the Diglett's switch sw left as it is.
  def pulses(gym, n, _sw)
    SpeakCapture.clear
    n.times { gym.tick }
    SpeakCapture.lines
  end

  # What the puzzles say on the next map frame, after what the block changes.
  def frame
    yield if block_given?
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # What the info key says on the map now.
  def info_key; PokeAccess::Info.map_text; end

  # The puzzles category as [x, y, name], sorted.
  def listed
    frame
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y, tg.name] }.sort_by { |x, y, _n| [x, y] }
  end

  # The tiles the puzzles category lists as the right way, sorted.
  def right_way
    listed.select { |_x, _y, n| n == t(:puzzle_right_way) }.map { |x, y, _n| [x, y] }
  end
end
