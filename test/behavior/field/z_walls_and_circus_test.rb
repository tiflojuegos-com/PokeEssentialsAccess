# Pokemon Z's rock walls for the Montura Gogoat, the Pesadilla del Circo's way to its ritual room, the trapdoor of the Faro
# Abandonado and the rooms of Registeel and Regice, on the shipped profile.
class ZWallsAndCircusTest < PokeAccessTest
  Walls = PokeAccess::ZGogoatWalls

  # A bag that holds the given item numbers.
  class HeldBag
    def initialize(items); @items = items; end
    def pbQuantity(item); @items.include?(item) ? 1 : 0; end
  end

  def setup
    super
    @kept = [$game_self_switches, $bag, $PokemonBag]
    $game_self_switches = {}
    $bag = nil
    $PokemonBag = HeldBag.new([])
  end

  def teardown
    $game_self_switches, $bag, $PokemonBag = @kept
    super
  end

  test "a wall that offers the mount is a rock wall to climb, never a sign, whatever words its build paints" do
    on_map(14)
    assert_equal t(:lo_climb_wall), PokeAccess::Locator.target_name(place(31, 5, 4, climb([1] * 5)))
    assert_equal t(:lo_climb_wall), PokeAccess::Locator.target_name(place(32, 6, 4, climb([1] * 5, "Use the Gogoat Mount?")))
  end

  test "a wall takes the player as far as its page's steps for the way they face" do
    assert_equal [0, 5], Walls.shift(climb([1] * 5), 2)
    assert_equal [4, 1], Walls.shift(climb([3, 3, 6, 3]), 6)
    assert_equal [[3, 0], [-2, 0], [0, 0]], [6, 4, 8].map { |facing| Walls.shift(both_ways, facing) }
  end

  test "without the mount the assisted route takes the wall as a gate that asks for it, and leaves it to the core with it" do
    on_map(14)
    place(31, 5, 4, climb([1] * 3))
    step = Walls.step(5, 3, [0, 1, 2], 0)
    assert_equal [5, 6, :lo_climb_wall, :BICYCLE], [step.x, step.y, step.gate[:label], step.gate[:item]]
    assert_nil Walls.step(4, 3, [0, 1, 2], 0), "off the wall"
    refute PokeAccess::LostieClimbing.gate?(step.gate), "the gear Ópalo's walls ask for has no say in Z's"
    assert_equal PokeAccess::FieldMoves.item_name(:BICYCLE), PokeAccess::FieldMoves.clearer(step.gate)
    with_mount { assert_nil Walls.step(5, 3, [0, 1, 2], 0) }
  end

  test "the circus room's near end, shut off until the three have gone, is sent back the way that leaves it" do
    on_map(380)
    PokeAccess::Config.puzzle_assist = true
    [[5, [5, 39]], [28, [15, 39]], [29, [16, 32]]].each do |id, (x, y)|
      place(id, x, y, [TestCmd.new(201, [0, 374, 23, 11, 0])], :trigger => 1)
    end
    $game_variables[224] = 1
    seen = [[5, 41], [14, 38]].map do |x, y|
      stand(x, y)
      World.next_frame
      targets.map { |target| target.to_a.last }
    end
    [669, 670, 671].each { |id| $game_switches[id] = true }
    stand(5, 41)
    World.next_frame
    assert_equal [[5], [28], [29]], seen.push(targets.map { |target| target.to_a.last })
  end

  test "the trapdoor keeps its name until it gives way, and is the way down it opened from then on" do
    on_map(400)
    ev = place(15, 4, 4, [TestCmd.new(201, [0, 401, 5, 5, 0])], :trigger => 1)
    assert_equal t(:z_trapdoor), PokeAccess::Puzzles.piece_name(ev)
    $game_switches[674] = true
    World.next_frame
    assert_nil PokeAccess::Puzzles.piece_name(ev)
  end

  test "the circus tells how many Morpeko have gone, and its way on to the assist alone" do
    on_map(380)
    place(33, 58, 12, [TestCmd.new(201, [0, 374, 23, 11, 0])], :trigger => 1)
    stand(55, 10)
    assert_empty targets
    tick
    $game_variables[224] = 1
    $game_switches[670] = true
    assert_equal [[t(:puzzle_progress, :label => t(:z_circus_morpekos), :n => 1, :of => 3), false]], tick
    assert_includes info_key.to_s, t(:z_circus_morpekos)
    refute_includes info_key.to_s, t(:z_circus_way)
    $game_switches[670] = false
    PokeAccess::Config.puzzle_assist = true
    World.next_frame
    assert_equal [33], targets.map { |target| target.to_a.last }
    assert_includes info_key, t(:z_circus_way)
  end

  test "each room behind the locked doors gives its key first and then its way out" do
    on_map(407)
    PokeAccess::Config.puzzle_assist = true
    place(12, 17, 8, [TestCmd.new(355, ["Kernel.pbItemBall(PBItems::LLAVECIRCO1)"])])
    place(11, 6, 4, [TestCmd.new(201, [0, 374, 56, 9, 0])], :trigger => 1)
    stand(10, 8)
    assert_equal [[12], t(:z_circus_key_here)], [targets.map { |target| target.to_a.last }, info_key]
    $game_switches[680] = true
    World.next_frame
    assert_equal [[11], t(:z_circus_way)], [targets.map { |target| target.to_a.last }, info_key]
  end

  test "once the three are there, the ritual room points at its portal, and nothing is left after Yveltal" do
    on_map(407)
    PokeAccess::Config.puzzle_assist = true
    [669, 670, 671].each { |id| $game_switches[id] = true }
    stand(51, 14)
    assert_includes info_key, t(:z_circus_portal)
    $game_switches[735] = true
    World.next_frame
    refute_includes info_key.to_s, t(:z_circus_portal)
  end

  test "the trapdoor, the braille of Registeel and Regice's say what they want to the assist alone" do
    asked = { 400 => [2, 2, t(:z_trapdoor_hint), 674],
              289 => [2, 2, t(:z_registeel_hint, :mon => PokeAccess::Data.species_name(:WAILORD)), 562],
              245 => [45, 10, t(:z_regice_hint, :item => PokeAccess::FieldMoves.item_name(:LENSOFTRUTH)), nil] }
    asked.each do |map, (x, y, line, done)|
      on_map(map)
      stand(x, y)
      refute_includes info_key.to_s, line, "map #{map}"
      PokeAccess::Config.puzzle_assist = true
      World.next_frame
      assert_includes info_key.to_s, line, "map #{map}"
      done ? $game_switches[done] = true : $game_self_switches[[245, 26, "A"]] = true
      World.next_frame
      refute_includes info_key.to_s, line, "map #{map}, done"
    end
  end

  private

  # What a frame of the map says.
  def tick
    SpeakCapture.clear
    World.next_frame
    PokeAccess::Puzzles.tick
    SpeakCapture.log
  end

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  def on_map(map)
    Harness.load_puzzles("pokemon_z")
    PokeAccess::Config.puzzle_assist = false
    $game_map.map_id = map
    $game_self_switches.clear
    $game_variables[224] = 0
    [562, 669, 670, 671, 674, 680, 681, 682, 735].each { |id| $game_switches[id] = false }
    World.next_frame
  end

  # Runs the block with the mount in the bag.
  def with_mount
    moves = PokeAccess::FieldMoves.singleton_class
    original = PokeAccess::FieldMoves.method(:bag_has?)
    moves.send(:define_method, :bag_has?) { |item| item == :BICYCLE }
    yield
  ensure
    moves.send(:define_method, :bag_has?, original)
  end

  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  def place(id, x, y, list, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => "", :list => list)
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page, :name => "EV#{id}")
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  # A command of an event's list, at an indent.
  def cmd(code, params, indent = 0)
    c = TestCmd.new(code, params)
    c.singleton_class.send(:define_method, :indent) { indent }
    c
  end

  # A move route of the player's with those step codes.
  def walk(steps, indent)
    route = Struct.new(:list).new(steps.map { |code| Struct.new(:code, :parameters).new(code, []) })
    cmd(209, [-1, route], indent)
  end

  # A wall's page: asked for with the mount in the bag, the ride across.
  def climb(steps, words = "¿Quieres usar la Montura Gogoat?")
    [cmd(111, [12, "$PokemonBag.pbQuantity(PBItems::BICYCLE)>0"]), cmd(101, [words], 1), cmd(102, [%w[Sí No], 2], 1),
     cmd(402, [0, "Sí"], 1), cmd(355, ["Kernel.pbMountBike"], 2), walk(steps, 2), cmd(355, ["Kernel.pbDismountBike"], 2),
     cmd(404, [], 1), cmd(412, []), cmd(0, [])]
  end

  # A page with one ride for a player facing right and another facing left.
  def both_ways
    [cmd(111, [6, -1, 6]), cmd(355, ["Kernel.pbMountBike"], 1), walk([3, 3, 3], 1), cmd(411, []),
     cmd(111, [6, -1, 4], 1), cmd(355, ["Kernel.pbMountBike"], 2), walk([2, 2], 2), cmd(411, [], 1), cmd(412, [], 1),
     cmd(412, []), cmd(0, [])]
  end

  def targets
    PokeAccess::Puzzles.category_targets
  end

  def info_key
    PokeAccess::Info.map_text
  end
end
