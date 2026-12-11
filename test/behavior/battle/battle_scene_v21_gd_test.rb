# v19-v21.1's battle scene, Battle::Scene, once the battle hooks bind under the name the battle namespace resolves to:
# with no Battle::Visuals it resolves to Battle::Scene, and all reads as before, the messages and the prompt's question
# said by the scene's own hooks, as its message methods never reach pbMessageDisplay. The battle files are evaluated
# again over the stand-in (battle_eras_stand_ins.rb) as this file loads.
require File.expand_path("battle_eras_stand_ins", File.dirname(__FILE__))

class BattleSceneV21GdTest < PokeAccessTest
  T = PokeAccess::I18n
  BOUND, MISSED, RESOLVED = BattleEras.bind(:Scene, BattleEras::Scene)

  test "resolves the battle namespace to Battle::Scene without Battle::Visuals, binding its hooks there" do
    assert_equal "Battle::Scene", RESOLVED
    assert_equal [], MISSED
    %w[Battle::Scene#pbDisplayMessage Battle::Scene#pbDisplayPausedMessage Battle::Scene#pbShowCommands
       Battle::Scene#pbShowAbilitySplash Battle::Scene#pbLevelUp Battle::Scene#pbFightMenu Battle::Scene#pbShowHelp
       Battle::Scene#updateJudgment Battle::Scene::MenuBase#index= Battle::Scene::MenuBase#setIndexAndMode
       Battle::Scene::MenuBase#mode= Battle::Scene::FightMenu#shiftMode=
       Battle::Scene::PokemonDataBox#refresh].each do |key|
      assert BOUND.key?(key), "#{key} bound"
    end
    assert_equal [], BOUND.keys.grep(/Visuals/)
  end

  test "a battle message is said by the scene's hook, once, which keeps the battle for the hp key" do
    battle = Object.new
    seen = PokeAccess.dialogue_seen
    with_scene { BattleEras::Scene.new(battle).pbDisplayMessage("¡Gyarados usó Placaje!") }
    assert_equal 1, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
    assert_equal [["¡Gyarados usó Placaje!", false]], SpeakCapture.log
    assert_same battle, PokeAccess::Battle.battle
  end

  test "a paused message and a prompt's question are said by the scene's hooks" do
    with_scene do
      scene = BattleEras::Scene.new
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbShowCommands("¿Quieres cambiar de Pokémon?", %w[Sí No], 0)
    end
    assert_equal [["Pidgey subió al nivel 13.", false], ["¿Quieres cambiar de Pokémon?", false]], SpeakCapture.log
  end

  test "the command menu reads its first command as it opens, queued, and the one the cursor moves to" do
    with_scene do
      menu = BattleEras::Scene::CommandMenu.new
      menu.setTexts(%w[Luchar Mochila Pokémon Huir])
      menu.setIndexAndMode(0, 0)
      menu.index = 2
    end
    assert_equal [["Luchar", false], ["Pokémon", true]], SpeakCapture.log
  end

  test "the fight menu opens on its move, then the Mega button, and a press says it on and the move again" do
    battler = BattleEras::Battler.new("Gyarados", 0)
    battler.moves = [BattleEras::Move.new(:TACKLE, "Placaje", :NORMAL, 35, 35, 40, 100)]
    line = PokeAccess::BattleScene.move_text(battler.moves[0], battler)
    with_scene do
      PokeAccess::Battle.note_special_action(nil)
      menu = BattleEras::Scene::FightMenu.new
      menu.battler = battler
      menu.setIndexAndMode(0, 1)
      menu.mode = 2
    end
    assert_equal [[line, false], [T.t(:bt_mega_ready), false], [T.t(:bt_mega_on), true], [line, false]],
                 SpeakCapture.log
  end

  test "the target menu reads the target the cursor sets" do
    with_scene do
      menu = BattleEras::Scene::TargetMenu.new
      menu.setDetails(["Pidgey", "Rattata", nil, nil], 0)
      menu.index = 1
    end
    assert_equal [["Rattata", true]], SpeakCapture.log
  end

  test "the ability splash and a level-up are said, queued, the level-up's own panels muted" do
    mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
    args = [mon, nil, 99, 98, 97, 96, 95, 94]
    battler = BattleEras::Battler.new("Gyarados", 0)
    with_scene do
      scene = BattleEras::Scene.new
      scene.pbShowAbilitySplash(battler)
      scene.pbLevelUp(*args)
    end
    assert_equal [[T.t(:bt_ability, :name => "Gyarados", :ability => "Intimidación"), false],
                  [PokeAccess::Battle.levelup_from_args(args, true), false]], SpeakCapture.log
  end

  test "a foe's databox keeps its marks in the order the box draws them" do
    foe = BattleEras::Battler.new("Rattata", 1)
    foe.shiny = true; foe.owned = true
    with_scene { BattleEras::Scene::PokemonDataBox.new(foe).refresh }
    assert_equal [T.t(:pk_shiny), T.t(:dex_caught)], PokeAccess::Battle.shown_marks(foe)
  end

  test "a styled databox is still found on Battle#scene" do
    box = Object.new
    box.instance_variable_set(:@style, :dbk)
    scene = BattleEras::Scene.new
    scene.instance_variable_set(:@sprites, { "dataBox_1" => box })
    foe = BattleEras::Battler.new("Rattata", 1)
    foe.battle = Struct.new(:scene, :visuals).new(scene, nil)
    assert_same box, PokeAccess::Battle.styled_box(foe)
  end

  test "the diagnostic still counts Battle::Scene as the battle scene" do
    assert PokeAccess::Engine.has?(:battle_scene)
  end

  private

  # Runs the block with the stand-in under Battle::Scene and its hooks attached.
  def with_scene(&blk)
    BattleEras.attached(:Scene, BattleEras::Scene, BOUND, &blk)
  end
end
