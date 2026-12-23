# The modern PC (PokemonStorageScene): the party's panel sliding in or out, whose redraw points at no slot.
class PcPartyTabGdTest < PokeAccessTest
  test "says nothing of the redraw the party's panel ends on, and reads the overlay after it" do
    [:pbShowPartyTab, :pbHidePartyTab].each do |slide|
      scene = PokemonStorageScene.new
      box = TestBox.new("Lluvia", [])
      scene.instance_variable_set(:@storage, TestStorage.new([box], []))
      SpeakCapture.clear
      scene.send(slide)
      assert_nothing_spoken slide.to_s
      scene.pbUpdateOverlay(-3)
      assert_equal [[PokeAccess::I18n.t(:pc_close), true]], SpeakCapture.log
    end
  end
end
