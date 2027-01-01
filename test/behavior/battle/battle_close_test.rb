# The battle closes as its pbStartBattle returns (battle_g6's hook on the battle classes), not when pbBattleAnimation
# does: what that block runs after the fight (an evolution, the end-of-battle events) reads as out of battle, so the
# HP key says the party, the info key lets go of the foe and the lines go to the dialogue history. The battle scene of
# the same file says its messages under both names they have.

# A battle as far as its end goes: pbStartBattle runs the fight (the block it was made with) and answers its decision.
module BattleCloseFight
  def initialize(&fight); @fight = fight; end
  def pbStartBattle(*_a)
    @fight.call if @fight
    :decision
  end
end

# The gen-6 battle, PokeBattle_Battle for the moment of the binding.
class BattleCloseStock
  include BattleCloseFight
  def pbAttackPhase; yield; end
  def pbThrowPokeBall; yield; end
  def pbEndOfRoundPhase; yield; end
  def pbEndOfBattle; yield; end
end
# The Safari Zone's battle, PokeBattle_SafariZone for the moment of the binding: not a PokeBattle_Battle.
class BattleCloseSafari
  include BattleCloseFight
  def pbThrowPokeBall; yield; end
end
# v18's battle scene, PokeBattle_Scene for the moment of the binding: pbDisplay, which an item used in battle calls,
# is an alias of pbDisplayMessage.
class BattleCloseScene
  def initialize(battle); @battle = battle; end
  def pbDisplayMessage(msg, _brief = false)
    yield if block_given?
    @shown = msg
  end
  alias pbDisplay pbDisplayMessage
  def pbDisplayPausedMessage(msg); @shown = msg; end
end

# A screen with a hooked method of its own, for a fight that runs it inside pbStartBattle.
class BattleCloseProbe
  def ping; :pong; end
end

PokeAccess::Hooks.before_hook("BattleCloseProbe", :ping) { |_p, _a| PokeAccess.speak("ping", false) }

