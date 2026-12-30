# v22's battle scene, Battle::Visuals (core/battle/v21, v22 and scene_reader): the battle hooks bind under the name the
# battle namespace resolves to, so its menus, the Mega button, the ability splash, the level-up gains and the
# databox's marks are said as on Battle::Scene; its messages and prompts go through pbMessageDisplay, so each is said
# once, by the dialogue reader, and the message hook only keeps the battle. The battle files are evaluated again over
# the stand-in (battle_eras_stand_ins.rb).
require File.expand_path("battle_eras_stand_ins", File.dirname(__FILE__))

class BattleVisualsV22GdTest < PokeAccessTest
  T = PokeAccess::I18n

  test "resolves the battle namespace to Battle::Visuals and binds every hook it needs there, none reported missing" do
    namespace, missed, bound = with_visuals { BattleEras.bound }
    assert_equal ["Battle::Visuals", []], [namespace, missed]
    %w[Battle::Visuals#pbDisplayMessage Battle::Visuals#pbShowAbilitySplash Battle::Visuals#pbLevelUp
       Battle::Visuals#pbShowHelp Battle::Visuals#updateJudgment Battle::Visuals::MenuBase#index=
       Battle::Visuals::CommandMenu#set_index_and_commands Battle::Visuals::FightMenu#set_battler_and_index
       Battle::Visuals::FightMenu#mega_evolution_state= Battle::Visuals::TargetMenu#update_input
       Battle::Visuals::PokemonDataBox#refresh].each do |key|
      assert_includes bound, key, "#{key} bound"
    end
  end

  test "leaves the paused message, the prompt and the fight menu's opening to v22's own path" do
    bound = with_visuals { BattleEras.bound }[2]
    %w[pbDisplayPausedMessage pbShowCommands pbFightMenu].each do |meth|
      refute_includes bound, "Battle::Visuals##{meth}", "#{meth} not bound"
    end
  end

  test "in a turn, a message takes the info keys back from a screen opened since the last one" do
    info = PokeAccess::Info
    with_visuals do
      PokeAccess::TurnLines.phase(Object.new) do
        info.set_info(:text, "Pidgey", "Pidgey, nivel 12")
        BattleEras::Visuals.new.pbDisplayMessage("¡Adelante, Pidgey!")
        assert_equal ["¡Adelante, Pidgey!"] * 2, [info.info_text, info.row_text]
      end
    end
  end

  test "a battle message is said once, by the dialogue reader, and the hook keeps the battle for the hp key" do
    battle = Object.new
    with_visuals do
      seen = PokeAccess.dialogue_seen
      BattleEras::Visuals.new(battle).pbDisplayMessage("¡Gyarados usó Placaje!")
      assert_equal 1, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
      assert_same battle, PokeAccess::Battle.battle
    end
    assert_equal [["¡Gyarados usó Placaje!", false]], SpeakCapture.log
  end

  test "a paused message and a prompt's question are each said once, by the dialogue reader" do
    with_visuals do
      seen = PokeAccess.dialogue_seen
      scene = BattleEras::Visuals.new
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbShowCommands("¿Quieres cambiar de Pokémon?", %w[Sí No], 0)
      assert_equal 2, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
    end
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

  test "the command menu, which asks nothing, names the one it takes orders for where the player's side fields several" do
    said = [[2, 2], [1, 2]].map do |sizes|
      SpeakCapture.clear
      with_visuals { BattleEras::Visuals.new(BattleEras.field(sizes)).pbCommandMenuEx(2, [:fight, :bag]) }
      SpeakCapture.log.dup
    end
    first = [T.t(:bt_cmd_fight), false]
    assert_equal [[["Eevee", false], first], [first]], said
  end

  test "the info key gives the foe and the balls the command menu draws, the other side's against a trainer alone" do
    well = Struct.new(:able?, :status).new(true, :NONE)
    ill = Struct.new(:able?, :status).new(true, :BURN)
    down = Struct.new(:able?, :status).new(false, :NONE)
    given = [false, true].map do |wild|
      battle = BattleEras.field([1, 1])
      battle.wild = wild
      battle.parties = [[well, ill, down], [well, nil]]
      with_visuals do
        BattleEras::Visuals.new(battle).pbCommandMenuEx(0, [:fight, :bag])
        PokeAccess::Info.info_text
      end
    end
    mine = PokeAccess::BattleLineup.side_line(0, [:ok, :status, :fainted])
    foes = PokeAccess::BattleLineup.side_line(1, [:ok])
    assert given[0].end_with?("#{mine}. #{foes}"), given[0]
    assert given[1].end_with?(mine), given[1]
  end

  test "a spread move says every position it lights, each with its side" do
    with_visuals do
      BattleEras::Visuals.new(BattleEras.field([2, 2])).pbChooseTarget(0, [nil, "Onix", "Eevee", "Rattata"], 1, 1)
    end
    line = ["Onix, #{T.t(:bt_target_foe)}", "Eevee, #{T.t(:bt_target_ally)}", "Rattata, #{T.t(:bt_target_foe)}"]
    assert_equal [[line.join(". "), true]], SpeakCapture.log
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
    assert_equal [["Rattata, #{T.t(:bt_target_foe)}", true], ["Pidgey, #{T.t(:bt_target_self)}", true]], SpeakCapture.log
  end

  test "the ability splash says the battler and its ability, queued, before the animation" do
    ret = with_visuals { BattleEras::Visuals.new.pbShowAbilitySplash(gyarados) }
    assert_equal :splash, ret
    assert_equal [[T.t(:bt_ability, :name => "Gyarados", :ability => "Intimidación"), false]], SpeakCapture.log
  end

  test "a level-up says the stats gained, queued, their own panel muted, then the panel of totals" do
    mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
    args = [mon, nil, 99, 98, 97, 96, 95, 94]
    ret = with_visuals { BattleEras::Visuals.new.pbLevelUp(*args) }
    assert_equal :leveled, ret
    assert_equal [[PokeAccess::Battle.levelup_from_args(args, true), false], ["Ataque 101", false]], SpeakCapture.log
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

  # The block's value with the stand-in under Battle::Visuals and its hooks attached.
  def with_visuals(&blk)
    BattleEras.attached(:Visuals, BattleEras::Visuals, &blk)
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
