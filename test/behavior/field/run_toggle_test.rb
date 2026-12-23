# The map key that turns automatic running on and off in the v17 games whose running key is set to Toggle: said as it
# changes on the map, and taken in silence when it changes anywhere else or with another save.
class RunToggleTest < PokeAccessTest
  Global = Struct.new(:runtoggle)
  System = Struct.new(:runstyle)

  def setup
    super
    @was = [$PokemonGlobal, $PokemonSystem, $scene]
    $PokemonGlobal = Global.new(false)
    $PokemonSystem = System.new(1)
    $scene = Scene_Map.allocate
    PokeAccess::RunToggle.instance_variable_set(:@was, nil)
    PokeAccess::RunToggle.tick
    SpeakCapture.clear
  end

  def teardown
    $PokemonGlobal, $PokemonSystem, $scene = @was
    super
  end

  test "says automatic running as the key turns it on and off on the map" do
    flip(true)
    flip(false)
    assert_equal [:run_toggle_on, :run_toggle_off].map { |k| [PokeAccess::I18n.t(k), true] }, SpeakCapture.log
  end

  test "says it too with Vitro's mix of tap and hold, where a tap turns it" do
    $PokemonSystem.runstyle = 2
    flip(true)
    assert_equal [[PokeAccess::I18n.t(:run_toggle_on), true]], SpeakCapture.log
  end

  test "says nothing while it stays, off the map, or with the running key held to run" do
    PokeAccess::RunToggle.tick
    $scene = nil
    flip(true)
    $scene = Scene_Map.allocate
    PokeAccess::RunToggle.tick
    $PokemonSystem.runstyle = 0
    flip(false)
    assert_nothing_spoken
  end

  test "takes the state of a loaded save in silence" do
    $PokemonGlobal = Global.new(true)
    PokeAccess::RunToggle.tick
    assert_nothing_spoken
  end

  test "a game with no such key is asked by no exception, a frame's cost" do
    $PokemonGlobal = Object.new
    raised = 0
    TracePoint.new(:raise) { |_tp| raised += 1 }.enable { PokeAccess::RunToggle.tick }
    assert_equal 0, raised
    assert_nothing_spoken
  end

  private

  def flip(state)
    $PokemonGlobal.runtoggle = state
    PokeAccess::RunToggle.tick
  end
end
