# What stands in the way until it is used (Routes::Uses): the planner takes the way through it up to it, as it does an
# obstacle a move clears, once the regions tell it keeps the player from ground they cannot walk to; what would tell a
# secret is told with the puzzle assist alone.
class UsesTest < PokeAccessTest
  Uses = PokeAccess::Routes::Uses
  Planner = PokeAccess::Routes::Planner
  Regions = PokeAccess::Routes::Regions
  T = PokeAccess::I18n
  # A corridor three tiles past the player, then more of it.
  CORRIDOR = ["#########",
              "#@......#",
              "#########"].freeze
  SELF_A = { :self_switch_valid => true, :self_switch_ch => "A" }.freeze

  test "an item ball in the only way is walked up to, told to be passed with the action button, and what is left" do
    on(CORRIDOR) do
      thing(4, 1, pickup("pbItemBall(:POTION)"))
      plan = Planner.plan(7, 1, true)
      gate = { :kind => :field, :label => :loc_object, :ev => $game_map.events[9], :x => 4, :y => 1, :use => true, :after => 4 }
      assert_equal [:assisted, [6, 6], gate], [plan.kind, plan.route.to_a, plan.gate]
      name = PokeAccess::Locator.target_name($game_map.events[9])
      blocked = "#{T.t(:loc_gate_route_bare, :what => name)}, #{T.t(:loc_act_route)}"
      assert_equal ", #{blocked}", PokeAccess::Routes::Text.listing(plan)
      side = T.t(:loc_gate_bare, :what => name, :dir => PokeAccess::Routes::Text.side(6))
      assert_equal "#{side}, #{T.t(:loc_act_route)}", PokeAccess::Routes::Text.hold(plan.gate, 3, 1)
    end
  end

  test "whatever leaves the page on one that stops nobody opens the way: a switch, a script, an erasure" do
    { "a self switch by script" => [TestCmd.new(355, ['pbSetSelfSwitch(9, "A", true)'])],
      "its own" => [TestCmd.new(355, ['pbSetSelfSwitch(@event_id, "A", true)'])],
      "its own by hand" => [TestCmd.new(355, ['$game_self_switches[[$game_map.map_id, @event_id, "A"]] = true'])],
      "the time it was used at" => [TestCmd.new(355, ["pbSetEventTime"])],
      "erased" => [TestCmd.new(116)],
      "erased by script" => [TestCmd.new(355, ["pbEraseThisEvent"])] }.each do |what, list|
      on(CORRIDOR) do
        thing(4, 1, list)
        assert_equal :assisted, Planner.plan(7, 1, true).kind, what
      end
    end
  end

  test "a temporary switch opens the way where a page asks for it" do
    asks = Struct.new(:switch1_valid, :switch1_id, :switch2_valid, :variable_valid, :self_switch_valid).new(true, 5, false, false, false)
    { 'tsOn?("A")' => :assisted, 'tsOn?("B")' => :none }.each do |script, want|
      on(CORRIDOR) do
        swapping(PokeAccess::World::Flags, :script, proc { |kind, id| kind == :switch && id == 5 ? script : nil }) do
          ev = thing(4, 1, [TestCmd.new(355, ['setTempSwitchOn("A")'])], "ball", 0, false)
          ev.instance_variable_get(:@event).pages[1].define_singleton_method(:condition) { asks }
          Regions.foot.status([[0, 0]])
          assert_equal want, Planner.plan(7, 1, true).kind, script
        end
      end
    end
  end

  test "what stays, turns another event's switch, takes the player away or answers from one side alone opens nothing" do
    { "a talk" => [TestCmd.new(101, ["Hola"])],
      "another event's self switch" => [TestCmd.new(355, ['pbSetSelfSwitch(3, "A", true)'])],
      "a transfer" => [TestCmd.new(123, ["A", 0]), TestCmd.new(201, [0, 99, 1, 1])],
      "one side" => [World.if_facing(8), TestCmd.new(123, ["A", 0], 1), World.end_] }.each do |what, list|
      on(CORRIDOR) do
        thing(4, 1, list)
        assert_equal :none, Planner.plan(7, 1, true).kind, what
      end
    end
  end

  test "a door its card opens opens the way once the card is in the bag" do
    on(CORRIDOR) do
      list = [TestCmd.new(111, [0, 77, 0]), TestCmd.new(123, ["A", 0], 1), World.end_]
      thing(4, 1, list)
      assert_equal :none, Planner.plan(7, 1, true).kind, "without it"
      $game_switches[77] = true
      World.next_frame
      PokeAccess::Pathfinder.invalidate_cache
      Regions.foot.status([[0, 0]])
      assert_equal :assisted, Planner.plan(7, 1, true).kind, "with it"
    end
  ensure
    $game_switches[77] = false
  end

  test "a wild Pokemon in the way is told with its battle" do
    on(CORRIDOR) do
      ev = thing(4, 1, pickup("pbWildBattle(:SNORLAX, 30)"), "143")
      plan = Planner.plan(7, 1, true)
      assert_equal [:assisted, true, true], [plan.kind, plan.gate[:use], plan.gate[:battle]]
      name = PokeAccess::Locator.target_name(ev)
      assert_equal ", #{T.t(:loc_gate_route_bare, :what => name)}, #{T.t(:loc_act_battle)}", PokeAccess::Routes::Text.listing(plan)
      side = T.t(:loc_gate_bare, :what => name, :dir => PokeAccess::Routes::Text.side(6))
      assert_equal "#{side}, #{T.t(:loc_act_battle)}", PokeAccess::Routes::Text.hold(plan.gate, 3, 1)
    end
  end

  test "a wild Pokemon that looks like an item is used as one, with no word of the battle but with the puzzle assist" do
    fight = pickup("pbWildBattle(:VOLTORB, 30)")
    named = { :target_name => proc { |_ev| "Poké Ball" } }
    { "by its sheet" => ["ball", {}], "by what its game calls it" => ["BWObjects", named],
      "by the items of its map" => ["cosa", { :doubtful_look? => proc { |sheet| sheet == "cosa" } }] }.each do |what, (sheet, says)|
      [false, true].each do |assist|
        on(CORRIDOR) do
          PokeAccess::Config.puzzle_assist = assist
          thing(4, 1, fight, sheet)
          plan = says.empty? ? Planner.plan(7, 1, true) : swapping(PokeAccess::Locator, says.keys[0], says.values[0]) { Planner.plan(7, 1, true) }
          assert_equal [:assisted, true, assist ? true : nil], [plan.kind, plan.gate && plan.gate[:use], plan.gate && plan.gate[:battle]], "#{what}, assist #{assist}"
        end
      end
    end
  end

  test "a thing its game calls an item ball opens the way, whatever hands it over" do
    { "Poké Ball" => :assisted, "Pokéball" => :assisted, "Poké Bola" => :assisted, "Bola de nieve" => :none, "Globo" => :none }.each do |name, kind|
      on(CORRIDOR) do
        thing(4, 1, [TestCmd.new(355, ["obtainHat(:CHEF)"]), TestCmd.new(123, ["A", 0])], "BWObjects")
        assert_equal kind, swapping(PokeAccess::Locator, :target_name, proc { |_ev| name }) { Planner.plan(7, 1, true) }.kind, name
      end
    end
  end

  test "what the screen does not show to go once used is told with the puzzle assist alone, a battle as such" do
    turn = [TestCmd.new(123, ["A", 0])]
    fight = pickup("pbWildBattle(:VOLTORB, 30)")
    { "drawn by the map" => ["", 384, false, turn, nil], "scenery" => ["estanteria", 0, false, turn, nil],
      "someone who leaves" => ["npc", 0, false, [TestCmd.new(101, ["Adiós"])].concat(turn), nil],
      "left out of the lists" => ["ball", 0, true, turn, nil],
      "a battle in scenery" => ["estanteria", 0, false, fight, true] }.each do |what, (sheet, tile, out, list, battle)|
      [false, true].each do |assist|
        on(CORRIDOR) do
          PokeAccess::Config.puzzle_assist = assist
          thing(4, 1, list, sheet, tile)
          plan = swapping(PokeAccess::Locator, :hidden?, proc { |_ev| out }) { Planner.plan(7, 1, true) }
          assert_equal assist ? :assisted : :none, plan.kind, "#{what}, assist #{assist}"
          battle ? assert_equal(battle, plan.gate[:battle], what) : assert_nil(plan.gate[:battle], what) if assist
        end
      end
    end
  end

  test "knows the sheets of an item ball from others with those letters" do
    ball = Uses::BALL_SHEET
    ["Object ball", "BWPokeball", "itemball3", "itemballB", "OBJ_Pokeball", "ball", "Items_ball"].each { |s| assert_match ball, s }
    ["caballero", "caballo", "balloon", "Ballena", "footballer"].each { |s| refute_match ball, s }
  end

  test "a door told to be shut is told to be passed" do
    on(CORRIDOR) do
      thing(4, 1, [TestCmd.new(123, ["A", 0])], "puerta")
      kind = swapping(PokeAccess::Locator, :locked_door?, proc { |_ev| true }) { Planner.plan(7, 1, true).kind }
      assert_equal :assisted, kind
    end
  end

  test "a target to be used is acted on from beside it, past another in the way" do
    on(CORRIDOR) do
      thing(4, 1, pickup("pbItemBall(:POTION)"))
      thing(7, 1, pickup("pbItemBall(:POTION)"), "ball", 0, true, 12)
      plan = Planner.plan(7, 1)
      assert_equal [:assisted, 4, 3], [plan.kind, plan.gate[:x], plan.gate[:after]]
    end
  end

  test "the first question on a map where none opens the way keeps what the search on foot took of the tiles" do
    on(CORRIDOR) do
      dropped = 0
      real = PokeAccess::Routes::Moves.method(:forget_classes)
      Regions.foot.status([[0, 0]])
      swapping(PokeAccess::Routes::Moves, :forget_classes, proc { dropped += 1; real.call }) { refute Uses.opening? }
      assert_equal 0, dropped
    end
  end

  test "to the pushes it stays a wall" do
    on(["#########",
        "#@......#",
        "#.......#",
        "####.####",
        "####.####",
        "#########"]) do
      thing(4, 3, pickup("pbItemBall(:POTION)"))
      rock = World.event(:id => 20, :name => "Boulder", :x => 3, :y => 1, :list => [TestCmd.new(355, ["pbPushThisBoulder"]), TestCmd.new(0)])
      rock.blocking = true
      World.next_frame
      PokeAccess::Pathfinder.invalidate_cache(true)
      Regions.foot.status([[0, 0]])
      assert Uses.opening?
      standing = nil
      swapping(PokeAccess::Routes::Pushes, :searched, proc { |*_a| standing = Uses.standing.keys; nil }) do
        PokeAccess::Routes::Pushes.route(PokeAccess::Routes::Goal.onto(4, 4))
      end
      assert_nil standing, "the walk tells that no push opens the way past it: nothing searched"
      found = PokeAccess::Routes::Pushes.route(PokeAccess::Routes::Goal.onto(4, 4))
      assert_nil found
    end
  end

  test "one that keeps the player from nothing leaves the assisted search alone" do
    on(["########",
        "#@..#..#",
        "#...#..#",
        "########"]) do
      thing(2, 1, pickup("pbItemBall(:POTION)"))
      refute Uses.opening?
      asked = 0
      real = Regions.method(:assisted)
      kind = swapping(PokeAccess::Pathfinder, :assist_possible?, proc { false }) do
        swapping(Regions, :assisted, proc { asked += 1; real.call }) { Planner.plan(6, 1, true).kind }
      end
      assert_equal :none, kind
      assert_equal 0, asked
    end
  end

  test "one right before something to act on, with nothing to walk to past it, opens the way to it" do
    on(["######",
        "#@...#",
        "######"]) do
      thing(3, 1, pickup("pbItemBall(:POTION)"))
      World.event(:id => 12, :x => 4, :y => 1).blocking = true
      Regions.foot.status([[0, 0]])
      assert_equal :assisted, Planner.plan(4, 1).kind
    end
  end

  test "a trainer who goes once beaten is walked into for the battle, and one who stays is a wall" do
    [[true, :assisted], [false, :none]].each do |goes, want|
      on(CORRIDOR) do
        PokeAccess::Config.puzzle_assist = true
        ev = thing(4, 1, pickup("pbTrainerBattle(:LEADER, 'Misty')"), "misty", 0, false)
        ev.name = "Trainer(3)"
        ev.instance_variable_set(:@trigger, 2)
        ev.instance_variable_get(:@event).pages.pop unless goes
        World.next_frame
        PokeAccess::World.reset!
        Regions.foot.status([[0, 0]])
        plan = Planner.plan(7, 1, true)
        assert_equal want, plan.kind
        next unless goes
        assert_equal [true, nil], [plan.gate[:bump], plan.gate[:use]]
        name = PokeAccess::Locator.target_name(ev)
        assert_equal ", #{T.t(:loc_gate_route_bump, :what => name)}", PokeAccess::Routes::Text.listing(plan)
        PokeAccess::Config.puzzle_assist = false
        PokeAccess::Pathfinder.invalidate_cache(true)
        Regions.foot.status([[0, 0]])
        assert_equal :none, Planner.plan(7, 1, true).kind, "who may stay is not told to go"
      end
    end
  end

  test "the line of a scene no one sees is walked over as plain ground, and a seen one or one that stays is not" do
    [[0, true, :walk], [255, true, :none], [0, false, :none]].each do |opacity, goes, want|
      on(CORRIDOR) do
        ev = thing(4, 1, [TestCmd.new(101, ["¿Qué ha sido eso?"]), TestCmd.new(123, ["A", 0])], "npc", 0, false)
        ev.define_singleton_method(:opacity) { opacity }
        ev.instance_variable_set(:@trigger, 1)
        ev.instance_variable_get(:@event).pages.pop unless goes
        PokeAccess::World.reset!
        Regions.foot.status([[0, 0]])
        plan = Planner.plan(7, 1, true)
        assert_equal want, plan.kind, "opacity #{opacity}, goes #{goes}"
        assert_equal [6] * 6, plan.route.to_a if want == :walk
      end
    end
  end

  test "the line of a scene in the only passage is walked over with no search over the map, however large it is" do
    PokeAccess::Config.astar_max = 100
    rows = [1, *2..20].map { |y| "#" + "." * 20 + (y == 1 ? "..." : "###") + "." * 20 + "#" }
    rows[-1][1] = "@"
    on(["#" * 45] + rows + ["#" * 45]) do
      ev = thing(22, 1, [TestCmd.new(101, ["¿Qué ha sido eso?"]), TestCmd.new(123, ["A", 0])], "npc", 0, false)
      ev.define_singleton_method(:opacity) { 0 }
      ev.instance_variable_set(:@trigger, 1)
      PokeAccess::World.reset!
      Regions.foot.slice(100_000)
      plan = Planner.plan(40, 10, true)
      assert_equal [:walk, :regions], [plan.kind, plan.stats[:algo]]
    end
  end

  test "counts among what could open a route, in the map frames' walk and for the map's edges as for the plan" do
    on(CORRIDOR) do
      swapping(PokeAccess::Routes::Moves, :assist_here?, proc { false }) do
        assert_equal false, PokeAccess::Pathfinder.assist_possible?
        thing(4, 1, pickup("pbItemBall(:POTION)"))
        assert_equal true, PokeAccess::Pathfinder.assist_possible?
      end
    end
  end

  test "tells nothing before the regions on foot are walked whole" do
    on(CORRIDOR) do
      thing(4, 1, pickup("pbItemBall(:POTION)"), "ball", 0, false)
      refute Uses.opening?, "none walked"
      reg = Regions.foot
      reg.root
      reg.advance(2, nil)
      assert_equal [[:yes, 0], false], [reg.known([[3, 1]]), reg.done?]
      refute Uses.opening?, "walked up to it"
      reg.status([[0, 0]])
      assert Uses.opening?, "all walked"
    end
  end

  private

  # The page of something picked up or fought: a condition by script, its self switch A turned on inside.
  def pickup(script)
    [TestCmd.new(111, [12, script]), TestCmd.new(123, ["A", 0], 1), World.end_]
  end

  # A solid event at (x,y) worked by the action button, running list, with a second page that shows nothing behind its
  # self switch A; the regions on foot walked with it there, unless walk is false.
  def thing(x, y, list, sheet = "ball", tile = 0, walk = true, id = 9)
    pages = [TestPage.new(:sprite => sheet, :list => list + [TestCmd.new(0)]),
             TestPage.new(:condition => SELF_A, :through => true)]
    pages.each { |pg| pg.graphic.define_singleton_method(:tile_id) { pg.equal?(pages[0]) ? tile : 0 } }
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => tile, :pages => pages)
    ev.blocking = true
    $game_map.events[id] = ev
    World.next_frame
    Regions.foot.status([[0, 0]]) if walk
    ev
  end

  # The block's value with mod.name answering by body for it.
  def swapping(mod, name, body)
    real = mod.method(name)
    mod.define_singleton_method(name, body)
    yield
  ensure
    mod.define_singleton_method(name, real)
  end

  # The block with the grid of rows loaded, its regions fresh, and put away afterwards.
  def on(rows)
    was = PokeAccess::Config.puzzle_assist
    World.clear_events
    $game_map.load_grid(rows)
    PokeAccess::Pathfinder.invalidate_cache(true)
    yield
  ensure
    PokeAccess::Config.puzzle_assist = was
    World.clear_events
    $game_map.clear_grid
    PokeAccess::Pathfinder.invalidate_cache(true)
  end
end
