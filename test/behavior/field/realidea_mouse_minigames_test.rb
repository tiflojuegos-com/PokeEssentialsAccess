# Realidea's mouse-only minigames played by keyboard (games/realidea/mouse_minigames.rb) on stand-ins that run as the
# game's own (test/support/realidea_mouse_games.rb), each played frame by frame from its opening: the arrows move the
# mod's cursor, the accept key makes the game's calls a click made, and every move, pick and result is said as the game
# stands when it is said, in chosen games and in whole ones left to chance.
require File.expand_path("../../support/realidea_mouse_games", File.dirname(__FILE__))

# The Gastly photos' outro, which slides in the picture of the result (five shots in variable 96 win).
def outrogastly; end

mouse_minigames = File.join(Harness::ROOT, "games", "realidea", "mouse_minigames.rb")
eval(Harness.source(mouse_minigames), TOPLEVEL_BINDING, mouse_minigames)

class RealideaMouseMinigamesTest < PokeAccessTest
  # The game's cocktails, as selecolor draws them, with the mod's word for each.
  COCKTAILS = { "azul2" => :rmg_ck_azul2, "amarillo2" => :rmg_ck_amarillo2, "rojo2" => :rmg_ck_rojo2,
                "verde" => :rmg_verde, "blanco2" => :rmg_ck_blanco2, "morado" => :rmg_ck_morado,
                "naranja" => :rmg_ck_naranja, "rosa" => :rmg_ck_rosa, "pollo" => :rmg_ck_pollo,
                "celeste" => :rmg_ck_celeste }
  # The bottles left to right, and two that mix each cocktail, by their places in the row.
  BOTTLES = [:rmg_rojo, :rmg_azul, :rmg_amarillo, :rmg_blanco]
  RECIPES = { "azul2" => [1, 1], "amarillo2" => [2, 2], "rojo2" => [0, 0], "verde" => [1, 2], "blanco2" => [3, 3],
              "morado" => [0, 1], "naranja" => [0, 2], "rosa" => [0, 3], "pollo" => [2, 3], "celeste" => [1, 3] }
  # The colours of a Minior board by their letters, in the order the game draws them from.
  MINIORS = "ravzl"
  # A board of green miniors with a red group of three on the bottom row's left and a lone yellow one above it.
  BOARD = ["vvvvvvvvv"] * 8 + ["avvvvvvvv", "rrrvvvvvv"]
  # Two stripes that leave no group but the ones on the bottom row: a red pair and a blue one.
  PAIRS = %w[lvlvlvlvl vlvlvlvlv] * 4 + %w[lvlvlvlvl rrlzzvlvl]
  # A shell game's draws, as rand makes them: the pearls of three rounds, and the crossings of the opening (which leave
  # the blue bag on the right, yellow left, red centre) and of the round after a win (red centre, blue left, yellow
  # right).
  SHELL_DRAWS = [0, 2, 0] + [2, 1, 2, 0] + [1]

  # The reader keeps from one board to the next whether its menu came before it.
  def setup
    super
    PokeAccess::ReaMouse.instance_variable_set(:@mg_keys, nil)
  end

  test "each mansion game says the instructions its door paints, its keys and the counters, before its first round" do
    { Cockteles => [:rmg_ck_keys, "Intentos: 0/9, Victorias: 0"],
      Perlita => [:rmg_pl_keys, "Intentos: 0/5, Victorias: 0"] }.each do |game, (keys, counters)|
      SpeakCapture.clear
      play(game)
      assert_equal [[game::INSTRUCTIONS, true], [played_with(keys), false], [counters, false]], SpeakCapture.log.first(3)
    end
  end

  test "a game's keys are said as the player has them bound" do
    was = [PokeAccess::Config.rebinds, PokeAccess::Config.key_hint_letters]
    PokeAccess::Config.rebinds = { :c => 0x4E }
    PokeAccess::Config.key_hint_letters = PokeAccess::KeyHints::RGSS_LETTERS
    play(Tresenraya)
    assert_equal played_with(:rmg_ttt_keys).sub("C:", "N:"), SpeakCapture.lines.first
  ensure
    PokeAccess::Config.rebinds, PokeAccess::Config.key_hint_letters = was
  end

  test "the bar opens with the cocktail to make and the bottle the cursor starts on, queued, and says them once" do
    bar = open_bar("morado")
    2.times { bar.frame }
    assert_equal [[target("morado"), false], [t(:rmg_rojo), false]], SpeakCapture.log.drop(3)
  end

  test "the same cocktail drawn for two rounds running is said for each" do
    bar = open_bar("verde", "verde")
    2.times { bar.frame(Input::C) }
    SpeakCapture.clear
    bar.frame
    assert_equal [[target("verde"), false]], SpeakCapture.log
  end

  test "the ninth round's verdict and the bar's result are said before the outro that shows it, five wins winning" do
    { 5 => :rmg_victory, 4 => :rmg_defeat }.each do |wins, result|
      bar = play(Cockteles)
      9.times { |i| mix(bar, bar.scene.instance_variable_get(:@seleccion), i >= 9 - wins) }
      said = [t(:rmg_ck_hit, :v => wins, :n => 9, :tot => 9), t(result)]
      assert_equal said, ReaStage.heard["resultadomansion"].last(2), "with #{wins} wins"
      assert_equal said, SpeakCapture.lines.last(2)
      assert bar.over?, "the ninth round ends the game"
    end
  end

  test "every cocktail the game draws is named with the mod's word" do
    COCKTAILS.each do |drawn, word|
      SpeakCapture.clear
      open_bar(drawn)
      assert_includes SpeakCapture.lines, t(:rmg_ck_target, :name => t(word)), "for #{drawn}"
    end
  end

  test "the cocktail is named in the player's language, and one the mod has no word for as the game names it" do
    PokeAccess::Config.language = :en
    open_bar("morado")
    assert_includes SpeakCapture.lines, target("morado")
    assert_equal "turquesa", PokeAccess::ReaMouse.cocktail_name("turquesa")
  end

  test "right walks the four bottles in the game's order and wraps back to the first" do
    bar = opened_bar
    4.times { bar.frame(Input::RIGHT) }
    assert_equal [1, 2, 3, 0].map { |i| [t(BOTTLES[i]), true] }, SpeakCapture.log
  end

  test "left from the first bottle wraps to the last" do
    opened_bar.frame(Input::LEFT)
    assert_equal [[t(:rmg_blanco), true]], SpeakCapture.log
  end

  test "the accept key pours the focused bottle into the game's glass and asks for the second" do
    bar = opened_bar
    bar.frame(Input::RIGHT)
    SpeakCapture.clear
    bar.frame(Input::C)
    assert_equal [["azul"], "Graphics/Pictures/Minijuegos mansion/cock teles/azul"],
                 [bar.scene.instance_variable_get(:@player), sprite(bar, "copa").name], "the game's glass, painted"
    assert_equal [[t(:rmg_ck_poured, :name => t(:rmg_azul)), true]], SpeakCapture.log
  end

  test "the second bottle resolves the round through the game's mix, a right one said as a hit" do
    bar = opened_bar
    pour(bar, Input::RIGHT)
    SpeakCapture.clear
    pour(bar, Input::LEFT)
    assert_equal [[t(:rmg_rojo), true], [t(:rmg_ck_hit, :v => 1, :n => 1, :tot => 9), true]], SpeakCapture.log
  end

  test "a wrong mix is said as a miss with the rounds played" do
    bar = opened_bar
    pour(bar)
    SpeakCapture.clear
    pour(bar)
    assert_equal [[t(:rmg_ck_miss, :v => 0, :n => 1, :tot => 9), true]], SpeakCapture.log
  end

  test "the next round's cocktail is said after the verdict, queued behind it" do
    bar = opened_bar
    2.times { pour(bar) }
    SpeakCapture.clear
    bar.frame
    assert_equal [[target("verde"), false]], SpeakCapture.log
  end

  test "the info key says the cocktail to make from the bar's opening until its second bottle, and then the next" do
    bar = opened_bar
    assert_equal target("morado"), info_key
    pour(bar)
    assert_equal target("morado"), info_key, "with one bottle in the glass"
    pour(bar)
    refute_equal target("morado"), info_key, "once the mix is done"
    bar.frame
    assert_equal target("verde"), info_key
  end

  test "the accept key never reaches the cocktail game's own input, which would count three wins" do
    bar = opened_bar
    bar.frame(Input::C)
    assert_equal [0, 0], score(bar)
  end

  # Whoever mixes what the last line asked for wins; a round played at random is told as the game counts it.
  test "whole bars at random: the cocktail said and parked is the one the bubble shows, and each verdict the game's count" do
    100.times do
      bar = whole(Cockteles)
      9.times do |round|
        bar.frame
        shown = target(bar.scene.instance_variable_get(:@seleccion))
        assert_equal [true, true], [sprite(bar, "bocadillo").visible, sprite(bar, "copamuestra").visible]
        assert_equal [1, shown], [SpeakCapture.lines.count { |l| l == shown }, info_key], "round #{round + 1}"
        right = rand(2) == 0
        before = score(bar)
        mix(bar, COCKTAILS.keys.find { |drawn| target(drawn) == info_key }, right)
        won = score(bar)
        assert_equal right ? 1 : 0, won[0] - before[0], "a mix made from what was heard"
        verdict = t(right ? :rmg_ck_hit : :rmg_ck_miss, :v => won[0], :n => round + 1, :tot => 9)
        assert_equal 1, SpeakCapture.lines.count(verdict), "round #{round + 1}"
        SpeakCapture.clear
      end
      assert_equal [true, nil], [bar.over?, PokeAccess::Minigames.board]
    end
  end

  test "the board opens with its keys and the cell the cursor starts on, and then the rival's first move" do
    play(Tresenraya, 0).frame
    assert_equal [[played_with(:rmg_ttt_keys), false], [ttt_cell(2, 2, :rmg_ttt_free), false],
                  [t(:rmg_ttt_enemy_move, :row => 2, :col => 2), false]], SpeakCapture.log
  end

  test "the tic-tac-toe cursor starts on the centre and each arrow says the cell it lands on and whose it is" do
    board = opened_board
    board.scene.instance_variable_get(:@playpos)[3][2] = true
    board.scene.instance_variable_get(:@enempos)[2][1] = true
    [Input::DOWN, Input::LEFT, Input::UP].each { |k| board.frame(k) }
    assert_equal [[ttt_cell(3, 2, :rmg_ttt_yours), true], [ttt_cell(3, 1, :rmg_ttt_free), true],
                  [ttt_cell(2, 1, :rmg_ttt_enemy), true]], SpeakCapture.log
  end

  test "the tic-tac-toe cursor stops at each edge of the board without a word" do
    { Input::UP => [1, 2], Input::DOWN => [3, 2], Input::LEFT => [2, 1], Input::RIGHT => [2, 3] }.each do |key, (r, c)|
      board = opened_board
      2.times { board.frame(key) }
      assert_equal [ttt_cell(r, c, :rmg_ttt_free)], SpeakCapture.lines, "pressing #{key} twice"
    end
  end

  test "the accept key puts a cross on the focused cell through the game's board, and the rival's answer follows" do
    board = opened_board
    board.frame(Input::C)
    assert_equal [[t(:rmg_ttt_placed, :row => 2, :col => 2), true],
                  [t(:rmg_ttt_enemy_move, :row => 1, :col => 1), false]], SpeakCapture.log
    assert_equal [[[2, 2]], [[1, 1]], 0], [held(board, :@playpos), held(board, :@enempos),
                                           board.scene.instance_variable_get(:@turno)], "the game's board and turn"
    assert_equal "Graphics/Pictures/Tresenraya/cruz", sprite(board, "hueco2_2").name, "painted as the game paints it"
  end

  test "the accept key on a taken cell places nothing" do
    [:@playpos, :@enempos].each do |side|
      board = opened_board
      board.scene.instance_variable_get(side)[2][2] = true
      board.frame(Input::C)
      assert_equal [], SpeakCapture.lines, "a cell held in #{side}"
    end
  end

  test "back closes the tic-tac-toe, its result unsaid as the game leaves it" do
    board = opened_board
    board.frame(Input::B)
    assert_equal [true, []], [board.over?, SpeakCapture.lines]
  end

  # The board as told is kept apart and held against the game's after every frame.
  test "whole tic-tac-toe games at random: every move said is one the game made, and its ending comes last" do
    endings = {}
    200.times do
      board = whole(Tresenraya)
      told = { :rmg_ttt_placed => [], :rmg_ttt_enemy_move => [] }
      scene = board.scene
      board.frame
      until board.over?
        hear_moves(told)
        assert_equal [held(board, :@playpos), held(board, :@enempos)], told.values.map { |cells| cells.sort }
        SpeakCapture.clear
        place(board, (Tresenraya::CELLS - told.values.flatten(1)).sample)
      end
      ending = Tresenraya::ENDINGS[scene.instance_variable_get(:@resultado)]
      assert_equal [ending, false], SpeakCapture.log.last
      hear_moves(told)
      assert_equal [held(board, :@playpos), held(board, :@enempos)], told.values.map { |cells| cells.sort }, "as it ended"
      endings[ending] = true
    end
    assert_equal 3, endings.length, "won, lost and drawn"
  end

  test "the minior cursor starts on the bottom-left and each arrow says the colour, its group's size and the cell" do
    board = opened_miniors
    [Input::UP, Input::RIGHT, Input::DOWN].each { |k| board.frame(k) }
    assert_equal [[mg_cell(:rmg_amarillo, 1, 9, 1), true], [mg_cell(:rmg_verde, 86, 9, 2), true],
                  [mg_cell(:rmg_rojo, 3, 10, 2), true]], SpeakCapture.log
  end

  test "the minior cursor stops at each edge of the board without a word" do
    { [Input::LEFT] => 0, [Input::DOWN] => 0, [Input::UP] * 10 => 9, [Input::RIGHT] * 9 => 8 }.each do |keys, said|
      board = opened_miniors
      keys.each { |k| board.frame(k) }
      assert_equal said, SpeakCapture.lines.length, "pressing #{keys.inspect}"
    end
  end

  test "each minior colour is named with the mod's word, and one it has no word for as the game names it" do
    words = [:rmg_rojo, :rmg_amarillo, :rmg_verde, :rmg_azul, :rmg_lila].map { |key| t(key) }
    board = opened_miniors(%w[vvvvvvvvv zvzvzvzvz] + %w[vzvzvzvzv zvzvzvzvz] * 3 + %w[vzvzvzvzv zravzlavz], 2)
    matrix(board)[9][6] = Minior.new("miniornegro", nil)
    6.times { board.frame(Input::RIGHT) }
    said = (words + ["miniornegro"]).each_with_index.map do |word, i|
      t(:rmg_mg_cell, :color => word, :n => 1, :row => 10, :col => i + 2)
    end
    assert_equal said, SpeakCapture.lines
  end

  test "an empty cell of the minior board is said as empty" do
    board = opened_miniors
    10.times { |i| matrix(board)[i][8] = nil }
    8.times { board.frame(Input::RIGHT) }
    assert_equal [t(:rmg_mg_empty, :row => 10, :col => 9), true], SpeakCapture.log.last
  end

  test "a burst's score is said once, when the game has taken its miniors and the rest have fallen, with the cell left" do
    board = opened_miniors(["vvvvvvvvv"] * 8 + ["rrrvvvvvv", "avvvvvvvv"])
    board.frame(Input::UP)
    SpeakCapture.clear
    silent = 0
    board.frame(Input::C)
    until SpeakCapture.lines.any?
      silent += 1
      board.frame
    end
    assert_equal 4, silent, "a frame for each minior the game takes, and one more to see the board stand still"
    8.times { board.frame }
    assert_equal [[burst_line(board, mg_cell(:rmg_verde, 86, 9, 1)), false]], SpeakCapture.log
    assert_equal [1200, 87], counts(board)
  end

  test "every later burst's score is said too, with what fell under the cursor" do
    board = opened_miniors(PAIRS, 2)
    settle(board, Input::C)
    SpeakCapture.clear
    3.times { board.frame(Input::RIGHT) }
    settle(board, Input::C)
    assert_equal [burst_line(board, cell_text(board, 9, 3)), false], SpeakCapture.log.last
    assert_equal 86, counts(board)[1]
  end

  test "a burst made before the last one settled is said once with it" do
    board = opened_miniors(PAIRS, 2)
    3.times { board.frame(Input::RIGHT) }
    board.frame(Input::C)
    board.scene.instance_variable_set(:@access_mg_c, 0)
    SpeakCapture.clear
    settle(board, Input::C)
    assert_equal [burst_line(board, cell_text(board, 9, 0))], SpeakCapture.lines
    assert_equal 86, counts(board)[1]
  end

  test "the accept key on a lone minior or an empty cell says it has no group and bursts nothing" do
    { "a lone minior" => lambda { |board| board.frame(Input::UP) },
      "an empty cell" => lambda { |board| (1..9).each { |i| matrix(board)[i][0] = nil } } }.each do |what, reach|
      board = opened_miniors
      reach.call(board)
      SpeakCapture.clear
      board.frame(Input::C)
      assert_equal [[t(:rmg_mg_no_group), true]], SpeakCapture.log, what
      assert_equal 0, counts(board)[0], "nothing taken away on #{what}"
    end
  end

  test "back closes the minior board for its menu and A starts it again, the game's own keys" do
    { Input::B => Menuminior, Input::A => Miniorgame }.each do |key, after|
      board = opened_miniors
      left = board.scene
      board.frame(key)
      refute_same left, board.scene
      assert_instance_of after, board.scene, "for key #{key}"
    end
  end

  test "a round says its goal and both counters as the game paints them, its reward and the focused cell, once" do
    board = open_miniors
    3.times { board.frame }
    assert_equal [[goal(0, 21), false], [mg_cell(:rmg_rojo, 3, 10, 1), false]], SpeakCapture.log
  end

  test "the first round after the menu says the board's keys too, and the rounds after it do not" do
    menu = play(Menuminior)
    menu.frame(Input::C)
    SpeakCapture.clear
    menu.frame
    assert_equal played_with(:rmg_mg_keys), SpeakCapture.lines[1]
    menu.frame(Input::A)
    SpeakCapture.clear
    menu.frame
    assert_equal 2, SpeakCapture.lines.length
    refute_includes SpeakCapture.lines, played_with(:rmg_mg_keys)
  end

  test "each difficulty's round says the goal the game paints for it and the reward it gives" do
    [[0, 0, 21], [0, 1, 22], [1, 0, 23], [2, 1, 26]].each do |level, drawn, item|
      SpeakCapture.clear
      open_miniors(BOARD, level, drawn).frame
      assert_equal goal(level, item), SpeakCapture.lines.first, "level #{level}"
    end
  end

  test "the info key says a round's goal, its counters as they stand and its reward, over the menu's no more" do
    board = opened_miniors
    assert_equal board_line(board, 0, 21), info_key
    settle(board, Input::C)
    assert_equal [board_line(board, 0, 21), [2800, 87]], [info_key, counts(board)], "after a burst"
    board.frame(Input::B)
    assert_equal "", info_key.to_s, "with the board closed"
  end

  # A game over comes within the frame of the last burst, before its board could be seen to settle.
  test "the burst that leaves no group is said with what is left before the game's own ending, and parked" do
    { %w[r] * 2 => "¡Genial!", %w[r] * 2 + %w[a v] * 3 => "¡No hay más combinaciones!" }.each do |row, ending|
      board = open_miniors
      board.frame
      lay(board, row)
      round = board.scene
      SpeakCapture.clear
      board.frame(Input::C)
      board.frame while board.scene.equal?(round)
      left = row.length - 2
      assert_equal [[t(:rmg_mg_score, :pts => 1200, :left => left), false], [ending, false]], SpeakCapture.log
      assert_includes info_key, t(:rmg_mg_score, :pts => 1200, :left => left)
    end
  end

  # The board and its counters as the round leaves them are held against what is said; a line said while miniors still
  # fall would not match the board of the next frame.
  test "whole Minior games at random: each burst is said once, as the game leaves the board, the last one too" do
    3.times do |level|
      34.times { play_miniors(level) }
    end
  end

  test "the focused difficulty and the menu's keys are said on the opening frame and not again while it stands" do
    menu = play(Menuminior)
    2.times { menu.frame }
    assert_equal [[t(:rmg_mm_easy), true], [t(:rmg_mm_keys), false]], SpeakCapture.log
  end

  test "with the key hints off the menu's keys are not said" do
    PokeAccess::Config.verbosity = :brief
    play(Menuminior).frame
    assert_equal [t(:rmg_mm_easy)], SpeakCapture.lines
  end

  test "the focused difficulty is said again as the help goes, by back or by the accept key" do
    [Input::B, Input::C].each do |key|
      menu = play(Menuminior)
      [Input::DOWN, Input::A].each { |k| menu.frame(k) }
      SpeakCapture.clear
      menu.frame(key)
      menu.frame
      assert_equal [[t(:rmg_mm_normal), true]], SpeakCapture.log, "with key #{key}"
    end
  end

  test "up and down say each difficulty the game moves to, wrapping as it does" do
    menu = opened_menu
    [Input::DOWN, Input::DOWN, Input::DOWN, Input::UP].each { |k| menu.frame(k) }
    assert_equal [t(:rmg_mm_normal), t(:rmg_mm_hard), t(:rmg_mm_easy), t(:rmg_mm_hard)], SpeakCapture.lines
  end

  test "the help the game paints over the menu is said once, as painted, and again when it opens again" do
    menu = opened_menu
    menu.frame(Input::A)
    menu.frame
    assert_equal [[menu.scene.class::HELP, true]], SpeakCapture.log
    menu.frame(Input::B)
    SpeakCapture.clear
    menu.frame(Input::A)
    assert_equal [menu.scene.class::HELP], SpeakCapture.lines
  end

  test "the balance opens with its keys, both sums and the Unown the cursor starts on, queued" do
    open_balance
    assert_equal [[played_with(:rmg_un_keys), false], [t(:rmg_un_totals, :right => 10, :left => 5512), false],
                  [un_piece("M", 1000, :rmg_un_left), false]], SpeakCapture.log
  end

  test "walking the Unown names each one's letter, value and side, wrapping past either end" do
    { [Input::RIGHT] => un_piece("M", 1000, :rmg_un_left), [Input::RIGHT] * 3 => un_piece("D", 500, :rmg_un_left),
      [Input::DOWN] * 7 => un_piece("C", 100, :rmg_un_left), [Input::DOWN] * 11 => un_piece("L", 50, :rmg_un_left),
      [Input::LEFT] => un_piece("I", 1, :rmg_un_left), [Input::UP] * 4 => un_piece("V", 5, :rmg_un_left),
      [Input::UP] * 5 => un_piece("X", 10, :rmg_un_right) }.each do |keys, line|
      balance = open_balance
      keys.each { |k| balance.frame(k) }
      assert_equal [line, true], SpeakCapture.log.last, "after #{keys.inspect}"
    end
  end

  test "the accept key carries the focused Unown across the split and says both totals" do
    balance = opened_balance
    balance.frame(Input::C)
    assert_equal [[t(:rmg_un_moved, :letter => "M", :right => 1010, :left => 4512), true]], SpeakCapture.log
    assert_equal [345, [1010, 4512]], [sprite(balance, "M0").x, sums(balance)], "120 past the split, the game's totals"
  end

  test "an Unown on the right is carried back to the left" do
    balance = opened_balance
    5.times { balance.frame(Input::LEFT) }
    SpeakCapture.clear
    balance.frame(Input::C)
    assert_equal [[t(:rmg_un_moved, :letter => "X", :right => 0, :left => 5522), true]], SpeakCapture.log
    assert_equal 105, sprite(balance, "X").x, "120 short of the split"
  end

  test "the Unown is let go within the frame, so the game's loop does not drag it after the mouse" do
    balance = opened_balance
    balance.frame(Input::C)
    balance.frame
    assert_equal 345, sprite(balance, "M0").x
  end

  test "A says both sides' Unown totals" do
    opened_balance.frame(Input::A)
    assert_equal [[t(:rmg_un_totals, :right => 10, :left => 5512), true]], SpeakCapture.log
  end

  test "an Unown the game has disposed of is passed over, and with every one gone the keys say nothing" do
    balance = opened_balance
    %w[M1 M2].each { |k| sprite(balance, k).dispose }
    balance.frame(Input::RIGHT)
    assert_equal [[un_piece("D", 500, :rmg_un_left), true]], SpeakCapture.log
    Unowngame::PIECES.each { |k| sprite(balance, k).dispose }
    SpeakCapture.clear
    [Input::RIGHT, Input::C, Input::A].each { |k| balance.frame(k) }
    assert_nothing_spoken
  end

  test "whole balances at random: the sums said are the game's and those of the pieces where they were said to stand" do
    100.times do
      balance = begun(whole(Unowngame))
      next if balance.over?
      12.times do
        rand(4).times { balance.frame(Input::RIGHT) }
        SpeakCapture.clear
        scene = balance.scene
        balance.frame(Input::A)
        break if balance.over?
        assert_equal [un_sums(scene)], SpeakCapture.lines
        balance.frame(Input::C)
        right, left = scene.instance_variable_get(:@puntuacion1), scene.instance_variable_get(:@puntuacion2)
        assert_match(/#{right}\D+#{left}\z/, SpeakCapture.last)
        assert_equal right == left, balance.over?
        break if balance.over?
      end
    end
  end

  test "a round says the bags' layout as they close, queued, and the pearl to find with the bubble that shows it" do
    shells = open_shells
    layout = [t(:rmg_pl_layout, :l => t(:rmg_pl_azul), :c => t(:rmg_pl_amarilla), :r => t(:rmg_pl_roja)), false]
    crossed = [[swap(:rmg_pl_left, :rmg_pl_center), false], [swap(:rmg_pl_center, :rmg_pl_right), false]]
    assert_equal [layout] + crossed, SpeakCapture.log.drop(3), "before the bubble is up"
    SpeakCapture.clear
    2.times { shells.frame }
    assert_equal [[pearl(:rmg_pl_azul), false], [t(:rmg_pl_center), false]], SpeakCapture.log
    assert_equal [true, true], [sprite(shells, "bocadillo").visible, sprite(shells, "bolabocadillo").visible]
  end

  test "with the puzzle assist on the pearl to find goes ahead of the layout, once, and the info key has it since" do
    PokeAccess::Config.puzzle_assist = true
    shells = open_shells
    assert_equal pearl(:rmg_pl_azul), SpeakCapture.lines[3]
    assert_equal pearl(:rmg_pl_azul), info_key, "while they are shuffled"
    2.times { shells.frame }
    assert_equal 1, SpeakCapture.lines.count(pearl(:rmg_pl_azul))
  end

  test "the info key says the pearl to find while the bubble shows it, and not once a bag is opened" do
    shells = open_shells
    refute_equal pearl(:rmg_pl_azul), info_key, "before the bubble is up"
    shells.frame
    assert_equal pearl(:rmg_pl_azul), info_key
    shells.frame(Input::C)
    refute_equal pearl(:rmg_pl_azul), info_key, "with the next round's still to be shown"
    shells.frame
    assert_equal pearl(:rmg_pl_roja), info_key
  end

  test "the pearl and the layout are named in the player's language, an unknown pearl as the game names it" do
    PokeAccess::Config.language = :en
    shells = open_shells
    assert_includes SpeakCapture.lines,
                    t(:rmg_pl_layout, :l => t(:rmg_pl_azul), :c => t(:rmg_pl_amarilla), :r => t(:rmg_pl_roja))
    shells.scene.instance_variable_set(:@saquito, "dorada")
    SpeakCapture.clear
    shells.frame
    assert_equal t(:rmg_pl_target, :color => "dorada"), SpeakCapture.lines.first
  end

  test "a shuffle is said as the two positions that crossed, never as the bags" do
    { 0 => [:rmg_pl_left, :rmg_pl_right], 1 => [:rmg_pl_center, :rmg_pl_right],
      2 => [:rmg_pl_left, :rmg_pl_center] }.each do |crossing, (a, b)|
      SpeakCapture.clear
      play(Perlita, 0, crossing)
      assert_equal [swap(a, b), false], SpeakCapture.log[4], "crossing #{crossing}"
    end
  end

  # The game's Ruby 1.8.7 keeps no order in a hash, so the bags before a shuffle can come in any order.
  test "a shuffle is said lowest position first, whatever order its bags are listed in" do
    shells = open_shells
    { "sacoazul" => 360, "sacoamarillo" => 210, "sacorojo" => 60 }.each { |k, x| sprite(shells, k).x = x }
    SpeakCapture.clear
    PokeAccess::ReaMouse.pl_swap(shells.scene, "sacorojo" => 360, "sacoamarillo" => 210, "sacoazul" => 60)
    assert_equal [[swap(:rmg_pl_left, :rmg_pl_right), false]], SpeakCapture.log
    SpeakCapture.clear
    PokeAccess::ReaMouse.pl_swap(shells.scene, "sacorojo" => 60, "sacoamarillo" => 210, "sacoazul" => 360)
    assert_nothing_spoken "with every bag in place"
  end

  test "the focused position is said as each round's shuffles end and the bags can be opened, queued" do
    shells = opened_shells
    shells.frame(Input::RIGHT)
    shells.frame(Input::C)
    SpeakCapture.clear
    shells.frame
    assert_equal [[pearl(:rmg_pl_roja), false], [t(:rmg_pl_right), false]], SpeakCapture.log
  end

  test "left and right walk the three positions from the centre, said by position, an edge said again" do
    shells = opened_shells
    [Input::LEFT, Input::LEFT, Input::RIGHT, Input::RIGHT, Input::RIGHT].each { |k| shells.frame(k) }
    assert_equal [:rmg_pl_left, :rmg_pl_left, :rmg_pl_center, :rmg_pl_right, :rmg_pl_right].map { |k| [t(k), true] },
                 SpeakCapture.log
  end

  test "the verdict does not cut off the next round's layout and shuffles that abrirsaquito started" do
    shells = opened_shells
    shells.frame(Input::RIGHT)
    SpeakCapture.clear
    shells.frame(Input::C)
    assert_equal [[t(:rmg_ck_hit, :v => 1, :n => 1, :tot => 5), true],
                  [t(:rmg_pl_layout, :l => t(:rmg_pl_amarilla), :c => t(:rmg_pl_roja), :r => t(:rmg_pl_azul)), false],
                  [swap(:rmg_pl_left, :rmg_pl_center), false], [swap(:rmg_pl_center, :rmg_pl_right), false],
                  [swap(:rmg_pl_left, :rmg_pl_center), false]], SpeakCapture.log
  end

  # The player holds what they heard and nothing else: the layout, then each crossing, then the pearl.
  test "whole shell games at random: who follows what is said opens the right bag every time, five wins of five" do
    places = [:rmg_pl_left, :rmg_pl_center, :rmg_pl_right].map { |k| t(k) }
    [false, true].each do |assist|
      PokeAccess::Config.puzzle_assist = assist
      50.times do
        shells = whole(Perlita)
        5.times do |round|
          before = SpeakCapture.lines.dup
          SpeakCapture.clear
          shells.frame
          asked = assist ? before : SpeakCapture.lines
          row = follow_shells(before, places)
          color = [:rmg_pl_azul, :rmg_pl_amarilla, :rmg_pl_roja].find { |k| asked.include?(pearl(k)) }
          assert_equal pearl(color), info_key
          assert_equal places[shells.scene.instance_variable_get(:@access_pl_idx) || 1], SpeakCapture.lines.last
          shells.frame(Input::LEFT)
          shells.frame(Input::LEFT)
          row.index(t(color)).times { shells.frame(Input::RIGHT) }
          SpeakCapture.clear
          shells.frame(Input::C)
          assert_equal t(:rmg_ck_hit, :v => round + 1, :n => round + 1, :tot => 5), SpeakCapture.lines.first
        end
        said = [t(:rmg_ck_hit, :v => 5, :n => 5, :tot => 5), t(:rmg_victory)]
        assert_equal [said, said, true], [ReaStage.heard["resultadomansion"].last(2), SpeakCapture.lines, shells.over?]
      end
    end
  end

  test "a shell game lost says each miss and its defeat before the outro that shows it, two wins short of three" do
    shells = play(Perlita)
    5.times do |round|
      shells.frame
      right = Perlita::BAGS[shells.scene.instance_variable_get(:@saquito)]
      order = Perlita::BAGS.values.sort_by { |k| sprite(shells, k).x }
      2.times { shells.frame(Input::LEFT) }
      order.index { |bag| (bag == right) == (round < 2) }.times { shells.frame(Input::RIGHT) }
      SpeakCapture.clear
      shells.frame(Input::C)
    end
    said = [t(:rmg_ck_miss, :v => 2, :n => 5, :tot => 5), t(:rmg_defeat)]
    assert_equal [said, said], [ReaStage.heard["resultadomansion"].last(2), SpeakCapture.lines]
  end

  test "the Gastly photos' outro says its result, five good shots winning" do
    { 5 => :rmg_victory, 4 => :rmg_defeat }.each do |hits, result|
      $game_variables[96] = hits
      SpeakCapture.clear
      outrogastly
      assert_equal [[t(result), false]], SpeakCapture.log, "with #{hits}"
    end
  end

  test "the accept key never reaches the shell game's own input, which would count three wins" do
    shells = opened_shells
    shells.frame(Input::C)
    assert_equal [0, 1], score(shells)
  end

  test "a game method that raises inside a frame leaves the minigame running and the reader silent" do
    { "the cocktail mix" => [:opened_bar, :colorescopa], "the tic-tac-toe check" => [:opened_board, :comprobar],
      "the minior burst" => [:opened_miniors, :buscarvecinos], "the Unown count" => [:opened_balance, :puntuacion],
      "the shell count" => [:opened_shells, :abrirsaquito] }.each do |what, (opening, meth)|
      game = send(opening)
      game.scene.define_singleton_method(meth) { |*_args| raise "broken" }
      SpeakCapture.clear
      game.frame(Input::C)
      assert_equal [[], false], [SpeakCapture.lines, game.over?], what
    end
  end

  private

  # The text of an i18n key in the language the test runs in.
  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  # A minigame opened, as an event opens it, with these draws to come first; it stands at the first frame of its loop.
  def play(game, *draws)
    ReaStage::Play.new(draws) { game.new }
  end

  # A game to be played whole by chance, with nothing said yet: the message that ends one is not taken for the one that
  # ended the game before.
  def whole(game, &start)
    SpeakCapture.clear
    PokeAccess.instance_variable_set(:@last_say, nil)
    ReaStage::Play.new([], true, &(start || lambda { game.new }))
  end

  # What the info key says now.
  def info_key
    PokeAccess::Info.info_text
  end

  def sprite(game, key)
    game.scene.instance_variable_get(:@sprites)[key]
  end

  # The rounds won and lost of a mansion game.
  def score(game)
    [:@victorias, :@derrotas].map { |ivar| game.scene.instance_variable_get(ivar) }
  end

  # The line that says a minigame's keys.
  def played_with(keys)
    "#{t(:rmg_keyboard)}. #{t(keys)}"
  end

  # A bar whose first rounds draw these cocktails.
  def open_bar(*cocktails)
    play(Cockteles, *cocktails.map { |name| COCKTAILS.keys.index(name) })
  end

  # A bar on its first round (purple to make, green next), its opening frame played and the speech cleared.
  def opened_bar
    begun(open_bar("morado", "verde"))
  end

  # A game with its first frame played and the speech cleared.
  def begun(game)
    game.frame
    SpeakCapture.clear
    game
  end

  # The line that asks for a cocktail.
  def target(cocktail)
    t(:rmg_ck_target, :name => t(COCKTAILS[cocktail]))
  end

  # Pours the bottle reached by walking with keys.
  def pour(bar, *walk)
    walk.each { |k| bar.frame(k) }
    bar.frame(Input::C)
  end

  # Pours the two bottles that make a cocktail, or two that make another.
  def mix(bar, cocktail, right)
    pair = right ? RECIPES[cocktail] : RECIPES.reject { |name, _two| name == cocktail }.values.sample
    pair.each do |bottle|
      (bottle - bar.scene.instance_variable_get(:@access_ck_idx).to_i).modulo(4).times { bar.frame(Input::RIGHT) }
      bar.frame(Input::C)
    end
  end

  # A tic-tac-toe the player starts, its first frame played and the speech cleared.
  def opened_board
    begun(play(Tresenraya, 9))
  end

  # The cells a side holds on the game's board, by @playpos or @enempos.
  def held(board, side)
    grid = board.scene.instance_variable_get(side)
    Tresenraya::CELLS.select { |r, c| grid[r][c] }
  end

  # Adds to told, by the line's key, the cells of the moves said since the last clear.
  def hear_moves(told)
    told.each do |key, cells|
      Tresenraya::CELLS.each { |r, c| cells.push([r, c]) if SpeakCapture.lines.include?(t(key, :row => r, :col => c)) }
    end
  end

  # Walks the cursor to a cell and puts a cross on it.
  def place(board, cell)
    ways = [[:@access_ttt_r, Input::UP, Input::DOWN], [:@access_ttt_c, Input::LEFT, Input::RIGHT]]
    ways.zip(cell).each do |(ivar, *keys), to|
      away = to - (board.scene.instance_variable_get(ivar) || 2)
      away.abs.times { board.frame(keys[away < 0 ? 0 : 1]) }
    end
    board.frame(Input::C)
  end

  # A cell of the tic-tac-toe board as the cursor says it.
  def ttt_cell(row, col, state)
    t(:rmg_ttt_cell, :row => row, :col => col, :state => t(state))
  end

  # A Minior round of a difficulty on a board of these rows, with the first or second of its rewards drawn.
  def open_miniors(rows = BOARD, level = 0, reward = 0)
    draws = rows.join.chars.map { |ch| MINIORS.index(ch) }
    ReaStage::Play.new(draws.push(reward)) { Miniorgame.new.diff(level) }
  end

  # The same with its first frame played and the speech cleared.
  def opened_miniors(rows = BOARD, level = 0)
    begun(open_miniors(rows, level))
  end

  def matrix(board)
    board.scene.instance_variable_get(:@miniorsmatrix)
  end

  # The board's score and how many miniors it counts left.
  def counts(board)
    [:@total, :@count].map { |ivar| board.scene.instance_variable_get(ivar) }
  end

  # Empties the board but for the bottom row's first miniors, given by their letters.
  def lay(board, row)
    cells = matrix(board)
    cells.each { |line| line.fill(nil) }
    row.each_with_index { |ch, j| cells[9][j] = Minior.new(Miniorgame::COLORS[MINIORS.index(ch)], nil) }
  end

  # A minior's cell as the cursor says it.
  def mg_cell(color, n, row, col)
    t(:rmg_mg_cell, :color => t(color), :n => n, :row => row, :col => col)
  end

  # The cell of the board as it stands, as the cursor says it.
  def cell_text(board, r, c)
    m = matrix(board)[r][c]
    return t(:rmg_mg_empty, :row => r + 1, :col => c + 1) unless m
    mg_cell(m.color.sub("minior", "rmg_").to_sym, group(board, r, c).length, r + 1, c + 1)
  end

  # The cells of the group a minior belongs to, counted apart from the game.
  def group(board, r, c)
    cells = matrix(board)
    found = [[r, c]]
    found.each do |i, j|
      [[i - 1, j], [i + 1, j], [i, j - 1], [i, j + 1]].each do |a, b|
        next unless a.between?(0, 9) && b.between?(0, 8) && cells[a][b] && cells[a][b].color == cells[r][c].color
        found.push([a, b]) unless found.include?([a, b])
      end
    end
    found
  end

  # What a burst says once the board has settled: the counters and the cell the cursor is on.
  def burst_line(board, cell)
    total, left = counts(board)
    "#{t(:rmg_mg_score, :pts => total, :left => left)}. #{cell}"
  end

  # Plays a frame with these keys and then more, until the board has stood still for a few.
  def settle(board, *keys)
    board.frame(*keys)
    still = 0
    while still < 4
      was = matrix(board).flatten
      board.frame
      still = matrix(board).flatten == was ? still + 1 : 0
    end
  end

  # What a Minior round says as it starts, with the reward drawn.
  def goal(level, item)
    "#{Miniorgame::GOALS[level]} Pts: 0. Restantes: 90. #{reward(item)}"
  end

  # What the info key says of a board: the goal as painted, the counters as they stand, and the reward.
  def board_line(board, level, item)
    total, left = counts(board)
    "#{Miniorgame::GOALS[level]} #{t(:rmg_mg_score, :pts => total, :left => left)}. #{reward(item)}"
  end

  def reward(item)
    t(:quest_reward, :what => PokeAccess::Data.item_name(item))
  end

  # A whole Minior round, a group drawn at random burst each time, held against the game burst by burst.
  def play_miniors(level)
    board = whole(Miniorgame) { Miniorgame.new.diff(level) }
    round = board.scene
    board.frame
    loop do
      cells = (0...10).to_a.product((0...9).to_a).shuffle
      r, c = cells.find { |i, j| matrix(board)[i][j] && group(board, i, j).length > 1 }
      round.instance_variable_set(:@access_mg_r, r)
      round.instance_variable_set(:@access_mg_c, c)
      SpeakCapture.clear
      board.frame(Input::C)
      board.frame while board.scene.equal?(round) && SpeakCapture.lines.empty?
      break unless board.scene.equal?(round)
      assert_equal [burst_line(board, cell_text(board, r, c))], SpeakCapture.lines
      still = matrix(board).flatten
      2.times { board.frame }
      assert_equal [still, 1, still.compact.length], [matrix(board).flatten, SpeakCapture.lines.length, counts(board)[1]],
                   "nothing moves nor is said after it"
    end
    total, left = [:@total, :@count].map { |ivar| round.instance_variable_get(ivar) }
    ending = left <= Miniorgame::MOST[level] ? "¡Genial!" : "¡No hay más combinaciones!"
    assert_equal round.instance_variable_get(:@miniorsmatrix).flatten.compact.length, left
    assert_equal [t(:rmg_mg_score, :pts => total, :left => left), ending], SpeakCapture.lines
  end

  # The difficulty menu with its first frame played and the speech cleared.
  def opened_menu
    begun(play(Menuminior))
  end

  # A balance with every Unown on the left but the X.
  def open_balance
    play(Unowngame, *([100, 50] * (Unowngame::PIECES.length - 1)), 300, 50)
  end

  def opened_balance
    begun(open_balance)
  end

  # Both sums the game keeps, the right one first.
  def sums(balance)
    [:@puntuacion1, :@puntuacion2].map { |ivar| balance.scene.instance_variable_get(ivar) }
  end

  # Both sums as said, counted from where the pieces stand.
  def un_sums(scene)
    totals = [0, 0]
    Unowngame::PIECES.each do |key|
      totals[scene.instance_variable_get(:@sprites)[key].x >= 225 ? 0 : 1] += Unowngame::VALUES[key[0, 1]]
    end
    t(:rmg_un_totals, :right => totals[0], :left => totals[1])
  end

  # An Unown piece as the cursor says it.
  def un_piece(letter, value, side)
    t(:rmg_un_piece, :letter => letter, :value => value, :side => t(side))
  end

  # A shell game past its opening, the bags closed over the first pearl drawn and shuffled twice, the draws of
  # SHELL_DRAWS to come.
  def open_shells
    play(Perlita, *SHELL_DRAWS)
  end

  def opened_shells
    begun(open_shells)
  end

  # The line that asks for a pearl.
  def pearl(color)
    t(:rmg_pl_target, :color => t(color))
  end

  # A shuffle as it is said, by the two positions that crossed.
  def swap(a, b)
    t(:rmg_pl_swap, :a => t(a), :b => t(b))
  end

  # The bags' colours by position after the layout and the shuffles heard in these lines.
  def follow_shells(lines, places)
    colors = [:rmg_pl_azul, :rmg_pl_amarilla, :rmg_pl_roja].map { |k| t(k) }
    row = colors.permutation.find { |l, c, r| lines.include?(t(:rmg_pl_layout, :l => l, :c => c, :r => r)) }
    lines.each do |line|
      a, b = [[0, 1], [0, 2], [1, 2]].find { |i, j| line == t(:rmg_pl_swap, :a => places[i], :b => places[j]) }
      row[a], row[b] = row[b], row[a] if a
    end
    row
  end
end
