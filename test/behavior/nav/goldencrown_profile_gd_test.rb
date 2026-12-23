# Pokemon Golden Crown's profile (games/goldencrown/): it names the game, and its passability is plain.
class GoldencrownProfileGdTest < PokeAccessTest
  test "the profile declares its passability plain" do
    assert_equal true, with_profile("passability") { PokeAccess::World::Probe.plain? }
  end

  test "both files name the profile" do
    names = with_profile("constants") { with_profile("passability") { PokeAccess::Game.profiles.dup } }
    assert_includes names, "goldencrown"
  end

  private

  # The block's value with one of the profile's files evaluated.
  def with_profile(name, &blk); with_files("games/goldencrown/#{name}.rb", &blk); end
end
