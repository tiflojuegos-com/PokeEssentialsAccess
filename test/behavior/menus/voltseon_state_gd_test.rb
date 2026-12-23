# The state icon of a member in Voltseon's pause menu (plugins/voltseon_pausemenu.rb): its later versions, whose classes are
# named VPM_, skip the first icon of the strip, sleep's.
class VoltseonStateGdTest < PokeAccessTest
  test "a member asleep has no icon in the later versions and has it in the first; one poisoned or fainted has it in both" do
    asleep, poisoned, down = Poke.build(:status => :SLEEP), Poke.build(:status => :POISON), Poke.build(:status => :SLEEP, :hp => 0)
    states = lambda { [asleep, poisoned, down].map { |pk| PokeAccess::VoltseonMenu.state(pk) } }
    first = states.call
    refute_includes first, nil
    Object.const_set(:VPM_PokemonPartyHud, Class.new)
    assert_equal [nil, first[1], first[2]], states.call
  ensure
    Object.send(:remove_const, :VPM_PokemonPartyHud)
  end
end
