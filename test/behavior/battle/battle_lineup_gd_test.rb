# The party lineups of core/battle/lineup.rb in the gamedata pass: v21.1's Battle::Scene::Animation::LineupAppear, read
# by its own ball-to-party mapping after the battle message it comes with, at the start and as a battler is replaced.
class BattleLineupGdTest < PokeAccessTest
  # A party member as v19 on has it: able? and a status symbol.
  Mon = Struct.new(:able, :status)
  class Mon
    def able?; able; end
  end

  def t(key, opts = {})
    PokeAccess::I18n.t(key, opts)
  end

  test "the start's two lineups follow the challenge, the player's first, empty balls left out" do
    mine = [Mon.new(true, :NONE), Mon.new(true, :POISON), Mon.new(false, :NONE)]
    foes = [Mon.new(true, :NONE), Mon.new(true, :NONE)]
    Battle::Scene::Animation::LineupAppear.new({}, nil, 0, mine, [0], true)
    Battle::Scene::Animation::LineupAppear.new({}, nil, 1, foes, [0], true)
    PokeAccess.say_dialogue("¡Te desafía la Entrenadora Ana!")
    ours = t(:bt_lineup, :name => t(:bt_side_yours),
                         :list => [t(:bt_lineup_ok, :n => 1), t(:bt_lineup_status, :n => 1),
                                   t(:bt_lineup_fainted, :n => 1)].join(", "))
    theirs = t(:bt_lineup, :name => t(:bt_side_foe), :list => t(:bt_lineup_ok, :n => 2))
    assert_equal ["¡Te desafía la Entrenadora Ana!", PokeAccess.sentences([ours, theirs])], SpeakCapture.lines
  end

  test "a replacement's lineup follows the send-out, and the next message says nothing more" do
    Battle::Scene::Animation::LineupAppear.new({}, nil, 1, [Mon.new(false, :NONE), Mon.new(true, :BURN)], [0], false)
    PokeAccess.say_dialogue("¡Ana saca a Geodude!")
    PokeAccess.say_dialogue("¿Cambiar de Pokémon?")
    theirs = t(:bt_lineup, :name => t(:bt_side_foe),
                           :list => [t(:bt_lineup_status, :n => 1), t(:bt_lineup_fainted, :n => 1)].join(", "))
    assert_equal ["¡Ana saca a Geodude!", theirs, "¿Cambiar de Pokémon?"], SpeakCapture.lines
  end
end
