# Both Infinite Fusion games push a boulder after the plain check (their pbPushThisEvent asks can_move_in_direction?
# with strict off), so their common profile declares the pushes loose and the probe asks the plain passable?.

class InfiniteFusionPushesTest < PokeAccessTest
  test "declares the pushes loose in both Infinite Fusion games' profile" do
    with_files("games/infinitefusion_common/passability.rb") do
      assert PokeAccess::World::Probe.instance_variable_get(:@loose_pushes)
    end
  end
end
