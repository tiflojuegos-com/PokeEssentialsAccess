# Using an item changes the selected member without a new cursor landing. The detail sheet and the whole row must
# agree during the result message, before the next selection.
class PartyItemReadbackGdTest < PokeAccessTest
  Info = PokeAccess::Info

  test "healing under the cursor updates both readings without another announcement" do
    pk = Poke.build(:name => "Pika", :level => 8)
    pk.hp = 2
    scene = PokemonParty_Scene.new([pk])
    scene.pbSelect(0)
    assert_includes Info.row_text, "2"
    assert_equal PokeAccess::Verbosity.whole { PokeAccess::UIV21.party_member(pk) }, Info.row_text
    SpeakCapture.clear
    pk.hp = 22
    assert_equal PokeAccess::Info.pokemon_info(pk), Info.info_text
    assert_includes Info.info_text, "22"
    assert_equal PokeAccess::Verbosity.whole { PokeAccess::UIV21.party_member(pk) }, Info.row_text
    assert_nothing_spoken
  end

  test "a prompt restores the live party row including the panel's annotation and origin tint" do
    pk = Poke.build(:name => "Pika", :level => 8)
    pk.hp = 2
    PokeAccess::Party.party_line([pk], 0, nil, true, true, true)
    Info.while_shown("How many?") do
      pk.hp = 22
      assert_equal "How many?", Info.row_text
    end
    assert_includes Info.row_text, "22"
    assert_includes Info.row_text, PokeAccess::I18n.t(:swap_chosen)
    PokeAccess::Party.party_line([pk], 0, "Able")
    assert_includes Info.row_text, "Able"
  end
end
