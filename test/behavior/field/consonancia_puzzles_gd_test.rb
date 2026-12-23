# Pokemon Consonancia's puzzles (games/consonancia/puzzles/) on the shipped profile, over events shaped like the game's:
# the Karulina Tower's levers, glass tiles, dragon statues, sword and mirrored rooms, the power plant's levers, the gyms
# of Elektra, Rifo and Cinaj, the Praula Fortress's barriers, the Bruna Ruins' and the Religia Cathedral's riddles, the
# Crysolita Mine's carts, the Folieca Jungle's ingredients, Rokkenjima's ring and key and Alik's leaders. Without the
# puzzle assist
# what the room shows is heard; with it, the counts, the hints and the way on. Gamedata pass.
class ConsonanciaPuzzlesGdTest < PokeAccessTest
  MAPS = [152, 153, 154, 155, 156, 163, 175, 199, 202, 217, 231, 265, 266, 267, 278, 279, 280, 283, 383, 457, 459, 460,
          517, 518, 519]
  SWITCHES = [6, 8, 9, 126, 127, 133, 134, 135, 138, 139, 140, 147, 164]
  VARS = [110, 111, 112, 115, 119, 126]
  HOLES = [[6, 18], [6, 19], [7, 14], [9, 19], [10, 14], [12, 13], [14, 19], [15, 13], [16, 13], [17, 15], [17, 16]]

  class << self
    attr_accessor :declared
  end

  def setup
    super
    @selfs = $game_self_switches
  end

  def teardown
    $game_self_switches = @selfs
    super
  end

  test "the levers say their colour and state as pulled, and the assist points at the blue and pink ones, then the door" do
    on_map(152, 58, 6)
    { 3 => [42, 8], 4 => [74, 29], 5 => [42, 30], 6 => [74, 8], 7 => [42, 17], 8 => [74, 17] }.each do |id, (x, y)|
      put(id, x, y, :sprite => "palancas")
    end
    put(2, 58, 4, :sprite => "Puerta Ruinas")
    assert_equal "#{t(:cons_lever_blue)}, #{t(:cons_lever_off)}", PokeAccess::Puzzles.piece_name(@events[3])
    assert_equal "#{t(:cons_lever_red)}, #{t(:cons_lever_off)}", PokeAccess::Puzzles.piece_name(@events[4])
    frame
    assert_equal ["#{t(:cons_lever_pink)}: #{t(:cons_lever_on)}"], frame { $game_self_switches[[152, 7, "A"]] = true }
    assert_equal "#{t(:cons_lever_pink)}, #{t(:cons_lever_on)}", PokeAccess::Puzzles.piece_name(@events[7])
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[42, 8]], right_way, "the pink one is pulled already"
    assert_includes info_key, t(:cons_levers_hint)
    $game_self_switches[[152, 6, "A"]] = true
    assert_equal [[74, 8]], right_way, "a wrong one goes back first"
    assert_includes info_key, t(:cons_levers_wrong, :list => t(:cons_lever_green))
    $game_self_switches[[152, 6, "A"]] = false
    $game_self_switches[[152, 3, "A"]] = true
    $game_switches[126] = true
    $game_switches[127] = true
    assert_equal [[58, 4]], right_way
    $game_self_switches[[152, 2, "A"]] = true
    assert_empty right_way
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the hall statue's text has the colours of its two words said, without the assist too" do
    on_map(152, 17, 12)
    put(14, 17, 11, :sprite => "Brillitos")
    page = [TestCmd.new(209, [0, nil]), TestCmd.new(101, ["\\c[4]Tiempo\\c[0], \\c[5]Espacio\\c[0]"]), TestCmd.new(0, [])]
    int = Object.new
    { :@list => page, :@index => 1, :@event_id => 14 }.each { |k, v| int.instance_variable_set(k, v) }
    PokeAccess.take_tail
    PokeAccess::Puzzles::Reach.forget
    PokeAccess::Puzzles::Reach.before_text(int)
    assert_equal t(:cons_levers_colours), PokeAccess.take_tail
  end

  test "the glass order steps on each of the 106 tiles once, from the tile before the entrance to the edge" do
    declare_puzzles
    order = PokeAccess::CNKarulina.glass_order
    assert_equal glass_cells.sort, order.sort
    assert_equal order.length, order.uniq.length
    order.each_cons(2) { |a, b| assert_equal 1, (a[0] - b[0]).abs + (a[1] - b[1]).abs, "#{a.inspect} to #{b.inspect}" }
    assert_equal [11, 20], order.first
    last = order.last
    assert(last[0] == 5 || last[0] == 17 || last[1] == 12 || last[1] == 20, "ends on the edge: #{last.inspect}")
  end

  test "the glass room tells its rule on the tiles, names the holes, and the assist gives the next tile of the order" do
    on_map(153, 11, 22)
    cells = glass_cells
    assert_equal [8, 16], cells[49]
    assert_equal [17, 20], cells[105]
    cells.each_with_index { |(x, y), i| put(i + 1, x, y, :trigger => 1) }
    HOLES.each_with_index { |(x, y), i| put(107 + i, x, y, :trigger => 1) }
    frame
    assert_equal t(:cons_glass_hole), PokeAccess::Puzzles.piece_name(@events[107])
    walk_to(11, 20)
    assert_includes frame, t(:cons_glass_rule)
    legs = [[6, :dir_left], [8, :dir_up], [12, :dir_right]].map { |n, dir| "#{n} #{t(dir)}" }.join(", ")
    refute_includes info_key.to_s, t(:cons_glass_next, :place => legs)
    PokeAccess::Config.puzzle_assist = true
    walk_to(11, 21)
    assert_includes info_key, t(:cons_glass_enter, :place => "1 #{t(:dir_up)}")
    $game_self_switches[[153, cells.index([11, 20]) + 1, "A"]] = true
    walk_to(11, 20)
    assert_includes info_key, t(:cons_glass_next, :place => legs)
    $game_self_switches[[153, 1, "A"]] = true
    assert_includes info_key, t(:cons_glass_restart)
    fire(@events[1])
    assert_equal t(:cons_glass_reset), PokeAccess::Puzzles.sent_back_line([5, 12, 153], [11, 22, 153])
    cells.each_index { |i| $game_self_switches[[153, i + 1, "A"]] = true }
    $game_variables[110] = 106
    walk_to(11, 21)
    assert_includes info_key, t(:cons_glass_door)
    walk_to(12, 20)
    assert_includes info_key, t(:cons_glass_leave, :dir => t(:toward_down))
    refute_includes frame, t(:cons_glass_rule)
    $game_self_switches[[153, 118, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the dragon statues say their name and facing as they turn, and the assist says whether it is right" do
    on_map(154, 12, 9)
    { 1 => [12, 7, "EstatuasTorre1"], 3 => [12, 29, "EstatuasTorre1"], 5 => [38, 7, "EstatuasTorre2"] }.each do |id, (x, y, sheet)|
      put(id, x, y, :sprite => sheet)
    end
    put(8, 25, 3, :sprite => "Puerta Ruinas")
    frame
    dragonite = t(:cons_dragon_statue, :name => PokeAccess::Data.species_name(:DRAGONITE).to_s)
    assert_match(/dragonite/i, dragonite)
    assert_equal dragonite, PokeAccess::Puzzles.piece_name(@events[1]), "named so in every list, not by its sheet"
    assert_equal ["#{dragonite}: #{t(:face_west)}"], frame { @events[1].direction = 4 }
    PokeAccess::Config.puzzle_assist = true
    assert_equal ["#{dragonite}: #{t(:face_north)}. #{t(:statue_goal, :dir => t(:face_west))}"],
                 frame { @events[1].direction = 8 }
    hydreigon = t(:cons_dragon_statue, :name => PokeAccess::Data.species_name(:HYDREIGON).to_s)
    assert_equal ["#{hydreigon}: #{t(:face_east)}. #{t(:statue_ok)}"], frame { @events[5].direction = 6 }
    assert_includes info_key, t(:cons_dragons_hint)
    $game_variables[111] = 7
    assert_equal [[25, 3]], right_way
    assert_includes info_key, t(:cons_dragons_door)
  end

  test "the sword room counts the shards with the assist and leads from the shards to the altars and the door" do
    on_map(155, 50, 20)
    [[2, 35, 15], [8, 68, 17], [9, 50, 29], [10, 57, 4], [12, 36, 4]].each do |id, x, y|
      put(id, x, y, :list => [TestCmd.new(355, ["pbReceiveItem(:CRYSTALSHARD1)"]), TestCmd.new(0, [])])
    end
    put(7, 47, 7, :sprite => "Brillitos")
    put(13, 50, 12, :sprite => "Brillitos")
    frame
    assert_equal t(:cons_forge_altar), PokeAccess::Puzzles.piece_name(@events[7])
    assert_equal [], frame { $game_self_switches[[155, 2, "A"]] = true }
    PokeAccess::Config.puzzle_assist = true
    assert_includes listed, [57, 4, t(:cons_crystal_shard)]
    assert_includes frame { $game_self_switches[[155, 8, "A"]] = true }, progress(:cons_shards, 2, 5)
    assert_includes info_key, t(:cons_sword_hint_shards)
    [9, 10, 12].each { |id| $game_self_switches[[155, id, "A"]] = true }
    assert_includes info_key, t(:cons_sword_hint_forge)
    $game_self_switches[[155, 7, "A"]] = true
    assert_includes info_key, t(:cons_sword_hint_place)
    $game_self_switches[[155, 13, "A"]] = true
    assert_includes info_key, t(:cons_sword_hint_door)
    $game_self_switches[[155, 1, "B"]] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the mirrored rooms name what moves, and the assist marks where the pot goes and what is left" do
    on_map(156, 50, 12)
    put(10, 35, 7)
    put(14, 48, 7, :tile_id => 428)
    put(18, 55, 15, :tile_id => 437)
    put(16, 52, 9, :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
    frame
    assert_equal t(:cons_pot), PokeAccess::Puzzles.piece_name(@events[14])
    assert_equal t(:cons_bookshelf), PokeAccess::Puzzles.piece_name(@events[10])
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:cons_mirror_hint_books)
    $game_self_switches[[156, 10, "A"]] = true
    assert_includes info_key, t(:cons_mirror_hint_pot)
    refute_includes listed, [52, 9, t(:cons_pot_spot)]
    $game_self_switches[[156, 14, "A"]] = true
    assert_includes listed, [52, 9, t(:cons_pot_spot)]
    $game_self_switches[[156, 16, "B"]] = true
    assert_includes info_key, t(:cons_mirror_hint_candle)
    $game_self_switches[[156, 20, "B"]] = true
    assert_includes info_key, t(:cons_mirror_hint_door)
    $game_self_switches[[156, 9, "B"]] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "the power plant's levers count with the assist, and its rule is the assist's hint" do
    on_map(283, 23, 38)
    (2..7).each_with_index do |id, i|
      first = 8 + i * 6
      list = [TestCmd.new(101, ["?"]), TestCmd.new(102, [["Si", "No"], 2]), TestCmd.new(402, [0, "Si"])] +
             (first...first + 6).map { |b| TestCmd.new(355, ["pbSetSelfSwitch(#{b},\"A\",true)"], 1) } +
             [TestCmd.new(0, [], 1), TestCmd.new(404, []), TestCmd.new(0, [])]
      put(id, 2 + i * 5, 40, :sprite => "Palancas Mina", :list => list)
    end
    frame
    links = PokeAccess::World::Mechanics::Links
    watched = mechanics.instances[0].spec[:watch].map { |w| links.key(w) }
    assert_equal((8..43).map { |id| [:self, id, "A"] }, watched, "a flag for every block, for the routes to open them all")
    assert_equal [], frame { $game_self_switches[[283, 2, "A"]] = true }
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:cons_plant_hint)
    assert_includes frame { $game_self_switches[[283, 3, "A"]] = true }, progress(:cons_plant_levers, 2, 6)
    assert_includes leave_and_return(283), t(:cons_plant_hint)
    $game_switches[147] = true
    assert_nil PokeAccess::Puzzles.info_line
    refute_includes leave_and_return(283), t(:cons_plant_hint), "no hint once Kalm is beaten"
  end

  test "Elektra's policy names only the room's buttons and way on, at every level" do
    declare_puzzles
    PokeAccess::CNElektra::POLICY.each do |map, levels|
      assert_equal [0, 1, 2, 3], levels.keys.sort, "levels of #{map}"
      levels.each_value do |entries|
        entries.each do |entry|
          act = entry[-1].to_s
          assert(act == "exit" || PokeAccess::CNElektra::BUTTONS[map].include?(act[/\d+\z/].to_i), "#{map}: #{act}")
          entry[0..-2].each { |b| assert(b[0] <= b[1] && b[2] <= b[3], "#{map}: #{b.inspect}") }
        end
      end
    end
  end

  test "Elektra's gears turn at a button, and the assist leads from button to button and on to the door" do
    on_map(278, 11, 17)
    put(2, 5, 9, :trigger => 1, :sprite => "")
    put(3, 17, 9, :trigger => 1, :sprite => "")
    put(32, 11, 3, :trigger => 1)
    frame
    assert_equal t(:cons_gear_button), PokeAccess::Puzzles.piece_name(@events[3])
    fire(@events[3])
    assert_includes frame, t(:cons_gears_turn)
    refute_includes info_key.to_s, t(:cons_gear_exit)
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:cons_gear_press, :place => "6 #{t(:dir_right)}, 8 #{t(:dir_up)}")
    assert_equal [[17, 9]], right_way
    walk_to(17, 9)
    $game_switches[138] = true
    assert_includes info_key, t(:cons_gear_press, :place => "12 #{t(:dir_left)}")
    assert_equal [[5, 9]], right_way
    walk_to(5, 9)
    $game_switches[139] = true
    assert_equal 2, PokeAccess::CNElektra.level(278)
    assert_includes info_key, t(:cons_gear_exit)
    assert_equal [[11, 3]], right_way
    $game_switches[9] = true
    assert_empty right_way
  end

  test "Rifo's gym takes the hay, leads the animal, puts the hay back and shuts each pen, then leads to Hela" do
    on_map(231, 19, 50)
    { 3 => [19, 43], 2 => [21, 55], 1 => [19, 48], 12 => [42, 43], 16 => [42, 48], 38 => [27, 8] }.each do |id, (x, y)|
      put(id, x, y, :sprite => "Brillitos")
    end
    frame
    assert_equal t(:cons_rifo_hay), PokeAccess::Puzzles.piece_name(@events[3])
    PokeAccess::Config.puzzle_assist = true
    mudbray = PokeAccess::Data.species_name(:MUDBRAY).to_s
    assert_includes info_key, t(:cons_rifo_take, :animal => mudbray)
    assert_equal [[19, 43]], right_way
    $game_switches[133] = true
    assert_includes info_key, t(:cons_rifo_lead, :animal => mudbray)
    assert_includes listed, [19, 44, t(:cons_rifo_pen_spot)]
    $game_self_switches[[231, 2, "A"]] = true
    assert_includes info_key, t(:cons_rifo_return, :animal => mudbray)
    $game_switches[133] = false
    assert_includes info_key, t(:cons_rifo_leave, :animal => mudbray)
    assert_equal [[19, 48]], right_way
    $game_self_switches[[231, 1, "A"]] = true
    assert_includes info_key, t(:cons_rifo_take, :animal => PokeAccess::Data.species_name(:LECHONK).to_s)
    assert_equal [[42, 43]], right_way
    $game_self_switches[[231, 16, "A"]] = true
    $game_self_switches[[231, 28, "A"]] = true
    assert_includes info_key, t(:cons_rifo_leader)
    assert_equal [[27, 8]], right_way
    $game_switches[8] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Cinaj's doors take their sign's words, and the assist leads to the room's trainer, then through its doors" do
    on_map(175, 24, 46)
    sign = lambda { |room| [TestCmd.new(101, ["En el cartel pone: \"#{room}\". ¿Quieres entrar?"]), TestCmd.new(0, [])] }
    locked = TestPage.new(:sprite => "Puertas3", :list => [TestCmd.new(101, ["Bloqueada."]), TestCmd.new(0, [])])
    put(7, 27, 40, :pages => [locked, TestPage.new(:sprite => "Puertas3", :list => sign.call("Sala de Defensa"))])
    put(6, 21, 40, :pages => [locked, TestPage.new(:sprite => "Puertas3", :list => sign.call("Sala de Confusión"))])
    put(27, 24, 43, :sprite => "NPC_Guay2")
    frame
    assert_equal t(:cons_cinaj_door, :sign => "Sala de Defensa"), PokeAccess::Puzzles.piece_name(@events[7])
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:cons_cinaj_trainer_hint)
    assert_equal [[24, 43]], right_way
    $game_self_switches[[175, 6, "A"]] = true
    assert_includes info_key, t(:cons_cinaj_door_hint)
    assert_equal [[21, 40], [27, 40]], right_way
    $game_switches[6] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Praula's barriers are named, and the assist sends for the card and then to the barrier" do
    on_map(457, 38, 37)
    (23..28).each_with_index { |id, i| put(id, 37 + i / 2, 34 - i % 2, :tile_id => 1254) }
    frame
    assert_equal t(:cons_barrier), PokeAccess::Puzzles.piece_name(@events[23])
    PokeAccess::Config.puzzle_assist = true
    card = PokeAccess::Data.item_name(:ELECTRONICCARD).to_s
    assert_includes info_key, t(:cons_praula_card_hint, :item => card)
    bag = $bag
    $bag = Object.new
    def $bag.quantity(item); item == :ELECTRONICCARD ? 1 : 0; end
    assert_includes info_key, t(:cons_praula_open_hint, :item => card)
    assert_equal [[37, 34], [38, 34], [39, 34]], right_way
    $game_self_switches[[457, 23, "A"]] = true
    assert_includes info_key, t(:cons_praula_on_hint)
    $game_switches[164] = true
    assert_nil PokeAccess::Puzzles.info_line
    $bag = bag
  end

  test "the Bruna Ruins' riddle doors say their word with the assist alone" do
    on_map(383, 9, 6)
    put(25, 9, 25)
    assert_equal [], use(@events[25])
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:puzzle_answer, :a => "PIEDRAAGUA")], use(@events[25])
  end

  test "the Religia Cathedral's riddle door says its word with the assist alone" do
    on_map(163, 28, 10)
    put(1, 28, 9)
    assert_equal [], use(@events[1])
    PokeAccess::Config.puzzle_assist = true
    assert_equal [t(:puzzle_answer, :a => "ARCEUS")], use(@events[1])
  end

  test "the mine's carts are numbered, and the assist leads cart by cart and lever by lever to the fuse and back" do
    on_map(217, 56, 71)
    { 1 => [43, 66], 2 => [13, 41], 3 => [43, 30], 4 => [50, 9] }.each { |id, (x, y)| put(id, x, y, :sprite => "Vagon") }
    put(5, 5, 74, :sprite => "Palancas Mina")
    put(26, 38, 4, :sprite => "Object ball")
    frame
    assert_equal t(:cons_mine_cart_name, :n => 3), PokeAccess::Puzzles.piece_name(@events[2]), "numbered from the north"
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_includes info_key, t(:cons_mine_cart, :dir => t(:face_north))
    assert_includes listed, [43, 67, t(:cons_mine_board)]
    $game_self_switches[[217, 1, "A"]] = true
    @events[1].x = 20
    walk_to(20, 68)
    assert_includes info_key, t(:cons_mine_lever)
    assert_equal [[5, 74]], right_way
    walk_to(56, 71)
    assert_includes listed, [43, 67, t(:cons_mine_board)], "the first cart again, its tile on the way home sending it back"
    $game_self_switches[[217, 26, "A"]] = true
    walk_to(40, 6)
    assert_includes info_key, t(:cons_mine_cart, :dir => t(:face_east))
    assert_includes listed, [49, 9, t(:cons_mine_board)]
    $game_self_switches[[216, 32, "A"]] = true
    refute_includes listed, [49, 9, t(:cons_mine_board)]
  end

  test "the jungle counts the ingredients with the assist and leads to the sparkles, then back to who asked" do
    on_map(265, 20, 10)
    put(58, 24, 3, :sprite => "Brillitos")
    put(59, 25, 3, :sprite => "Brillitos")
    assert_equal [], frame { $game_variables[119] = 1 }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[24, 3], [25, 3]], right_way
    assert_includes info_key, t(:cons_jungle_hint)
    assert_includes frame { $game_variables[119] = 2 }, progress(:cons_jungle_ingredients, 2, 4)
    $game_variables[119] = 4
    assert_includes info_key, t(:cons_jungle_back)
    $game_variables[119] = 5
    assert_nil PokeAccess::Puzzles.info_line
  end

  test "Rokkenjima names the portrait and the lock as seen, and the assist leads ring, portrait, lock and chest" do
    on_map(202, 25, 33)
    put(18, 25, 29, :sprite => "Object ball")
    put(13, 25, 25)
    put(7, 25, 5, :sprite => "Cofre")
    frame
    assert_equal t(:cons_rokken_lock), PokeAccess::Puzzles.piece_name(@events[13])
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    items = { :ring => PokeAccess::Data.item_name(:GOLDENRING).to_s, :key => PokeAccess::Data.item_name(:GOLDENKEY).to_s }
    assert_includes info_key, t(:cons_rokken_ring_hint, items)
    assert_equal [[25, 29]], right_way
    bag = $bag
    $bag = Object.new
    def $bag.quantity(item); item == :GOLDENRING ? 1 : 0; end
    assert_includes info_key, t(:cons_rokken_offer_hint, items)
    assert_empty right_way, "the portrait is on another map"
    def $bag.quantity(item); item == :GOLDENKEY ? 1 : 0; end
    assert_includes info_key, t(:cons_rokken_lock_hint, items)
    assert_equal [[25, 25]], right_way
    $game_self_switches[[202, 13, "A"]] = true
    assert_includes info_key, t(:cons_rokken_chest_hint, items)
    assert_equal [[25, 25]], right_way, "in by the door that opened"
    walk_to(25, 12)
    assert_equal [[25, 5]], right_way
    $game_variables[115] = 1
    $game_self_switches[[202, 17, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line, "nothing left behind the lock"
    $bag = bag
  end

  test "Rokkenjima's portrait is named without the assist and is the way on with the ring" do
    on_map(199, 12, 31)
    put(12, 12, 29)
    frame
    assert_equal t(:cons_rokken_portrait), PokeAccess::Puzzles.piece_name(@events[12])
    bag = $bag
    $bag = Object.new
    def $bag.quantity(item); item == :GOLDENRING ? 1 : 0; end
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[12, 29]], right_way
    $bag = bag
  end

  test "Alik's palace counts the leaders sent back with the assist alone and leads to the rooms still held" do
    on_map(518, 16, 30)
    put(17, 14, 26)
    put(18, 18, 26)
    assert_equal [], frame { $game_variables[126] = 1 }
    assert_empty right_way
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[14, 26], [18, 26]], right_way
    $game_self_switches[[519, 9, "A"]] = true
    assert_equal [[18, 26]], right_way, "the room whose leader went back is left out"
    assert_includes frame { $game_variables[126] = 2 }, progress(:cons_alik_leaders, 2, 8)
    assert_includes info_key, t(:cons_alik_hint)
  end

  test "Alik's leaders' rooms are the way on with the assist, and the last door once all eight are back" do
    on_map(519, 14, 42)
    put(12, 13, 39)
    PokeAccess::Config.puzzle_assist = true
    assert_equal [[13, 39]], right_way
    on_map(517, 22, 20)
    put(16, 22, 8)
    PokeAccess::Config.puzzle_assist = true
    assert_empty right_way
    PokeAccess::CNAlik::ROOMS.each { |room| $game_self_switches[[519, room[1], "A"]] = true }
    $game_variables[126] = 8
    assert_includes info_key, t(:cons_alik_door_hint)
    assert_equal [[22, 8]], right_way
    $game_self_switches[[517, 16, "A"]] = true
    assert_nil PokeAccess::Puzzles.info_line
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  # The mechanics registry.
  def mechanics; PokeAccess::World::Mechanics; end

  # A count's line as said when it grows.
  def progress(label, n, of); t(:puzzle_progress, :label => t(label), :n => n, :of => of); end

  # The glass tiles' cells in the game's event order (1 to 106): the room in reading order, less its holes.
  def glass_cells
    (12..20).map { |y| (5..17).map { |x| [x, y] } }.flatten(1) - HOLES
  end

  # Declares the profile's puzzles on their maps, loading its files once per process.
  def declare_puzzles
    self.class.declared ||= begin
      Harness.load_puzzles("consonancia")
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

  # An event on the map with the trigger, sprite, tile and commands of opts, or its own :pages.
  def put(id, x, y, opts = {})
    pages = opts[:pages] || [TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""),
                                          :list => opts.fetch(:list, [TestCmd.new(101, ["..."]), TestCmd.new(0, [])]))]
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :tile_id => opts.fetch(:tile_id, 0), :pages => pages)
    $game_map.events[id] = ev
    World.next_frame
    @events[id] = ev
  end

  # What the player's use of an event does, as the interpreter's setup tells it.
  def fire(ev)
    PokeAccess::Puzzles::Auto.fired($game_system.map_interpreter, PokeAccess.ivar(ev, :@list), ev.id)
  end

  # What is said as the player uses an event.
  def use(ev)
    frame { fire(ev) }
  end

  # What the puzzles say on the next map frame, after the block.
  def frame
    SpeakCapture.clear
    yield if block_given?
    PokeAccess::Puzzles.tick
    SpeakCapture.lines
  end

  # Leaves for another map and comes back to map: what was said on arriving again.
  def leave_and_return(map)
    $game_map.map_id = 1
    PokeAccess::Caches.reset_all
    frame
    $game_map.map_id = map
    PokeAccess::Caches.reset_all
    frame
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
