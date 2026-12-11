# What the locator and the watchers make of events named for their sight alone by what they do (Locator.sight_role)
# where the game's data is GameData, on pages copied from the games: someone who blocks the way, trainers fought from a
# partner's autorun page or a common event, a wild Pokemon, and a trainer already beaten.
class SightRolesGdTest < PokeAccessTest
  Loc = PokeAccess::Locator
  Sight = PokeAccess::Routes::Sight
  CATS = [:all, :people, :objects, :exits, :signs, :extras]
  # A common event as the engine keeps it.
  CommonEvent = Struct.new(:list, :trigger, :switch_id)

  def setup
    super
    @commons = $data_common_events
  end

  def teardown
    $data_common_events = @commons
    Loc.forget_partners
    PokeAccess::Config.avoid_trainers = false
    Sight.clear
    World.clear_events
    World.next_frame
    super
  end

  test "Infinite Fusion 171:58, someone who pushes the player a step back off the road, blocks the way and watches" do
    back = TestMoveRoute.new([TestMoveCmd.new(4), TestMoveCmd.new(0)])
    turn = TestMoveRoute.new([TestMoveCmd.new(18), TestMoveCmd.new(0)])
    list = [cmd(355, ["pbCallBub(2,@event_id) "]), cmd(101, ["Hey, are you going to the Pokémon league?"]),
            cmd(355, ["pbCallBub(2,@event_id) "]), cmd(101, ["Pfff, you don't even have a Pokédex yet!"]),
            cmd(401, ["I'm not letting you through!"]), cmd(209, [-1, back]), cmd(209, [0, turn])]
    ev = sight_event(58, "Trainer(4)", 5, 8, "BW004", list, 6)
    said = PokeAccess::I18n.t(:loc_sight_block, :name => PokeAccess::I18n.t(:loc_person))
    assert_equal [:block, said, [:all, :people], :npc, true], [Loc.sight_role(ev)] + seen(ev)
  end

  test "Fire Ash 214:129, a duet leader whose sight turns on the autorun page that fights, is a trainer" do
    Loc.register_battle_call(/\bduetBattle\b/, :trainer)
    milo = [cmd(101, ["\\bMilo: Well then, shall we get this haystack rolling? This is gonna be a doozy!"]),
            cmd(122, [56, 56, 1, 0, 1])]
    ev = sight_event(129, "Trainer(7)", 5, 4, "SECRET_Milo", milo, 4)
    duet = [cmd(122, [56, 56, 0, 0, 0]), cmd(111, [12, "duetBattle"]), cmd(117, [24], 1), cmd(0, [], 1), cmd(411),
            cmd(355, ["pbDeregisterPartner"], 1), cmd(115, [], 1), cmd(0, [], 1), cmd(412), cmd(0)]
    pages = [TestPage.new(:trigger => 0, :list => [cmd(0)]),
             TestPage.new(:trigger => 3, :list => duet, :condition => { :variable_valid => true, :variable_id => 56,
                                                                       :variable_value => 2 })]
    place(TestGameEvent.new(:id => 135, :name => "Duet Battle", :x => 2, :y => 2, :pages => pages))
    PokeAccess::Config.avoid_trainers = true
    assert_equal [:trainer, PokeAccess::I18n.t(:loc_trainer), true], [Loc.sight_role(ev)] + seen(ev).values_at(0, 3)
  ensure
    Loc::BATTLE_CALLS.delete_if { |re, _k| re == /\bduetBattle\b/ }
  end

  test "Vitro 80:1, a Persian statue whose common event fights the Rockets, is a trainer" do
    rockets = [cmd(355, ["pbTrainerIntro(:TEAMROCKET_M)"]), cmd(101, ["¡Oye! ¿Y tú cómo has entrado aquí?"]),
               cmd(355, ["trainer = createTrainer(56, \"Rocket\", "]), cmd(655, ["party)"]),
               cmd(655, ["result = customTrainerBattle(trainer, "]), cmd(655, ["_I(\"¡Vaya...! Fallé...\"))"]), cmd(0)]
    $data_common_events = { 70 => CommonEvent.new(rockets, 0, 1) }
    list = [cmd(111, [12, "$game_player.x != 11"]), cmd(101, ["\\w[menuskin]\\C[8]Es una estatua de Persian... "], 1),
            cmd(0, [], 1), cmd(411), cmd(207, [0, 3], 1), cmd(117, [70], 1), cmd(0, [], 1), cmd(412)]
    ev = sight_event(1, "Trainer(4)", 11, 4, "Estatua Persian", list, 2)
    assert_equal [:trainer, PokeAccess::I18n.t(:loc_trainer)], [Loc.sight_role(ev), Loc.target_name(ev)]
  end

  test "Ashen Frost 283:2, a Litwick that attacks on sight, is said as the wild species it fights" do
    list = [cmd(106, [15]), cmd(101, ["\\c[7]Wick!"]), cmd(355, ["Pokemon.play_cry(:LITWICK)"]),
            cmd(355, ["WildBattle.start(:LITWICK,40)"])]
    ev = sight_event(2, "Trainer(1)", 6, 6, "607_attack", list, 4)
    said = with_species(:LITWICK) { Loc.target_name(ev) }
    name = PokeAccess::Data.species_name(:LITWICK)
    assert_equal [:wild, PokeAccess::I18n.t(:loc_wild, :name => name), [:all, :people], :npc],
                 [Loc.sight_role(ev), said] + seen(ev)[1, 2]
  end

  test "Golden Crown 86:8, a trainer whose page after the battle still starts by sight, stays a beaten trainer" do
    fight = [cmd(355, ["pbTrainerIntro(:LASS)"]), cmd(355, ["pbNoticePlayer(get_character(0))"]), cmd(101, ["Can we battle?"]),
             cmd(111, [12, "pbTrainerBattle(:LASS,\"Cliss\")"]), cmd(123, ["A", 0], 1), cmd(0, [], 1), cmd(412),
             cmd(355, ["pbTrainerEnd"]), cmd(0)]
    pages = [TestPage.new(:trigger => 2, :sprite => "trchar038", :list => fight),
             TestPage.new(:trigger => 2, :sprite => "trchar038", :list => [cmd(101, ["Such a shame on me!"]), cmd(0)],
                          :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
    ev = place(TestGameEvent.new(:id => 8, :name => "Trainer(3)", :x => 5, :y => 9, :pages => pages, :active_page => pages[1]))
    PokeAccess::Config.avoid_trainers = true
    beaten = PokeAccess::I18n.t(:loc_trainer_beaten, :name => Loc.battle_class(ev) || PokeAccess::I18n.t(:loc_trainer))
    assert_equal [:trainer, beaten, [:all, :people], true], [Loc.sight_role(ev)] + seen(ev).values_at(0, 1, 3)
  end

  # [name, the categories it is in, what it sounds as, whether it watches] for an event.
  def seen(ev)
    World.next_frame
    [Loc.target_name(ev), CATS.select { |c| Loc.in_category?(ev, c) }, PokeAccess::Sound::Scene.family_of(ev),
     Sight.watchers.any? { |w| w.rec.ev.equal?(ev) }]
  end

  # An event at (x,y) facing d, started by event touch, drawn with sheet and running list.
  def sight_event(id, name, x, y, sheet, list, d)
    page = TestPage.new(:trigger => 2, :sprite => sheet, :list => list + [cmd(0)])
    ev = TestGameEvent.new(:id => id, :name => name, :x => x, :y => y, :pages => [page])
    ev.direction = d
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

  # Runs the block with only the species ids given known to GameData::Species.try_get.
  def with_species(*ids)
    sp = GameData::Species
    sp.define_singleton_method(:try_get) { |i| ids.include?(i) ? sp.get(i) : nil }
    yield
  ensure
    sp.singleton_class.send(:remove_method, :try_get)
  end
end
