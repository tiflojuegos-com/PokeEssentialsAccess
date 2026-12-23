# The wild Pokemon that starts after the player (plugins/voe_aggressive.rb), which the game shows with an animation over it
# on every step: said once, with where it is.
class VoeAggressiveGdTest < PokeAccessTest
  CHASE = 7
  Wild = Struct.new(:name, :aggressive) do
    def shiny?; false; end
  end

  # A visible wild Pokemon of the plugin's, on a tile.
  class Visible
    attr_reader :x, :y, :pokemon, :character_name

    def initialize(x, y, name, aggressive)
      @x = x
      @y = y
      @pokemon = Wild.new(name, aggressive)
      @character_name = ""
    end
  end

  def setup
    super
    @was = [$game_map, $game_player]
    Object.const_set(:Game_PokeEvent, Visible)
    Object.const_set(:VisibleEncounterSettings, Module.new { const_set(:AGG_ANIMATIONS, [CHASE, nil, nil]) })
    events = { 1 => Visible.new(5, 3, "Rattata", true), 2 => Visible.new(4, 5, "Pidgey", false) }
    $game_map = Struct.new(:events).new(events)
    $game_player = Struct.new(:x, :y).new(5, 5)
  end

  def teardown
    $game_map, $game_player = @was
    Object.send(:remove_const, :Game_PokeEvent)
    Object.send(:remove_const, :VisibleEncounterSettings)
    super
  end

  test "the one that starts after the player is said once, with where it is" do
    2.times { shown(CHASE, 5, 3) }
    dir = PokeAccess::Locator.dir_phrase(0, -2)
    wild = PokeAccess::I18n.t(:loc_wild, :name => "Rattata")
    assert_equal [[PokeAccess::I18n.t(:voe_chase, :name => wild, :dir => dir), false]], SpeakCapture.log
  end

  test "another animation, one on a calm Pokemon and one on bare ground say nothing" do
    shown(3, 5, 3)
    shown(CHASE, 4, 5)
    shown(CHASE, 9, 9)
    assert_empty SpeakCapture.log
  end

  private

  def shown(id, x, y); PokeAccess::AggressiveEncounters.animated(id, x, y); end
end
