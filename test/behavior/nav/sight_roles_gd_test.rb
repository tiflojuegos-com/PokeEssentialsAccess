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
    Sight.clear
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

  test "Golden Crown 110:32, a trainer whose event is the gym's door once beaten, is that way out from then on" do
    fight = [cmd(355, ["pbTrainerIntro(:LASS)"]), cmd(101, ["Erika uses grass-type Pokemons."]),
             cmd(111, [12, "pbTrainerBattle(:LASS,\"Cliss\")"]), cmd(123, ["A", 0], 1), cmd(0, [], 1), cmd(412), cmd(0)]
    door = [cmd(250, [nil]), cmd(223, [nil, 6]), cmd(106, [8]), cmd(201, [0, 77, 5, 5, 0, 0]), cmd(0)]
    pages = [TestPage.new(:trigger => 2, :sprite => "trchar072", :list => fight),
             TestPage.new(:trigger => 1, :list => door, :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
    with_trainer_classes(:LASS => "Lass") do
      names = pages.map do |live|
        Loc.clear_verdicts
        Loc.target_name(place(TestGameEvent.new(:id => 32, :name => "Trainer(7)", :x => 5, :y => 9, :pages => pages, :active_page => live)))
      end
      assert_equal ["Lass", PokeAccess::I18n.t(:loc_exit)], names
    end
  end

  # Platinum Dawn 487:90, a contest's rival: a Hiker in the first round and, from the page his defeat turns on, Jessilina,
  # each page followed by the one its battle leaves.
  def contest_event(live)
    round = lambda do |sheet, line, call, letter|
      TestPage.new(:trigger => 2, :sprite => sheet, :list => [cmd(101, [line]), cmd(111, [12, call]), cmd(0, [], 1), cmd(412), cmd(0)],
                   :condition => letter ? { :self_switch_valid => true, :self_switch_ch => letter } : {})
    end
    after = lambda do |sheet, line, letter|
      TestPage.new(:trigger => 3, :sprite => sheet, :list => [cmd(101, [line]), cmd(0)],
                   :condition => { :self_switch_valid => true, :self_switch_ch => letter })
    end
    pages = [round.call("trchar026", "\\bI'll hypnotize the crowd.", "pbTrainerBattle(:HIKER,\"Seagull\",nil,false,0,false,0)", nil),
             after.call("trchar026", "\\bThat's the battle.", "A"),
             round.call("trchar020", "\\rJessilina: It's my time to shine!",
                        "pbTrainerBattle(:BEAUTY,\"Jessilina\",nil,false,1,false,0)", "B"),
             after.call("trchar006", "\\bJames: That's the battle.", "C")]
    place(TestGameEvent.new(:id => 90, :name => "Trainer(6)", :x => 5, :y => 9, :pages => pages, :active_page => pages[live]))
  end

  test "Platinum Dawn 487:90, a rival who changes with each round, is named by the battle of the page it is on" do
    with_trainer_classes(:HIKER => "Hiker", :BEAUTY => "Beauty") do
      beaten = lambda { |name| PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) }
      assert_equal ["Hiker", beaten.call("Hiker"), "Beauty Jessilina", beaten.call("Beauty")],
                   (0..3).map { |live| Loc.trainer_name(contest_event(live)) }
    end
  end

  # An event named for its sight whose pages are each [sheet, line, battle call or nil, condition or nil], the live one by
  # index: a page that fights is started by sight, any other by the action key.
  def changing_event(name, pages, live)
    built = pages.map do |sheet, line, call, cond|
      list = [cmd(101, [line])]
      list.concat([cmd(111, [12, call]), cmd(123, ["A", 0], 1), cmd(0, [], 1), cmd(412)]) if call
      TestPage.new(:trigger => call ? 2 : 0, :sprite => sheet, :list => list.push(cmd(0)), :condition => cond || {})
    end
    place(TestGameEvent.new(:id => 22, :name => name, :x => 5, :y => 9, :pages => built, :active_page => built[live]))
  end

  # The names an event of changing_event is said by on each of its pages.
  def names_by_page(name, pages)
    (0...pages.length).map { |live| Loc.target_name(changing_event(name, pages, live)) }
  end

  BEATEN = { :self_switch_valid => true, :self_switch_ch => "A" }

  test "Fire Ash 115:22, a waiter of the S.S. Anne who turns out a Rocket, is no trainer until he shows it" do
    alarm = { :switch1_valid => true, :switch1_id => 37 }
    pages = [["NPC 09", "\\bHow may I serve you?"],
             ["trchar056", "\\bGet back in your room!", "pbTrainerBattle(:TEAMROCKET_M,\"Grunt\")", alarm],
             ["trchar056", "\\bJust get out of here.", nil, BEATEN]]
    with_trainer_classes(:TEAMROCKET_M => "Team Rocket") do
      beaten = PokeAccess::I18n.t(:loc_trainer_beaten, :name => "Team Rocket")
      assert_equal [PokeAccess::I18n.t(:loc_person), "Team Rocket", beaten], names_by_page("Trainer(4)", pages)
    end
  end

  test "Eternal Emerald 638:30, a boy who drops his disguise once beaten, keeps the class he fought as" do
    pages = [["Npc- Fake Tree", "Have you seen me?", "TrainerBattle.start(:NINJABOY, \"Lung\", 0)"],
             ["NPC 01 (2)", "You know what's crummy about hiding? It's lonely.", nil, BEATEN]]
    with_trainer_classes(:NINJABOY => "Ninja Boy") do
      beaten = PokeAccess::I18n.t(:loc_trainer_beaten, :name => "Ninja Boy")
      assert_equal ["Ninja Boy", beaten], names_by_page("Trainer(2)", pages)
    end
  end

  test "Zeta 686:18, a Cipher grunt or an Aqua one by the side the player took, is each said by the battle of their own sheet" do
    aqua = { :switch1_valid => true, :switch1_id => 269 }
    pages = [["cipher_grunt", "\\bThis is where everything ends, hehehe.", "pbTrainerBattle(:CIPHERGRUNT,\"Grunt\")"],
             ["grunt_m", "\\bGrr! You foolish Cipher agent!", "pbTrainerBattle(:AQUAGRUNT_M,\"Grunt\")", aqua],
             ["cipher_grunt", "\\bDo you legitimately think you can stop us?", nil, BEATEN],
             ["grunt_m", "\\bMy other friends won't let you get all the way!", nil, BEATEN.merge(aqua)]]
    with_trainer_classes(:CIPHERGRUNT => "Team Cipher") do
      aqua_name = PokeAccess::Data.trainer_type_name(:AQUAGRUNT_M)
      beaten = ["Team Cipher", aqua_name].map { |name| PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) }
      assert_equal ["Team Cipher", aqua_name] + beaten, names_by_page("Trainer(4)", pages)
    end
  end

  test "a trainer's own name is left out where the class already says it" do
    with_trainer_classes(:LEADER_Koga => "Leader Koga") do
      list = [cmd(101, ["\\bKoga: Fwahahaha!"]), cmd(111, [12, "pbTrainerBattle(:LEADER_Koga,\"Koga\")"]), cmd(0, [], 1), cmd(412)]
      assert_equal "Leader Koga", Loc.trainer_name(sight_event(1, "Trainer(3)", 5, 8, "trchar073", list, 2))
    end
  end

  test "a trainer whose line another speaker opens, or whose battle has another name, keeps the class" do
    with_trainer_classes(:TEAMROCKET => "Team Rocket") do
      said = ["\\bJames: Jessie, how much longer?", "\\bListen, is that a voice I hear?"].map do |line|
        list = [cmd(101, [line]), cmd(111, [12, "pbTrainerBattle(:TEAMROCKET,\"Jessie and James\")"]), cmd(0, [], 1), cmd(412)]
        Loc.trainer_name(sight_event(1, "Trainer(3)", 5, 8, "trchar073", list, 2))
      end
      assert_equal ["Team Rocket", "Team Rocket"], said
    end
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

  # Runs the block with these trainer classes in the game's data, by id.
  def with_trainer_classes(names)
    GameData::TrainerType::NAMES.merge!(names)
    yield
  ensure
    names.each_key { |id| GameData::TrainerType::NAMES.delete(id) }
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
