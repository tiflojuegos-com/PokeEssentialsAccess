# Pokemon Eternal Emerald's puzzles on the shipped profile: the statues of Mossdeep Gym, the pads of Mauville Gym, the
# cracked ice of Sootopolis Gym, the hidden holes of Lavaridge Gym and the panels of Team Aqua's hideout, and the side
# sites' switches, each as heard with the puzzle assist and without it.
class EmeraldPuzzlesTest < PokeAccessTest
  def setup
    super
    @self_switches = $game_self_switches
    $game_self_switches = {}
  end

  def teardown
    $game_self_switches = @self_switches
    super
  end

  test "Mossdeep Gym names its statues and switches, and the assist counts the steps each switch still needs" do
    on_mossdeep
    assert_includes names, t(:em_statue)
    assert_equal 3, names.count(t(:em_statue_switch)), "the one inside a wall is not listed"
    refute_includes info_key.to_s, t(:em_mossdeep_press_hint, :n => 2, :place => "2 #{t(:dir_right)}")
    PokeAccess::Config.puzzle_assist = true
    assert_equal 3, names.count(t(:em_statue_switch)), "nor with the assist"
    assert_equal [:em_mossdeep_press_hint, { :n => 2, :place => "2 #{t(:dir_right)}" }], mossdeep.press_hint(51)
    hint = t(:em_mossdeep_press_hint, :n => 2, :place => "2 #{t(:dir_right)}")
    assert_match(/2 .*\.\z/, hint, "the line names the count and ends whole")
    assert_includes info_key, hint
    stand(16, 34)
    assert_equal PokeAccess.sentences([t(:em_mossdeep_press_hint, :n => 2, :place => t(:em_here)), t(:em_step_again)]),
                 mossdeep.press_hint(51), "on the switch itself it says how to step on it again"
    stand(14, 34)
    layout(51, 2)
    assert_equal [:em_mossdeep_press_hint, { :n => 3, :place => "6 #{t(:dir_left)}, 29 #{t(:dir_up)}" }], mossdeep.press_hint(45)
    layout(45, 3)
    assert_includes info_key, "Las estatuas dejan el paso libre: las placas llevan hasta Tate y Liza."
    move(48, 1, 1)
    assert_equal :em_mossdeep_reset_hint, mossdeep.press_hint(51), "statues out of every layout ask to start over"
    $game_switches[10] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Mauville Gym's second room points to each pad in turn and drops a pad's name once it is down" do
    on_map(184)
    { 1 => [14, 43], 10 => [5, 38], 22 => [13, 34] }.each { |id, (x, y)| place(id, x, y, [], :trigger => 1, :tile_id => 443) }
    assert_equal 3, names.count(t(:em_mauville_pad))
    PokeAccess::Config.puzzle_assist = true
    assert_equal [:em_mauville_next, { :place => "5 #{t(:dir_right)}, 3 #{t(:dir_down)}" }], mauville.next_pad
    $game_switches[153] = true
    assert_equal [:em_mauville_next, { :place => "4 #{t(:dir_left)}, 2 #{t(:dir_up)}" }], mauville.next_pad
    assert_equal 2, names.count(t(:em_mauville_pad))
    $game_switches[154] = true
    $game_switches[155] = true
    assert_nil mauville.next_pad
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Sootopolis Gym follows the order the player takes on each floor and asks to start over off every order" do
    on_map(581)
    ICE.each { |id, (x, y)| place(id, x, y, [], :trigger => 1, :tile_id => 459) }
    $game_player.x = 8
    $game_player.y = 20
    PokeAccess::Config.puzzle_assist = true
    assert_equal [8, 19], soot.next_tile(0)
    crack(9)
    assert_equal [7, 19], soot.next_tile(0)
    crack(16)
    assert_nil soot.next_tile(0), "a tile out of the only order"
    assert_equal :em_soot_restart_hint, soot.hint(0)
    assert_includes info_key, "romper una baldosa pisada para caer al sótano"
    $game_variables[141] = 7
    crack(14)
    crack(29)
    assert_equal [10, 14], soot.next_tile(1), "the east-first order of the second floor"
    assert_equal [:em_soot_next_hint, { :place => "2 #{t(:dir_right)}, 6 #{t(:dir_up)}" }], soot.hint(1)
    $game_variables[142] = 19
    assert_equal [8, 9], soot.next_tile(2)
  end

  test "Lavaridge Gym and Aqua's hideout list the right way and leave the rest out, with the assist alone" do
    on_map(237)
    { 3 => [10, 25], 7 => [4, 30], 8 => [2, 32], 11 => [2, 20] }.each do |id, (x, y)|
      place(id, x, y, [TestCmd.new(201, [0, 236, 1, 1, 2, 0])], :trigger => 1)
    end
    stand(3, 26)
    assert_equal 11, lava.right(237), "one vent per tile, the one that leads on"
    refute PokeAccess::Puzzles.hidden_event?($game_map.events[7]), "nothing hidden without the assist"
    PokeAccess::Config.puzzle_assist = true
    assert PokeAccess::Puzzles.hidden_event?($game_map.events[7])
    refute PokeAccess::Puzzles.hidden_event?($game_map.events[11])
    assert_equal 1, names.count(t(:puzzle_right_way)), "a single right way listed"
    stand(10, 25)
    assert_equal 7, lava.right(237), "not the vent back to the middle"
    stand(4, 31)
    assert_equal 7, lava.right(237)
    on_map(236)
    stand(7, 21)
    assert_equal 15, lava.right(236), "the vent from (4,31) lands here, and this hole leads on to (3,26), whose way is 11"
    stand(18, 19)
    assert_equal :walk, lava.right(236)
    on_map(388)
    stand(45, 10)
    assert_equal 14, aqua.right(388)
    stand(45, 14)
    assert_equal 19, aqua.right(388), "panel 14 lands here and this tile points on, not back"
    $game_switches[264] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Aqua's hideout lists every panel once Matt is beaten, assist or not, and only the way to Matt before" do
    on_map(389)
    { 9 => [8, 8, 389], 10 => [31, 17, 389], 11 => [32, 20, 388] }.each do |id, (x, y, map)|
      place(id, x, y, [TestCmd.new(201, [0, map, 1, 1, 2, 0])], :trigger => 1)
    end
    PokeAccess::Config.puzzle_assist = true
    hidden = lambda { [9, 10, 11].select { |id| PokeAccess::Puzzles.hidden_event?($game_map.events[id]) } }
    stand(9, 8)
    assert_equal [[10, 11], 1], [hidden.call, names.count(t(:puzzle_right_way))]
    stand(24, 19)
    assert_equal [9, 10, 11], hidden.call
    $game_switches[264] = true
    World.next_frame
    assert_equal [[], 0], [hidden.call, names.count(t(:puzzle_right_way))]
    stand(9, 8)
    assert_equal [[], 0], [hidden.call, names.count(t(:puzzle_right_way))]
  end

  test "the swamp's buttons and the plant's count go with the assist, the forest's and the desert's levers for all" do
    on_map(791)
    { 87 => [100, 4], 88 => [39, 8], 94 => [44, 35] }.each { |id, (x, y)| place(id, x, y, [TestCmd.new(101, ["?"])]) }
    refute_includes names, t(:em_swamp_button)
    PokeAccess::Config.puzzle_assist = true
    assert_equal 3, names.count(t(:em_swamp_button))
    $game_self_switches[[791, 88, "A"]] = true
    assert_equal 2, names.count(t(:em_swamp_button))
    on_map(530)
    [1, 2, 12, 40].each_with_index { |id, i| place(id, 10 + i, 10, [], :tile_id => 1589) }
    assert_equal 4, names.count(t(:em_lever)), "drawn as levers"
    $game_switches[1287] = true
    assert_includes tick.map(&:first), t(:em_levers_open)
    on_map(475)
    PokeAccess::Config.puzzle_assist = true
    assert_equal :em_sealed_hint, story.sealed_hint, "a party the test has not set is not ready"
    assert_includes info_key, t(:em_sealed_hint)
    on_map(842)
    place(22, 95, 9, [TestCmd.new(201, [0, 841, 102, 17, 2, 0])], :tile_id => 2248)
    assert_equal t(:em_lever), PokeAccess::Locator.target_name($game_map.events[22]),
                 "a lever that shows its far passage is named as one, not as the way it takes"
    place(23, 90, 9, [TestCmd.new(201, [0, 841, 102, 17, 2, 0])], :tile_id => 2248)
    refute_equal t(:em_lever), PokeAccess::Locator.target_name($game_map.events[23])
    on_map(539)
    place(8, 26, 41, [], :tile_id => 2630)
    assert_equal [t(:em_lever)], names
  end

  test "Baobab Lab's assist names the next can of the plan by the switches on, and the way once the doors allow it" do
    on_map(536)
    $game_player.x = 46
    $game_player.y = 42
    PokeAccess::Config.puzzle_assist = true
    assert_equal [:em_baobab_press, { :place => "19 #{t(:dir_left)}, 6 #{t(:dir_up)}" }], baobab.hint
    $game_switches[245] = true
    assert_equal 9, baobab.next_step
    $game_switches[246] = true
    assert_equal 21, baobab.next_step
    [245, 246].each { |s| $game_switches[s] = false }
    $game_switches[249] = true
    assert_equal :em_baobab_walk, baobab.hint
    assert_includes info_key, t(:em_baobab_walk)
    $game_self_switches[[536, 39, "A"]] = true
    assert_equal [:em_baobab_restore, { :place => "19 #{t(:dir_left)}, 6 #{t(:dir_up)}" }], baobab.restore_hint
    $game_switches[245] = true
    assert_equal [:em_baobab_restore, { :place => "18 #{t(:dir_left)}, 13 #{t(:dir_up)}" }], baobab.restore_hint
    $game_switches[246] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "a Baobab can warns with the assist alone, before it is pressed, of the story it would undo elsewhere" do
    on_map(536)
    baobab::CANS.each { |id, (x, y)| place(id, x, y, [TestCmd.new(101, ["?"])]) }
    [245, 246].each { |s| $game_switches[s] = true }
    tick
    assert_empty use(22), "nothing without the assist"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:em_baobab_undo_both)], use(22)
    assert_equal [t(:em_baobab_undo_grunts)], use(8)
    assert_empty use(9), "a can that turns neither off says nothing"
    $game_switches[246] = false
    assert_empty use(8), "nothing to undo once that flag is already off"
    assert_equal [t(:em_baobab_undo_kecleon)], use(21)
    assert_match(/Devon Scope\.\z/, t(:em_baobab_undo_kecleon), "the warning ends whole")
  end

  test "the Trick House points to each switch, the scroll and the door, and room 7 follows its statues" do
    on_map(222)
    PokeAccess::Config.puzzle_assist = true
    $game_player.x = 13
    $game_player.y = 14
    assert_equal [:em_trick_next, { :place => "1 #{t(:dir_up)}" }], trick.hint(222)
    [172, 173, 174, 179].each { |s| $game_switches[s] = true }
    assert_equal :em_trick_scroll_hint, trick.hint(222)[0]
    $game_switches[175] = true
    assert_equal :em_trick_door_hint, trick.hint(222)[0]
  end

  test "the Trick House's room 7 is searched from where the player and the statues stand" do
    room7
    assert_equal [:em_trick_next, { :place => "7 #{t(:dir_right)}, 2 #{t(:dir_up)}" }], trick.hint7, "in step on a fresh visit"
    step7(7)
    assert_equal 5, trick.search7(:scroll)
    step7(5)
    assert_equal :em_step_again, trick.hint7, "the same trigger once more, with the player on it"
    [5, 9, 11].each { |id| step7(id) }
    assert_equal :em_trick_scroll_hint, trick.hint7[0]
    $game_switches[1147] = true
    stand(13, 19)
    assert_equal 11, trick.search7(:door), "after the scroll the door's steps begin"
    room7
    [7, 9, 5, 5].each { |id| step7(id) }
    assert_equal 9, trick.search7(:scroll), "9 stepped on before 5: 11 lies behind its statue until 9 is stepped on again"
    $game_switches[1148] = true
    assert_nil PokeAccess::Puzzles.info_line, "nothing more once the door is open"
  end

  test "the Trick House's room 7 keeps its answer until a statue or a trigger's turn changes, or the player comes in again" do
    room7
    runs = 0
    was = trick.method(:turns7)
    trick.define_singleton_method(:turns7) { runs += 1; was.call }
    first = trick.hint7
    stand(10, 23)
    assert_equal [first[0], 1], [trick.hint7[0], runs], "walking about searches nothing again"
    step7(7)
    assert_equal t(:em_trick_next, :place => "8 #{t(:dir_left)}, 5 #{t(:dir_up)}"), t(*trick.hint7)
    assert_equal 2, runs
    PokeAccess::World::Epoch.touch(:map)
    trick.hint7
    assert_equal 3, runs
  ensure
    trick.define_singleton_method(:turns7, was) if was
  end

  test "the Trick House's room 7 left with its first trigger one step short asks for that step and to come back in" do
    room7
    half7(7, 3)
    assert_equal [:em_trick7_finish, { :place => "7 #{t(:dir_right)}, 2 #{t(:dir_up)}" }], trick.hint7
    stand(16, 21)
    assert_equal PokeAccess.sentences([t(:em_step_again), t(:em_trick7_reenter)]), trick.hint7, "on the trigger itself"
    move(4, 15, 19)
    move(3, 17, 21)
    half7(7, 0)
    stand(16, 21)
    assert_equal :em_trick7_reenter, trick.hint7, "the turn is ended, and the statue left in the corridor goes on coming back in"
    room7
    [5, 9, 11].each { |id| half7(id, 3) }
    assert_equal :em_trick_next, trick.hint7[0], "the others left short shut nothing"
  end

  test "Baobab Lab's assist tells the side of the doors the player is on, and overlooks the switch that opens nothing" do
    on_map(536)
    [245, 248, 250].each { |s| $game_switches[s] = true }
    stand(28, 36)
    assert_equal 9, baobab.next_step, "in the south only the cans at (28,29) and (37,36) are within reach"
    stand(20, 22)
    assert_equal 22, baobab.next_step
    { [250, 245] => 9, [250, 247] => 8, [250, 245, 246] => 21, [246] => 21 }.each do |on, can|
      (245..250).each { |s| $game_switches[s] = on.include?(s) }
      assert_equal can, baobab.next_step, "with #{on.sort.inspect} on"
    end
  end

  test "cracked floors are said as such, whole or broken, and on Sky Pillar's fourth floor the way up is the fall" do
    on_map(576)
    place(1, 12, 6, [TestCmd.new(201, [0, 575, 12, 6, 2, 0])], :trigger => 1, :tile_id => 440)
    place(9, 14, 7, [TestCmd.new(201, [0, 575, 14, 7, 2, 0])], :trigger => 1, :tile_id => 440)
    $game_self_switches[[576, 9, "A"]] = true
    assert_equal [t(:em_crack), t(:em_crack_broken)].sort, names.sort
    assert_equal t(:em_crumble_rule), PokeAccess::Puzzles.info_line
    PokeAccess::Config.puzzle_assist = true
    assert_equal "Hay que cruzar en bici, sin soltar la flecha y sin pisar dos veces la misma baldosa. " \
                 "Suelo agrietado: cede y hace caer al piso de abajo.", PokeAccess::Puzzles.info_line
    on_map(578)
    stand(12, 3)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, "sin pisar dos veces la misma baldosa, hasta 7 izquierda, 2 abajo, un suelo firme"
    stand(7, 3)
    assert_equal t(:em_crumble_rule), PokeAccess::Puzzles.info_line, "past the fall only the stairs are left"
    on_map(144)
    PokeAccess::Config.puzzle_assist = true
    assert_equal "Hay que cruzar en bici. Suelo agrietado: a pie cede y hace caer al piso de abajo.", PokeAccess::Puzzles.info_line
  end

  test "Navel Rock's assist tells where each maze's panels lead, and nothing in the rooms between them" do
    on_map(716)
    PokeAccess::Config.puzzle_assist = true
    stand(14, 10)
    assert_equal t(:em_navel_upper_hint), info_key
    stand(38, 57)
    assert_nil PokeAccess::Puzzles.info_line, "no panel here leads to Ho-Oh"
    stand(17, 75)
    assert_equal t(:em_navel_hint), info_key
  end

  test "Seafoam says each boulder that falls, without the assist too; the Sky Base points to seed and soil in turn" do
    on_map(725)
    place(4, 27, 15, [TestCmd.new(355, ["pbPushThisBoulder"])], :trigger => 1, :sprite => "Object boulder")
    refute_includes tick.map(&:first), t(:em_seafoam_fell)
    $game_switches[650] = true
    assert_includes tick.map(&:first), t(:em_seafoam_fell)
    assert_equal [], names, "which boulders count goes with the assist"
    on_map(566)
    $game_player.x = 21
    $game_player.y = 50
    PokeAccess::Config.puzzle_assist = true
    assert_equal [:em_sky_seed_hint, { :place => "3 #{t(:dir_down)}" }], sky.hint(566)
    $game_switches[514] = true
    assert_equal [:em_sky_plant_hint, { :place => "11 #{t(:dir_left)}, 4 #{t(:dir_up)}" }], sky.hint(566)
    $game_switches[515] = true
    assert_equal :em_sky_seed_hint, sky.hint(566)[0]
  end

  private

  def baobab; PokeAccess::EmBaobab; end
  def lava; PokeAccess::EmLavaridge; end
  def aqua; PokeAccess::EmAquaHideout; end

  # Puts the player on (x, y).
  def stand(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end
  def trick; PokeAccess::EmTrickHouse; end

  # Where each trigger of room 7 leaves its statues, step by step, as its pages move them.
  TURNS7 = { 7 => [{ 4 => [16, 19], 3 => [17, 22] }, { 4 => [16, 20], 3 => [16, 22] }, { 4 => [17, 20], 3 => [16, 23] },
                   { 4 => [17, 19], 3 => [17, 23] }],
             5 => [{ 6 => [12, 19] }, { 6 => [11, 19] }, { 6 => [11, 20] }, { 6 => [12, 20] }],
             9 => [{ 8 => [18, 4] }, { 8 => [18, 5] }, { 8 => [19, 5] }, { 8 => [19, 4] }],
             11 => [{ 10 => [12, 8] }, { 10 => [11, 8] }, { 10 => [11, 9] }, { 10 => [12, 9] }] }

  # A fresh visit to room 7, on its way in, with the assist.
  def room7
    on_map(314)
    [1147, 1148].each { |s| $game_switches[s] = false }
    @turned = Hash.new(0)
    TURNS7.each { |id, lays| lays[0].each { |ev, (x, y)| place(ev, x, y, [], :tile_id => 527) }; half7(id, 0) }
    stand(9, 23)
    PokeAccess::Config.puzzle_assist = true
  end

  # One step onto the trigger id of room 7, in step.
  def step7(id)
    @turned[id] = (@turned[id] + 1) % 4
    TURNS7[id][@turned[id]].each { |ev, (x, y)| move(ev, x, y) }
    half7(id, @turned[id])
    stand(*trick::AT7[id])
  end

  # The flags the trigger id of room 7 keeps after n steps of a turn.
  def half7(id, n)
    $game_self_switches[[314, id, "A"]] = n > 0
    $game_variables[trick::VARS7[id]] = n > 0 ? n - 1 : -1
  end
  def sky; PokeAccess::EmSkyBase; end

  ICE = { 9 => [8, 19], 12 => [7, 19], 13 => [7, 18], 15 => [8, 18], 16 => [9, 18], 17 => [9, 17], 18 => [8, 17],
          14 => [8, 14], 19 => [7, 14], 29 => [9, 14], 30 => [10, 14], 28 => [9, 13] }

  def mossdeep; PokeAccess::EmMossdeep; end
  def mauville; PokeAccess::EmMauville; end
  def soot; PokeAccess::EmSootopolis; end
  def story; PokeAccess::EmStorySwitches; end

  # The lines said as the player uses event id.
  def use(id)
    tick
    PokeAccess::World::Mechanics.used($game_map.events[id])
    tick.map(&:first)
  end

  # The spoken text of an i18n key.
  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end

  # Declares the shipped puzzles and puts the player on map with every flag of these puzzles off.
  def on_map(map)
    Harness.load_puzzles("emerald")
    PokeAccess::Puzzles.instance_variable_set(:@told, {})
    PokeAccess::Config.puzzle_assist = false
    $game_map.map_id = map
    $game_map.events.clear
    ([7, 10, 11, 151, 152, 153, 154, 155, 172, 173, 174, 175, 177, 179, 264, 777, 778, 1075, 1147, 1287] + (245..250).to_a +
     (514..521).to_a + (648..655).to_a).each { |s| $game_switches[s] = false }
    [141, 142, 143, 152, 176, 243].each { |v| $game_variables[v] = 0 }
    $game_player.x = 9
    $game_player.y = 40
    World.next_frame
  end

  # Mossdeep Gym as the player enters it: statues where the map draws them, the switches and the player at the door.
  def on_mossdeep
    on_map(452)
    mossdeep::LAYOUTS.each_value { |lays| lays[0].each { |id, (x, y)| place(id, x, y, [], :tile_id => 462) } }
    [[17, 5, 8], [23, 4, 18], [24, 5, 18], [34, 4, 8], [35, 9, 7], [36, 11, 8]].each { |id, x, y| place(id, x, y, [], :tile_id => 462) }
    { 51 => [16, 34], 45 => [8, 5], 25 => [2, 18], 38 => [1, 10] }.each do |id, (x, y)|
      place(id, x, y, [TestCmd.new(209, [40, nil])], :trigger => 1)
    end
    $game_player.x = 14
    $game_player.y = 34
  end

  # Puts group's statues in its layout n.
  def layout(group, n)
    mossdeep::LAYOUTS[group][n].each { |id, (x, y)| move(id, x, y) }
  end

  # Cracks the Sootopolis tile id: its self switch A.
  def crack(id)
    $game_self_switches[[581, id, "A"]] = true
    World.next_frame
  end

  # An event at (x, y) whose live page runs list, placed on the map.
  def place(id, x, y, list, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""), :list => list)
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page,
                           :tile_id => opts.fetch(:tile_id, 0))
    $game_map.events[id] = ev
    World.next_frame
    ev
  end

  # Moves event id to (x, y).
  def move(id, x, y)
    ev = $game_map.events[id]
    ev.x = x
    ev.y = y
    World.next_frame
  end

  # The names the puzzles category lists now.
  def names
    PokeAccess::Puzzles.category_targets.map { |x| x.respond_to?(:key) ? x.name : PokeAccess::Locator.target_name(x) }
  end

  # One frame of the puzzle: what it said.
  def tick
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.log.dup
  end

  # What the info key says on the map now.
  def info_key
    PokeAccess::Info.map_text
  end
end
