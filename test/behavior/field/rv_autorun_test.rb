# Automatic running in the engine Reborn, Rejuvenation and Desolation share (games/rv_common/autorun_rv.rb): said as its
# key changes it on the map, and taken in silence when a menu does.
Harness.load_common("rv_common")

class RvAutorunTest < PokeAccessTest
  Settings = Struct.new(:autorunning)

  def setup
    super
    @was = [$Settings, $scene]
    $Settings = Settings.new(0)
    $scene = Scene_Map.allocate
    PokeAccess::AutorunRV.instance_variable_set(:@state, nil)
    PokeAccess::AutorunRV.tick
    SpeakCapture.clear
  end

  def teardown
    $Settings, $scene = @was
    super
  end

  test "says automatic running as its key turns it off and on again on the map" do
    2.times { |i| $Settings.autorunning = 1 - i; PokeAccess::AutorunRV.tick }
    assert_equal [:rv_autorun_off, :rv_autorun_on].map { |k| [PokeAccess::I18n.t(k), true] }, SpeakCapture.log
  end

  test "says nothing while it stays, nor of a change made off the map" do
    PokeAccess::AutorunRV.tick
    $scene = nil
    $Settings.autorunning = 1
    PokeAccess::AutorunRV.tick
    $scene = Scene_Map.allocate
    PokeAccess::AutorunRV.tick
    assert_equal [], SpeakCapture.log
  end
end
