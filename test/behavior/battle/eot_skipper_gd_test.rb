# End of Turn Skipper (plugins/eot_skipper.rb): the end of a round shows none of its messages, so the status a box takes
# or drops there is said, and the boxes of the plugin's own notifications as they come up.
class EotSkipperGdTest < PokeAccessTest
  Fighter = Struct.new(:name, :pokemon, :status, :hp) do
    def fainted?; hp <= 0; end
    def statusCount; 0; end
  end

  Fight = Struct.new(:battlers, :single) do
    def singleBattle?; single; end
  end

  def setup
    super
    @muk = Fighter.new("Muk", Object.new, :NONE, 10)
    @foe = Fighter.new("Gligar", Object.new, :BURN, 10)
    @fight = Fight.new([@muk, @foe, nil], false)
  end

  def teardown
    Object.send(:remove_const, :END_OF_TURN) if Object.const_defined?(:END_OF_TURN)
    Object.send(:remove_const, :EOR_NOTIFICATIONS) if Object.const_defined?(:EOR_NOTIFICATIONS)
    super
  end

  test "a status taken and one dropped at the round's end are said, queued, box by box" do
    round(2) do
      @muk.status = :POISON
      @foe.status = :NONE
    end
    assert_equal [[t(:eot_status, :name => "Muk", :status => shown(:POISON)), false],
                  [t(:eot_cured, :name => "Gligar"), false]], SpeakCapture.log
  end

  test "a box that keeps its status, one fainted and one with another Pokemon now say nothing" do
    round(2) { @muk.hp = 0 }
    round(2) do
      @foe.pokemon = Object.new
      @foe.status = :NONE
    end
    assert_nothing_spoken "no status changed on a standing box"
  end

  test "where the messages are shown, or the plugin gathers them in its boxes, nothing is added" do
    change = lambda { @muk.status = @muk.status == :NONE ? :POISON : :NONE }
    round(0, &change)
    round(2, true, &change)
    @fight.single = true
    round(1, &change)
    assert_nothing_spoken "the plugin set not to skip"
    @fight.single = false
    round(1, &change)
    assert_equal 1, SpeakCapture.log.length, "a double battle of a game that skips all but single ones"
  end

  private

  # A round's end with the plugin's settings, which the block changes.
  def round(mode, boxes = false)
    Object.send(:remove_const, :END_OF_TURN) if Object.const_defined?(:END_OF_TURN)
    Object.send(:remove_const, :EOR_NOTIFICATIONS) if Object.const_defined?(:EOR_NOTIFICATIONS)
    Object.const_set(:END_OF_TURN, mode)
    Object.const_set(:EOR_NOTIFICATIONS, boxes)
    assert_equal :over, PokeAccess::EotSkipper.round_end(@fight) { yield; :over }
  end

  def shown(status); PokeAccess::Battle.shown_status(Fighter.new("", nil, status, 1)); end
  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
