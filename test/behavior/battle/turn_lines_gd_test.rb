# A turn on the info keys (core/battle/turn_lines.rb) in the modern battle and in the online one that is no subclass of it:
# from its first line both say the last one, the damage said between messages included, through the attack and into the
# round's close, and the menu's selection comes back after each.
class TurnLinesGdTest < PokeAccessTest
  # Battle as far as its phases go, each a block here.
  class Fight
    def pbAttackPhase; yield; end
    def pbEndOfRoundPhase; yield; end
    def pbEndOfBattle; yield; end
  end

  test "a turn's last line stays on both keys, from the attack into the round's close" do
    fights do |fight|
      info = PokeAccess::Info
      info.set_info(:text, "Placaje", "Placaje, 35 PP")
      said = lambda { [info.info_text, info.row_text] }
      fight.pbAttackPhase do
        assert_equal ["Placaje", "Placaje, 35 PP"], said.call, "nothing said yet"
        PokeAccess.speak("Onix pierde 4 PS.", false, :battle)
        assert_equal ["Onix pierde 4 PS."] * 2, said.call
      end
      assert_equal ["Placaje", "Placaje, 35 PP"], said.call
      fight.pbEndOfRoundPhase { assert_equal ["Onix pierde 4 PS."] * 2, said.call }
      fight.pbEndOfRoundPhase { assert_equal ["Placaje", "Placaje, 35 PP"], said.call, "a round later" }
    end
  end

  test "an answer to a key and a menu's line are no news of the fight" do
    fights do |fight|
      fight.pbAttackPhase do
        PokeAccess.speak("Onix pierde 4 PS.", false, :battle)
        PokeAccess.speak("Pikachu, 20 de 35", true, :battle)
        PokeAccess.speak("Mochila", false, :menu)
        assert_equal "Onix pierde 4 PS.", PokeAccess::Info.info_text
      end
    end
  end

  test "a message shown from within another leaves the keys to the fight's next line" do
    fights do |fight|
      fight.pbAttackPhase do
        PokeAccess::TurnLines.showing("¡Pikachu usó Rayo!") { PokeAccess::TurnLines.showing("¡Es muy eficaz!") {} }
        assert_equal "¡Es muy eficaz!", PokeAccess::Info.info_text
        PokeAccess.speak("Onix pierde 4 PS.", false, :battle)
        assert_equal "Onix pierde 4 PS.", PokeAccess::Info.info_text
      end
    end
  end

  test "the final sequence keeps the result until the fight returns" do
    fights do |fight|
      info = PokeAccess::Info
      info.set_info(:text, "Placaje", "Placaje, 35 PP")
      fight.pbEndOfBattle do
        PokeAccess::TurnLines.showing("¡Victoria!") {}
        assert_equal ["¡Victoria!"] * 2, [info.info_text, info.row_text]
      end
      assert_equal ["Placaje", "Placaje, 35 PP"], [info.info_text, info.row_text]
    end
  end

  private

  # Runs the block with a battle of each class bound.
  def fights
    [:Battle, :PokeBattle_OnlineBattle].each do |cname|
      fresh = Class.new(Fight)
      with_files("core/battle/turn_lines.rb", :named => { cname => fresh }) { yield fresh.new }
    end
  end
end
