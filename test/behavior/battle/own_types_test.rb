# Pokemon Z's databox (208_Tipos Pokemon) draws a battler's types while it has no status condition, which takes their place:
# said on the HP key of the player's own.
class OwnTypesTest < PokeAccessTest
  # A gen-6 battler as its box and the readers see it, its battle types beside its Pokemon.
  Battler = Struct.new(:index, :name, :level, :hp, :totalhp, :displayGender, :status, :type1, :type2, :pokemon)

  test "the player's own says its types after its state, from medium" do
    lines = vb_levels { PokeAccess::Battle.battler_state(battler(0, 0)) }
    plain = lines[0]
    assert_equal [plain, "#{plain}, #{types(10, 2)}", "#{plain}, #{types(10, 2)}"], lines
  end

  test "with a status condition the box has no room for them" do
    refute_includes PokeAccess::Battle.battler_state(battler(0, 1)), types(10, 2)
  end

  test "a foe's stay in the foes' own line" do
    refute_includes PokeAccess::Battle.battler_state(battler(1, 0), true), types(10, 2)
  end

  private

  def battler(index, status)
    Battler.new(index, "Charizard", 36, 30, 30, 0, status, 10, 2, Object.new)
  end

  def types(*ids)
    PokeAccess::I18n.t(:bt_type, :t => ids.map { |i| PokeAccess::Data.type_name(i) }.join(" "))
  end
end
