# The databox a boss has in Anil and in Elite Battle: DX's boss battles, said as a mark of its battler.
require File.expand_path("ebdx_stand_ins", File.dirname(__FILE__))
EbdxStandIns.load_plugin

class BossBoxGdTest < PokeAccessTest
  Battler = Struct.new(:index, :name, :pokemon)

  # A Pokemon as Elite Battle: DX's databox asks it.
  class Mon
    def shiny?; false; end
  end

  test "Anil's boxes painted for a boss battle mark the foe's alone" do
    want = { [1, true] => [t(:bt_mark_boss)], [0, true] => [], [1, nil] => [] }
    want.each do |(index, boss), marks|
      foe = Battler.new(index, "Onix", Object.new)
      box = Battle::Scene::PokemonDataBox.new(foe)
      box.instance_variable_set(:@is_boss_battle, boss)
      box.refresh
      assert_equal marks, PokeAccess::Battle.shown_marks(foe), "slot #{index}, boss battle #{boss.inspect}"
    end
    assert_equal [[t(:bt_marks_entry, :name => "Onix", :marks => t(:bt_mark_boss)), false]], SpeakCapture.log
  end

  test "Elite Battle: DX's boss picture marks a foe's box, and no other picture nor the player's" do
    { ["dataBoxBoss", false] => [t(:bt_mark_boss)], ["dataBox", false] => [], ["dataBoxRaid", false] => [],
      ["dataBoxBoss", true] => [] }.each do |(picture, mine), marks|
      battler = EbdxBattler.new(mine ? 0 : 1, "Regirock")
      box = DataBoxEBDX.new(battler, Mon.new, {})
      box.instance_variable_set(:@baseBitmap, picture)
      box.instance_variable_set(:@playerpoke, mine)
      box.refresh
      assert_equal marks, PokeAccess::Battle.shown_marks(battler), "#{picture}, the player's: #{mine}"
    end
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
