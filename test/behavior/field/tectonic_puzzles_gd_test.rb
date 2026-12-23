# Pokémon Tectonic's puzzles (games/tectonic/puzzles/) on the shipped profile, over events shaped like the game's: the
# circuit board's answer, Novo Gym's guide and pads, Rafael's combination lock, the catacombs' dragon candles, the
# Oasis System's chambers, the mirrored crystals and mystical warps, the canyon's two times, the Alloyed Thicket and the
# hidden switches. Without the puzzle assist what is in sight is heard; with it, the answer. Gamedata pass.
class TectonicPuzzlesGdTest < PokeAccessTest
  MAPS = [62, 107, 282, 361, 362, 27, 406, 407, 409, 410, 382, 383, 380, 378, 404, 403, 379, 219, 368, 369, 370, 371, 372, 373, 374, 20,
          357, 197, 333, 430, 431]
  SWITCHES = [5, 110]
  VARS = [42, 33]
  Part = Struct.new(:x, :y, :state)
  # The bag's items as counts.
  class Bag
    def initialize(counts); @counts = counts; end
    def pbQuantity(item); @counts[item].to_i; end
  end
  Global = Struct.new(:dragonFlamesCount, :visitedMaps, :timeModifiedEvents)

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
    @bag = $PokemonBag
    @global = $PokemonGlobal
  end

  def teardown
    $game_self_switches = @selfs
    $PokemonBag = @bag
    $PokemonGlobal = @global
    PokeAccess::TecMirrors.forget
    [:LABYRINTH_WARP_1, :CIRCUIT_PUZZLES, :CIRCUIT_COMPONENTS].each do |name|
      Object.send(:remove_const, name) if Object.const_defined?(name)
    end
    super
  end

  test "the circuit board's answer leads press by press to the nearest solution, round those short of a target" do
    on_map(407, 42, 32)
    circuits
    parts = [Part.new(2, 2, 0), Part.new(4, 2, 1)]
    screen = board(parts)
    assert_nil PokeAccess::TecCircuit.assist(screen, parts[0])
    PokeAccess::Config.puzzle_assist = true
    assert_equal t(:tec_circ_press), PokeAccess::TecCircuit.assist(screen, parts[1]),
                 "WL_PRISON's [0, 0] drops both fences as [1, 0] does, and is one press away"
    assert_equal "#{t(:tec_circ_in_place)}, #{t(:tec_circ_next, :x => 5, :y => 3)}",
                 PokeAccess::TecCircuit.assist(screen, parts[0])
    assert_equal t(:tec_circ_next, :x => 5, :y => 3), PokeAccess::TecCircuit.assist(screen, nil)
    parts[1].state = 0
    assert_equal t(:tec_circ_ready), PokeAccess::TecCircuit.assist(screen, parts[0])
    parts[0].state = 1
    parts[1].state = 1
    assert_equal "#{t(:tec_circ_in_place)}, #{t(:tec_circ_next, :x => 5, :y => 3)}",
                 PokeAccess::TecCircuit.assist(screen, parts[0]), "from [1, 1], on to [1, 0]"
    parts[1].state = 0
    assert_equal t(:tec_circ_ready), PokeAccess::TecCircuit.assist(screen, parts[1])
    assert_equal t(:tec_circ_next, :x => 3, :y => 3), PokeAccess::TecCircuit.assist(board([Part.new(2, 2, 0)]), nil),
                 "one piece at (2, 2) on this map is the exit's board"
    $game_map.map_id = 410
    tc = [Part.new(4, 1, 0), Part.new(3, 2, 0), Part.new(2, 3, 1), Part.new(4, 3, 2)]
    assert_equal t(:tec_circ_press), PokeAccess::TecCircuit.assist(board(tc), tc[3]),
                 "TC_EXIT's [0, 0, 1, 3] is one turn of the turntable away, and frees Regieleki as [0, 0, 0, 2] does"
    assert_equal "#{t(:tec_circ_in_place)}, #{t(:tec_circ_next, :x => 5, :y => 4)}",
                 PokeAccess::TecCircuit.assist(board(tc), tc[2])
    tc[3].state = 3
    assert_equal t(:tec_circ_ready), PokeAccess::TecCircuit.assist(board(tc), tc[3])
    $game_map.map_id = 382
    cage = [Part.new(3, 1, 1), Part.new(2, 2, 2), Part.new(3, 2, 3), Part.new(4, 2, 1)]
    assert_equal t(:tec_circ_press), PokeAccess::TecCircuit.assist(board(cage), cage[0]),
                 "toward [0, 0, 2, 1], the puzzle powered and the Drifblim's fence up"
    cage[0].state = 0
    cage[1].state = 0
    assert_equal "#{t(:tec_circ_in_place)}, #{t(:tec_circ_next, :x => 4, :y => 3)}",
                 PokeAccess::TecCircuit.assist(board(cage), cage[1])
    cage[2].state = 2
    assert_equal t(:tec_circ_ready), PokeAccess::TecCircuit.assist(board(cage), cage[2])
    [1, 1, 1, 0].each_with_index { |v, k| cage[k].state = v }
    assert_match(/\A#{Regexp.escape(t(:tec_circ_later))}/, PokeAccess::TecCircuit.assist(board(cage), cage[0]),
                 "turning the first piece now would lock the box in [0, 1, 1, 0], a solution that drops the fence")
    [1, 0, 3, 1].each_with_index { |v, k| cage[k].state = v }
    assert_equal t(:tec_circ_locked), PokeAccess::TecCircuit.assist(board(cage), cage[0]),
                 "once in a solution, the box takes no more presses"
    one = [Part.new(2, 2, 1)]
    assert_nil PokeAccess::TecCircuit.assist(board(one), one[0]), "no wave runs the wrong way for the wave board at (2, 2)"
  end

  test "the Oasis leads through its tutorial boxes and counts Regieleki's fences; Read Only and Terminal Confusion" do
    on_map(406, 13, 28)
    { 44 => [18, 25], 49 => [32, 42] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8260) }
    assert_includes listed, [18, 25, t(:tec_circuit_box)]
    assert_includes info_key, progress(:tec_oasis_regieleki, 0, 3)
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[18, 25]], right_way
    $game_self_switches[[406, 43, "A"]] = true
    assert_equal [[32, 42]], right_way
    $game_self_switches[[406, 57, "A"]] = true
    assert_empty right_way
    assert_includes info_key, t(:tec_oasis_chambers_hint)
    [78, 84].each { |id| $game_self_switches[[406, id, "A"]] = true }
    assert_includes info_key, progress(:tec_oasis_regieleki, 2, 3)
    $game_self_switches[[406, 80, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
    on_map(409, 20, 40)
    { 1 => [12, 38], 5 => [25, 71] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8268) }
    { 18 => [31, 25], 42 => [24, 9] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8260) }
    PokeAccess::Config.puzzle_assist = true
    { 1 => [[25, 71]], 5 => [[31, 25]], 45 => [[24, 9]] }.each do |done, way|
      $game_self_switches[[409, done, "A"]] = true
      assert_equal way, right_way, "after #{done}"
    end
    $game_self_switches[[409, 43, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
    on_map(410, 20, 20)
    { 18 => [11, 19], 20 => [27, 9] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8260) }
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[27, 9]], right_way
    $game_self_switches[[410, 5, "A"]] = true
    assert_equal [[11, 19]], right_way
    $game_self_switches[[406, 80, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Novo Gym names its pads, and with the assist where each leads and how the thirsty guide moves aside" do
    on_map(62, 17, 36)
    { 4 => [18, 29], 7 => [17, 20], 5 => [21, 20], 12 => [21, 14] }.each { |id, (x, y)| put(id, x, y, :tile_id => 725) }
    put(25, 17, 33, :sprite => "NPC04")
    assert_equal [t(:tec_novo_pad)], listed.map { |_x, _y, n| n }.uniq
    refute_includes info_key.to_s, t(:tec_novo_water_hint)
    PokeAccess::Config.puzzle_assist = true
    names = listed.map { |x, y, n| [[x, y], n] }
    assert_includes names, [[18, 29], t(:tec_novo_pad_on)]
    assert_includes names, [[17, 20], t(:tec_novo_pad_on)]
    assert_includes names, [[21, 20], t(:tec_novo_pad_back)]
    assert_includes names, [[21, 14], t(:tec_novo_pad_back)]
    assert_includes info_key, t(:tec_novo_water_hint)
    $game_self_switches[[62, 25, "A"]] = true
    assert_includes info_key, t(:tec_novo_pads_hint)
    refute_includes info_key, t(:tec_novo_water_hint)
    $game_switches[5] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Rafael's lock counts the digit slips up to four; the assist names the maps still holding one" do
    on_map(107, 13, 12)
    put(1, 13, 11, :sprite => "doors3")
    $PokemonBag = Bag.new(:DIGITSLIP => 2)
    assert_equal [[13, 11, t(:tec_slips_door)]], listed
    assert_includes info_key, progress(:tec_slips_count, 2, 4)
    refute_includes info_key, t(:tec_slips_hint, :places => "").sub(/\.\z/, "")
    PokeAccess::Config.puzzle_assist = true
    [[8, 24, "A"], [9, 4, "A"], [105, 2, "A"], [109, 2, "A"], [111, 3, "A"], [112, 4, "A"]].each do |key|
      $game_self_switches[key] = true
    end
    names = PokeAccess::MapNames.send(:store)
    names[100] = "Rearranged Building"
    names[114] = "Velenz Underground East"
    begin
      assert_includes info_key, t(:tec_slips_hint, :places => "Rearranged Building, Velenz Underground East")
    ensure
      names.delete(100)
      names.delete(114)
    end
    $PokemonBag = Bag.new(:DIGITSLIP => 6)
    assert_includes info_key, progress(:tec_slips_count, 4, 4)
    assert_includes info_key, t(:tec_slips_hint_door)
    $game_self_switches[[107, 1, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
    assert_empty listed
  end

  test "Catacombs B1 tells the room's rule and the flame taken and left; the assist leads the plan candle by candle" do
    on_map(282, 20, 40)
    $PokemonGlobal = Global.new(0)
    candles(282, 9 => [20, 30, true], 10 => [31, 28, true], 11 => [25, 20, false], 13 => [26, 15, false])
    put(12, 25, 19, :name => "size(2,4)DARKBLOCK", :sprite => "Object_ShadowBlockTall")
    put(14, 25, 14, :name => "size(2,4)DARKBLOCK", :sprite => "Object_ShadowBlockTall")
    assert_equal [t(:tec_cat_rule)], frame
    names = listed.map { |x, y, n| [[x, y], n] }
    assert_includes names, [[20, 30], t(:tec_cat_candle_lit)]
    assert_includes names, [[25, 20], t(:tec_cat_candle_out)]
    assert_includes names, [[25, 19], t(:tec_cat_block)]
    assert_empty right_way
    assert_equal [t(:tec_cat_flame_taken)], frame { take(282, 9) }
    assert_includes listed, [20, 30, t(:tec_cat_candle_out)]
    assert_equal [t(:tec_cat_flame_left)], frame { give(282, 11) }
    assert_includes listed, [25, 20, t(:tec_cat_candle_lit)]
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[31, 28]], right_way
    assert_includes info_key, t(:tec_cat_take)
    take(282, 10)
    assert_equal [[26, 15]], right_way
    assert_includes info_key, t(:tec_cat_give)
    give(282, 13)
    $game_self_switches[[282, 12, "A"]] = true
    $game_self_switches[[282, 14, "A"]] = true
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Catacombs B3's relay: by the side of the water, to the crossing or on past it; a flame lost, a reset" do
    on_map(362, 28, 33)
    $PokemonGlobal = Global.new(0)
    lit = [5, 6, 9, 62]
    candles(362, Hash[[5, 6, 7, 9, 10, 11, 12, 13, 14, 62].map { |id| [id, [id, 40, lit.include?(id)]] }])
    PokeAccess::Config.puzzle_assist = true
    [[:take, 6], [:give, 11], [:take, 62], [:give, 10], [:take, 5]].each { |act, id| send(act, 362, id) }
    assert_equal [[7, 40]], right_way
    assert_includes info_key, t(:tec_cat_relay)
    give(362, 7)
    walk_to(27, 31)
    assert_equal [[7, 40]], right_way
    assert_includes info_key, t(:tec_cat_take)
    take(362, 7)
    assert_equal [[12, 40]], right_way, "past the relay, not back to it"
    walk_to(30, 31)
    assert_equal [[7, 40]], right_way, "on the near side, the relay still to do"
    walk_to(20, 30)
    take(362, 9)
    assert_empty right_way
    assert_includes info_key, t(:tec_cat_reset)
  end

  test "Catacombs B3's flame left at the crossing is taken from across the water, by the hint and the routes alike" do
    on_map(362, 29, 31)
    $PokemonGlobal = Global.new(0)
    lit = [5, 6, 9, 62]
    at = Hash[[5, 6, 9, 10, 11, 12, 13, 14, 62].map { |id| [id, [id, 40, lit.include?(id)]] }]
    candles(362, at.merge(7 => [28, 31, false]))
    PokeAccess::Config.puzzle_assist = true
    [[:take, 6], [:give, 11], [:take, 62], [:give, 10], [:take, 5]].each { |act, id| send(act, 362, id) }
    assert_includes info_key, t(:tec_cat_relay)
    give(362, 7)
    assert_equal [[28, 31]], right_way
    assert_includes info_key, t(:tec_cat_relay_take), "from the same side the flame would only go back"
    assert_equal [2, 6], PokeAccess::TecCatacombs.sides_of(@events[7]), "worked from the north alone"
    walk_to(27, 31)
    assert_includes info_key, t(:tec_cat_take)
    PokeAccess::Config.puzzle_assist = false
    assert_nil PokeAccess::TecCatacombs.sides_of(@events[7]), "without the assist, from any side"
  end

  test "the catacombs' search solves each floor from its start in as many moves as the author's plan" do
    { 282 => [20, 40, 4], 361 => [45, 46, 12], 362 => [13, 17, 14], 27 => [16, 16, 8] }.each do |map, (x, y, n)|
      on_map(map, x, y)
      $PokemonGlobal = Global.new(0)
      assert_equal n, PokeAccess::TecCatacombs.plan(map).length, "map #{map}"
    end
  end

  test "Catacombs B1: another order of the same moves still leads on; with a flame lost, a reset" do
    on_map(282, 20, 40)
    $PokemonGlobal = Global.new(0)
    candles(282, 9 => [20, 30, true], 10 => [31, 28, true], 11 => [25, 20, false], 13 => [26, 15, false])
    PokeAccess::Config.puzzle_assist = true
    take(282, 10)
    assert_equal [[25, 20]], right_way, "EV10's flame first lights EV11 as well as EV9's"
    assert_includes info_key, t(:tec_cat_give)
    give(282, 11)
    assert_equal [[20, 30]], right_way
    take(282, 9)
    assert_equal [[26, 15]], right_way
    on_map(282, 20, 40)
    $PokemonGlobal = Global.new(0)
    candles(282, 9 => [20, 30, true], 10 => [31, 28, true], 11 => [25, 20, false], 13 => [26, 15, false])
    PokeAccess::Config.puzzle_assist = true
    take(282, 9)
    $PokemonGlobal.dragonFlamesCount = 0
    assert_empty right_way
    assert_includes info_key, t(:tec_cat_reset)
  end

  test "Catacombs B2 to B4: an order the author's plan does not take is followed on, by the area the player stands in" do
    on_map(361, 45, 46)
    $PokemonGlobal = Global.new(0)
    lit = [1, 5, 8, 12]
    at = { 1 => [42, 47], 2 => [36, 43], 3 => [39, 43], 5 => [29, 49], 6 => [26, 33], 7 => [31, 28], 8 => [22, 44],
           9 => [12, 19], 10 => [15, 19], 12 => [28, 9] }
    candles(361, Hash[at.map { |id, (x, y)| [id, [x, y, lit.include?(id)]] }])
    PokeAccess::Config.puzzle_assist = true
    [[:take, 5], [:give, 2], [:take, 1], [:give, 3], [:take, 8], [:give, 6], [:take, 12], [:give, 7], [:take, 6],
     [:give, 10]].each { |act, id| send(act, 361, id) }
    walk_to(15, 20)
    assert_equal [[31, 28]], right_way, "EV6's flame on EV10 before EV9: EV7's now lights EV9"
    assert_includes info_key, t(:tec_cat_take)
    take(361, 7)
    assert_equal [[12, 19]], right_way, "shut in above the blocks, EV9 is in reach"

    on_map(362, 13, 17)
    $PokemonGlobal = Global.new(0)
    lit = [5, 6, 9, 62]
    candles(362, Hash[[5, 6, 7, 9, 10, 11, 12, 13, 14, 62].map { |id| [id, [id, 40, lit.include?(id)]] }])
    PokeAccess::Config.puzzle_assist = true
    take(362, 9)
    assert_equal [[11, 40]], right_way, "EV9's flame first, where the plan takes EV6's"
    assert_includes info_key, t(:tec_cat_give)

    on_map(27, 16, 16)
    $PokemonGlobal = Global.new(0)
    lit = [12, 15, 52, 56]
    at = { 2 => [21, 14], 12 => [20, 14], 13 => [20, 17], 14 => [21, 17], 15 => [17, 8], 52 => [24, 37],
           53 => [17, 34], 56 => [15, 29], 57 => [10, 29] }
    candles(27, Hash[at.map { |id, (x, y)| [id, [x, y, lit.include?(id)]] }])
    PokeAccess::Config.puzzle_assist = true
    take(27, 15)
    give(27, 57)
    walk_to(23, 37)
    take(27, 52)
    [16, 55].each { |id| $game_self_switches[[27, id, "A"]] = true }
    assert_equal [[21, 14]], right_way, "EV52's flame walks back over the grates while block 3 is melted"
    walk_to(20, 16)
    give(27, 13)
    assert_equal [[15, 29]], right_way, "EV52's flame on EV13 before EV2: EV56's lights EV2"
    assert_includes info_key, t(:tec_cat_take)
  end

  test "Wave Lengths names its levers, reset and boxes; its plan starts over from the levers and the land as they stand" do
    on_map(407, 13, 20)
    { 21 => [27, 13], 15 => [42, 31] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8260) }
    { 35 => [24, 17], 18 => [51, 13], 14 => [35, 30], 34 => [35, 11] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8284) }
    assert_includes listed, [27, 13, t(:tec_circuit_box)]
    assert_includes listed, [24, 17, t(:tec_wl_lever)]
    assert_includes listed, [35, 11, t(:tec_wl_reset)]
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[24, 17]], right_way, "the exit box cannot be got to from the west door"
    assert_includes info_key, t(:tec_wl_lever_hint)
    walk_to(27, 14)
    assert_equal [[27, 13]], right_way, "the other door comes out beside it"
    assert_includes info_key, t(:tec_oasis_box_hint)
    walk_to(43, 30)
    $game_self_switches[[407, 25, "A"]] = true
    assert_equal [[42, 31]], right_way
    $game_self_switches[[407, 26, "A"]] = true
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Integration Chamber's tile puzzles say whether they are powered; the waves come first, from where they are shut" do
    on_map(382, 34, 18)
    { 1 => [30, 60], 70 => [48, 45], 69 => [22, 11] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8260) }
    { 2 => [32, 60], 50 => [26, 45], 51 => [24, 41], 68 => [24, 15] }.each { |id, (x, y)| put(id, x, y, :tile_id => 8268) }
    assert_includes listed, [26, 45, t(:tec_tiles_off)]
    assert_includes listed, [24, 41, t(:tec_tiles)]
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[30, 60]], right_way, "the device turns both currents, and the way back runs on one"
    assert_includes info_key, t(:tec_oasis_box_hint)
    $game_self_switches[[382, 2, "A"]] = true
    assert_equal [[32, 60]], right_way
    assert_includes info_key, t(:tec_ic_waves_hint)
    $game_self_switches[[382, 4, "A"]] = true
    assert_equal [[24, 41]], right_way
    { [51, "A"] => [48, 45], [104, "A"] => [22, 11], [68, "B"] => [24, 15] }.each do |(id, letter), way|
      $game_self_switches[[382, id, letter]] = true
      assert_equal [way], right_way, "after #{id} #{letter}"
    end
    $game_self_switches[[382, 50, "B"]] = true
    assert_includes listed, [26, 45, t(:tec_tiles)]
    $game_self_switches[[382, 50, "A"]] = true
    assert_includes listed, [26, 45, t(:tec_tiles_done)]
    $game_self_switches[[382, 68, "A"]] = true
    assert_empty right_way
    assert_includes info_key, t(:tec_ic_prisons_hint)
    [41, 42, 43].each { |id| $game_self_switches[[382, id, "A"]] = true }
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the wave box's answer is the one position in which the device turns what runs the wrong way, and no more" do
    on_map(382, 31, 60)
    circuits
    box = [Part.new(2, 2, 0)]
    PokeAccess::Config.puzzle_assist = true
    want = { [] => 1, [3] => 0, [3, 4] => 3, [4] => nil }
    want.each do |turned, goal|
      [3, 4].each { |id| $game_self_switches[[382, id, "A"]] = turned.include?(id) }
      box[0].state = goal == 0 ? 1 : 0
      told = PokeAccess::TecCircuit.assist(board(box), box[0])
      goal ? assert_equal(t(:tec_circ_press), told, "with #{turned.inspect} turned") : assert_nil(told)
      box[0].state = goal.to_i
      assert_equal t(:tec_circ_ready), PokeAccess::TecCircuit.assist(board(box), box[0]) if goal
    end
  end

  test "a glowing crystal is named as seen, with the assist how far its twin lies; a mystical warp tells its offset" do
    on_map(383, 40, 21)
    put(3, 44, 21, :name => "crystalglow", :list => script("mirroredTeleportToEvent(23)"))
    put(23, 20, 21, :name => "crystalglow", :list => script("mirroredTeleportToEvent(3)"))
    assert_equal [[20, 21, t(:tec_mirror_crystal)], [44, 21, t(:tec_mirror_crystal)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[20, 21, t(:tec_mirror_twin_right, :n => 24)], [44, 21, t(:tec_mirror_twin_left, :n => 24)]], listed
    on_map(379, 20, 20)
    Object.const_set(:LABYRINTH_WARP_1, [38, -52])
    put(29, 26, 11, :name => "Mystical warp 1", :tile_id => 8084,
                    :list => script("mysticalOffsetWarp(LABYRINTH_WARP_1)"))
    assert_equal [[26, 11, t(:tec_warp)]], listed
    PokeAccess::Config.puzzle_assist = true
    want = [t(:tec_warp), t(:tec_warp_up, :n => 52), t(:tec_warp_right, :n => 38)].join(", ")
    assert_equal [[26, 11, want]], listed
    on_map(404, 20, 20)
    put(79, 15, 21, :name => "Mystical warp", :tile_id => 8084, :list => script("mysticalOffsetWarp(0,35)"))
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[15, 21, "#{t(:tec_warp)}, #{t(:tec_warp_down, :n => 35)}"]], listed
  end

  test "the canyon says the time the player crosses into; its teleporters are named with the assist alone" do
    on_map(371, 26, 13)
    put(5, 9, 21, :name => "timeteleporter -- present", :list => script("timeTravelToEvent(6)"))
    put(6, 41, 20, :name => "timeteleporter -- past", :list => script("timeTravelToEvent(5)"))
    put(8, 15, 20, :name => "boulderhole", :sprite => "Object_BoulderHole")
    frame
    assert_equal [[15, 20, t(:tec_canyon_hole)]], listed
    assert_equal [t(:tec_canyon_past)], frame { walk_to(41, 21) }
    assert_equal [t(:tec_canyon_present)], frame { walk_to(9, 22) }
    PokeAccess::Config.puzzle_assist = true
    names = listed
    assert_includes names, [9, 21, t(:tec_canyon_to_past)]
    assert_includes names, [41, 20, t(:tec_canyon_to_present)]
    $game_self_switches[[371, 5, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line, "in the present and with the hole filled, the info key is the map's"
    walk_to(41, 21)
    assert_equal t(:tec_canyon_past), PokeAccess::Puzzles.info_line
  end

  test "the unseen teleporters to another time of Stone Nest are named with the assist alone, and no route walks on them then" do
    on_map(219, 28, 40)
    put(12, 28, 44, :name => "timeteleporterfake -- present", :trigger => 1, :list => script("fakeTimeTravelToEvent(23,372,2)"))
    put(14, 28, 37, :name => "timeteleporterfake -- present", :trigger => 1, :list => script("fakeTimeTravelToEvent(1,374)"))
    canyon = PokeAccess::TecCanyon
    assert_equal [[], [:unseen, :unseen]], [listed, @events.values.map { |ev| canyon.step(ev) }]
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[28, 37, t(:tec_canyon_to_past)], [28, 44, t(:tec_canyon_to_future)]], listed.sort.last(2)
    assert_equal [[:exit], [:exit]], @events.values.map { |ev| canyon.step(ev) }
    on_map(374, 17, 20)
    put(1, 17, 14, :name => "timeteleporterfake -- past", :trigger => 1, :list => script("fakeTimeTravelToEvent(14,219)"))
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[17, 14, t(:tec_canyon_to_present)]], listed
  end

  test "Alloyed Thicket: with the assist, a lump, a whetsteel and a blade lead along the cuts to Registeel" do
    on_map(20, 70, 12)
    $PokemonBag = Bag.new({})
    cuts = { 10 => [74, 15], 25 => [95, 27], 92 => [106, 41], 94 => [26, 40] }
    cuts.each { |id, (x, y)| put(id, x, y, :sprite => "tree") }
    { 11 => [77, 11], 23 => [54, 23] }.each { |id, (x, y)| put(id, x, y, :tile_id => 4000) }
    assert_includes listed, [74, 15, t(:tec_alloy_sapling)]
    assert_includes listed, [77, 11, t(:tec_alloy_whetsteel)]
    PokeAccess::Config.puzzle_assist = true
    assert_empty right_way
    assert_includes info_key, t(:tec_alloy_lump_hint)
    put(1, 72, 20, :sprite => "avatar")
    put(71, 100, 30, :sprite => "Object_Item_Bag")
    assert_equal [[72, 20]], right_way, "the bag past the second sapling is no use yet"
    $PokemonBag = Bag.new(:ALLOYEDLUMP => 1)
    assert_equal [[77, 11]], right_way, "nor the whetsteel past the log"
    $PokemonBag = Bag.new(:ALLOYEDBLADE => 1)
    assert_equal [[74, 15]], right_way
    assert_includes info_key, t(:tec_alloy_cut_hint)
    $game_self_switches[[20, 10, "A"]] = true
    assert_equal [[95, 27]], right_way
    [25, 92, 94].each { |id| $game_self_switches[[20, id, "A"]] = true }
    put(96, 90, 60, :sprite => "tree")
    put(103, 62, 70)
    assert_equal [[62, 70]], right_way
    assert_includes info_key, t(:tec_alloy_cave_in_hint)
    $game_switches[110] = true
    put(67, 95, 62, :sprite => "MELTAN")
    assert_equal [[90, 60], [95, 62]], right_way, "the last Meltan hides past one more tree"
    assert_includes info_key, t(:tec_alloy_meltan_hint)
    $game_self_switches[[20, 96, "A"]] = true
    assert_equal [[95, 62]], right_way
    $game_variables[33] = 9
    refute_includes info_key.to_s, t(:tec_alloy_meltan_hint)
  end

  test "the assist's routes cross a crystal and a mystical warp, landing where the game puts the player" do
    on_map(383, 43, 21)
    put(3, 44, 21, :name => "crystalglow", :list => script("mirroredTeleportToEvent(23)"))
    put(23, 20, 21, :name => "crystalglow", :list => script("mirroredTeleportToEvent(3)"))
    step = PokeAccess::TecMirrors.step(43, 21, [1, 0, 6], 0)
    assert_equal [21, 21, true], [step.x, step.y, step.warp], "from the crystal's left, the twin's right"
    assert_equal({ :kind => :act, :face => 6, :x => 43, :y => 21 }, step.gate)
    step = PokeAccess::TecMirrors.step(44, 22, [0, -1, 8], 0)
    assert_equal [20, 22], [step.x, step.y], "from below, below the twin"
    assert_nil PokeAccess::TecMirrors.step(43, 20, [1, 0, 6], 0), "facing no portal"
    on_map(404, 15, 22)
    put(79, 15, 21, :name => "Mystical warp", :tile_id => 8084, :list => script("mysticalOffsetWarp(0,35)"))
    step = PokeAccess::TecMirrors.step(15, 22, [0, -1, 8], 0)
    assert_equal [15, 57], [step.x, step.y]
  end

  test "Regice's way ends its hints with the maze walked: a visit to the Crevasse, and each reservoir used" do
    on_map(383, 50, 14)
    put(8, 14, 13)
    PokeAccess::Config.puzzle_assist = true
    $PokemonGlobal = Global.new(0, {})
    assert_equal [[14, 13]], right_way
    assert_includes info_key, t(:tec_mirror_hint)
    $PokemonGlobal.visitedMaps[380] = true
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
    { 404 => [59, 20, 9, [32, 80]], 403 => [26, 12, 8, [36, 14]] }.each do |map, (x, y, id, at)|
      on_map(map, x, y)
      put(id, *at)
      assert_empty right_way
      PokeAccess::Config.puzzle_assist = true
      assert_equal [at], right_way, "map #{map}"
      assert_includes info_key, t(:tec_mirror_reservoir_hint)
      $game_self_switches[[map, id, "A"]] = true
      assert_empty right_way
      assert_nil PokeAccess::Puzzles.info_line, "map #{map} is done"
    end
    on_map(403, 47, 11)
    { 8 => [36, 14], 10 => [39, 12] }.each { |id, at| put(id, *at) }
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[39, 12]], right_way, "come back from the Mirror Maze, the other reservoir is the way down"
    { 379 => [18, [10, 9], 18], 378 => [15, [60, 35], 21] }.each do |map, (id, at, reservoir)|
      on_map(map, 30, 40)
      put(id, *at)
      PokeAccess::Config.puzzle_assist = true
      assert_equal [at], right_way
      assert_includes info_key, t(:tec_mirror_exit_hint)
      $game_self_switches[[380, reservoir, "A"]] = true
      assert_empty right_way
      assert_nil PokeAccess::Puzzles.info_line
    end
  end

  test "Catacombs B4 leads to its fake walls first, and out of the corridor a flame is shut in with" do
    on_map(27, 16, 16)
    $PokemonGlobal = Global.new(0)
    candles(27, 15 => [17, 8, true], 56 => [15, 29, false])
    put(17, 17, 12, :name => "hiddenitemsize(2,1) -- Fake wall trigger")
    put(54, 16, 36, :name => "hiddenitemsize(2,1) -- Fake wall trigger")
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[16, 36]], right_way
    assert_includes info_key, t(:tec_cat_wall_hint)
    $PokemonGlobal.dragonFlamesCount = 1
    walk_to(16, 30)
    assert_equal [[15, 29]], right_way, "the flame goes back to the corridor's candle, the only way out being the wall"
    assert_includes info_key, t(:tec_cat_give)
    $PokemonGlobal.dragonFlamesCount = 0
    $game_self_switches[[27, 55, "A"]] = true
    assert_equal [[17, 12]], right_way
    $game_self_switches[[27, 16, "A"]] = true
    refute_includes info_key, t(:tec_cat_wall_hint)
  end

  test "a one-way gate's opener is worked from its far side alone, and is named as shut only while it is" do
    { 368 => [2, 25, 19, 8], 371 => [7, 22, 10, 6], 373 => [8, 20, 11, 4] }.each do |map, (id, x, y, way)|
      on_map(map, 12, 18)
      put(id, x, y)
      assert_equal [way], PokeAccess::TecCanyon.sides_of(@events[id])
      assert_includes listed, [x, y, t(:tec_one_way_gate)]
      $game_self_switches[[map, id, "A"]] = true
      assert_empty listed
    end
    put(99, 5, 5)
    assert_nil PokeAccess::TecCanyon.sides_of(@events[99])
  end

  test "Alloyed Thicket's bells say what they do with the assist, which leads the Bronzong on; Meltan are counted" do
    on_map(20, 20, 50)
    $PokemonBag = Bag.new({})
    { 12 => [24, 23], 13 => [11, 44], 14 => [29, 46], 15 => [29, 55] }.each do |id, (x, y)|
      put(id, x, y, :name => "Alloyed bell", :sprite => "Object_AlloyedBell")
    end
    put(66, 35, 35, :name => "Hiding meltan", :sprite => "MELTAN")
    put(73, 62, 65, :name => "size(4,1)hiddenitem -- Alloyed wire spot", :tile_id => 8232)
    names = listed
    assert_includes names, [24, 23, t(:tec_alloy_bell)]
    assert_includes names, [35, 35, t(:tec_alloy_meltan)]
    refute_includes names.map { |_x, _y, n| n }, t(:tec_alloy_wire_spot)
    PokeAccess::Config.puzzle_assist = true
    names = listed
    assert_includes names, [24, 23, t(:tec_alloy_bell_call)]
    assert_includes names, [11, 44, t(:tec_alloy_bell_bronzong)]
    assert_includes names, [62, 65, t(:tec_alloy_wire_spot)]
    assert_empty right_way, "the bells stand past the third cut"
    [10, 25, 92].each { |id| $game_self_switches[[20, id, "A"]] = true }
    put(16, 40, 60, :sprite => "BRONZONG")
    assert_equal [[29, 55]], right_way, "the one bell that takes it where a Shell Bell can be won"
    assert_includes info_key, t(:tec_alloy_bronzong_hint)
    $game_self_switches[[20, 63, "B"]] = true
    assert_empty right_way, "moved by another bell, the Shell Bell is lost and nothing leads to it"
    $game_self_switches[[20, 16, "B"]] = true
    assert_equal [[40, 60]], right_way
    assert_includes info_key, t(:tec_alloy_shell_bell_hint)
    $game_self_switches[[20, 16, "A"]] = true
    assert_empty right_way
    $game_switches[110] = true
    $game_variables[33] = 4
    assert_includes info_key, progress(:tec_alloy_meltan_count, 4, 9)
  end

  test "the hidden switches are named with the assist alone: the monument's bush and Noel's book; holes as seen" do
    on_map(357, 30, 21)
    put(6, 35, 21, :tile_id => 918)
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[35, 21, t(:tec_monument_switch)]], listed
    $game_variables[42] = 1
    assert_empty listed
    on_map(197, 14, 11)
    put(1, 13, 9, :name => "size(3,3)hiddenitem", :tile_id => 5128)
    assert_empty listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[13, 9, t(:tec_noel_book)]], listed
    on_map(333, 10, 27)
    put(3, 17, 27, :name => "size(3,3)hiddenitem", :sprite => "Object_AncientGrassHole")
    assert_equal [[17, 27, t(:tec_grass_hole)]], listed
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[17, 27]], right_way
    assert_includes info_key, t(:tec_grass_hole_hint)
    $game_self_switches[[333, 3, "A"]] = true
    assert_empty listed
    assert_nil PokeAccess::Puzzles.info_line
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # A count's line as said when it grows.
  def progress(label, n, of); t(:puzzle_progress, :label => t(label), :n => n, :of => of); end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("tectonic")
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
    PokeAccess::TecMirrors.forget
    PokeAccess::Caches.reset_all
    mechanics.forget
  end

  # Moves the player to (x, y).
  def walk_to(x, y)
    $game_player.x = x
    $game_player.y = y
    World.next_frame
  end

  # An event on the map with the name, trigger, tile, graphic and commands of opts.
  def put(id, x, y, opts = {})
    page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                        :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => opts.fetch(:name, "EV#{id}"),
                           :tile_id => opts.fetch(:tile_id, 0), :pages => [page])
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # A page that runs one line of script.
  def script(text)
    [TestCmd.new(355, [text]), TestCmd.new(0, [])]
  end

  # The dragon candles of a floor, each id => [x, y, lit at first].
  def candles(map, list)
    list.each do |id, (x, y, lit)|
      put(id, x, y, :name => lit ? "DRAGONCANDLELIT" : "DRAGONCANDLEUNLIT", :sprite => "Object_DragonCandle")
    end
  end

  # The player takes a candle's flame: its self switch flips and the flame is held.
  def take(map, id)
    $game_self_switches[[map, id, "A"]] = !$game_self_switches[[map, id, "A"]]
    $PokemonGlobal.dragonFlamesCount = 1
  end

  # The player gives the flame to a candle.
  def give(map, id)
    $game_self_switches[[map, id, "A"]] = !$game_self_switches[[map, id, "A"]]
    $PokemonGlobal.dragonFlamesCount = 0
  end

  # A circuit screen showing a board's components.
  def board(parts)
    screen = Object.new
    screen.instance_variable_set(:@components, parts)
    screen
  end

  # The game's circuit boards and components that these tests use, as CircuitPuzzleDefinitions.rb gives them.
  def circuits
    Object.const_set(:CIRCUIT_COMPONENTS, { :tswitch_left => { :states => 2 }, :tswitch_up => { :states => 2 },
                                            :tswitch_cross => { :states => 4 }, :cross_switch => { :states => 2 },
                                            :turntable => { :states => 4 }, :ground_spinner => { :states => 4 } })
    cage = [[1, 0, 0, 1], [1, 0, 1, 1], [1, 0, 2, 1], [1, 0, 3, 1], [1, 0, 1, 0], [0, 1, 1, 0], [1, 0, 2, 0],
            [0, 0, 2, 0], [1, 0, 3, 0]]
    Object.const_set(:CIRCUIT_PUZZLES, {
      :WL_PRISON => { :interactables => [[:tswitch_left, 2, 2, 0], [:tswitch_left, 4, 2, 1]],
                      :solution_states => [[0, 0], [1, 0]] },
      :WL_EXIT => { :interactables => [[:cross_switch, 2, 2, 0]], :solution_states => [[1]] },
      :TC_EXIT => { :interactables => [[:tswitch_up, 4, 1, 1], [:tswitch_up, 3, 2, 1], [:tswitch_cross, 2, 3, 3],
                                       [:turntable, 4, 3, 1]],
                    :solution_states => [[0, 0, 0, 2], [0, 0, 1, 3]] },
      :IC_AVATAR_CAGE => { :interactables => [[:cross_switch, 3, 1, 1], [:turntable, 2, 2, 2],
                                              [:tswitch_cross, 3, 2, 3], [:tswitch_up, 4, 2, 1]],
                           :solution_states => cage },
      :IC_WAVE => { :interactables => [[:ground_spinner, 2, 2, 0]], :legal_states => [[0], [1], [2], [3]] }
    })
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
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
