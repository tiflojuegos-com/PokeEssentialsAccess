# The stock gen-6 fight menu's Mega Evolution and Ultra Burst buttons (megaButton=, ultraButton=, set every turn: 0
# hidden, 1 available, 2 pressed): a button coming up is said queued, behind the move; pressing and releasing it is
# said at once. The gen-6 battle hooks are evaluated again over a FightMenuDisplay made here.
class MegaReadyTest < PokeAccessTest
  T = PokeAccess::I18n

  # The stock gen-6 FightMenuDisplay as far as the hooks go: the cursor, the battler and the two buttons.
  Display = Class.new do
    def initialize; @index = 0; @battler = nil; end
    def setIndex(v); @index = v; end
    def battler=(b); @battler = b; end
    def megaButton=(v); @megaButton = v; end
    def ultraButton=(v); @ultraButton = v; end
  end

  test "says the Mega button coming up, queued behind the move the menu opens on" do
    with_fight_menu do |menu|
      menu.battler = Struct.new(:moves).new([Struct.new(:name, :id, :pp, :totalpp).new("Ember", 1, 15, 15)])
      menu.setIndex(0)
      menu.megaButton = 1
    end
    move = ["Ember", T.t(:cat_special), T.t(:mv_pp, :pp => 15, :tot => 15)].join(". ")
    assert_equal [[move, true], [T.t(:bt_mega_ready), false]], SpeakCapture.log
  end

  test "says pressing and releasing the Mega button at once" do
    with_fight_menu do |menu|
      menu.megaButton = 1
      SpeakCapture.clear
      menu.megaButton = 2
      menu.megaButton = 1
    end
    assert_equal [[T.t(:bt_mega_on), true], [T.t(:bt_mega_off), true]], SpeakCapture.log
  end

  test "says the Mega button coming up again each turn" do
    with_fight_menu do |menu|
      [0, 1, 2, 0, 1].each { |v| menu.megaButton = v }
    end
    assert_equal [[T.t(:bt_mega_ready), false], [T.t(:bt_mega_on), true], [T.t(:bt_mega_ready), false]],
                 SpeakCapture.log
  end

  test "says nothing for a button that stays hidden, stays as it was or is set pressed straight away" do
    [[0, 0], [1, 1], [2, 2], [0, 2], [nil, 2], [1, 0], [2, 0], [1, 3]].each do |from, to|
      with_fight_menu do |menu|
        menu.megaButton = from unless from.nil?
        SpeakCapture.clear
        menu.megaButton = to
      end
      assert_nothing_spoken "from #{from.inspect} to #{to}"
    end
  end

  test "says the Ultra Burst button in its own words" do
    with_fight_menu do |menu|
      [0, 1, 2, 1].each { |v| menu.ultraButton = v }
    end
    assert_equal [[T.t(:bt_ultra_ready), false], [T.t(:bt_ultra_on), true], [T.t(:bt_ultra_off), true]],
                 SpeakCapture.log
  end

  test "keeps each button's state apart" do
    with_fight_menu do |menu|
      menu.megaButton = 1
      menu.ultraButton = 1
      menu.megaButton = 2
      menu.ultraButton = 2
    end
    assert_equal [T.t(:bt_mega_ready), T.t(:bt_ultra_ready), T.t(:bt_mega_on), T.t(:bt_ultra_on)], SpeakCapture.lines
  end

  private

  # Yields a new display with the gen-6 battle hooks bound to it.
  def with_fight_menu
    with_files("core/battle/gen6/battle_g6.rb", :named => { :FightMenuDisplay => Display }) { yield Display.new }
  end
end
