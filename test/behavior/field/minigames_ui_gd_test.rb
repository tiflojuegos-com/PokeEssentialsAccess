# Mining and the Slot Machine as Essentials' dev branch rewrote them after v22 (core/field/minigames_ui.rb): the same
# lines the readers of the older scenes say, read through UI::MiningGame, UI::SlotMachine and their parts.

# Stand-ins for the rewritten classes, with the signatures of 017_Minigames/006_Minigame_Mining.rb and
# 003_Minigame_SlotMachine.rb on the dev branch. They keep the state the readers take and do what the real methods do
# to it; the animations, sounds and input loops are left out, and main runs the moves a test scripts (play).
module UI
  # The crack bar (UI::MiningGameCounter): the wall damage taken, drawn a frame per HITS_PER_FRAME.
  class MiningGameCounter
    HITS_IN_SEGMENT = 6
    HITS_PER_FRAME = 4
    attr_accessor :value
    def initialize(value); @value = value; end
  end

  # A wall square (UI::MiningGameTile): the rock left on it.
  class MiningGameTile
    attr_accessor :layer
    def initialize(layer); @layer = layer; end
  end

  # The cursor (UI::MiningGameCursor): its square [x, y] and the tool in hand.
  class MiningGameCursor
    attr_reader :position
    attr_accessor :mode

    def initialize(x_pos, y_pos, mode, _theme = nil, _viewport = nil)
      @position = [x_pos, y_pos]
      @mode = mode
    end

    def set_position(new_x, new_y)
      return if @position == [new_x, new_y]
      @position = [new_x, new_y]
    end

    def set_tool(tool); @mode = tool; end
  end

  # The wall's visuals (UI::MiningGameVisuals): 13 x 10 squares under three layers of rock, the cursor in the middle
  # with the pick, and the crack bar. A blow digs its pattern around the cursor and adds its damage to the bar; move
  # stands for the arrow keys, which refresh_on_index_changed turns into set_position.
  class MiningGameVisuals
    BOARD_WIDTH = 13
    BOARD_HEIGHT = 10
    attr_reader :tool, :sprites

    def initialize(hits)
      @tool = :pick
      @sprites = { :hit_bar => MiningGameCounter.new(hits) }
      @sprites[:cursor] = MiningGameCursor.new((BOARD_WIDTH - 1) / 2, (BOARD_HEIGHT - 1) / 2, @tool)
      (BOARD_WIDTH * BOARD_HEIGHT).times { |i| @sprites[:"tile#{i}"] = MiningGameTile.new(3) }
    end

    def position; @sprites[:cursor].position.clone; end
    def hit_count; @sprites[:hit_bar].value; end
    def position_in_board?(x, y); x >= 0 && x < BOARD_WIDTH && y >= 0 && y < BOARD_HEIGHT; end
    def tile_depth(x, y); @sprites[:"tile#{(y * BOARD_WIDTH) + x}"].layer; end

    def set_tile_depth(x, y, depth)
      tile = @sprites[:"tile#{(y * BOARD_WIDTH) + x}"]
      tile.layer = [depth, 0].max if tile
    end

    def hit(wall_damage, damage_pattern, _hit_type = :normal)
      size = Math.sqrt(damage_pattern.length).floor
      middle_pos = position
      size.times do |j|
        tile_y = middle_pos[1] - (size / 2) + j
        size.times do |i|
          tile_x = middle_pos[0] - (size / 2) + i
          next if !position_in_board?(tile_x, tile_y)
          set_tile_depth(tile_x, tile_y, tile_depth(tile_x, tile_y) - damage_pattern[(j * size) + i])
        end
      end
      @sprites[:hit_bar].value += wall_damage
    end

    def swap_tool(offset = 1)
      tools = UI::MiningGame::DAMAGE_PATTERNS.keys
      @tool = tools[(tools.index(@tool) + offset) % tools.length]
      @sprites[:cursor].set_tool(@tool)
    end

    def move(dx, dy); @sprites[:cursor].set_position(position[0] + dx, position[1] + dy); end
  end

  # The mining game (UI::MiningGame): the items buried ([row, x, y, dug out], rows [item, file, gx, gy, width, height,
  # pattern]) and the iron ([row, x, y], rows [file, gx, gy, width, height, pattern]). hit leaves out the game's iron
  # rule (a blow on iron digs only its centre).
  class MiningGame
    DAMAGE_PATTERNS = { :pick => [0, 1, 0, 1, 2, 1, 0, 1, 0], :hammer => [1, 2, 1, 2, 2, 2, 1, 2, 1] }
    HIT_DAMAGE = { :pick => 4, :hammer => 8 }
    BOARD_HEALTH = 196
    SPHERE_NAMES = { :SMALLREDSPHERE => ["Red Sphere", "FF8C8C,AD6384"] }
    attr_reader :visuals
    attr_writer :play

    def initialize(items = [], irons = [], hits = 0)
      @visuals = UI::MiningGameVisuals.new(hits)
      @items = items
      @irons = irons
    end

    def main; @play.call(self) if @play; end
    def hit_count; @visuals.hit_count; end
    def tool; @visuals.tool; end

    def thing_at_position(x, y)
      ret = nil
      [@items, @irons].each_with_index do |group, i|
        group.each do |item|
          next if item[1] + item[0][4 - i] <= x
          next if item[2] + item[0][5 - i] <= y
          next if x < item[1]
          next if y < item[2]
          existing_pattern = item[0][6 - i]
          existing_pattern.length.times do |j|
            next if existing_pattern[j] == 0
            this_x = item[1] + (j % item[0][4 - i])
            this_y = item[2] + (j / item[0][4 - i])
            next if this_x != x || this_y != y
            ret = [(i == 0) ? :item : :iron, item]
            break
          end
          break if ret
        end
        break if ret
      end
      ret || [:none]
    end

    def fully_revealed_items
      @items.reject { |item| item[3] }.select do |item|
        (0...item[0][6].length).all? do |j|
          item[0][6][j] == 0 || @visuals.tile_depth(item[1] + (j % item[0][4]), item[2] + (j / item[0][4])) == 0
        end
      end
    end

    def hit
      @visuals.hit(HIT_DAMAGE[tool] || 4, DAMAGE_PATTERNS[tool] || DAMAGE_PATTERNS[:pick])
      fully_revealed_items.each { |item| item[3] = true }
    end

    def sphere_name(item, colored = true)
      ret = SPHERE_NAMES[item]
      return "<c3=#{ret[1]}>#{ret[0]}</c3>" if ret && colored
      ret ? ret[0] : "Strange Sphere"
    end
  end

  # A reel (UI::SlotMachineReel): the icons it shows, top to bottom; land stands for the slipping that ends in
  # stop_spinning.
  class SlotMachineReel
    ICON_POSITION = { :cherries => 0, :low1 => 1, :low2 => 2, :high1 => 3, :high2 => 4, :red7 => 5, :blue7 => 6,
                      :replay => 7 }

    def initialize(icons); @icons = icons; @state = :stopped; end
    def start_spinning; @state = :spinning; end
    def stop_spinning; @state = :stopped; end
    def spinning?; @state != :stopped; end
    def shown_icons; @icons; end
    def land(icons); @icons = icons; stop_spinning; end
  end

  # A counter of the slot machine (UI::SlotMachineScore): the credit or the payout.
  class SlotMachineScore
    attr_accessor :value
    def initialize(value); @value = value; end
  end

  # The slot machine's visuals (UI::SlotMachineVisuals): the coins in, the counters and the three reels; insert_coin
  # is what the Down key does (update_interaction), win and payout move the prize into the credit.
  class SlotMachineVisuals
    MAX_WAGER = 3
    attr_reader :wager, :sprites

    def initialize(credit)
      @wager = 0
      @sprites = { :credit_number => UI::SlotMachineScore.new(credit), :payout_number => UI::SlotMachineScore.new(0) }
      3.times { |i| @sprites[:"reel_#{i}"] = UI::SlotMachineReel.new([:cherries, :low1, :low2]) }
    end

    def reels; (0...3).map { |i| @sprites[:"reel_#{i}"].shown_icons }; end
    def refresh_at_start_of_round; @wager = 0; end
    def replay; @wager = MAX_WAGER; end
    def start_spinning; 3.times { |i| @sprites[:"reel_#{i}"].start_spinning }; end
    def land(icons); icons.each_with_index { |col, i| @sprites[:"reel_#{i}"].land(col) }; end
    def win(_won_rows, payout, _bonus = 0); @sprites[:payout_number].value = payout; end

    def insert_coin
      return if @wager >= MAX_WAGER
      @wager += 1
      @sprites[:credit_number].value -= 1
    end

    def payout
      @sprites[:credit_number].value += @sprites[:payout_number].value
      @sprites[:payout_number].value = 0
    end
  end

  # The slot machine (UI::SlotMachine): start_spinning lands the reels on the outcome a test sets, then scores them
  # with the game's own change_score, score_row and each_row.
  class SlotMachine
    attr_reader :visuals
    attr_writer :play, :outcome, :replay

    def initialize(credit)
      @visuals = UI::SlotMachineVisuals.new(credit)
      @replay = false
    end

    def main; @play.call(self) if @play; end
    def credit; @visuals.sprites[:credit_number].value; end
    def wager; @visuals.wager; end
    def reels; @visuals.reels; end

    def start_spinning
      @visuals.start_spinning
      @visuals.land(@outcome)
      change_score
    end

    def change_score
      @replay = false
      @bonus = 0
      payout = 0
      won_rows = []
      each_row do |row, icons|
        score_for_row = score_row(icons)
        next if score_for_row == 0
        won_rows.push(row)
        payout += score_for_row if score_for_row > 0
      end
      return if won_rows.empty?
      @visuals.win(won_rows, payout, @bonus)
      @visuals.payout
    end

    def score_row(icons)
      if icons.uniq.length == 1
        case icons[0]
        when :low1, :low2 then return 8
        when :high1, :high2 then return 15
        when :red7, :blue7
          @bonus = 2 if @bonus < 2
          return 300
        when :replay
          @replay = true
          return -1
        end
      end
      if icons.all? { |icon| [:red7, :blue7].include?(icon) }
        @bonus = 1 if @bonus < 1
        return 90
      end
      return (icons[1] == :cherries) ? 4 : 2 if icons[0] == :cherries
      0
    end

    def each_row(icons = nil)
      icons ||= reels
      yield 0, [icons[0][1], icons[1][1], icons[2][1]] if wager >= 1
      if wager >= 2
        yield 1, [icons[0][0], icons[1][0], icons[2][0]]
        yield 2, [icons[0][2], icons[1][2], icons[2][2]]
      end
      if wager >= 3
        yield 3, [icons[0][0], icons[1][1], icons[2][2]]
        yield 4, [icons[0][2], icons[1][1], icons[2][0]]
      end
    end
  end
