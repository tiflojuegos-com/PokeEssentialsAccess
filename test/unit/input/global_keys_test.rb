# The keys of every scene (Keys.global_poll): which each one answers, which wait for what, and what the spoken status of
# Ctrl+Alt+F10 says, in the mod's language.
class GlobalKeysTest < PokeAccessTest
  Keys = PokeAccess::Keys

  test "the history keys go one message back and on, their ends with Ctrl and the views with Shift" do
    history = PokeAccess::History
    { [:hist_prev] => [:step, -1], [:hist_next] => [:step, 1],
      [:hist_prev, :ctrl] => [:to_end, -1], [:hist_next, :ctrl] => [:to_end, 1],
      [:hist_prev, :shift] => [:switch_category, -1], [:hist_next, :shift] => [:switch_category, 1] }.each do |keys, want|
      calls = calls_of(history, [:step, :to_end, :switch_category]) { pressing(*keys) }
      assert_equal [want], calls, keys.inspect
    end
  end

  test "the verbosity key takes the next scheme" do
    assert_equal [[:rotate_scheme]], calls_of(PokeAccess::Verbosity, [:rotate_scheme]) { pressing(:verbosity) }
  end

  test "the configuration key opens the menu, and is the game's while a menu of its own reads the keyboard" do
    opened = lambda { calls_of(PokeAccess::ConfigMenu, [:open]) { pressing(:config) } }
    assert_equal [[:open]], opened.call
    Keys.menu_lock!
    assert_equal [], opened.call, "under the lock"
    3.times { pressing }
    assert_equal [[:open]], opened.call, "once the lock runs out"
  end

  test "the other keys go on answering under a menu's lock" do
    Keys.menu_lock!
    assert_equal [[:step, -1]], calls_of(PokeAccess::History, [:step]) { pressing(:hist_prev) }
  end

  test "the coordinates key answers on the map and not in a battle" do
    said = lambda { calls_of(PokeAccess::Locator, [:announce_coords]) { pressing(:coords) } }
    assert_equal [[:announce_coords]], said.call
    PokeAccess::Battle.battle_started
    assert_equal [], said.call
  ensure
    PokeAccess::Battle.battle_ended
  end

  test "no key answers while a text is typed, nor with the mod off" do
    answers = lambda { calls_of(PokeAccess::History, [:step]) { pressing(:hist_prev) } }
    Keys.typing!
    assert_equal [], answers.call, "while typing"
    4.times { pressing }
    assert_equal [[:step, -1]], answers.call, "four frames after the last letter"
    with_ivar(Keys, :@enabled, false) { assert_equal [], answers.call, "with the mod off" }
  end

  test "with the mod off the readers of the screens are silent too, and the last line of dialogue is there once it is on" do
    with_ivar(Keys, :@enabled, false) { PokeAccess.say_dialogue("Hola, soy Erika.") }
    assert_equal [[], "Hola, soy Erika."], [SpeakCapture.lines, PokeAccess.last_dialogue]
  end

  test "switching the mod off shuts its menu, which would be left silent with the keys taken" do
    menu = PokeAccess::ConfigMenu
    f8 = PokeAccess::Keyboard::VK_F8
    closed = lambda do
      with_ivar(Keys, :@enabled, true) do
        calls_of(menu, [:close]) { swapping(Keys, :hotkey? => lambda { |key| key == f8 }) { Keys.toggle_poll } }
      end
    end
    assert_equal [], closed.call, "with no menu open"
    with_ivar(menu, :@active, true) { assert_equal [[:close]], closed.call }
  end

  test "the spoken status is said in the mod's language" do
    PokeAccess.speak("Poción")
    { :es => /\Aescena \w+\. mapa .+, 5, 5\. última línea: Poción/,
      :en => /\Ascene \w+\. map .+, 5, 5\. last line: Poción/ }.each do |lang, want|
      PokeAccess::Config.language = lang
      assert_match want, Keys.spoken_diag
    end
  end

  test "the spoken status counts the hooks that bound to nothing, and says nothing of them when there are none" do
    kept = PokeAccess::Hooks.missing.dup
    PokeAccess::Hooks.missing.replace(["Scene_Map#typo", "Scene_Map#other"])
    assert_match(/hooks sin atar: 2\z/, Keys.spoken_diag)
    PokeAccess::Hooks.missing.clear
    refute_match(/hooks/, Keys.spoken_diag)
  ensure
    PokeAccess::Hooks.missing.replace(kept)
  end

  private

  # One poll of the keys with these mod keys going down (:ctrl and :shift held), the game's window in front.
  def pressing(*names)
    swapping(Keys, :key => lambda { |name| names.include?(name) }, :focused? => lambda { true },
                   :hotkey? => lambda { |_f| false }, :ctrl_down? => lambda { names.include?(:ctrl) },
                   :shift_down? => lambda { names.include?(:shift) }) { Keys.global_poll }
  end

  # The calls the block makes to these methods of mod, as [method, arguments], which run nothing.
  def calls_of(mod, meths)
    calls = []
    swapping(mod, meths.to_h { |m| [m, lambda { |*args| calls.push([m, *args]); nil }] }) { yield }
    calls
  end

  # The block's value with these methods of mod answering as given, the real ones put back after.
  def swapping(mod, bodies)
    real = bodies.keys.to_h { |m| [m, mod.method(m)] }
    bodies.each { |m, body| mod.define_singleton_method(m, &body) }
    yield
  ensure
    real.each { |m, body| mod.define_singleton_method(m, body) }
  end

  def with_ivar(mod, name, value)
    was = mod.instance_variable_get(name)
    mod.instance_variable_set(name, value)
    yield
  ensure
    mod.instance_variable_set(name, was)
  end
end
