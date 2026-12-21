# FL's Roulette in its multiversion release (plugins/fl_roulette_bridge.rb), over a stand-in of its Roulette module
# bound under the game's name: the bet under the cursor with the multiplier drawMultiplier paints, the cells come up
# for the info key, the coins once their box stops counting, and the cell each spin's ball falls on.
module RouletteBridgeStandIn
  COLUMNS = 4
  ROWS = 3

  # The coin holder the plugin's Bridge reads.
  module Bridge
    def self.coins; @coins || 0; end
    def self.coins=(n); @coins = n; end
  end

  # The cursor over the table: indexX 0 is the header column, indexY 0 the header row, -1 not placed yet.
  class Cursor
    attr_accessor :indexX, :indexY, :multiplier
    def initialize; @indexX = -1; @indexY = -1; @multiplier = 0; end
  end

  # Roulette::Scene with the three painters the reader hooks: drawMultiplier paints nothing for a played-out bet,
  # drawCredits the coins shown, one more each step of its count.
  class Scene
    attr_accessor :result
    def initialize
      @cursor = Cursor.new
      @playedBalls = [false] * (COLUMNS * ROWS)
      @displayedCredits = 0
    end
    def played!(i); @playedBalls[i] = true; end
    def bet(x, y, multiplier)
      @cursor.indexX = x
      @cursor.indexY = y
      @cursor.multiplier = multiplier
      drawMultiplier
    end
    def drawMultiplier
      return if @cursor.multiplier == 0
      pbDrawTextPositions(nil, [[@cursor.multiplier.to_s, 250, 180, true, nil, nil]])
    end
    def count_to(n)
      while @displayedCredits != n
        @displayedCredits += (n > @displayedCredits ? 1 : -1)
        drawCredits
      end
    end
    def drawCredits; pbDrawTextPositions(nil, [[@displayedCredits.to_s, 480, 34, true, nil, nil]]); end
    def endSpin; nil; end
    def endScene; nil; end
  end
end

class FlRouletteBridgeGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "plugins", "fl_roulette_bridge.rb")

  # Evaluates the reader once per process with the stand-in under the game's module name, so its hooks bind to the
  # stand-in and stay there; the name is put back after, as the reader finds the module through the scene's class.
  def self.bind_reader
    prior = Object.const_defined?(:Roulette) ? Object.send(:remove_const, :Roulette) : nil
    Object.const_set(:Roulette, RouletteBridgeStandIn)
    eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
  ensure
    Object.send(:remove_const, :Roulette) if Object.const_defined?(:Roulette)
    Object.const_set(:Roulette, prior) if prior
  end
  bind_reader

  test "the bet under the cursor is said by its row and column with the multiplier its box paints, cutting in" do
    RouletteBridgeStandIn::Scene.new.bet(2, 3, 12)
    assert_equal [["#{cell(3, 2)}. #{t(:flr_multiplier, :n => '12')}", true]], SpeakCapture.log
  end

  test "the header column bets on a whole row, the header row on a whole column" do
    { [0, 2] => t(:flr_row, :n => 2), [3, 0] => t(:flr_column, :n => 3) }.each do |(x, y), bet|
      SpeakCapture.clear
      RouletteBridgeStandIn::Scene.new.bet(x, y, 4)
      assert_equal ["#{bet}. #{t(:flr_multiplier, :n => '4')}"], SpeakCapture.lines, "the cursor at (#{x}, #{y})"
    end
  end

  test "a bet with nothing left to come up paints no multiplier, and says so" do
    RouletteBridgeStandIn::Scene.new.bet(3, 2, 0)
    assert_equal ["#{cell(2, 3)}. #{t(:flr_played)}"], SpeakCapture.lines
  end

  test "a repaint after a spin that leaves the bet as it was says nothing; a changed multiplier is said" do
    scene = RouletteBridgeStandIn::Scene.new
    scene.bet(2, 3, 12)
    scene.drawMultiplier
    scene.bet(2, 3, 0)
    assert_equal ["#{cell(3, 2)}. #{t(:flr_multiplier, :n => '12')}", "#{cell(3, 2)}. #{t(:flr_played)}"],
                 SpeakCapture.lines
  end

  test "a cursor not placed yet says no bet" do
    RouletteBridgeStandIn::Scene.new.bet(-1, -1, 12)
    assert_nothing_spoken
  end

  test "the info key holds the bet and the cells come up so far, row by row" do
    scene = RouletteBridgeStandIn::Scene.new
    [6, 1].each { |i| scene.played!(i) }
    scene.bet(2, 3, 12)
    assert_equal "#{cell(3, 2)}. #{t(:flr_multiplier, :n => '12')}. " \
                 "#{t(:flr_hits, :list => "#{cell(1, 2)}, #{cell(2, 3)}")}", PokeAccess::Info.info_text
  end

  test "the coins are said once their box has counted to the player's, once per change, queued" do
    scene = RouletteBridgeStandIn::Scene.new
    RouletteBridgeStandIn::Bridge.coins = 3
    scene.count_to(3)
    scene.drawCredits
    RouletteBridgeStandIn::Bridge.coins = 1
    scene.count_to(1)
    assert_equal [[t(:mg_coins, :n => 3), false], [t(:mg_coins, :n => 1), false]], SpeakCapture.log
  end

  test "a spin ends on the cell its ball falls on, queued before the messages that say whether the bet won" do
    { 6 => cell(2, 3), 0 => cell(1, 1), 11 => cell(3, 4) }.each do |result, landed|
      scene = RouletteBridgeStandIn::Scene.new
      scene.result = result
      SpeakCapture.clear
      scene.endSpin
      assert_equal [[t(:flr_landed, :cell => landed), false]], SpeakCapture.log, "ball #{result}"
    end
  end

  private

  def t(key, args = {}); PokeAccess::I18n.t(key, args); end

  # A cell of the table by its row and column, as the reader names it.
  def cell(row, col); t(:mg_rowcol, :row => row, :col => col); end
end
