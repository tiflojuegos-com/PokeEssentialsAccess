# Soulstones' puzzles on the shipped profile: the subway's track panels, Sleeper Spire's door switches and traps, the tile
# floors of Carleton, the Time Matrix, Genesis' code, the tomb's inscriptions, the Media HQ, Fhenzhu's boulders, Jenola's
# buttons, Beta Omicron's keys and gravestones, the sewers' step by step and the side quests, each as heard without the
# puzzle assist and with it. Labels are checked as the key and values they give.
class Soulstones1PuzzlesTest < PokeAccessTest
  # The tiles of map 117 in event order (events 2 to 26), the only way across.
  FLOOR117 = [[12, 12], [12, 11], [11, 11], [10, 11], [9, 11], [8, 11], [8, 10], [8, 9], [9, 9], [9, 10], [10, 10], [11, 10],
              [11, 9], [12, 9], [12, 10], [13, 10], [13, 11], [14, 11], [15, 11], [16, 11], [16, 10], [16, 9], [15, 9], [14, 9],
              [13, 9]]
  # The tiles of map 119 in event order (events 2 to 72), as the map has them.
  FLOOR119 = [[12, 18], [12, 17], [13, 17], [14, 17], [15, 17], [16, 17], [16, 16], [15, 16], [14, 16], [13, 16],
              [12, 16], [11, 16], [11, 17], [10, 17], [9, 17], [8, 17], [8, 16], [9, 16], [10, 16], [10, 15],
              [9, 15], [8, 15], [8, 14], [9, 14], [9, 13], [8, 13], [8, 12], [8, 11], [8, 10], [8, 9], [9, 9],
              [9, 10], [9, 11], [9, 12], [10, 12], [10, 11], [10, 10], [11, 10], [11, 11], [11, 12], [11, 13],
              [11, 14], [11, 15], [12, 15], [12, 14], [13, 14], [14, 14], [14, 15], [15, 15], [16, 15], [16, 14],
              [16, 13], [15, 13], [14, 13], [13, 13], [12, 13], [12, 12], [13, 12], [14, 12], [15, 12], [16, 12],
              [16, 11], [16, 10], [15, 10], [15, 9], [14, 9], [13, 9], [13, 10], [12, 10], [12, 9], [11, 9]]

  # Mt. Fhenzhu's floors as the map walks them, from [x, y]: "#" wall, "E" a hole or a ladder, "=" the stones across the
  # lava. Each with where the player comes in and its boulders by event.
  FHENZHU = {
    208 => [[8, 7], [17, 11], { 6 => [13, 8], 7 => [10, 17], 8 => [18, 23] },
            %w(####.......### ##..........## .............. ..#......E..#. .............. ..E........... ..............
               .............. ...#.......##. ..##.#........ ..........#..# .............# ..E..........# ...........E.#
               .............# .............# .............# ###.##E##....# ###.#####....# .#..#####..###)],
    209 => [[8, 8], [29, 13], { 2 => [11, 17], 12 => [12, 25] },
            %w(#####..################ ###....################ ##...E.#########.#..... ##.....#########.......
               ##.....#########.....E. ##.E...#########....... ##.....#########....... ##.....##########......
               ##.....#########....... ##.....#########......# ##......########.#..... ##...#...#######.......
               ##.......#######....... ##.#.....#######...#### ##.......=======...#### .........#######...####
               .........#######...#### .........#######.###### .........#######...#### ...####################
               ...#################### ...#################### .E.####################)]
  }

  test "the subway numbers its panels in reading order and gives away the fakes with the assist alone" do
    on_map(396)
    sub = PokeAccess::SoulstonesSubway
    { 98 => [13, 14], 109 => [32, 14], 131 => [32, 25], 12 => [43, 76] }.each { |id, (x, y)| place(id, x, y, [TestCmd.new(122, [])]) }
    assert_equal junction(1, 0, "nsne"), sub.label(ev(98))
    assert_equal junction(3, 0, "oeno"), sub.label(ev(131)), "a fake one is a panel like the rest"
    assert_equal junction(13, 0, "oeso"), sub.label(ev(12))
    PokeAccess::Config.puzzle_assist = true
    assert_equal [:ss1_subway_fake, { :n => 3 }], sub.label(ev(131))
    $game_variables[259] = 2
    assert_equal junction(2, 2, "oeno"), sub.label(ev(109)), "the name goes with the lever"
    assert_equal junction(2, 0, "nsno"), sub.press_line(ev(109)), "a lever of three positions goes round"
    assert_equal junction(1, 1, "oese"), sub.press_line(ev(98))
    tick
    (251..264).each { |v| $game_variables[v] = 0 }
    assert_equal [], tick, "Cara's reset of every lever is told by her own words alone"
    $game_switches[177] = true
    assert_nil sub.press_line(ev(98)), "aboard, the panels no longer move"
  end

  test "the subway tells where the train and the cracked wall are, and with the assist the presses left after it" do
    on_map(396)
    place(170, 28, 5, nil)
    assert_equal PokeAccess.sentences([t(:ss1_subway_goal), t(:ss1_subway_rule)]), info_key
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(PokeAccess::SoulstonesSubway.hint[0], PokeAccess::SoulstonesSubway.hint[1])
    assert_includes PokeAccess::Puzzles.category_targets.map { |x| PokeAccess::Locator.target_name(x) }, t(:ss1_subway_wall)
    $game_switches[177] = true
    refute PokeAccess::Puzzles.active?
  end

  test "the subway's junctions, as named, take the train from the south to the wall with the levers Cara wants alone" do
    on_map(396)
    assert_equal 2, ride([0, 0, 1, 0, 1, 2, 1, 1, 2]), "out of the junction of panel 2 by the north"
    [251, 252, 253, 254, 255, 256, 257, 258, 259].each_with_index do |_v, i|
      off = [0, 0, 1, 0, 1, 2, 1, 1, 2]
      off[i] = (off[i] + 1) % 2
      refute_equal 2, ride(off), "with lever #{251 + i} off its place"
    end
  end

  test "the subway's assist counts the presses each true panel still needs, round its cycle, and sends to Cara once right" do
    on_map(396)
    sub = PokeAccess::SoulstonesSubway
    (251..264).each { |v| $game_variables[v] = 0 }
    assert_equal [[1, 1], [2, 2], [5, 1], [6, 2], [9, 1], [12, 1]], sub.presses
    assert_equal :ss1_subway_hint, sub.hint[0]
    $game_variables[256] = 1
    $game_variables[251] = 1
    assert_equal [[1, 1], [2, 2], [5, 1], [6, 1], [9, 1], [12, 1], [13, 1]], sub.presses, "a lever past its place goes on round"
    { 251 => 0, 252 => 0, 253 => 1, 254 => 0, 255 => 1, 256 => 2, 257 => 1, 258 => 1, 259 => 2 }.each { |v, n| $game_variables[v] = n }
    $game_variables[260] = 1
    assert_equal :ss1_subway_ready, sub.hint, "the fakes do not count"
    $game_switches[177] = true
    refute PokeAccess::Puzzles.active?
  end

  test "Sleeper Spire names its door switches by their number and says them as they flip" do
    on_map(44)
    place(10, 8, 8, [TestCmd.new(101, ["Activate?"])], :name => "Switch - Door 1")
    place(21, 22, 8, [TestCmd.new(101, ["Activate?"])], :name => "Switch - Door 2")
    assert_equal [:ss1_spire_switch, { :n => 2 }], PokeAccess::SoulstonesSpire.switch_label(ev(21))
    w = spec[:watch].find { |x| x[:switch] == 113 }
    assert_equal [[:ss1_spire_switch, { :n => 2 }], :ss1_spire_on], [w[:label], w[:on]]
    tick
    $game_switches[113] = true
    assert_equal 1, tick.length
  end

  test "Sleeper Spire's hidden traps are listed nowhere, its stones are while their slab has not been stood on" do
    on_map(41)
    trap = place(21, 5, 32, [TestCmd.new(201, [0, 41, 7, 33, 0, 0])], :trigger => 1, :name => "Walking Puzzle 1")
    exit_door = place(1, 7, 37, [TestCmd.new(201, [0, 40, 7, 3, 0, 0])], :trigger => 1, :name => "Exit")
    assert_equal [true, false], [trap, exit_door].map { |e| PokeAccess::Puzzles.hidden_event?(e) }
    assert_equal 18, listed.length
    assert_includes listed, [8, 25]
    $game_switches[114] = true
    World.next_frame
    assert_equal 12, listed.length, "the first stretch is disarmed"
    refute_includes listed, [8, 25]
  end

  test "what the game leaves to find out is said with the assist alone: the shrine's reset, the doors' and tiles' rules" do
    on_map(44)
    place(5, 9, 34, [TestCmd.new(102, [["Heal", "Reset Switches"], 0])], :name => "Healing Shrine")
    assert_equal t(:ss1_spire_shrine), name_of(5)
    refute_includes tick, t(:ss1_spire_rule)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_spire_shrine_reset), name_of(5)
    assert_includes info_key, t(:ss1_spire_rule)
    on_map(117)
    refute_includes info_key, t(:ss1_carleton_rule)
    on_map(401)
    place(32, 9, 11, [TestCmd.new(101, ["This terminal already has a set of explosives."])], :name => "Bomb Panel")
    assert_equal t(:ss1_plant_terminal), name_of(32)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_plant_terminal_set), name_of(32)
  end

  test "Windvale Monastery names the illusions that close its ways as they look" do
    on_map(138)
    place(4, 19, 17, [TestCmd.new(101, ["A wall of flame"])], :trigger => 1, :name => "Light", :sprite => "x")
    place(8, 16, 17, [TestCmd.new(101, ["A void"])], :trigger => 1, :name => "Particle effect - soot", :sprite => "x")
    assert_equal [t(:ss1_windvale_flames), t(:ss1_windvale_void)], [name_of(4), name_of(8)]
  end

  test "Sleeper Spire's assist leads room by room up to the summit as the switches stand" do
    on_map(41)
    spire = PokeAccess::SoulstonesSpire
    [[41, 7, 36, {}, :ss1_spire_hint_trap, 56], [41, 12, 22, { 114 => true }, :ss1_spire_hint_story, 135],
     [41, 18, 11, { 114 => true, 121 => true }, :ss1_spire_hint_north, 3],
     [44, 19, 36, { 112 => true }, :ss1_spire_hint_off1, 10], [44, 19, 36, {}, :ss1_spire_hint_door9, 9],
     [44, 28, 36, {}, :ss1_spire_hint_side_room, 5], [44, 10, 35, { 124 => true }, :ss1_spire_hint_side_room, 6],
     [46, 40, 10, {}, :ss1_spire_hint_side_room, 12], [46, 3, 32, {}, :ss1_spire_hint_side_room, 4],
     [46, 18, 36, {}, :ss1_spire_hint_side_room, 14], [46, 21, 24, {}, :ss1_spire_hint_side_room, 5],
     [46, 20, 10, {}, :ss1_spire_hint_on3, 10],
     [46, 20, 11, { 122 => true }, :ss1_spire_hint_door7, 7], [45, 19, 6, { 122 => true }, :ss1_spire_hint_on5, 33],
     [45, 19, 8, { 124 => true }, :ss1_spire_hint_door28, 28], [45, 19, 35, { 124 => true }, :ss1_spire_hint_maze, 34],
     [46, 39, 41, { 122 => true, 124 => true }, :ss1_spire_hint_summit, 1], [46, 5, 11, {}, :ss1_spire_hint_side_room, 6]
    ].each do |map, x, y, on, key, event|
      on_map(map)
      [112, 113, 114, 121, 122, 123, 124].each { |s| $game_switches[s] = on[s] || false }
      go(x, y)
      assert_equal key, spire.step, "map #{map} at #{x},#{y}"
      event ? assert_equal(event, spire.right_event, "at #{x},#{y}") : assert_nil(spire.right_event, "at #{x},#{y}")
    end
    $game_variables[195] = 9
    assert_nil spire.right_event, "the climb over"
  end

  test "Sleeper Spire says a trap tile threw the player back, and only for the tiles of that floor" do
    on_map(41)
    trap = place(21, 5, 32, [TestCmd.new(201, [0, 41, 7, 33, 0, 0]), TestCmd.new(0, [])], :name => "Walking Puzzle 1",
                 :trigger => 1)
    tick
    PokeAccess::Puzzles::Auto.instance_variable_set(:@last_used, trap.id)
    assert_equal t(:ss1_spire_trap_back), PokeAccess::Puzzles.sent_back_line([5, 32, 41], [7, 33, 41])
    assert_nil PokeAccess::Puzzles.sent_back_line([5, 32, 41], [13, 20, 41]), "the start of another floor"
  end

  test "a Carleton floor points the assist at the next tile of its way, and says when the steps left it" do
    on_map(117)
    lab = PokeAccess::SoulstonesCarleton
    plan = lab::FLOORS[117][0]
    FLOOR117.each_with_index { |(x, y), i| place(plan[i], x, y, [TestCmd.new(0, [])], :trigger => 1) }
    go(12, 13)
    assert_equal 2, lab.next_tile(plan)
    step_on(117, [2, 3, 4])
    go(11, 11)
    assert_equal 5, lab.next_tile(plan)
    assert_equal :ss1_carleton_hint, lab.hint(plan)
    step_on(117, [9])
    assert_nil lab.next_tile(plan)
    assert_equal :ss1_carleton_off_plan, lab.hint(plan)
    step_on(117, plan)
    assert_equal :ss1_carleton_done, lab.hint(plan)
    $game_self_switches = {}
    step_on(117, [2, 3, 4])
    assert_empty right_way, "the way is the assist's"
    assert_equal [true, true, true, false], plan[0, 4].map { |id| PokeAccess::Locator.hidden?(ev(id)) }, "a tile stepped on is left out"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[10, 11]], right_way
  end

  test "the floor below a Carleton room says the player fell, only when dropped from that room" do
    on_map(118)
    assert_equal t(:ss1_carleton_fell), PokeAccess::Puzzles.sent_back_line([9, 9, 117], [12, 10, 118], :map)
    assert_nil PokeAccess::Puzzles.sent_back_line([9, 9, 119], [12, 10, 118], :map)
  end

  test "a level of the Time Matrix counts the holograms touched, and goes quiet once its barrier lets the player by" do
    on_map(48)
    place(69, 30, 37, [TestCmd.new(101, ["..."])], :sprite => "object_holograms2", :trigger => 1)
    assert_equal t(:ss1_matrix_object), name_of(69)
    tick
    $game_self_switches[[48, 69, "A"]] = true
    assert_equal [t(:puzzle_progress, :label => t(:ss1_matrix_objects), :n => 1, :of => 5)], tick
    $game_variables[270] = 5
    refute PokeAccess::Puzzles.active?
  end

  test "Genesis keeps the digits the scientists gave, in their places, for the info key" do
    on_map(391)
    assert_nil PokeAccess::SoulstonesGenesis.info
    $game_self_switches[[391, 37, "A"]] = true
    $game_self_switches[[391, 35, "A"]] = true
    assert_equal [[1, 1], [4, 9]], PokeAccess::SoulstonesGenesis.heard
    refute_nil PokeAccess::SoulstonesGenesis.info
  end

  test "Genesis' door is told to take a code once it has asked for it, or with the assist, not from afar" do
    on_map(391)
    gen = PokeAccess::SoulstonesGenesis
    assert_nil gen.door_label
    PokeAccess::Config.puzzle_assist = true
    assert_equal :ss1_genesis_door, gen.door_label
    PokeAccess::Config.puzzle_assist = false
    $game_self_switches[[391, 13, "D"]] = true
    assert_equal :ss1_genesis_door, gen.door_label
    $game_variables[277] = 5
    assert_nil gen.door_label, "open, it is the way out the core tells"
  end

  test "the tomb names its inscriptions, and the next one so with the assist alone, both last ones at seven" do
    on_map(275)
    [[5, 34, 45], [10, 15, 19], [11, 87, 3], [33, 108, 3]].each { |id, x, y| place(id, x, y, [TestCmd.new(101, ["..."])]) }
    $game_variables[147] = 1
    assert_equal t(:ss1_tomb_inscription), name_of(5)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_tomb_next), name_of(5)
    assert_equal t(:ss1_tomb_inscription), name_of(10)
    $game_variables[147] = 7
    assert_equal [t(:ss1_tomb_next)] * 2, [name_of(11), name_of(33)]
    $game_self_switches[[275, 11, "A"]] = true
    assert_equal [33], PokeAccess::SoulstonesTomb.next_ids
  end

  test "the Media HQ's assist follows the chain, and its bookcase switch is named with the assist alone" do
    on_map(377)
    place(50, 33, 23, [TestCmd.new(101, ["Turn it on?"])], :trigger => 1)
    refute_equal t(:ss1_media_bookcase_switch), name_of(50)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_media_bookcase_switch), name_of(50)
    media = PokeAccess::SoulstonesMediaHq
    $game_variables[230] = 4
    assert_equal :ss1_media_hint_employee, media.hint
    $game_variables[230] = 5
    assert_equal :ss1_media_hint_feeds, media.hint
    $game_switches[137] = true
    assert_equal :ss1_media_hint_terminal, media.hint
    assert_includes info_key, t(:ss1_media_hint_terminal)
    PokeAccess::Config.puzzle_assist = false
    assert_equal t(:ss1_media_bookcase_switch), name_of(50), "found and used, it is named to anyone"
    refute_includes info_key, t(:ss1_media_hint_terminal)
  end

  test "Mt. Fhenzhu says a filled hole as a sighted player sees it, and gives the pushes of the boulders still out" do
    on_map(208)
    tick
    $game_switches[77] = true
    assert_equal [t(:ss1_fz_filled)], tick
    PokeAccess::Config.puzzle_assist = true
    refute_includes info_key, t(:ss1_fz_west)
    [:ss1_fz_south, :ss1_fz_north, :ss1_strength].each { |key| assert_includes info_key, t(key) }
    $game_switches[76] = $game_switches[78] = true
    refute PokeAccess::Puzzles.active?
  end

  test "the pushes Mt. Fhenzhu gives, done as they are said, take every boulder into a hole over the floor as it is" do
    FHENZHU.each_key do |map|
      floor = fhenzhu(map)
      PokeAccess::SoulstonesFhenzhu::ROCKS[map].each do |sw, id, _place, _pushes, name|
        said = said_pushes(t(name))
        refute_empty said, "#{t(name)} of #{map}"
        said.each_with_index do |(dx, dy), i|
          push(floor, id, dx, dy)
          assert_equal said[i + 1..-1], said_pushes(t(name)), "what is left of it" if i + 1 < said.length
        end
        assert_equal "E", cell(floor, [ev(id).x, ev(id).y]), "#{t(name)} of #{map} on a hole"
        $game_switches[sw] = true
        $game_map.events.delete(id)
        World.next_frame
      end
      refute PokeAccess::Puzzles.active?, "map #{map} done"
    end
  end

  test "a boulder off its way sends the player out and in again, and a floor with stones still under the lava, below" do
    fhenzhu(208)
    ev(6).x += 1
    assert_includes info_key, t(:ss1_fz_lost, :rock => t(:ss1_fz_north))
    refute_includes info_key, t(:ss1_fz_south), "no pushes until it is back in its place"
    [[209, 76], [210, 80]].each do |map, sw|
      on_map(map)
      PokeAccess::Config.puzzle_assist = true
      [76, 77, 78, 79, 80].each { |s| $game_switches[s] = s != sw && (map == 210 || s < 79) }
      assert_includes info_key, t(:ss1_fz_below), "map #{map}"
    end
    $game_switches[80] = true
    refute PokeAccess::Puzzles.active?, "both of the second floor filled"
  end

  test "the Turtonator is told only while it stands in the way of the south boulder" do
    fhenzhu(209)
    refute_includes info_key, t(:ss1_fz_turtonator)
    place(18, 9, 28, [TestCmd.new(101, ["The Turtonator storms off"])], :trigger => 1, :sprite => "pkmn_turtonator")
    assert_includes info_key, t(:ss1_fz_turtonator)
    $game_switches[80] = true
    refute_includes info_key, t(:ss1_fz_turtonator)
  end

  test "Windvale's assist says one spirit of each pair is enough, until every row of the map is open" do
    on_map(138)
    refute PokeAccess::Puzzles.active?
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_windvale_hint), info_key
    $game_self_switches[[138, 1, "A"]] = true
    assert PokeAccess::Puzzles.active?, "the other row still shut"
    $game_self_switches[[138, 9, "A"]] = true
    refute PokeAccess::Puzzles.active?
  end

  test "Jenola's pad is the reset one until it turns into a teleporter, and its assist ends with the fossil taken" do
    on_map(98)
    place(28, 9, 20, [TestCmd.new(101, ["Reset"])], :trigger => 1, :name => "Reset All Buttons")
    assert_equal t(:ss1_jenola_reset_pad), name_of(28)
    $game_self_switches[[98, 28, "A"]] = true
    refute_equal t(:ss1_jenola_reset_pad), name_of(28)
    PokeAccess::Config.puzzle_assist = true
    assert PokeAccess::Puzzles.active?
    $game_self_switches[[98, 30, "A"]] = true
    refute PokeAccess::Puzzles.active?, "the fossil on foot, with no teleporter used"
    assert_nil PokeAccess::SoulstonesJenola.right_event
  end

  test "Jenola names its buttons, drawn on the floor, and its assist follows the presses to the fossil from any state" do
    on_map(98)
    place(14, 27, 22, [TestCmd.new(355, ["pbSetSelfSwitch(13,'A',true)"])], :trigger => 1, :name => "Button2")
    assert_equal t(:ss1_jenola_button, :n => 2), name_of(14), "a sighted player sees the round buttons, the second one"
    jen = PokeAccess::SoulstonesJenola
    go(12, 22)
    assert_equal [:button, 0], jen.step
    assert_equal [:ss1_jenola_next, { :n => 1 }], jen.hint
    refute_includes info_key, t(:ss1_jenola_next, :n => 1)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ss1_jenola_next, :n => 1)
    assert_equal [0, 1, 3, 2, 5, 1], follow_jenola(jen), "the fewest presses from the start"
    assert_equal [:done], jen.step
    assert_equal :ss1_jenola_done, jen.hint
    set_jenola(jen, [0, 2, 3, 5])
    refute_equal [:done], jen.step, "buttons 1, 3, 4 and 6 on but rock 7 still standing: no way to the fossil yet"
    follow_jenola(jen)
    assert_equal [:done], jen.step
    set_jenola(jen, [0, 1, 1, 0])
    follow_jenola(jen)
    assert_equal [:done], jen.step, "from a state off any plan too"
  end

  test "a Carleton floor of many ways follows the one the player walks, and asks to start over only when none is left" do
    on_map(119)
    lab = PokeAccess::SoulstonesCarleton
    plan = lab::FLOORS[119][0]
    FLOOR119.each_with_index { |(x, y), i| place(plan[i], x, y, [TestCmd.new(0, [])], :trigger => 1) }
    go(12, 19)
    assert_equal plan.first, lab.next_tile(plan), "the floor is entered by its first tile"
    step_on(119, [2, 3])
    go(12, 17)
    assert_equal 4, lab.next_tile(plan), "the event order while the player keeps to it"
    step_on(119, [14])
    go(11, 17)
    assert_equal 15, lab.next_tile(plan), "a step off the event order that leaves a way is followed"
    assert_equal :ss1_carleton_hint, lab.hint(plan)
    $game_self_switches = {}
    step_on(119, (2..6).to_a + [9])
    go(15, 16)
    assert_nil lab.next_tile(plan), "the tile in the corner is left with one way in"
    assert_equal :ss1_carleton_off_plan, lab.hint(plan)
  end

  test "Beta Omicron names its doors by number and points the assist at the next key as variable 178 grows" do
    on_map(11)
    place(12, 56, 22, [TestCmd.new(101, ["The number on the door is 321"])], :trigger => 1)
    bo = PokeAccess::SoulstonesBetaOmicron
    assert_equal [:ss1_bo_door, { :n => 321 }], bo.door_label(ev(12))
    [[1, 24], [4, 25], [5, 35], [6, 26], [7, 59], [8, 22]].each do |v, want|
      $game_variables[178] = v
      assert_equal want, bo.next_key, "at #{v}"
    end
    refute_includes info_key, t(:ss1_bo_keys_hint)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:ss1_bo_keys_hint)
    $game_variables[180] = 2
    assert_equal 22, bo.next_key, "the way out, open now"
    $game_variables[180] = 3
    assert_nil bo.next_key, "taken already"
  end

  test "the sewers name every panel alike, its pair of sectors with the assist, and keep the lowered ones for the info key" do
    on_map(193)
    place(11, 25, 14, [TestCmd.new(101, ["Sector 1 Gates Lowered"])], :name => "Control Panel 1")
    sewers = PokeAccess::SoulstonesSewers
    assert_equal t(:rbn_control_panel), PokeAccess::Puzzles.piece_name(ev(11))
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_sewers_panel, :a => 1, :b => 2), PokeAccess::Puzzles.piece_name(ev(11))
    $game_switches[69] = true
    assert_equal [2, 4, 5, 8, 10], sewers.lowered
  end

  test "the sewers' step follows the gang members room by room and then the showdown, from where the player stands" do
    on_map(193)
    sewers = PokeAccess::SoulstonesSewers
    $game_variables[105] = 1
    go(5, 37)
    assert_equal [:press, 193, 11, 67], sewers.step
    assert_equal [:ss1_sewers_step_press, { :a => 1, :b => 2 }], sewers.hint
    $game_switches[67] = true
    assert_equal [:door, 193, 6], sewers.step
    go(70, 70)
    assert_nil sewers.step, "off every known region"
    assert_equal :ss1_sewers_step_lost, sewers.hint
  end

  test "following the sewers' step from the city beats all nine gang members and reaches the showdown" do
    on_map(193)
    sewers = PokeAccess::SoulstonesSewers
    $game_variables[105] = 1
    map, region, mask = 193, 2, 0
    steps = 0
    loop do
      act = sewers.plan(map, region, mask)
      refute_nil act, "a step from map #{map} region #{region}"
      break if act[0] == :goal
      case act[0]
      when :press
        mask ^= sewers.bit(act[3])
        region = sewers::ROOMS[map][3].find { |p| p[1] == act[2] }[0]
      when :door
        to = sewers::ROOMS[map][2].find { |d| d[1] == act[2] }[2]
        map, region, mask = to == :city ? [193, 2, 0] : [to[0], to[1], mask]
      when :thug
        $game_self_switches[[act[1], act[2], "A"]] = true
        $game_variables[105] += 1
        region = sewers::ROOMS[map][4].find { |r| r[1] == act[2] }[0]
      end
      steps += 1
      assert steps < 60, "the walk ends"
    end
    assert_equal 10, $game_variables[105]
    assert_equal [197, 15], [map, region]
  end

  test "past the showdown the sewers' step goes on to the leader chosen, to Dent and to Alexis, and ends with the story" do
    on_map(197)
    sewers = PokeAccess::SoulstonesSewers
    go(15, 82)
    $game_variables[105] = 10
    assert_equal [[:goal, 197, 27, :ss1_sewers_step_goal], :ss1_sewers_step_goal], [sewers.step, sewers.hint]
    $game_variables[105] = 11
    $game_switches[74] = true
    assert_equal [23, :ss1_sewers_step_leader], [sewers.step[2], sewers.hint], "Marcus"
    $game_switches[74] = false
    $game_switches[73] = true
    assert_equal 24, sewers.after[2], "Tyrone"
    $game_variables[105] = 12
    assert_equal [25, :ss1_sewers_step_dent], [sewers.step[2], sewers.hint]
    $game_variables[105] = 13
    $game_variables[100] = 8
    (0...32).select { |mask| mask & sewers.bit(72) != 0 }.each do |mask|
      map, region = 197, 15
      m = mask
      40.times do
        act = sewers.plan(map, region, m)
        refute_nil act, "a way to Alexis with switches #{mask} (72 on, or the room is out of reach)"
        break assert_equal([:goal, 196, 29, :ss1_sewers_step_alexis], act) if act[0] == :goal
        if act[0] == :press
          m ^= sewers.bit(act[3])
          region = sewers::ROOMS[map][3].find { |p| p[1] == act[2] }[0]
        else
          to = sewers::ROOMS[map][2].find { |d| d[1] == act[2] }[2]
          map, region, m = to == :city ? [193, 2, 0] : [to[0], to[1], m]
        end
      end
    end
    $game_variables[100] = 9
    assert_nil sewers.step, "every gate open, nothing to follow"
  end

  test "Kakui Beach tells the Staryu's rule while their quest is under way, and names its clams by what they hold with the assist" do
    on_map(149)
    $game_variables[87] = 0
    refute_includes info_key, t(:ss1_staryu_rule)
    $game_variables[87] = 3
    refute_includes info_key, t(:ss1_staryu_rule), "no one says it: with the assist alone"
    PokeAccess::Config.puzzle_assist = true
    assert_equal 1, info_key.scan(t(:ss1_staryu_rule)).length, "the rule once"
    $game_variables[87] = 7
    refute_includes info_key, t(:ss1_staryu_rule)
    PokeAccess::Config.puzzle_assist = false
    place(27, 20, 12, [TestCmd.new(101, ["It's a clam"])])
    place(28, 17, 11, [TestCmd.new(101, ["It's a clam"])])
    $game_variables[89] = 1
    place(31, 42, 8, [TestCmd.new(101, ["It's a clam"])])
    assert_equal [t(:ss1_clam)] * 3, [27, 28, 31].map { |id| name_of(id) }
    PokeAccess::Config.puzzle_assist = true
    holds = lambda { |species| t(:ss1_clam_pokemon, :name => PokeAccess::Data.species_name(species)) }
    assert_equal [t(:ss1_clam_gem), holds.call(:CLAMPERL), holds.call(:SHELLDER)], [27, 28, 31].map { |id| name_of(id) }
    assert_equal (27..37).to_a, (PokeAccess::SoulstonesQuests::GEM_CLAMS | PokeAccess::SoulstonesQuests::CLAMS.keys).sort
  end

  test "each Staryu still on the beach gives the assist the tile north of it, the only side it goes back from" do
    on_map(149)
    place(3, 19, 23, [TestCmd.new(355, ["x"])], :trigger => 1, :sprite => "pkmn_staryu")
    place(7, 64, 25, [TestCmd.new(355, ["x"])], :trigger => 1, :sprite => "pkmn_staryu")
    $game_variables[87] = 1
    assert_empty listed & [[19, 22], [64, 24]], "the assist's"
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[19, 22], [64, 24]], (listed & [[19, 22], [64, 24]]).sort
    $game_self_switches[[149, 3, "A"]] = true
    assert_equal [[64, 24]], listed & [[19, 22], [64, 24]]
    $game_variables[87] = 0
    assert_empty listed & [[19, 22], [64, 24]], "before the boy asks"
  end

  test "Route 110's trapped Lapras tell the side they are freed from with the assist alone" do
    on_map(234)
    place(7, 56, 16, [TestCmd.new(101, ["Lapras"])], :sprite => "pkmn_lapras", :name => "Trapped Lapras")
    $game_variables[120] = 2
    refute_equal t(:ss1_lapras_from_west), name_of(7)
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_lapras_from_west), name_of(7)
    assert_includes listed, [55, 16], "the tile it is freed from"
    $game_self_switches[[234, 7, "A"]] = true
    refute_includes listed, [55, 16]
  end

  test "the gravestones of Beta Omicron and the shrubs of Rasha Prime count with the assist alone" do
    on_map(287)
    place(15, 10, 12, [TestCmd.new(101, ["Gravestone"])])
    assert_equal t(:ss1_phantom_grave), name_of(15)
    $game_self_switches[[287, 15, "A"]] = true
    assert_includes listed, [10, 12], "a gravestone read looks the same"
    PokeAccess::Config.puzzle_assist = true
    refute_includes listed, [10, 12]
    PokeAccess::Config.puzzle_assist = false
    tick
    $game_variables[183] = 2
    assert_equal [], tick
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:puzzle_progress, :label => t(:ss1_phantom_graves), :n => 2, :of => 5)
    on_map(494)
    place(4, 15, 30, [TestCmd.new(101, ["shrub"])])
    $game_variables[335] = 1
    assert_equal t(:ss1_sample_shrub), name_of(4)
    assert_includes listed, [15, 30]
    $game_self_switches[[494, 4, "A"]] = true
    refute_includes listed, [15, 30], "a shrub harvested drops out of the puzzles"
  end

  test "the Realm of Deception points the assist at the scene of the next branch, and says nothing of it without" do
    on_map(280)
    { 28 => [6, 7], 31 => [41, 3], 37 => [33, 42], 15 => [3, 37] }.each { |id, (x, y)| place(id, x, y, [TestCmd.new(101, ["..."])], :trigger => 1) }
    assert_empty right_way
    refute_includes info_key, t(:ss1_deception_hint)
    PokeAccess::Config.puzzle_assist = true
    [[0, [6, 7]], [1, [41, 3]], [2, [33, 42]]].each do |v, at|
      $game_variables[149] = v
      assert_equal [at], right_way, "at #{v}"
    end
    assert_includes info_key, t(:ss1_deception_hint)
    $game_variables[149] = 3
    refute_includes info_key, t(:ss1_deception_hint)
    assert_equal [[3, 37]], right_way, "Dahlia's battle, where it starts"
    $game_self_switches[[280, 15, "A"]] = true
    assert_empty right_way, "nothing left to point at"
  end

  test "the Refugee Tunnels count the Joltik picked up with the assist alone" do
    on_map(15)
    $game_switches[117] = true
    $game_variables[194] = 4
    progress = t(:puzzle_progress, :label => t(:ss1_joltik), :n => 3, :of => 9)
    refute_includes info_key, progress
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, progress
    assert_includes info_key, t(:ss1_joltik_hint)
    assert_includes info_key, t(:ss1_joltik_here, :n => 2)
    $game_self_switches[[15, 32, "A"]] = true
    assert_includes info_key, t(:ss1_joltik_here, :n => 1), "one of this map picked up"
    $game_variables[194] = 11
    assert_includes info_key, t(:ss1_joltik_done_far, :way => t(:ss1_joltik_by_south)), "the boulders are far from here"
    $game_variables[194] = 12
    refute PokeAccess::Puzzles.active?
    $game_variables[194] = 0
    $game_switches[117] = false
    refute PokeAccess::Puzzles.active?, "no Joltik shows up without Artie along"
  end

  test "Agency Base Delta says the barrier as its panel flips it, and points the assist at the panel until it is off" do
    on_map(238)
    place(25, 47, 9, [TestCmd.new(101, ["Electric Barrier Disabled"])], :sprite => "")
    assert_equal t(:ss1_agency_barrier_panel), name_of(25)
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[47, 9]], right_way
    assert_includes info_key, t(:ss1_agency_hint_barrier)
    tick
    $game_switches[272] = true
    assert_equal ["#{t(:ss1_agency_barrier)}: #{t(:ss1_agency_barrier_off)}"], tick
    assert_empty right_way
    assert_includes info_key, t(:ss1_agency_hint_north)
  end

  test "the power plant lists the terminals, tells the one already set apart with the assist alone, and counts them then" do
    on_map(401)
    place(33, 49, 4, [TestCmd.new(101, ["You place a set of explosives"])])
    place(32, 9, 11, [TestCmd.new(101, ["already has a set of explosives"])])
    assert_equal t(:ss1_plant_terminal), name_of(33)
    assert_equal t(:ss1_plant_terminal), name_of(32), "it looks like the rest"
    assert_equal [[49, 4], [9, 11]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:ss1_plant_terminal_set), name_of(32)
    assert_equal [[49, 4]], listed
    $game_self_switches[[401, 33, "A"]] = true
    assert_empty listed
    PokeAccess::Config.puzzle_assist = false
    assert_equal [[49, 4], [9, 11]], listed, "done or not, the six look alike"
    $game_variables[279] = 2
    progress = t(:puzzle_progress, :label => t(:ss1_plant_explosives), :n => 2, :of => 5)
    refute_includes info_key, progress
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, progress
  end

  test "the Ishizu temple lists its tablets while the translation lasts and counts them with the assist" do
    on_map(299)
    place(24, 29, 6, [TestCmd.new(101, ["tablet"])])
    assert_empty listed, "before the legend the tablets say nothing"
    $game_variables[320] = 3
    assert_equal t(:ss1_ishizu_tablet), name_of(24)
    assert_equal [[29, 6]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:puzzle_progress, :label => t(:ss1_ishizu_tablets), :n => 2, :of => 5)
    $game_variables[320] = 6
    assert_empty listed
    assert_includes info_key, t(:ss1_ishizu_back)
    $game_variables[320] = 7
    refute PokeAccess::Puzzles.active?
    $game_variables[320] = 0
    assert_equal :ss1_ishizu_start, PokeAccess::SoulstonesIshizu.temple_hint
  end

  test "with all nine Joltik every tunnel marks the way on, door by door up to the boulders" do
    doors = { 19 => [1, 15], 15 => [3, 17], 20 => [2, 18], 18 => [2, 21], 17 => [3, 21] }
    doors.each do |map, (id, _to)|
      on_map(map)
      place(id, 9, 17, [TestCmd.new(201, [0, 21, 15, 27, 8])], :trigger => 1)
      $game_switches[117] = true
      PokeAccess::Config.puzzle_assist = true
      $game_variables[194] = 10
      assert_empty right_way, "map #{map} with one to go"
      $game_variables[194] = 11
      assert_equal [[9, 17]], right_way, "map #{map}"
    end
    doors.each_key do |map|
      at = map
      doors.length.times { at = doors[at][1] if doors[at] }
      assert_equal 21, at, "the doors marked from #{map} end at the boulders"
    end
    on_map(21)
    place(24, 56, 23, [TestCmd.new(101, ["..."])], :sprite => "rockC")
    $game_switches[117] = true
    PokeAccess::Config.puzzle_assist = true
    $game_variables[194] = 11
    assert_includes info_key, t(:ss1_joltik_done)
    assert_equal [[56, 23]], right_way
  end

  test "the Joltik of the upper half of the third tunnel is told apart until the player is up there or has it" do
    on_map(18)
    $game_switches[117] = true
    $game_variables[194] = 1
    PokeAccess::Config.puzzle_assist = true
    tunnels = PokeAccess::SoulstonesTunnels
    upper = t(:ss1_joltik_upper, :map => tunnels.floor_name(18), :from => tunnels.floor_name(17))
    go(12, 29)
    assert_includes info_key, upper
    go(9, 9)
    refute_includes info_key, upper
    go(12, 29)
    $game_self_switches[[18, 14, "A"]] = true
    refute_includes info_key, upper
  end

  test "the Wailord's push answers the info key only while Ken's quest is on, with the way to the water for the assist" do
    on_map(234)
    place(2, 64, 65, [TestCmd.new(355, ["pbPushThisBoulder"])], :sprite => "pkmn_wailord", :trigger => 1)
    PokeAccess::Config.puzzle_assist = true
    refute_includes info_key, t(:ss1_wailord_hint), "before Ken asks"
    $game_self_switches[[234, 2, "A"]] = true
    tick
    assert_includes info_key, t(:ss1_wailord_hint)
    PokeAccess::Config.puzzle_assist = false
    refute_includes info_key, t(:ss1_wailord_hint)
    PokeAccess::Config.puzzle_assist = true
    $game_self_switches[[234, 2, "B"]] = true
    tick
    refute_includes info_key, t(:ss1_wailord_hint), "back in the sea"
  end

  private

  # A subway panel's line: its number, its lever's position and its junction as four of the letters of the :dir_ keys.
  def junction(n, pos, sides)
    a, b, c, d = sides.split(//).map { |side| t("dir_#{side}".to_sym) }
    [:ss1_subway_panel, { :n => n, :pos => pos, :track => t(:ss1_subway_track, :a => a, :b => b, :c => c, :d => d) }]
  end

  # The tracks between the junctions, by panel number: { [panel, side it leaves by] => [panel, side it comes in by] }.
  TRACKS = { [13, "o"] => [14, "e"], [13, "e"] => nil, [14, "n"] => [12, "s"], [12, "n"] => [11, "s"],
             [11, "o"] => [9, "e"], [11, "e"] => [10, "o"], [9, "n"] => [6, "s"], [6, "n"] => [5, "s"],
             [6, "e"] => [7, "o"], [7, "n"] => [3, "s"], [7, "e"] => [8, "o"], [5, "n"] => [1, "s"],
             [5, "e"] => [3, "o"], [1, "e"] => [2, "o"] }

  # The panel whose junction the train leaves by the north to the wall, riding from the south with these levers
  # (variables 251 to 259), or nil where its track ends first: a curve that holds its side turns it, else it goes
  # straight.
  def ride(levers)
    at = [13, "s"]
    20.times do
      row = PokeAccess::SoulstonesSubway::PANELS[at[0] - 1]
      sides = row[3][levers[row[1] - 251].to_i]
      pair = [sides[2, 2], sides[0, 2]].find { |x| x.include?(at[1]) }
      return nil unless pair
      out = pair.delete(at[1])
      return at[0] if at[0] == 2 && out == "n"
      at = TRACKS[[at[0], out]]
      return nil unless at
    end
    nil
  end

  # Presses the buttons the assist names, standing on each, until the fossil is in reach; the buttons pressed.
  def follow_jenola(jen)
    out = []
    20.times do
      s = jen.step
      break if s.nil? || s == [:done]
      if s[0] == :pad
        $game_self_switches = {}
        go(*jen::PAD_AT)
        next
      end
      set_jenola(jen, [s[1]], false)
      out << s[1]
    end
    out
  end

  # Presses buttons in order as the game does, from all rocks standing when fresh, leaving the player on the last.
  def set_jenola(jen, presses, fresh = true)
    $game_self_switches = {} if fresh
    rocks, btns = jen.state
    presses.each { |i| rocks, btns = jen.press(rocks, btns, i) }
    jen::ROCKS.each_with_index { |id, i| $game_self_switches[[98, id, "A"]] = rocks & (1 << i) != 0 }
    jen::BUTTONS.each_with_index { |id, i| $game_self_switches[[98, id, "A"]] = btns & (1 << i) != 0 }
    go(*jen::BUTTON_AT[presses.last])
  end


  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end

  def on_map(map)
    Harness.load_puzzles("soulstones1")
    PokeAccess::Config.puzzle_assist = false
    $game_map.map_id = map
    $game_map.events.clear
    $game_self_switches = {}
    [9, 67, 68, 69, 70, 72, 76, 77, 78, 79, 80, 112, 113, 114, 121, 122, 123, 124, 136, 137, 177, 272].each { |s| $game_switches[s] = false }
    [87, 89, 105, 120, 147, 149, 178, 183, 194, 230, 259, 270, 279, 320, 335].each { |v| $game_variables[v] = 0 }
    go(1, 1)
    World.next_frame
  end

  def place(id, x, y, list, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""), :list => list)
    e = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page,
                          :name => opts.fetch(:name, "EV#{id}"))
    $game_map.events[id] = e
    World.next_frame
    e
  end

  def ev(id)
    $game_map.events[id]
  end

  def spec
    tick
    PokeAccess::World::Mechanics.instances.map { |i| i.spec }.find { |s| s[:watch] && !s[:watch].empty? }
  end

  def go(x, y)
    $game_player.x = x
    $game_player.y = y
  end

  # Puts the player and the boulders on a floor of Mt. Fhenzhu, its stones raised and the assist on.
  def fhenzhu(map)
    on_map(map)
    floor = FHENZHU[map]
    [76, 77, 78].each { |sw| $game_switches[sw] = map == 209 }
    floor[2].each { |id, (x, y)| place(id, x, y, [TestCmd.new(355, ["pbPushThisBoulder"])], :trigger => 1, :sprite => "x") }
    go(*floor[1])
    PokeAccess::Config.puzzle_assist = true
    floor
  end

  # What a floor of Mt. Fhenzhu has on a tile.
  def cell(floor, at)
    x, y = at[0] - floor[0][0], at[1] - floor[0][1]
    x < 0 || y < 0 ? "#" : (floor[3][y] || "")[x, 1].to_s
  end

  # The pushes the info key says a boulder has left, one [dx, dy] each.
  def said_pushes(name)
    dirs = PokeAccess::SoulstonesFhenzhu::MOVES.values.map { |dx, dy, key| [t(key), [dx, dy]] }
    line = info_key.split(". ").find { |part| part.start_with?(name) }.to_s
    line.scan(/(\d+) (#{dirs.map { |words, _step| words }.join("|")})/).map { |n, words| [dirs.assoc(words)[1]] * n.to_i }.flatten(1)
  end

  # Walks round a boulder and pushes it a tile, failing when the player cannot get there or it cannot move.
  def push(floor, id, dx, dy)
    rock = ev(id)
    from = [rock.x, rock.y]
    seen = [[$game_player.x, $game_player.y]]
    seen.each do |x, y|
      [[0, 1], [0, -1], [1, 0], [-1, 0]].each do |sx, sy|
        c = [x + sx, y + sy]
        next if seen.include?(c) || !".=".include?(cell(floor, c)) || cell(floor, c) == ""
        seen.push(c) unless $game_map.events.values.any? { |e| [e.x, e.y] == c }
      end
    end
    assert_includes seen, [from[0] - dx, from[1] - dy], "where boulder #{id} is pushed from at #{from.inspect}"
    to = [from[0] + dx, from[1] + dy]
    assert_includes [".", "E"], cell(floor, to), "boulder #{id} from #{from.inspect}"
    rock.x, rock.y = to
    go(*from)
    World.next_frame
  end

  def step_on(map, ids)
    ids.each { |id| $game_self_switches[[map, id, "A"]] = true }
    PokeAccess::Frame.instance_variable_set(:@serial, PokeAccess::Frame.serial + 1)
  end

  def name_of(id)
    PokeAccess::Locator.target_name($game_map.events[id])
  end

  def listed
    PokeAccess::Puzzles.category_targets.map { |tg| [tg.x, tg.y] }
  end

  def right_way
    PokeAccess::Puzzles.category_targets.select do |tg|
      name = tg.is_a?(PokeAccess::Locator::SurfaceTarget) ? tg.name : PokeAccess::Locator.target_name(tg)
      name == t(:puzzle_right_way)
    end.map { |tg| [tg.x, tg.y] }
  end

  def tick
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    SpeakCapture.log.map { |line, _interrupt| line }
  end

  def info_key
    PokeAccess::Info.map_text.to_s
  end
end
