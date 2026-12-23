# The move-list cursor method differs by gen-6 fork: the stock FightMenuDisplay has setIndex; both Infinite Fusion
# games inherit index= from a BattleMenuBase parent, with no setIndex, and open the menu with setIndexAndMode. The
# gen-6 battle hooks bind the method the display has; they are evaluated again here over each shape, as this file
# loads.
class FightCursorForkTest < PokeAccessTest
  T = PokeAccess::I18n

  # The stock gen-6 FightMenuDisplay as far as the hooks go: setIndex and index=, and the battler.
  Stock = Class.new do
    def initialize; @index = 0; @battler = nil; end
    def setIndex(v); @index = v; end
    def index=(v); @index = v; end
    def battler=(b); @battler = b; end
  end

  # Infinite Fusion's BattleMenuBase: index=, mode= and setIndexAndMode, which opens the menu without either setter.
  MenuBase = Class.new do
    def initialize; @index = 0; @mode = 0; @battler = nil; end
    def index=(v); @index = v; end
    def mode=(v); @mode = v; end
    def setIndexAndMode(index, mode); @index = index; @mode = mode; end
  end

  # Infinite Fusion's FightMenuDisplay, all from its base but the battler: no setIndex.
  Fork = Class.new(MenuBase) { def battler=(b); @battler = b; end }

  test "reads the stock display's move on setIndex, and leaves its index= alone" do
    with_display(Stock) do |menu|
      menu.battler = fighter
      menu.setIndex(1)
      menu.index = 0
    end
    assert_equal [[growl_line, true]], SpeakCapture.log
  end

  test "reads the Infinite Fusion display's move on the index= its base class gives it" do
    with_display(Fork) do |menu|
      menu.battler = fighter
      menu.index = 1
    end
    assert_equal [[growl_line, true]], SpeakCapture.log
  end

  test "leaves the fork's other menus on the same base class unhooked" do
    with_display(Fork) do |menu|
      sibling = Class.new(MenuBase).new
      sibling.instance_variable_set(:@battler, fighter)
      sibling.index = 1
    end
    assert_nothing_spoken
  end

  test "reads the fork's opening move queued, then says the Mega button ready" do
    with_display(Fork) do |menu|
      menu.battler = fighter
      menu.setIndexAndMode(0, 1)
    end
    assert_equal [[ember_line, false], [T.t(:bt_mega_ready), false]], SpeakCapture.log
  end

  test "reads only the fork's opening move when its button is hidden" do
    with_display(Fork) do |menu|
      menu.battler = fighter
      menu.setIndexAndMode(0, 0)
    end
    assert_equal [[ember_line, false]], SpeakCapture.log
  end

  test "primes the fork's button from the opening, so the first press is said" do
    with_display(Fork) do |menu|
      menu.battler = fighter
      menu.setIndexAndMode(0, 1)
      SpeakCapture.clear
      menu.mode = 2
    end
    assert_equal [[T.t(:bt_mega_on), true]], SpeakCapture.log
  end

  private

  # A battler with Ember (move 1, 15 of 15 pp) and Growl (move 2, 30 of 40 pp).
  def fighter
    move = Struct.new(:name, :id, :pp, :totalpp)
    Struct.new(:moves).new([move.new("Ember", 1, 15, 15), move.new("Growl", 2, 30, 40)])
  end

  # The fight menu's line for Ember: name, category (from the move data) and pp.
  def ember_line
    ["Ember", T.t(:cat_special), T.t(:mv_pp, :pp => 15, :tot => 15)].join(". ")
  end

  # The fight menu's line for Growl: name, category (from the move data) and pp.
  def growl_line
    ["Growl", T.t(:cat_status), T.t(:mv_pp, :pp => 30, :tot => 40)].join(". ")
  end

  # Yields a new display of klass with the gen-6 battle hooks bound to it.
  def with_display(klass)
    with_files("core/battle/gen6/battle_g6.rb", :named => { :FightMenuDisplay => klass }) { yield klass.new }
  end
end