end

class MinigamesUiGdTest < PokeAccessTest
  Minigames = PokeAccess::Minigames
  PATH = File.join(Harness::ROOT, "core", "field", "minigames_ui.rb")
  # The blocks of core/field/minigames_ui.rb that bind the rewrite's hooks, each behind its visuals class.
  GATED = /^if PokeAccess::Engine\.has\?\("UI::(\w+)"\)\n.*?^end\n/m
  # Buried rows as the game's tables give them: an item one square wide, one two squares wide, a Sphere, and iron.
  POTION_ROW = [:POTION, "items", 0, 0, 1, 1, [1]].freeze
  WIDE_ROW = [:POTION, "items", 0, 0, 2, 1, [1, 1]].freeze
  SPHERE_ROW = [:SMALLREDSPHERE, "items_spheres", 0, 0, 1, 1, [1]].freeze
  IRON_ROW = ["irons", 0, 0, 1, 1, [1]].freeze
  # The reels' icons for a spin, left to right, each top to bottom: three red sevens on the centre row, and nothing.
  SEVENS = [[:low1, :red7, :low2], [:high1, :red7, :low1], [:low2, :red7, :high1]].freeze
  BLANK = [[:low1, :low2, :high1], [:high2, :high1, :low1], [:low1, :high2, :low2]].freeze

  # Binds, once, the hooks core/field/minigames_ui.rb declares: the mod loaded before the stand-ins existed, so its
  # gates found no visuals class. The source comes through the harness, so a mutant of it is the one bound.
  def self.bind_hooks
    @bound ||= begin
      src = Harness.source(PATH)
      src.scan(GATED) { eval($&, TOPLEVEL_BINDING, PATH, src[0, $~.begin(0)].count("\n") + 1) }
      true
    end
  end
  private_class_method :bind_hooks

  def setup
    super
    self.class.send(:bind_hooks)
    @screen = PokeAccess::Hooks.screen
  end

  def teardown
    PokeAccess::Hooks.note_screen(@screen)
    super
  end

  test "the mine says the cursor's square, the rock left and the tool in hand as its game starts" do
    UI::MiningGame.new.main
    assert_equal [["#{rowcol(5, 7)}, #{t(:mg_rock, :n => 3)}, #{t(:mg_pick)}", true]], SpeakCapture.log
  end

  test "a mining cursor move names the new square, and taking the other tool names it with the blows it has left" do
    screen = UI::MiningGame.new([], [], 48)
    screen.play = lambda do |game|
      SpeakCapture.clear
      game.visuals.move(1, 0)
      2.times { game.visuals.swap_tool }
    end
    screen.main
    rock = t(:mg_rock, :n => 3)
    assert_equal [["#{rowcol(5, 8)}, #{rock}", true],
                  ["#{rowcol(5, 8)}, #{rock}, #{t(:mg_hammer)}, #{t(:mg_wall_left, :n => 19)}", true],
                  ["#{rowcol(5, 8)}, #{rock}, #{t(:mg_pick)}, #{t(:mg_wall_left, :n => 38)}", true]], SpeakCapture.log
  end

  test "a mining cursor outside a game says nothing, and a move to its own square neither" do
    visuals = UI::MiningGameVisuals.new(0)
    visuals.move(1, 0)
    visuals.swap_tool
    screen = UI::MiningGame.new
    screen.play = lambda { |game| SpeakCapture.clear; game.visuals.move(0, 0) }
    screen.main
    assert_nothing_spoken
  end

  test "a blow names the item it unearthed, the iron it brought into sight and the square under it, then the blows left" do
    screen = UI::MiningGame.new([[POTION_ROW.dup, 6, 4, false]], [[IRON_ROW, 7, 4]], 20)
    screen.visuals.set_tile_depth(6, 4, 2)
    screen.visuals.set_tile_depth(7, 4, 1)
    screen.play = lambda { |game| SpeakCapture.clear; game.hit }
    with_items([:POTION]) { screen.main }
    assert_equal [[t(:mg_found, :name => PokeAccess::Data.item_name(:POTION)), false],
                  ["#{t(:mg_iron_at, :where => rowcol(5, 8))}, #{t(:mg_tile_item_won)}", false],
                  [t(:mg_wall_left, :n => 44), false]], SpeakCapture.log
  end

  test "an item already named is not named again, nor what was in sight before" do
    screen = UI::MiningGame.new([[POTION_ROW.dup, 6, 4, false]], [[IRON_ROW, 7, 4]])
    screen.visuals.set_tile_depth(6, 4, 2)
    screen.visuals.set_tile_depth(7, 4, 1)
    screen.play = lambda { |game| game.hit; SpeakCapture.clear; game.hit }
    with_items([:POTION]) { screen.main }
    assert_equal [[t(:mg_tile_item_won), false]], SpeakCapture.log
  end

  test "a Sphere, which is no item, is named as the game pays it out" do
    screen = UI::MiningGame.new([[SPHERE_ROW.dup, 6, 4, false]])
    screen.visuals.set_tile_depth(6, 4, 2)
    screen.play = lambda { |game| SpeakCapture.clear; game.hit }
    with_items([]) { screen.main }
    assert_equal [t(:mg_found, :name => "Red Sphere"), t(:mg_tile_item_won)], SpeakCapture.lines
  end

  test "a dug-through mining square says part of an item, one already dug out, iron or nothing; one off the wall nothing" do
    screen = UI::MiningGame.new([[POTION_ROW, 1, 0, false], [POTION_ROW, 2, 0, true]], [[IRON_ROW, 3, 0]])
    (1..4).each { |x| screen.visuals.set_tile_depth(x, 0, 0) }
    { 1 => :mg_tile_item, 2 => :mg_tile_item_won, 3 => :mg_tile_iron, 4 => :mg_tile_clear }.each do |x, key|
      assert_equal t(key), Minigames.ui_mining_tile(screen, x, 0), "column #{x + 1}"
    end
    assert_nil Minigames.ui_mining_tile(screen, 0, 10), "below the wall"
  end

  test "the info key reads the wall: the cracks in the bar's frames out of those that cave it in, then items, iron and squares dug" do
    screen = UI::MiningGame.new([[WIDE_ROW, 0, 0, false]], [[IRON_ROW, 3, 0]], 24)
    [0, 3, 4].each { |x| screen.visuals.set_tile_depth(x, 0, 0) }
    board = nil
    screen.play = lambda { |_game| board = PokeAccess::Info.info_text }
    screen.main
    want = [t(:mg_mine_cracks, :n => 6, :max => 50), t(:mg_item_at, :where => rowcol(1, 1)),
            t(:mg_iron_at, :where => rowcol(1, 4)), t(:mg_mine_dug, :n => 3)]
    assert_equal want.join(". "), board, "while the game is played"
    assert_nil Minigames.board, "once it ended"
  end

  test "the blows left count the tool's own damage, the one that caves the wall in included, and none once it has" do
    { [192, :hammer] => 1, [188, :hammer] => 2, [196, :pick] => 1, [0, :drill] => 50, [200, :pick] => nil,
      [197, :hammer] => nil }.each do |(hits, tool), left|
      got = Minigames.ui_mining_left(UI::MiningGame.new([], [], hits), tool)
      left ? assert_equal(left, got, "#{hits} damage, #{tool}") : assert_nil(got, "#{hits} damage, #{tool}")
    end
    assert_equal "drill", Minigames.ui_tool_name(:drill), "a tool the game adds"
  end

  test "the mining wall says the blows left at each new block of the crack bar, and nothing within a block" do
    screen = UI::MiningGame.new
    said = [0, 20, 24, 44, 48].map do |hits|
      SpeakCapture.clear
      screen.visuals.sprites[:hit_bar].value = hits
      Minigames.ui_mining_wall(screen)
      SpeakCapture.log.dup
    end
    assert_equal [[], [], [[t(:mg_wall_left, :n => 44), false]], [], [[t(:mg_wall_left, :n => 38), false]]], said
  end

  test "the slot machine says the credit and its keys as its game starts, and the info key gives the prize table" do
    screen = UI::SlotMachine.new(120)
    board = nil
    screen.play = lambda { |_game| board = PokeAccess::Info.info_text }
    screen.main
    keys = t(:mg_slot_keys, :wager => t(:key_arrow_down), :spin => "C", :quit => "X")
    assert_equal [["#{t(:mg_slot_credit, :n => 120)}. #{keys}", false]], SpeakCapture.log
    table = t(:mg_slot_paytable, :a => t(:mg_slot_magnemite), :b => t(:mg_slot_shellder), :c => t(:mg_slot_pikachu),
                                 :d => t(:mg_slot_psyduck))
    assert_equal "#{t(:mg_slot_credit, :n => 120)}. #{table}", board, "while the game is played"
    assert_nil Minigames.board, "once it ended"
  end

  test "each coin says the wager, the credit left and the key that spins, read on the frame's pulse" do
    screen = UI::SlotMachine.new(50)
    screen.play = lambda do |game|
      SpeakCapture.clear
      game.visuals.insert_coin
      PokeAccess::Frame.pulse
    end
    screen.main
    assert_equal [[coin_line(1, 49), true]], SpeakCapture.log
  end

  test "a third coin, or the last of the credit, starts the reels by itself: no key to spin is said" do
    { 3 => 52, 1 => 1 }.each do |coins, credit|
      screen = UI::SlotMachine.new(credit)
      screen.play = lambda do |game|
        SpeakCapture.clear
        coins.times { game.visuals.insert_coin }
        Minigames.ui_slot_poll
      end
      screen.main
      assert_equal ["#{t(:mg_slot_wager, :n => coins)}, #{t(:mg_slot_credit, :n => credit - coins)}"], SpeakCapture.lines,
                   "#{coins} coins in"
    end
  end

  test "a third coin that starts the reels says the wager first, then the spin, as the game spins before any pulse" do
    screen = UI::SlotMachine.new(50)
    screen.outcome = SEVENS
    screen.play = lambda do |game|
      SpeakCapture.clear
      3.times { game.visuals.insert_coin }
      game.start_spinning
      Minigames.ui_slot_poll
    end
    screen.main
    wager = "#{t(:mg_slot_wager, :n => 3)}, #{t(:mg_slot_credit, :n => 47)}"
    assert_equal [wager, Minigames.slot_spin_line], SpeakCapture.lines.first(2)
    assert_equal [true, false], SpeakCapture.log.first(2).map { |e| e[1] }
  end

  test "the same wager on the next frame says nothing, and the next round's first coin is said again" do
    screen = UI::SlotMachine.new(50)
    screen.play = lambda do |game|
      game.visuals.insert_coin
      Minigames.ui_slot_poll
      SpeakCapture.clear
      Minigames.ui_slot_poll
      assert_nothing_spoken "the same wager"
      game.visuals.refresh_at_start_of_round
      Minigames.ui_slot_poll
      assert_nothing_spoken "the round's empty wager"
      game.visuals.insert_coin
      Minigames.ui_slot_poll
    end
    screen.main
    assert_equal [coin_line(1, 48)], SpeakCapture.lines
  end

  test "the free spin's three coins nobody put in are not said" do
    screen = UI::SlotMachine.new(9)
    screen.play = lambda do |game|
      Minigames.ui_slot_poll
      SpeakCapture.clear
      game.replay = true
      game.visuals.replay
      Minigames.ui_slot_poll
    end
    screen.main
    assert_nothing_spoken
  end

  test "a spin says the reels starting with the key that stops them, each reel's centre icon, then a paying row's prize" do
    screen = UI::SlotMachine.new(50)
    screen.outcome = SEVENS
    screen.play = lambda do |game|
      game.visuals.insert_coin
      Minigames.ui_slot_poll
      SpeakCapture.clear
      game.start_spinning
    end
    screen.main
    seven = t(:mg_slot_seven_red)
    row = "#{t(:mg_slot_row_mid, :syms => [seven, seven, seven].join(', '))}, #{t(:mg_slot_pays, :n => 300)}"
    result = [row, t(:mg_slot_won, :n => 300), t(:mg_slot_bonus_big), t(:mg_slot_credit, :n => 349)].join(". ")
    spin = PokeAccess::Verbosity.with_hint(t(:mg_slot_spinning), t(:mg_slot_stop_hint, :key => "C"))
    assert_equal [[spin, false], [seven, false], [seven, false], [seven, false], [result, false]], SpeakCapture.log
  end

  test "three coins read the top and bottom rows and the diagonals too, and a spin that pays nothing says so" do
    screen = UI::SlotMachine.new(50)
    screen.outcome = BLANK
    screen.play = lambda do |game|
      3.times { game.visuals.insert_coin }
      SpeakCapture.clear
      game.start_spinning
    end
    screen.main
    rows = [[:mg_slot_row_top, [1, 4, 1]], [:mg_slot_row_bottom, [3, 1, 2]], [:mg_slot_diag1, [1, 3, 2]],
            [:mg_slot_diag2, [3, 3, 1]]].map do |key, syms|
      t(key, :syms => syms.map { |s| Minigames.slot_symbol(s) }.join(", "))
    end
    want = rows + [t(:mg_slot_lost), t(:mg_slot_credit, :n => 47)]
    assert_equal want.join(". "), SpeakCapture.lines.last
  end

  test "three replay symbols say a free game, not a loss" do
    screen = UI::SlotMachine.new(50)
    screen.outcome = [[:low1, :replay, :low2], [:high1, :replay, :low1], [:low2, :replay, :high1]]
    screen.play = lambda { |game| game.visuals.insert_coin; SpeakCapture.clear; game.start_spinning }
    screen.main
    assert_equal "#{t(:mg_slot_replay_win)}. #{t(:mg_slot_credit, :n => 49)}", SpeakCapture.lines.last
  end

  test "an icon the game's table does not place is said by its name, and leaves the rows unsaid" do
    screen = UI::SlotMachine.new(50)
    screen.outcome = [[:low1, :high3, :low2], [:high1, :red7, :low1], [:low2, :red7, :high1]]
    screen.play = lambda { |game| game.visuals.insert_coin; Minigames.ui_slot_poll; SpeakCapture.clear; game.start_spinning }
    screen.main
    assert_equal "high3", SpeakCapture.lines[1], "the reel"
    assert_equal "#{t(:mg_slot_lost)}. #{t(:mg_slot_credit, :n => 49)}", SpeakCapture.lines.last, "the result"
  end

  test "once the slot machine's game ends its wager is no longer polled" do
    screen = UI::SlotMachine.new(50)
    screen.main
    SpeakCapture.clear
    screen.visuals.insert_coin
    Minigames.ui_slot_poll
    assert_nothing_spoken
  end

  test "nothing binds where the rewrite's visuals classes are absent, as in every game before it" do
    chains = PokeAccess::Hooks.instance_variable_get(:@chains)
    pollers = PokeAccess::Frame.instance_variable_get(:@pollers)
    Harness.source(PATH).scan(GATED).flatten.each do |name|
      had = UI.send(:remove_const, name)
      before = ui_chains(chains)
      count = pollers.length
      begin
        eval(Harness.source(PATH)[/^if PokeAccess::Engine\.has\?\("UI::#{name}"\)\n.*?^end\n/m], TOPLEVEL_BINDING, PATH)
        assert_equal before, ui_chains(chains), "#{name} absent: the hooks"
        assert_equal count, pollers.length, "#{name} absent: the pulse"
      ensure
        UI.const_set(name, had)
      end
    end
  end

  private

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # A wall square's row and column as said.
  def rowcol(row, col)
    t(:mg_rowcol, :row => row, :col => col)
  end

  # A coin's line as said: the wager w, the credit left and the key that spins.
  def coin_line(w, credit)
    PokeAccess::Verbosity.with_hint("#{t(:mg_slot_wager, :n => w)}, #{t(:mg_slot_credit, :n => credit)}",
                                    t(:mg_slot_spin_hint, :key => "C"))
  end

  # How many bodies each hook on a UI:: class holds.
  def ui_chains(chains)
    chains.keys.grep(/\AUI::/).sort.map { |k| [k, chains[k].length] }
  end

  # Runs the block with GameData::Item answering exists? for the ids known alone, then puts back what it answered.
  def with_items(known)
    meta = class << GameData::Item; self; end
    had = GameData::Item.respond_to?(:exists?) ? GameData::Item.method(:exists?).unbind : nil
    meta.send(:define_method, :exists?) { |id| known.include?(id) }
    yield
  ensure
    had ? meta.send(:define_method, :exists?, had) : meta.send(:remove_method, :exists?)
  end
end
