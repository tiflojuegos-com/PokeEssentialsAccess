# From Essentials 19 on the game's Surf asks a shore as the player (World::Probe.surfs_from?): ice and a tile under a bridge
# are shores to it, whether or not the game keeps the badge check of its own (Tectonic has none).
class PlayerShoreGdTest < PokeAccessTest
  test "a shore open to the player alone is one Surf starts from" do
    with_tile_world(["######", '#@i~~#', "######"], SideWorld) do
      probe = PokeAccess::World::Probe
      assert_equal [true, false], [probe.surfs_from?(2, 1, 6), probe.open?(2, 1, 6, nil)]
    end
  end
end
