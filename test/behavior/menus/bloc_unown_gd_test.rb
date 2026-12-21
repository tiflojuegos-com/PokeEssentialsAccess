# PokéLiberty's Unown notebook (plugins/bloc_unown.rb) on the GameData era: the keys hint names the port's own keys,
# Action to erase the last letter and Special to clear the word (Consonancia's BlocUnownScene#showScene).
class BlocUnownGdTest < PokeAccessTest
  test "the keys hint names Action to erase and Special to clear" do
    keys = PokeAccess::KeyHints
    want = PokeAccess::I18n.t(:unown_hint, :key => keys.key(:c, PokeAccess::I18n.t(:key_enter)),
                              :erase => keys.key(:a, "Z"), :clear => keys.key(:z, "D"))
    assert_equal want, PokeAccess::BlocUnown.keys_hint
  end
end
