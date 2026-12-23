# The secret bases of the plugin on the map: the spots where one can be made and the ways into those already made, which
# the plugin adds as a map loads, and the PC and the owner of the base inside.
module SecretBaseMethods
  OPEN = []
  def self.is_active_secret_base?(id); OPEN.include?(id); end
end unless defined?(SecretBaseMethods)

module SecretBaseSettings
  SECRET_BASE_MAP = 288
end unless defined?(SecretBaseSettings)

class SecretBaseSpotsGdTest < PokeAccessTest
  def teardown
    SecretBaseMethods::OPEN.clear
    super
  end

  test "a spot where a base can be made is listed as such, and as a way in once one stands there" do
    spot = event(40, "SecretBase(Tree3115)", ["pbSecretBase(:Tree3115)"])
    assert_equal PokeAccess::I18n.t(:sb_spot), locator.target_name(spot)
    assert_equal :objects, locator.ruled_category(spot)
    assert locator.transfers?(spot)
    SecretBaseMethods::OPEN << :Tree3115
    assert_equal PokeAccess::I18n.t(:sb_entrance), locator.target_name(spot)
    assert_nil locator.ruled_category(spot), "an exit, as core files it"
  end

  test "the mapper's empty copy of a spot is no spot" do
    refute_equal PokeAccess::I18n.t(:sb_spot), locator.target_name(event(41, "SecretBase(Tree3115)", []))
  end

  test "inside, the PC and the owner are said as what they are, and the owner of the player's own base is not there" do
    assert_equal PokeAccess::I18n.t(:loc_pc), locator.target_name(event(1, "SecretPC", ["pbSecretBasePC"], "secret_base_pc"))
    owner = event(2, "BaseOwner", ["pbSecretBaseOwner"], "NPC 01")
    assert_equal PokeAccess::I18n.t(:loc_person), locator.target_name(owner)
    refute locator.hidden?(owner)
    assert locator.hidden?(event(3, "BaseOwner", ["pbSecretBaseOwner"]))
  end

  private

  def locator; PokeAccess::Locator; end

  # An event of the map with that name and script calls, wearing sprite.
  def event(id, name, scripts, sprite = "")
    page = TestPage.new(:trigger => 1, :sprite => sprite, :list => scripts.map { |s| TestCmd.new(355, [s]) })
    ev = TestGameEvent.new(:id => id, :name => name, :x => 5, :y => 5, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end
end
