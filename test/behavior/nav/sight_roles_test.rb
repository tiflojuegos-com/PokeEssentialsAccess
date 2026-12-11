# What the locator, the sonar and the watchers make of events named for their sight alone ("Trainer(3)") by what they
# do (Locator.sight_role, core/nav/sight_roles.rb), on pages copied from the games: an unseen exit, passage, bridge
# switch, block and scene, a watcher who sends the player back, an escort, a townsperson and a trainer's mark of a
# game's own.
class SightRolesTest < PokeAccessTest
  Loc = PokeAccess::Locator
  Sight = PokeAccess::Routes::Sight
  CATS = [:all, :people, :objects, :exits, :signs, :extras]
  # An open map, walls round it.
  ROWS = ["#" * 20] + ["#" + "." * 18 + "#"] * 18 + ["#" * 20]
  # The sheet Awakening leaves transparent to hide its walk-in triggers (trainer084, alpha 0 on every pixel).
  CLEAR_SHEET = "trainer084"
  MapInfo = Struct.new(:name)

  # A map event a sighted player may not see: its page's opacity and the frame its sheet shows.
  class SeenEvent < TestGameEvent
    attr_accessor :opacity, :pattern
    def initialize(opts = {})
      super
      @opacity = opts.fetch(:opacity, 255)
      @pattern = 0
      @direction = opts.fetch(:direction, 2)
    end
  end

  def setup
    super
    $game_map.load_grid(ROWS)
    @mapinfos = Loc.instance_variable_get(:@mapinfos)
    Loc.instance_variable_set(:@mapinfos, { 50 => MapInfo.new("Moki Town (professor lab)"), 38 => MapInfo.new("Percorso 1"),
                                            167 => MapInfo.new("Trick House"), 254 => MapInfo.new("Bosque Edelweiss") })
    Loc.singleton_class.send(:alias_method, :frame_drawn_unspied?, :frame_drawn?)
    Loc.define_singleton_method(:frame_drawn?) { |name, d, p| name == CLEAR_SHEET ? false : frame_drawn_unspied?(name, d, p) }
    Loc.instance_variable_set(:@frames_drawn, {})
  end

  def teardown
    Loc.singleton_class.send(:alias_method, :frame_drawn?, :frame_drawn_unspied?)
    Loc.singleton_class.send(:remove_method, :frame_drawn_unspied?)
    Loc.instance_variable_set(:@frames_drawn, {})
    Loc.instance_variable_set(:@mapinfos, @mapinfos)
    PokeAccess::Config.avoid_trainers = false
    Sight.clear
    World.clear_events
    $game_map.clear_grid
    World.next_frame
    super
  end

  test "Awakening 37:2, a transparent sheet that sends the player off the map by sight, is an exit, not a trainer" do
    list = [cmd(223, [nil, 20]), cmd(106, [20]), cmd(201, [0, 254, 9, 38, 8, 0]), cmd(235, [19]), cmd(106, [20])]
    ev = sight_event(1, "Trainer(3)", 6, 1, :sprite => CLEAR_SHEET, :direction => 6, :through => true, :list => list)
    assert_equal [t(:loc_exit_to, :map => "Bosque Edelweiss"), [:all, :exits], :door, false], seen(ev)
  end

  test "Awakening 58:5, one that sends the player elsewhere on the same map, is a passage" do
    list = [cmd(223, [nil, 20]), cmd(106, [20]), cmd(201, [0, $game_map.map_id, 16, 1, 2, 0]), cmd(106, [20])]
    ev = sight_event(1, "Trainer(3)", 12, 15, :sprite => CLEAR_SHEET, :direction => 4, :list => list)
    assert_equal [t(:loc_passage_dir, :dir => t(:dir_ne)), [:all, :exits], :door, false], seen(ev)
  end

  test "Awakening 67:5, an unseen bridge switch, is neither listed nor heard" do
    ev = sight_event(1, "Trainer(4)", 5, 5, :sprite => CLEAR_SHEET, :direction => 4, :through => true,
                     :list => [cmd(355, ["pbBridgeOff"])])
    assert_equal [:unseen, [], nil, false], [Loc.sight_role(ev)] + seen(ev)[1, 3]
  end

  test "Uranium 18:16, an unseen block on a wall, is not listed, and its line turns the walks back" do
    route = TestMoveRoute.new([TestMoveCmd.new(1), TestMoveCmd.new(0)])
    list = [cmd(101, ["I shouldn't go any further without getting the mission details from Dad."]), cmd(209, [-1, route])]
    ev = sight_event(1, "Trainer(8)", 0, 5, :sprite => "HGSS_014", :opacity => 0, :direction => 6, :through => true,
                     :list => list)
    effects = [6, 8, 2].map { |d| PokeAccess::Routes::Effects.touch_at(1, 5, d, true) }
    assert_equal [[], nil, false, [[:barrier], [:barrier], nil]], seen(ev)[1, 3] + [effects]
  end

  test "Uranium 32:78 (PR 61), an unseen scene that talks and takes the player away, is a scene's trigger among exits" do
    walk = TestMoveRoute.new([TestMoveCmd.new(1), TestMoveCmd.new(0)])
    list = [cmd(209, [-1, walk]), cmd(210), cmd(207, [79, 17]), cmd(355, ["pbCallBub(2,79,2)"]),
            cmd(101, ["Ah, \\PN, you made it!\\wt[20]\\nGood, good."]),
            cmd(101, ["Why don't you follow me back to the Lab? We have a lot to discuss!"]),
            cmd(355, ["pbSetSelfSwitch(78,\"A\",true)"]), cmd(655, ["pbSetSelfSwitch(79,\"A\",true)"]),
            cmd(201, [0, 50, 14, 7, 8, 1])]
    ev = sight_event(78, "Trainer(6)", 7, 12, :sprite => "HGSS_026", :opacity => 0, :through => true, :list => list)
    said = "#{t(:loc_scene_trigger)}, #{t(:loc_takes_to, :map => "Moki Town (professor lab)")}"
    assert_equal [said, [:all, :exits], :door, false], seen(ev)
  end

  test "Xenoverse 231:2, a Rattata that sends the player off its nest, watches: named by its sheet and facing" do
    list = [cmd(207, [2, 5]), cmd(355, ["fbNewMugshot(\"Rattata\",\"ranch/rattata\",\"default\",:left)"]),
            cmd(355, ["fbText(\"Rat...!\")"]), cmd(101, ["[old]Accidenti! Rattata si è accorto della tua presenza!"]),
            cmd(106, [8]), cmd(355, ["$Trainer.outfit=0"]), cmd(121, [802, 802, 1]), cmd(201, [0, 38, 18, 8, 2, 0])]
    ev = sight_event(2, "Trainer(4)", 12, 6, :sprite => "rattata", :direction => 4, :list => list)
    said = t(:loc_sight_watch, :name => "rattata", :dir => t(:face_west))
    assert_equal [said, [:all, :people], :npc, true], seen(ev)
    assert_equal "A la vista de rattata", Sight.camera_line(11, 6)
  end

  test "Awakening 112:5, a guard who sends the player back across the map, watches by the name its box gives" do
    list = [cmd(355, ["Kernel.pbNoticePlayer(get_character(0))"]), cmd(101, ["\\js[Guardia]¡Alto allí! \\n¡Te he atrapado!"]),
            cmd(106, [2]), cmd(121, [94, 94, 0]), cmd(201, [0, $game_map.map_id, 39, 6, 2, 0]), cmd(106, [20])]
    pages = [TestPage.new(:trigger => 0),
             TestPage.new(:trigger => 2, :sprite => "NPC PirataF", :list => list + [cmd(0)]),
             TestPage.new(:trigger => 0, :condition => { :variable_valid => true, :variable_id => 184, :variable_value => 6 })]
    ev = place(SeenEvent.new(:id => 5, :name => "Trainer(3)", :x => 10, :y => 15, :pages => pages, :active_page => pages[1]))
    said = t(:loc_sight_watch, :name => "Guardia", :dir => t(:face_south))
    assert_equal [said, [:all, :people], :npc, true], seen(ev)
  end

  test "an unseen watcher who talks and keeps the player on this map is no exit; one taking them off the map is" do
    back = sight_event(30, "Trainer(2)", 5, 5, :sprite => CLEAR_SHEET,
                       :list => [cmd(101, ["Go back."]), cmd(201, [0, $game_map.map_id, 5, 9, 2, 0])])
    off = sight_event(31, "Trainer(2)", 9, 5, :sprite => CLEAR_SHEET,
                      :list => [cmd(101, ["Go on."]), cmd(201, [0, 50, 1, 1, 2, 0])])
    assert_equal [false, true], [back, off].map { |ev| Loc.in_category?(ev, :exits) }
  end

  test "with scene guidance on, an unseen watcher who sends the player back on this map is a scene; an exit stays one" do
    sent = [cmd(101, ["Back."]), cmd(121, [90, 90, 0]), cmd(201, [0, $game_map.map_id, 5, 15, 2, 0])]
    watcher = sight_event(33, "Trainer(2)", 5, 5, :sprite => CLEAR_SHEET, :list => sent)
    plain = sight_event(34, "EV034", 9, 5, :sprite => "", :list => sent)
    PokeAccess::Config.scene_triggers = true
    World.next_frame
    assert_equal [[false, true], [true, false]],
                 [watcher, plain].map { |ev| [Loc.in_category?(ev, :exits), Loc.in_category?(ev, :scenes)] }
  ensure
    PokeAccess::Config.scene_triggers = false
  end

  test "a guard seen who talks and shoves the player back is got to from its side where its line is walled off" do
    assert_equal :found, guard_route([[4, 6], [6, 6], [4, 7], [6, 7], [4, 8], [6, 8], [5, 9]], 12, 12)
  end

  test "a guard seen who talks and shoves the player back is got to by walking into its line where its sides are walls" do
    assert_equal :found, guard_route([[4, 5], [6, 5], [5, 4]], 5, 12)
  end

  test "an unseen block that shoves the player back is no guard to walk up to" do
    shove = TestMoveRoute.new([TestMoveCmd.new(1), TestMoveCmd.new(0)])
    sight_event(36, "Trainer(3)", 5, 5, :sprite => CLEAR_SHEET, :direction => 2,
                :list => [cmd(101, ["No entry."]), cmd(209, [-1, shove])])
    assert_equal false, PokeAccess::Routes::Effects.talking_watcher?(5, 5)
  end

  test "a watcher's role is read again once its opacity shows or hides it on the same page" do
    ev = sight_event(32, "Trainer(3)", 5, 5, :sprite => "NPC 07", :opacity => 0,
                     :list => [cmd(101, ["Halt!"]), cmd(201, [0, 50, 1, 1, 2, 0])])
    hidden = Loc.sight_role(ev)
    ev.opacity = 255
    assert_equal [:unseen, :watch], [hidden, Loc.sight_role(ev)]
  end

  test "a watcher's line that only talks and sends the player back is no warp a route may take" do
    list = [cmd(101, ["\\js[Guardia]¡Alto allí!"]), cmd(201, [0, $game_map.map_id, 39, 6, 2, 0])]
    pages = [TestPage.new(:trigger => 2, :sprite => "NPC PirataF", :list => list + [cmd(0)])]
    place(SeenEvent.new(:id => 5, :name => "Trainer(3)", :x => 10, :y => 15, :pages => pages, :active_page => pages[0]))
    assert_nil PokeAccess::Routes::Effects.touch_at(10, 16, 8, true)
  end

  test "Emerald 202:5, the Mechadoll's quiz that takes the player out, stays an escort that no avoidance goes round" do
    quiz = [cmd(355, ["pbNoticePlayer(get_self)"]), cmd(101, ["CLICKETY-CLACK. MECHADOLL 1 AM I!"]),
            cmd(102, [["ELECTRIKE", "SHELLOS", "BUDEW"], 2]), cmd(402, [0, "ELECTRIKE"]),
            cmd(101, ["BZZZT. DISAPPOINTMENT. ERROR."], 1), cmd(201, [0, 167, 11, 18, 2, 0], 1), cmd(121, [1133, 1133, 1], 1),
            cmd(0, [], 1), cmd(404)]
    ev = sight_event(5, "Trainer(4)", 6, 9, :sprite => "trchar014", :direction => 4, :list => quiz)
    PokeAccess::Config.avoid_trainers = true
    World.next_frame
    assert_equal [:plain, true, false], [Loc.sight_role(ev), Loc.target_name(ev).end_with?(", lleva a Trick House"),
                                         watcher?(ev)]
  end

  test "Africanvs 104:18, a Gaul whose sight sets what the camp's autorun battle waits for, is a trainer: no warp on its line" do
    galo = [cmd(355, ["Kernel.pbNoticePlayer(get_character(0))"]), cmd(101, ["¡Eh! No deberías estar aquí."]),
            cmd(223, [nil, 6]), cmd(106, [4]), cmd(201, [0, $game_map.map_id, 15, 16, 8, 0]), cmd(122, [26, 26, 2, 0, 1])]
    ev = sight_event(18, "Trainer(4)", 10, 8, :sprite => "GALO", :direction => 6, :list => galo)
    camp = [TestPage.new(:trigger => 1, :list => [cmd(0)]),
            TestPage.new(:trigger => 3, :list => [cmd(355, ["pbTrainerBattle(:BARBARIAN, \"Galo\")"]), cmd(0)],
                         :condition => { :variable_valid => true, :variable_id => 26, :variable_value => 6 })]
    place(SeenEvent.new(:id => 24, :name => "EV024", :x => 15, :y => 16, :pages => camp))
    assert_equal [:trainer, nil], [Loc.sight_role(ev), PokeAccess::Routes::Effects.touch_at(11, 8, 6, true)]
  end

  test "Rejuvenation 19:25, a townsperson named trainer, is said by its sheet's class, never as a trainer" do
    talk = [cmd(101, ["I'm still walking around these streets,"]), cmd(401, ["reminiscing another time."])]
    ev = place(SeenEvent.new(:id => 25, :name => "trainer", :x => 6, :y => 6,
                             :pages => [TestPage.new(:trigger => 0, :sprite => "trchar044", :list => talk + [cmd(0)])]))
    said = Loc.sprite_trainer_class("trchar044") || t(:loc_person)
    assert_equal [:plain, said, [:all, :people], :npc, false], [Loc.sight_role(ev)] + seen(ev)
  end

  test "a game's own sight mark, a bridge flag and a reflection are no part of the name; Trainer V4 fights as a trainer" do
    Loc.register_trainer_name(/\ATrainer V4\z/)
    fight = [cmd(355, ["TrainerBattle.start(:YOUNGSTER, \"Joey\")"])]
    v4 = sight_event(3, "Trainer V4", 4, 4, :trigger => 0, :sprite => "NPC_USUM_Anabel", :list => fight)
    names = ["Trainer(3) on_bridge", "man Reflection", "Gardener \\reflection"].map { |n| Loc.own_name(TestGameEvent.new(:name => n)) }
    assert_equal [:trainer, ["Trainer", "man", "Gardener"]], [Loc.sight_role(v4), names]
  ensure
    Loc::TRAINER_NAMES.delete(/\ATrainer V4\z/)
  end

  test "a game's battle call counts as a battle of its kind, and a wild one is said by the species it fights" do
    Loc.register_battle_call(/\bpbBossFight\b/, :wild)
    added = !PBSpecies.const_defined?(:GROUDON)
    PBSpecies.const_set(:GROUDON, 383) if added
    boss = sight_event(4, "Trainer(2)", 4, 4, :sprite => "HGSS_026", :list => [cmd(355, ["pbBossFight(:GROUDON,70)"])])
    said = t(:loc_wild, :name => PokeAccess::Data.species_name(PBSpecies::GROUDON))
    assert_equal [:wild, said], [Loc.sight_role(boss), Loc.target_name(boss)]
  ensure
    Loc::BATTLE_CALLS.delete_if { |re, _k| re == /\bpbBossFight\b/ }
    PBSpecies.send(:remove_const, :GROUDON) if added
  end

  test "a game whose engine reads Trainer(n) anywhere in the name has its watchers read so" do
    Sight.name_marks(/Trainer\((\d+)\)/)
    fight = [cmd(355, ["pbTrainerBattle(:HIKER)"])]
    ev = sight_event(6, "Cultist Trainer(3)", 4, 4, :sprite => "trchar020", :list => fight)
    PokeAccess::Config.avoid_trainers = true
    World.next_frame
    assert_equal [true, true], [watcher?(ev), Sight.seen?(4, 5)]
  ensure
    Sight.name_marks(nil)
  end

  # [name, the categories it is in, what it sounds as, whether it watches] for an event.
  def seen(ev)
    World.next_frame
    [Loc.target_name(ev), CATS.select { |c| Loc.in_category?(ev, c) }, PokeAccess::Sound::Scene.family_of(ev), watcher?(ev)]
  end

  # The status of the way on foot from (px,py) to a guard on (5,5) facing down, seen, who talks and shoves the player
  # back, on the open map with walls on the tiles given and under the guard, as the engine keeps the player off a solid
  # event's tile.
  def guard_route(walls, px, py)
    rows = ROWS.map { |r| r.dup }
    (walls + [[5, 5]]).each { |x, y| rows[y][x] = "#" }
    $game_map.load_grid(rows)
    shove = TestMoveRoute.new([TestMoveCmd.new(1), TestMoveCmd.new(0)])
    guard = sight_event(35, "Trainer(3)", 5, 5, :sprite => "NPC 07", :direction => 2,
                        :list => [cmd(101, ["No entry."]), cmd(209, [-1, shove])])
    $game_player.x = px
    $game_player.y = py
    PokeAccess::Routes::Planner.forget
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::Routes::Planner.walk(guard.x, guard.y, false).status
  end

  # Whether ev is among the map's watchers.
  def watcher?(ev)
    Sight.watchers.any? { |w| w.rec.ev.equal?(ev) }
  end

  # An event at (x,y) with one page: started by event touch unless :trigger says, its sheet, opacity, facing and list.
  def sight_event(id, name, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 2), :sprite => opts.fetch(:sprite, ""), :through => opts[:through] || false,
                        :list => opts.fetch(:list, []) + [cmd(0)])
    ev = SeenEvent.new(:id => id, :name => name, :x => x, :y => y, :pages => [page], :opacity => opts.fetch(:opacity, 255),
                       :direction => opts.fetch(:direction, 2))
    ev.through = opts[:through] || false
    place(ev)
  end

  # Puts ev on the map and starts a new frame.
  def place(ev)
    $game_map.events[ev.id] = ev
    PokeAccess::Pathfinder.invalidate_cache(true)
    World.next_frame
    ev
  end

  # An event command.
  def cmd(code, pars = [], indent = 0)
    TestCmd.new(code, pars, indent)
  end

  # A spoken text by its key.
  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end
end