class BattleCloseTest < PokeAccessTest
  Harness.named(:PokeBattle_Battle => BattleCloseStock, :PokeBattle_SafariZone => BattleCloseSafari,
                :PokeBattle_Scene => BattleCloseScene) do
    Harness.evaluate("core/battle/gen6/battle_g6.rb")
    Harness.evaluate("core/battle/turn_lines.rb")
  end

  test "what an item used in battle does, written through pbDisplay, is said as any other battle message" do
    scene = BattleCloseScene.new(nil)
    scene.pbDisplayMessage("You used a Poké Flute.")
    scene.pbDisplay("Pikachu woke up.")
    assert_equal [["You used a Poké Flute.", false], ["Pikachu woke up.", false]], SpeakCapture.log
  end

  test "the info keys read the battle line on screen and restore the earlier selection" do
    scene = BattleCloseScene.new(nil)
    info = PokeAccess::Info
    info.set_info(:text, "Bite", "Bite. PP 13 of 25")
    scene.pbDisplayMessage("\\c[1]Nidoran used Leer!\\c[0]", true) do
      assert_equal ["Nidoran used Leer!"] * 2, [info.info_text, info.row_text]
    end
    assert_equal ["Bite", "Bite. PP 13 of 25"], [info.info_text, info.row_text]
    scene.pbDisplay("Pikachu woke up.") do
      assert_equal ["Pikachu woke up."] * 2, [info.info_text, info.row_text]
    end
    assert_equal ["Bite", "Bite. PP 13 of 25"], [info.info_text, info.row_text]
    assert_equal [["Nidoran used Leer!", false], ["Pikachu woke up.", false]], SpeakCapture.log
  end

  test "a blank message keeps the selection and a failed display restores it" do
    scene = BattleCloseScene.new(nil)
    info = PokeAccess::Info
    info.set_info(:text, "Bite", "Bite. PP 13 of 25")
    scene.pbDisplayMessage("") { assert_equal "Bite", info.info_text }
    assert_raises(RuntimeError) { scene.pbDisplay("Pikachu woke up.") { raise "display failed" } }
    assert_equal ["Bite", "Bite. PP 13 of 25"], [info.info_text, info.row_text]
  end

  test "a throw during command selection gives both keys the throw through the animation" do
    PokeAccess::Battle.battle_started
    battle = BattleCloseStock.new
    scene = BattleCloseScene.new(battle)
    info = PokeAccess::Info
    info.set_info(:text, "Poké Ball. A device for catching wild Pokémon.", "Poké Ball: 4, 1 of 2")
    result = battle.pbThrowPokeBall do
      scene.pbDisplayMessage("Nori threw one Poké Ball!", true)
      assert_equal ["Nori threw one Poké Ball!"] * 2, [info.info_text, info.row_text]
      PokeAccess.speak("Information", true, :info)
      assert_equal ["Nori threw one Poké Ball!"] * 2, [info.info_text, info.row_text]
      scene.pbDisplayMessage("Shoot! It was so close, too!")
      assert_equal ["Shoot! It was so close, too!"] * 2, [info.info_text, info.row_text]
      :missed
    end
    assert_equal :missed, result
    assert_equal ["Poké Ball. A device for catching wild Pokémon.", "Poké Ball: 4, 1 of 2"],
                 [info.info_text, info.row_text]
  ensure
    PokeAccess::Battle.battle_ended
  end

  test "a Safari ball keeps its last line on both keys between its messages" do
    info = PokeAccess::Info
    info.set_info(:text, "Nosepass", "Nosepass, 12")
    BattleCloseSafari.new.pbThrowPokeBall do
      PokeAccess::TurnLines.showing("Nori threw a Safari Ball!") {}
      assert_equal ["Nori threw a Safari Ball!"] * 2, [info.info_text, info.row_text]
    end
    assert_equal ["Nosepass", "Nosepass, 12"], [info.info_text, info.row_text]
  end

  test "a throw nested in an attack leaves its result on the keys until the next report" do
    battle = BattleCloseStock.new
    info = PokeAccess::Info
    info.set_info(:text, "Poké Ball", "Poké Ball: 3")
    battle.pbAttackPhase do
      battle.pbThrowPokeBall do
        PokeAccess::TurnLines.showing("Nori threw one Poké Ball!") {}
        PokeAccess::TurnLines.showing("Gotcha! Nosepass was caught!") {}
      end
      assert_equal ["Gotcha! Nosepass was caught!"] * 2, [info.info_text, info.row_text]
    end
    assert_equal ["Poké Ball", "Poké Ball: 3"], [info.info_text, info.row_text]
  end

  test "the dex opened during a catch keeps its own information and a failed throw unwinds the phase" do
    battle = BattleCloseStock.new
    info = PokeAccess::Info
    info.set_info(:text, "Poké Ball", "Poké Ball: 3")
    assert_raises(RuntimeError) do
      battle.pbThrowPokeBall do
        PokeAccess::TurnLines.showing("Gotcha! Nosepass was caught!") {}
        info.set_info(:text, "Nosepass, caught", "Nosepass")
        PokeAccess.speak("Nosepass, caught", false, :battle)
        assert_equal ["Nosepass, caught", "Nosepass"], [info.info_text, info.row_text]
        raise "display failed"
      end
    end
    PokeAccess.speak("Later message", false, :battle)
    assert_equal ["Poké Ball", "Poké Ball: 3"], [info.info_text, info.row_text]
  end

  test "between lines of a turn the last battle report stays on both info keys" do
    PokeAccess::Battle.battle_started
    scene = BattleCloseScene.new(nil)
    info = PokeAccess::Info
    info.set_info(:text, "Bite", "Bite. PP 13 of 25")
    answer = BattleCloseStock.new.pbAttackPhase do
      scene.pbDisplayMessage("Squirtle used Bite!")
      assert_equal ["Squirtle used Bite!"] * 2, [info.info_text, info.row_text]
      PokeAccess.speak("Nidoran lost 4 HP.", false, :battle)
      PokeAccess.speak("Information", true, :info)
      assert_equal ["Nidoran lost 4 HP."] * 2, [info.info_text, info.row_text]
      :resolved
    end
    assert_equal :resolved, answer
    PokeAccess.speak("Later message", false, :battle)
    assert_equal ["Bite", "Bite. PP 13 of 25"], [info.info_text, info.row_text]
  ensure
    PokeAccess::Battle.battle_ended
  end

  test "end of round status and replacements stay on the info keys until the next command" do
    PokeAccess::Battle.battle_started
    info = PokeAccess::Info
    scene = BattleCloseScene.new(nil)
    info.set_info(:text, "Thunder Shock", "Thunder Shock. PP 25 of 30")
    result = BattleCloseStock.new.pbEndOfRoundPhase do
      scene.pbDisplayMessage("Pikachu was poisoned!", true)
      assert_equal ["Pikachu was poisoned!"] * 2, [info.info_text, info.row_text]
      PokeAccess.speak("Thunder Shock", true, :info)
      assert_equal ["Pikachu was poisoned!"] * 2, [info.info_text, info.row_text]
      scene.pbDisplayMessage("The foe sent out Koffing!")
      PokeAccess.speak("Foe side: one healthy.", false, :battle)
      assert_equal ["Foe side: one healthy."] * 2, [info.info_text, info.row_text]
      :finished
    end
    assert_equal :finished, result
    PokeAccess.speak("Later message", false, :battle)
    assert_equal ["Thunder Shock", "Thunder Shock. PP 25 of 30"], [info.info_text, info.row_text]
  ensure
    PokeAccess::Battle.battle_ended
  end

  test "the last attack report carries into the next phase of this battle once only" do
    info = PokeAccess::Info
    info.set_info(:text, "Thunder Shock", "Thunder Shock. PP 25 of 30")
    battle = BattleCloseStock.new
    battle.pbAttackPhase { PokeAccess.speak("Pikachu loses 4 HP.", false, :battle) }
    assert_equal "Thunder Shock", info.info_text
    BattleCloseStock.new.pbEndOfRoundPhase { assert_equal "Thunder Shock", info.info_text }
    battle.pbEndOfRoundPhase do
      assert_equal ["Pikachu loses 4 HP."] * 2, [info.info_text, info.row_text]
      PokeAccess.speak("Pikachu was hurt by poison!", false, :battle)
      assert_equal ["Pikachu was hurt by poison!"] * 2, [info.info_text, info.row_text]
    end
    battle.pbEndOfRoundPhase { assert_equal "Thunder Shock", info.info_text }
    assert_equal "Thunder Shock. PP 25 of 30", info.row_text
  end

  test "a new attack and a failed attack both discard the previous turn's report" do
    info = PokeAccess::Info
    info.set_info(:text, "Fight", "Fight")
    battle = BattleCloseStock.new
    battle.pbAttackPhase { PokeAccess.speak("Earlier hit", false, :battle) }
    assert_raises(RuntimeError) { battle.pbAttackPhase { raise "attack failed" } }
    battle.pbEndOfRoundPhase { assert_equal "Fight", info.info_text }
    battle.pbAttackPhase { PokeAccess.speak("Earlier hit", false, :battle) }
    battle.pbAttackPhase { PokeAccess.speak("Information", true, :info) }
    battle.pbEndOfRoundPhase { assert_equal "Fight", info.info_text }
  end

  test "a screen opened during a turn keeps its own on the info keys, and the next message takes them back" do
    info = PokeAccess::Info
    scene = BattleCloseScene.new(nil)
    info.set_info(:text, "Bite", "Bite. PP 13 of 25")
    after = in_battle_turn do
      scene.pbDisplayMessage("Pikachu grew to level 20!")
      info.set_info(:text, "Thunder Shock", "Thunder Shock. PP 25 of 30")
      PokeAccess.speak("Choose the move to forget.", false)
      assert_equal ["Thunder Shock", "Thunder Shock. PP 25 of 30"], [info.info_text, info.row_text]
      scene.pbDisplayPausedMessage("Pikachu learned Slam!")
      assert_equal ["Pikachu learned Slam!"] * 2, [info.info_text, info.row_text]
      info.set_info(:text, "Pidgey", "Pidgey, level 12")
      scene.pbDisplayMessage("Go! Pidgey!")
      assert_equal ["Go! Pidgey!"] * 2, [info.info_text, info.row_text]
    end
    assert_equal ["Bite", "Bite. PP 13 of 25"], after
  end

  test "a round closed again from within itself stays one phase, its last line kept to the end" do
    info = PokeAccess::Info
    battle = BattleCloseStock.new
    info.set_info(:text, "Bite")
    battle.pbEndOfRoundPhase do
      PokeAccess.speak("Celebi sped time up.", false, :battle)
      battle.pbEndOfRoundPhase { PokeAccess.speak("Pikachu was hurt by poison!", false, :battle) }
      assert_equal "Pikachu was hurt by poison!", info.info_text
      PokeAccess.speak("The rain stopped.", false, :battle)
      assert_equal "The rain stopped.", info.info_text
    end
    assert_equal "Bite", info.info_text
  end

  test "a failed turn releases the keys and restores the previous information" do
    info = PokeAccess::Info
    info.set_info(:text, "Fight", "Fight")
    assert_raises(RuntimeError) do
      BattleCloseStock.new.pbAttackPhase do
        PokeAccess.speak("Squirtle used Bite!", false, :battle)
        raise "attack failed"
      end
    end
    PokeAccess.speak("Later message", false, :battle)
    assert_equal ["Fight", "Fight"], [info.info_text, info.row_text]
  end

  test "inside pbStartBattle the battle runs and can be read" do
    seen = nil
    fight(BattleCloseStock) { seen = [PokeAccess::Battle.in_battle?, PokeAccess::Battle.battle] }
    assert_equal [true, :the_battle], seen
  end

  test "the battle is over as its pbStartBattle returns, still inside pbBattleAnimation" do
    [BattleCloseStock, BattleCloseSafari].each do |klass|
      fight(klass)
      refute PokeAccess::Battle.in_battle?, klass.name
      assert_nil PokeAccess::Battle.battle, klass.name
    end
  end

  test "an evolution after the fight: the HP key says the party, its lines go to the dialogue history" do
    fight(BattleCloseStock)
    with_party([Poke.build(:name => "Charmeleon", :hp => 46, :totalhp => 46)]) { PokeAccess::Battle.announce_hp(false) }
    said = PokeAccess::I18n.t(:pty_member_nolv, :name => "Charmeleon", :sex => "", :hp => 46, :tot => 46)
    assert_equal [[said, true]], SpeakCapture.log
    assert_equal :dialogue, PokeAccess.dialogue_category
  end

  test "the info key lets go of the battle's foe as the battle returns" do
    fight(BattleCloseStock) { PokeAccess::Info.set_info(:battle_foe, nil, "Rattata, nivel 3") }
    assert_nil PokeAccess::Info.row_text
  end

  test "keeps the battle's own decision" do
    assert_equal :decision, fight(BattleCloseStock)
  end

  test "the hooks of what the battle runs keep reading inside its pbStartBattle" do
    fight(BattleCloseStock) { BattleCloseProbe.new.ping }
    assert_equal ["ping"], SpeakCapture.lines
  end

  test "the last battle message stays on both keys while the scene fades out" do
    info = PokeAccess::Info
    scene = BattleCloseScene.new(nil)
    info.set_info(:text, "Bite", "Bite. PP 13 of 25")
    battle = BattleCloseStock.new
    result = battle.pbEndOfBattle do
      scene.pbDisplayPausedMessage("Nori is out of usable Pokémon!")
      assert_equal ["Nori is out of usable Pokémon!"] * 2, [info.info_text, info.row_text]
      PokeAccess.speak("Information", true, :info)
      assert_equal ["Nori is out of usable Pokémon!"] * 2, [info.info_text, info.row_text]
      :lost
    end
    assert_equal :lost, result
    assert_equal ["Bite", "Bite. PP 13 of 25"], [info.info_text, info.row_text]
  end

  private

  # Runs the block as the attack phase of a battle under way, whose uncategorised lines are filed under it; answers what
  # the info keys say after it.
  def in_battle_turn(&turn)
    PokeAccess::Battle.battle_started
    BattleCloseStock.new.pbAttackPhase(&turn)
    [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
  ensure
    PokeAccess::Battle.battle_ended
  end

  # Starts a battle of klass the way pbBattleAnimation's block does, running the block as its fight with the battle
  # stored as the message hook stores it; answers pbStartBattle's own value.
  def fight(klass, &inside)
    PokeAccess::Battle.battle_started
    klass.new do
      PokeAccess::Battle.set_battle(:the_battle)
      inside.call if inside
    end.pbStartBattle
  end

  # Runs the block with the player's party as these members, put back after.
  def with_party(members)
    saved = $Trainer
    $Trainer = Struct.new(:party).new(members)
    yield
  ensure
    $Trainer = saved
  end
end
