# A game's own surf rule (Insurgence's still water once Seed Flare cleans the map's sludge slot): the SURF bit of a tag
# follows it, and is taken again when the map's tiles change. A wild rule does the same for the WILD bit.

class TerrainSurfRuleTest < PokeAccessTest
  OWN_TAG = 40

  test "gives the SURF bit to a tag the rule lets the player surf on" do
    with_rule(lambda { |n| n == OWN_TAG }) do
      assert_equal true, surf?(OWN_TAG)
      assert_equal false, surf?(OWN_TAG + 1)
    end
  end

  test "takes the bit again once the tiles change" do
    clean = false
    with_rule(lambda { |n| n == OWN_TAG && clean }) do
      assert_equal false, surf?(OWN_TAG)
      clean = true
      PokeAccess::World::Epoch.touch(:tiles)

      assert_equal true, surf?(OWN_TAG)
    end
  end

  test "gives the WILD bit to a tag the wild rule says can start an encounter here, map by map" do
    desert = true
    with_rule(lambda { |n| n == OWN_TAG && desert }, :wild) do
      assert_equal [true, false], [wild?(OWN_TAG), wild?(OWN_TAG + 1)]
      assert_equal false, surf?(OWN_TAG)
      desert = false
      PokeAccess::World::Epoch.touch(:tiles)

      assert_equal false, wild?(OWN_TAG)
    end
  end

  private

  def wild?(tag)
    PokeAccess::World::Terrain.tag_bits(tag) & PokeAccess::World::Terrain::WILD != 0
  end

  def surf?(tag)
    PokeAccess::World::Terrain.tag_bits(tag) & PokeAccess::World::Terrain::SURF != 0
  end

  def with_rule(rule, kind = :surf)
    terrain = PokeAccess::World::Terrain
    terrain.reset!
    terrain.send(:"#{kind}_rule", &rule)
    yield
  ensure
    terrain.instance_variable_get(:"@#{kind}_rules").pop
    terrain.reset!
  end
end
