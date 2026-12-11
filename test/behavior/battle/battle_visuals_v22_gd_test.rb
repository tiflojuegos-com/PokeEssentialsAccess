# v22's battle scene, Battle::Visuals (core/battle/v21, v22 and scene_reader): the battle hooks bind under the name the
# battle namespace resolves to, so its menus, the Mega button, the ability splash, the level-up gains and the
# databox's marks are said as on Battle::Scene; its messages and prompts go through pbMessageDisplay, so each is said
# once, by the dialogue reader, and the message hook only keeps the battle. The battle files are evaluated again over
# the stand-in (battle_eras_stand_ins.rb) as this file loads.
require File.expand_path("battle_eras_stand_ins", File.dirname(__FILE__))

class BattleVisualsV22GdTest < PokeAccessTest
  T = PokeAccess::I18n
  BOUND, MISSED, RESOLVED = BattleEras.bind(:Visuals, BattleEras::Visuals)

  test "resolves the battle namespace to Battle::Visuals and binds every hook it needs there, none reported missing" do
    assert_equal "Battle::Visuals", RESOLVED
    assert_equal [], MISSED
    %w[Battle::Visuals#pbDisplayMessage Battle::Visuals#pbShowAbilitySplash Battle::Visuals#pbLevelUp
       Battle::Visuals#pbShowHelp Battle::Visuals#updateJudgment Battle::Visuals::MenuBase#index=
       Battle::Visuals::CommandMenu#set_index_and_commands Battle::Visuals::FightMenu#set_battler_and_index
       Battle::Visuals::FightMenu#mega_evolution_state= Battle::Visuals::TargetMenu#update_input
       Battle::Visuals::PokemonDataBox#refresh].each do |key|
      assert BOUND.key?(key), "#{key} bound"
    end
  end

  test "leaves the paused message, the prompt and the fight menu's opening to v22's own path" do
    %w[pbDisplayPausedMessage pbShowCommands pbFightMenu].each do |meth|
      refute BOUND.key?("Battle::Visuals##{meth}"), "#{meth} not bound"
    end
  end

  test "a battle message is said once, by the dialogue reader, and the hook keeps the battle for the hp key" do
    battle = Object.new
    seen = PokeAccess.dialogue_seen
    with_visuals { BattleEras::Visuals.new(battle).pbDisplayMessage("¡Gyarados usó Placaje!") }
    assert_equal 1, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
    assert_equal [["¡Gyarados usó Placaje!", false]], SpeakCapture.log
    assert_same battle, PokeAccess::Battle.battle
  end

  test "a paused message and a prompt's question are each said once, by the dialogue reader" do
    seen = PokeAccess.dialogue_seen
    with_visuals do
      scene = BattleEras::Visuals.new
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbShowCommands("¿Quieres cambiar de Pokémon?", %w[Sí No], 0)
    end
    assert_equal 2, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
    assert_equal [["Pidgey subió al nivel 13.", false], ["¿Quieres cambiar de Pokémon?", false]], SpeakCapture.log
  end

  test "the command menu reads its first command as it opens, queued, and each one the cursor moves to" do
    with_visuals do
      menu = BattleEras::Visuals::CommandMenu.new
      menu.set_index_and_commands(0, [:fight, :bag, nil, :pokemon, :run])
      menu.active = true
      menu.update_input
      menu.cursor = 2
      menu.update_input
    end
    assert_equal [[T.t(:bt_cmd_fight), false], [T.t(:bt_cmd_pokemon), true]], SpeakCapture.log
  end

  test "the fight menu reads the move under the cursor as it opens, queued, and the one it moves to" do
    battler = gyarados
    with_visuals do
      menu = BattleEras::Visuals::FightMenu.new
      menu.set_battler_and_index(battler, 0)
      menu.active = true
      menu.cursor = 1
      menu.update_input
    end
    assert_equal [[move_line(battler, 0), false], [move_line(battler, 1), true]], SpeakCapture.log
  end

  test "the Mega button says it is available as it comes up, queued, then on and off as it is pressed" do
    with_visuals do
      menu = BattleEras::Visuals::FightMenu.new
      [1, 2, 1, 1].each { |state| menu.mega_evolution_state = state }
    end
    assert_equal [[T.t(:bt_mega_ready), false], [T.t(:bt_mega_on), true], [T.t(:bt_mega_off), true]], SpeakCapture.log
  end

  test "the Mega button is said available every time the same fight menu opens with it, as on v21" do
    battler = gyarados
    with_visuals do
      menu = BattleEras::Visuals::FightMenu.new
      2.times do
        menu.set_battler_and_index(battler, 0)
        menu.mega_evolution_state = 1
      end
    end
    turn = [[move_line(battler, 0), false], [T.t(:bt_mega_ready), false]]
    assert_equal turn + turn, SpeakCapture.log
  end

  test "the same fight menu opened again without the Mega button says nothing of it" do
    battler = gyarados
    with_visuals do
      menu = BattleEras::Visuals::FightMenu.new
      menu.set_battler_and_index(battler, 0)
      menu.mega_evolution_state = 1
      menu.set_battler_and_index(battler, 0)
      menu.mega_evolution_state = 0
    end
    assert_equal [[move_line(battler, 0), false], [T.t(:bt_mega_ready), false], [move_line(battler, 0), false]],
                 SpeakCapture.log
  end

  test "the target menu reads the first target as it opens and each one the cursor moves to, once" do
    with_visuals do
      menu = BattleEras::Visuals::TargetMenu.new
      menu.set_texts_and_mode(["Pidgey", "Rattata", nil, nil], 0)
      menu.index = 1
      menu.active = true
      menu.update_input
      menu.cursor = 0
      menu.update_input
    end
    assert_equal [["Rattata", true], ["Pidgey", true]], SpeakCapture.log
  end

  test "the ability splash says the battler and its ability, queued, before the animation" do
    ret = with_visuals { BattleEras::Visuals.new.pbShowAbilitySplash(gyarados) }
    assert_equal :splash, ret
    assert_equal [[T.t(:bt_ability, :name => "Gyarados", :ability => "Intimidación"), false]], SpeakCapture.log
  end

  test "a level-up says the stats gained, queued, with the scene's own panels muted" do
    mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
    args = [mon, nil, 99, 98, 97, 96, 95, 94]
    ret = with_visuals { BattleEras::Visuals.new.pbLevelUp(*args) }
    assert_equal :leveled, ret
    assert_equal [[PokeAccess::Battle.levelup_from_args(args, true), false]], SpeakCapture.log
  end

  test "a foe's databox says its marks as it enters, in the order the box draws them" do
    foe = BattleEras::Battler.new("Rattata", 1)
    foe.shiny = true; foe.mega = true; foe.owned = true
    ret = with_visuals { BattleEras::Visuals::PokemonDataBox.new(foe).refresh }
    assert_equal :refreshed, ret
    marks = [T.t(:pk_shiny), T.t(:bt_mark_mega), T.t(:dex_caught)]
    assert_equal marks, PokeAccess::Battle.shown_marks(foe)
    assert_spoken_once(/#{Regexp.escape(marks.join(", "))}/)
  end

  test "the Bug Contest's comparison is said as its help window shows" do
    with_visuals { BattleEras::Visuals.new.pbShowHelp("Pokémon guardado:\nVenonat Nv.12") }
    assert_equal [["Pokémon guardado: Venonat Nv.12", false]], SpeakCapture.log
  end

  test "a styled databox is found on Battle#visuals, as v22 names the battle's scene" do
    box = Object.new
    box.instance_variable_set(:@style, :dbk)
    scene = BattleEras::Visuals.new
    scene.instance_variable_set(:@sprites, { "dataBox_1" => box })
    foe = BattleEras::Battler.new("Rattata", 1)
    foe.battle = Struct.new(:visuals).new(scene)
    assert_same box, PokeAccess::Battle.styled_box(foe)
  end

  test "the diagnostic counts Battle::Visuals as the battle scene, with no Battle::Scene" do
    with_visuals do
      refute PokeAccess.const_at("Battle::Scene"), "v22 has no Battle::Scene"
      assert PokeAccess::Engine.has?(:battle_scene)
    end
  end

  private

  # Runs the block with the stand-in under Battle::Visuals and its hooks attached; answers the block's value.
  def with_visuals
    ret = nil
    BattleEras.attached(:Visuals, BattleEras::Visuals, BOUND) { ret = yield }
    ret
  end

  # A Gyarados with two moves, as the fight menu holds it.
  def gyarados
    b = BattleEras::Battler.new("Gyarados", 0)
    b.moves = [BattleEras::Move.new(:TACKLE, "Placaje", :NORMAL, 35, 35, 40, 100),
               BattleEras::Move.new(:BITE, "Mordisco", :DARK, 25, 25, 60, 100)]
    b
  end

  # The line the fight menu's reader says for the battler's move in slot idx.
  def move_line(battler, idx)
    PokeAccess::BattleScene.move_text(battler.moves[idx], battler)
  end
end
