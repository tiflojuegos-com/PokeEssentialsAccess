# The databox some gen-6 games paint for a boss, said first among its marks: as the boss comes in and on the foe's lines.
class BossBoxTest < PokeAccessTest
  # A gen-6 battler as its box and the readers see it.
  Battler = Struct.new(:index, :name, :level, :hp, :totalhp, :displayGender, :status, :pokemon)

  test "without a game's own boss box no battler has the mark" do
    assert_equal [[], []], marks([1, 0])
  end

  test "Edas and Perseida mark battler 1 of a battle without captures, and nobody outside one" do
    Object.const_set(:NO_CAPTURES_SWITCH, 99)
    with_files("games/clara_common/boss_box.rb") { assert_boss(99, [1], [0, 2, 3]) }
  ensure
    Object.send(:remove_const, :NO_CAPTURES_SWITCH)
  end

  test "Reminiscencia marks battler 1 under its boss's switch" do
    with_files("games/reminiscencia/battle_box.rb") { assert_boss(120, [1], [0, 2, 3]) }
  end

  test "Awakening marks every foe of a boss battle" do
    with_files("games/awakening/boss_box.rb") { assert_boss(200, [1, 3], [0, 2]) }
  end

  test "the boss is said ahead of the icons its box draws, queued, and stays on the info key's line" do
    with_files("games/awakening/boss_box.rb") do
      $game_switches[200] = true
      foe = battler(1)
      box = PokemonDataBox.new(foe)
      box.owned = true
      box.refresh
      words = "#{t(:bt_mark_boss)}, #{t(:dex_caught)}"
      assert_equal [[t(:bt_marks_entry, :name => "Onix", :marks => words), false]], SpeakCapture.log
      PokeAccess::Battle.set_battle(Struct.new(:battlers).new([nil, foe]))
      assert_match(/, #{Regexp.escape(words)}\z/, PokeAccess::Battle.foe_info)
    end
  end

  private

  # Asserts that under switch the boxes of bosses alone have the mark, and with it off none has.
  def assert_boss(switch, bosses, others)
    $game_switches[switch] = true
    assert_equal bosses.map { [t(:bt_mark_boss)] } + others.map { [] }, marks(bosses + others)
    $game_switches[switch] = false
    assert_equal [], marks(bosses + others).flatten, "with the switch off"
  end

  # The marks of a battler in each slot once its box is painted.
  def marks(slots)
    slots.map do |i|
      b = battler(i)
      PokemonDataBox.new(b).refresh
      PokeAccess::Battle.shown_marks(b)
    end
  end

  def battler(index); Battler.new(index, "Onix", 40, 30, 30, 2, 0, Object.new); end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
