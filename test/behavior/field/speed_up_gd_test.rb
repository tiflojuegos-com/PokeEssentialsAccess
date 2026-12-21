# The Speed Up plugin's key (plugins/speed_up.rb) through Input.update: a speed change made inside it off the free map,
# as in a battle, is said; an update that moves nothing, or a game without the plugin, says nothing.
require File.expand_path("turbo_cases", File.dirname(__FILE__))

class SpeedUpGdTest < PokeAccessTest
  test "says a press of the speed key in a battle, where the core stays silent" do
    with_speed_key do
      PokeAccess::Battle.battle_started
      update
      assert_equal [[speed_text(1.5), true]], update(1)
    end
  end

  test "says nothing for an update that moves nothing" do
    with_speed_key do
      PokeAccess::Battle.battle_started
      update
      assert_equal [], update
    end
  end

  test "says nothing in a game without the plugin's battles-only setting" do
    with_speed_key(false) do
      PokeAccess::Battle.battle_started
      update
      assert_equal [], update(1)
    end
  end

  private

  # The speed line for multiplier n, as said in Spanish.
  def speed_text(n)
    PokeAccess::I18n.t(:turbo_speed, :n => PokeAccess::I18n.number(n))
  end

  # Runs one Input.update whose innermost original first sets $GameSpeed to step (none for :none) and returns what was
  # said during it, as [text, interrupt] pairs.
  def update(step = :none)
    @steps.push(step) unless step == :none
    SpeakCapture.clear
    Input.update
    SpeakCapture.log.dup
  end

  # Runs the block on the free map with Consonancia's stage table ([1, 1.5, 2]), the speed index at 0, the plugin's
  # setting on the game's options unless installed is false, and the innermost Input.update standing in for the
  # plugin's: it takes the next queued step into $GameSpeed. Everything is put back after.
  def with_speed_key(installed = true)
    saved = [$scene, $GameSpeed]
    made = !Object.const_defined?(:PokemonSystem)
    Object.const_set(:PokemonSystem, Class.new) if made
    PokemonSystem.send(:attr_accessor, :only_speedup_battles) if installed
    inner = Input.method(:update__access_orig)
    steps = @steps = []
    Input.define_singleton_method(:update__access_orig) do |*_a|
      $GameSpeed = steps.shift unless steps.empty?
      :updated
    end
    TurboCases.stages([1, 1.5, 2])
    $scene = Scene_Map.new
    $GameSpeed = 0
    TurboCases.reset
    yield
  ensure
    Input.define_singleton_method(:update__access_orig, inner)
    [:only_speedup_battles, :only_speedup_battles=].each do |m|
      PokemonSystem.send(:remove_method, m) if installed && PokemonSystem.method_defined?(m)
    end
    Object.send(:remove_const, :PokemonSystem) if made
    PokeAccess::Battle.battle_ended
    $scene, $GameSpeed = saved
    TurboCases.stages(nil)
    TurboCases.reset
  end
end
