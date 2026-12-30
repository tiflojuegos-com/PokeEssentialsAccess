# v19-v21.1's battle scene, Battle::Scene, once the battle hooks bind under the name the battle namespace resolves to:
# with no Battle::Visuals it resolves to Battle::Scene, and all reads as before, the messages and the prompt's question
# said by the scene's own hooks, whether it writes them itself or hands them to pbMessageDisplay as La Base de Sky's does.
# The battle files are evaluated again over the stand-in (battle_eras_stand_ins.rb).
require File.expand_path("battle_eras_stand_ins", File.dirname(__FILE__))

class BattleSceneV21GdTest < PokeAccessTest
  T = PokeAccess::I18n

  test "resolves the battle namespace to Battle::Scene without Battle::Visuals, binding its hooks there" do
    namespace, missed, bound = with_scene { BattleEras.bound }
    assert_equal ["Battle::Scene", []], [namespace, missed]
    %w[Battle::Scene#pbDisplayMessage Battle::Scene#pbDisplayPausedMessage Battle::Scene#pbShowCommands
       Battle::Scene#pbShowAbilitySplash Battle::Scene#pbLevelUp Battle::Scene#pbFightMenu Battle::Scene#pbShowHelp
       Battle::Scene#updateJudgment Battle::Scene::MenuBase#index= Battle::Scene::MenuBase#setIndexAndMode
       Battle::Scene::MenuBase#mode= Battle::Scene::FightMenu#shiftMode=
       Battle::Scene::PokemonDataBox#refresh].each do |key|
      assert_includes bound, key, "#{key} bound"
    end
    assert_equal [], bound.grep(/\ABattle::Visuals/)
  end

  test "a scene that hands its text to pbMessageDisplay after waiting for a brief one says each message once" do
    with_sky_scene do |scene|
      scene.pbDisplayMessage("¡Onix usó Placaje!", true)
      scene.pbDisplayMessage("¡Es muy eficaz!", true)
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbDisplayMessage("Onix se debilitó.", true)
      scene.pbShowCommands("¿Cambiar de Pokémon?", ["Sí", "No"], 1)
    end
    assert_equal ["¡Onix usó Placaje!", "¡Es muy eficaz!", "Pidgey subió al nivel 13.", "Onix se debilitó.",
                  "¿Cambiar de Pokémon?"], SpeakCapture.lines
  end

  test "the same message shown again once the first is over is said again, however the scene shows it" do
    with_sky_scene do |scene|
      scene.pbDisplayMessage("¡Pero falló!", true)
      scene.pbDisplayMessage("¡Pero falló!", true)
    end
    assert_equal ["¡Pero falló!", "¡Pero falló!"], SpeakCapture.lines
  end

  test "a battle message is said by the scene's hook, once, which keeps the battle for the hp key" do
    battle = Object.new
    with_scene do
      seen = PokeAccess.dialogue_seen
      BattleEras::Scene.new(battle).pbDisplayMessage("¡Gyarados usó Placaje!")
      assert_equal 1, PokeAccess.dialogue_seen - seen, "lines the dialogue reader was handed"
      assert_same battle, PokeAccess::Battle.battle
    end
    assert_equal [["¡Gyarados usó Placaje!", false]], SpeakCapture.log
  end

  test "what an item used in battle does, written through the scene's pbDisplay alias, is said too" do
    with_scene { BattleEras::Scene.new.pbDisplay("Pidgey se despertó.") }
    assert_equal [["Pidgey se despertó.", false]], SpeakCapture.log
  end

  test "a paused message and a prompt's question are said by the scene's hooks" do
    with_scene do
      scene = BattleEras::Scene.new
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbShowCommands("¿Quieres cambiar de Pokémon?", %w[Sí No], 0)
    end
    assert_equal [["Pidgey subió al nivel 13.", false], ["¿Quieres cambiar de Pokémon?", false]], SpeakCapture.log
  end

  test "a paused message and a prompt's question hold the info key while they wait, and give back the move" do
    info = PokeAccess::Info
    heard = []
    with_scene do
      scene = BattleEras::Scene.new
      waits = lambda { heard << [info.info_text, info.row_text] }
      scene.waiting = waits
      info.set_info(:text, "Placaje", "Placaje, 1 de 4")
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      waits.call
      scene.pbShowCommands("¿Quieres cambiar de Pokémon?", %w[Sí No], 0)
      waits.call
    end
    assert_equal [["Pidgey subió al nivel 13."] * 2, ["Placaje", "Placaje, 1 de 4"],
                  ["¿Quieres cambiar de Pokémon?"] * 2, ["Placaje", "Placaje, 1 de 4"]], heard
  end

  test "the command menu reads its first command as it opens, queued, and the one the cursor moves to" do
    with_scene do
      menu = BattleEras::Scene::CommandMenu.new
      menu.setTexts(["¿Qué hará Pikachu?", "Luchar", "Mochila", "Pokémon", "Huir"])
      menu.setIndexAndMode(0, 0)
      menu.index = 2
    end
    assert_equal [["Luchar", false], ["Pokémon", true]], SpeakCapture.log
  end

  test "the command menu asks whose orders it takes only where the player's side fields several, by name without a question" do
    asked = ["¿Qué debería\nhacer Pikachu?", "", "Acción: lanzar rápido"].map do |title|
      orders([2, 2], [title, "Luchar"])
    end
    first = ["Luchar", false]
    assert_equal [[["¿Qué debería hacer Pikachu?", false], first]] + [[["Pikachu", false], first]] * 2, asked
    assert_equal [[first], [first]], [[1, 2], [1, 1]].map { |sizes| orders(sizes, ["¿Qué debería\nhacer Pikachu?", "Luchar"]) }
  end

  test "a Bug Catching Contest's command box says the balls left as it opens and as they change, the HP key at any time" do
    contest = BattleEras.field([1, 1])
    contest.define_singleton_method(:ballCount) { 20 }
    first = ["Luchar", false]
    said = lambda { |&blk| SpeakCapture.clear; blk.call; SpeakCapture.log.dup }
    with_scene do
      menu = lambda { |left| said.call { BattleEras::Scene.new(contest).pbCommandMenuEx(0, ["Sport Balls: #{left}", "Luchar"]) } }
      assert_equal [[["Sport Balls: 20", false], first], [first], [["Sport Balls: 19", false], first]], [20, 20, 19].map(&menu)
      PokeAccess::Battle.set_battle(contest)
      own, foe = [false, true].map { |side| said.call { PokeAccess::Battle.announce_hp(side) }[0][0] }
      assert_equal [true, false], [own, foe].map { |line| line.end_with?("Sport Balls: 19") }
      PokeAccess::Battle.battle_ended
      assert_equal [["Sport Balls: 19", false], first], menu.call(19), "another battle"
    end
  end

  test "a spread move says every position it lights, each with its side as the one choosing sees it" do
    with_scene { BattleEras::Scene.new(BattleEras.field([2, 2])).pbChooseTarget(2, ["Pikachu", "Onix", nil, ""], 1, 1) }
    line = ["Pikachu, #{T.t(:bt_target_ally)}", "Onix, #{T.t(:bt_target_foe)}", "#{T.t(:bt_empty_slot)}, #{T.t(:bt_target_foe)}"]
    assert_equal [[line.join(". "), true]], SpeakCapture.log
  end

  test "a target cancelled goes back to the move under the cursor, said again, queued" do
    battle = BattleEras.field([1, 2])
    battle.battlers[0].moves = [BattleEras::Move.new(:TACKLE, "Placaje", :NORMAL, 35, 35, 40, 100)]
    move = [PokeAccess::BattleScene.move_text(battle.battlers[0].moves[0], battle.battlers[0]), false]
    target = ["Onix, #{T.t(:bt_target_foe)}", true]
    answers = [-1, 1]
    with_scene do
      scene = BattleEras::Scene.new(battle)
      scene.pbFightMenu(0) { |_index| scene.pbChooseTarget(0, [nil, "Onix", nil, "Rattata"], 0, answers.shift) >= 0 }
    end
    assert_equal [move, target, move, target], SpeakCapture.log
  end

  test "a message is on both info keys while the scene shows it, and what they said comes back" do
    info = PokeAccess::Info
    seen = []
    with_scene do
      scene = BattleEras::Scene.new
      scene.waiting = lambda { seen.push([info.info_text, info.row_text]) }
      info.set_info(:text, "Placaje", "Placaje, 35 PP")
      scene.pbDisplayMessage("¡Onix usó Placaje!")
      scene.pbDisplayPausedMessage("Pidgey subió al nivel 13.")
      scene.pbShowCommands("¿Cambiar de Pokémon?", ["Sí", "No"], 1)
      scene.waiting.call
    end
    assert_equal [["¡Onix usó Placaje!"] * 2, ["Pidgey subió al nivel 13."] * 2, ["¿Cambiar de Pokémon?"] * 2,
                  ["Placaje", "Placaje, 35 PP"]], seen
  end

  test "in a turn, a message takes the info keys back from a screen opened since the last one" do
    info = PokeAccess::Info
    with_scene do
      scene = BattleEras::Scene.new
      PokeAccess::TurnLines.phase(Object.new) do
        [[:pbDisplayMessage, "¡Adelante, Pidgey!"], [:pbDisplayPausedMessage, "Pidgey subió al nivel 13."]].each do |meth, line|
          info.set_info(:text, "Pidgey", "Pidgey, nivel 12")
          PokeAccess.speak("¿Qué hacer con Pidgey?", false, :battle)
          assert_equal ["Pidgey", "Pidgey, nivel 12"], [info.info_text, info.row_text], "the screen's own"
          scene.send(meth, line)
          assert_equal [line] * 2, [info.info_text, info.row_text], meth.to_s
        end
      end
    end
  end

  test "a target chosen or cancelled leaves the info keys as they were" do
    info = PokeAccess::Info
    with_scene do
      [1, -1].each do |answer|
        info.set_info(:text, "Placaje", "Placaje, 35 PP")
        BattleEras::Scene.new(BattleEras.field([1, 2])).pbChooseTarget(0, [nil, "Onix", nil, "Rattata"], 0, answer)
        assert_equal ["Placaje", "Placaje, 35 PP"], [info.info_text, info.row_text], "answering #{answer}"
      end
    end
  end

  test "a target cancelled with no move menu behind it, as from the Bag, says no move" do
    with_scene { BattleEras::Scene.new(BattleEras.field([1, 2])).pbChooseTarget(0, [nil, "Onix", nil, "Rattata"], 0, -1) }
    assert_equal [["Onix, #{T.t(:bt_target_foe)}", true]], SpeakCapture.log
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

  test "the info key says the type and the category the fight menu paints for its user, as the line did" do
    move = BattleEras::Move.new(:WEATHERBALL, "Meteorobola", :NORMAL, 10, 10, 50, 100)
    move.define_singleton_method(:display_type) { |_battler| :WATER }
    move.define_singleton_method(:display_category) { |_battler| 0 }
    move.define_singleton_method(:category) { 1 }
    battler = BattleEras::Battler.new("Castform", 0)
    battler.moves = [move]
    sheet = with_scene do
      menu = BattleEras::Scene::FightMenu.new
      menu.battler = battler
      menu.setIndexAndMode(0, 0)
      PokeAccess::Info.info_text
    end
    painted = "Meteorobola. #{T.t(:mv_type, :t => 'TypeWATER')}. #{T.t(:cat_physical)}. "
    assert_includes SpeakCapture.last, painted
    assert_includes sheet, painted
  end

  test "the target menu reads the target the cursor sets" do
    with_scene do
      menu = BattleEras::Scene::TargetMenu.new
      menu.setDetails(["Pidgey", "Rattata", nil, nil], 0)
      menu.index = 1
    end
    assert_equal [["Rattata, #{T.t(:bt_target_foe)}", true]], SpeakCapture.log
  end

  test "the ability splash and a level-up are said, queued, the gains' own panel muted and the totals' read" do
    mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
    args = [mon, nil, 99, 98, 97, 96, 95, 94]
    battler = BattleEras::Battler.new("Gyarados", 0)
    with_scene do
      scene = BattleEras::Scene.new
      scene.pbShowAbilitySplash(battler)
      scene.pbLevelUp(*args)
    end
    assert_equal [[T.t(:bt_ability, :name => "Gyarados", :ability => "Intimidación"), false],
                  [PokeAccess::Battle.levelup_from_args(args, true), false], ["Ataque 101", false]], SpeakCapture.log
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

  # What the command menu says as it opens for Pikachu in a battle of those side sizes, with those texts.
  def orders(sizes, texts)
    SpeakCapture.clear
    with_scene { BattleEras::Scene.new(BattleEras.field(sizes)).pbCommandMenuEx(0, texts) }
    SpeakCapture.log.dup
  end

  # Runs the block with the stand-in under Battle::Scene and its hooks attached.
  def with_scene(&blk)
    BattleEras.attached(:Scene, BattleEras::Scene, &blk)
  end

  # Runs the block with a scene of La Base de Sky's under Battle::Scene, the mod's clock at the seconds it waits.
  def with_sky_scene
    SkyMessages.clocked do
      BattleEras.attached(:Scene, BattleEras::SkyScene) { yield BattleEras::SkyScene.new }
    end
  end
end
