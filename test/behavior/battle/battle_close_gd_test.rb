# The v20+ battle closes as its pbStartBattle returns, as the gen-6 one does (battle_close_test.rb): battle_g6's hook
# binds to Battle and SafariBattle too, so what pbBattleAnimation's block runs after the fight reads as out of battle.

# A v20+ battle as far as its end goes: pbStartBattle runs the fight (the block it was made with) and answers its
# decision.
module BattleCloseGdFight
  def initialize(&fight); @fight = fight; end
  def pbStartBattle(*_a)
    @fight.call if @fight
    :decision
  end
end

# The v20+ battle, Battle for the moment of the binding.
class BattleCloseGdStock; include BattleCloseGdFight; end
# The v20+ Safari Zone's battle, SafariBattle for the moment of the binding: not a Battle.
class BattleCloseGdSafari; include BattleCloseGdFight; end
class BattleCloseGdTest < PokeAccessTest
  Harness.named(:Battle => BattleCloseGdStock, :SafariBattle => BattleCloseGdSafari) do
    Harness.evaluate("core/battle/gen6/battle_g6.rb")
  end

  test "inside the v20+ pbStartBattle the battle runs and can be read" do
    seen = nil
    fight(BattleCloseGdStock) { seen = [PokeAccess::Battle.in_battle?, PokeAccess::Battle.battle] }
    assert_equal [true, :the_battle], seen
  end

  test "the v20+ battle and Safari Zone are over as their pbStartBattle returns, still inside pbBattleAnimation" do
    [BattleCloseGdStock, BattleCloseGdSafari].each do |klass|
      fight(klass)
      refute PokeAccess::Battle.in_battle?, klass.name
      assert_nil PokeAccess::Battle.battle, klass.name
    end
  end

  test "keeps the v20+ battle's own decision" do
    assert_equal :decision, fight(BattleCloseGdSafari)
  end

  private

  # Starts a battle of klass the way pbBattleAnimation's block does, running the block as its fight with the battle
  # stored as the message hook stores it; answers pbStartBattle's own value.
  def fight(klass, &inside)
    PokeAccess::Battle.battle_started
    klass.new do
      PokeAccess::Battle.set_battle(:the_battle)
      inside.call if inside
    end.pbStartBattle
  end
end
