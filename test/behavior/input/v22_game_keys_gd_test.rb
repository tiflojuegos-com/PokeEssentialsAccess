require "tmpdir"
require "fileutils"

# Essentials v22 binds five of its buttons to keys in Ruby (Input.input_to_keys over $PokemonSystem.controls) and
# leaves Z, L and R to mkxp-z: the mod reads those five's keys from the game (NativeKeys.game_table), so the hints say
# the key the player picked in the game's Options and the remapper knows what holds Shift; a game without that input
# (v21.1) goes by F1 and mkxp-z's defaults as before.
class V22GameKeysGdTest < PokeAccessTest
  NK = PokeAccess::NativeKeys
  Remap = PokeAccess::Remap
  KeyHints = PokeAccess::KeyHints
  RGSS = PokeAccess::KeyHints::RGSS_LETTERS

  # v22's fixed keyboard keys and pad buttons of the inputs it binds (DEFAULT_INPUT_MAPPINGS, 004_Input.rb), by its
  # button numbers: USE (C), BACK (B), ACTION (A), JUMPUP (X), JUMPDOWN (Y) and UP.
  FIXED = { 13 => [[:SPACE, :RETURN], []], 12 => [[:ESCAPE], []], 11 => [[:BACKSPACE], []], 14 => [[:PAGEUP], []],
            15 => [[:PAGEDOWN], []], 8 => [[:UP], [:LSTICK_UP, :RSTICK_UP]] }.freeze

  # What its Options start the player's own key and pad button on (DEFAULT_INPUT_MAPPINGS_REMAPPABLE).
  REMAPPABLE = { 13 => [:C, :A], 12 => [:X, :B], 11 => [:Z, :X], 14 => [:A, :LEFTSHOULDER],
                 15 => [:S, :RIGHTSHOULDER], 8 => [nil, :DPAD_UP] }.freeze

  # The keys the game gives each button it binds with those defaults, as virtual keys.
  DEFAULT_KEYS = { :c => [0x20, 0x0D, 0x43], :b => [0x1B, 0x58], :a => [0x08, 0x5A], :x => [0x21, 0x41],
                   :y => [0x22, 0x53] }.freeze

  # $PokemonSystem down to its controls, as v22's Options keep them.
  Options = Struct.new(:controls)

  test "each button the game binds has its fixed keys and the player's, and Z, L and R stay mkxp-z's" do
    assert_equal DEFAULT_KEYS, on_v22 { NK.game_table }
  end

  test "a key the player picks in the game's Options is read at once, a digit by its virtual key" do
    got = on_v22 do |controls|
      first = KeyHints.localize("[C] Usar", RGSS)
      controls[13] = [:V, :A]
      second = KeyHints.localize("[C] Usar", RGSS)
      controls[13] = [0x32, :A]
      [first, second, NK.game_table[:c]]
    end
    assert_equal ["[C] Usar", "[V] Usar", [0x20, 0x0D, 0x32]], got
  end

  test "before the game has its options, a button answers its fixed keys alone" do
    assert_equal [0x20, 0x0D], on_v22(nil) { NK.game_table[:c] }
  end

  test "the game's own keys go over F1's for the buttons it binds, and F1 still moves the ones it leaves" do
    f1 = [[13, 1, 8], [16, 1, 6]]
    v22 = with_mkxp(f1) { on_v22 { [KeyHints.localize("[C] Usar", RGSS), KeyHints.localize("[D] Menu", RGSS)] } }
    v21 = with_mkxp(f1) { us_layout { [KeyHints.localize("[C] Usar", RGSS), KeyHints.localize("[D] Menu", RGSS)] } }
    assert_equal [["[C] Usar", "[C] Menu"], ["[E] Usar", "[C] Menu"]], [v22, v21]
  end

  test "the remapper takes the game's keys for the buttons it binds and mkxp-z's for the rest" do
    got = with_mkxp(nil) do
      on_v22 do |controls|
        keys = Remap.native_buttons
        before = Remap.shift_button
        controls[11] = [:LSHIFT, :X]
        [keys[:a], keys[:z], before, Remap.shift_button]
      end
    end
    assert_equal [[0x08, 0x5A], Remap::MKXP_DEFAULT_KEYS[:z], nil, [:a, 0x10, [0x08]]], got
  end

  test "a game without v22's input gives no keys of its own, and the remapper and hints go as before" do
    got = with_mkxp(nil) { us_layout { [NK.game_table, NK.active?, Remap.native_buttons == Remap.mkxp_buttons] } }
    assert_equal [{}, false, true], got
  end

  private

  # The block's value with Input binding its buttons as v22's does and $PokemonSystem's controls at the Options'
  # defaults (none for nil), given those controls; keys read as a US keyboard has them, all put back after.
  def on_v22(controls = REMAPPABLE)
    mine = controls ? Hash[controls.map { |k, v| [k, v.dup] }] : nil
    was = $PokemonSystem
    $PokemonSystem = mine ? Options.new(mine) : nil
    Input.define_singleton_method(:input_to_keys) do |input|
      fixed = FIXED[input]
      ret = [fixed ? fixed[0].dup : [], fixed ? fixed[1].dup : []]
      own = $PokemonSystem && $PokemonSystem.controls[input]
      if own
        ret[0].push(own[0]) if own[0]
        ret[1].push(own[1]) if own[1]
      end
      (ret[0].empty? && ret[1].empty?) ? nil : ret
    end
    NK.reset
    us_layout { yield mine }
  ensure
    Input.singleton_class.send(:remove_method, :input_to_keys) if Input.respond_to?(:input_to_keys)
    $PokemonSystem = was
    NK.reset
  end

  # The block's value with Windows mapping no scan code through the keyboard layout, so keys read as a US keyboard has
  # them; put back after.
  def us_layout
    fake = Object.new
    fake.define_singleton_method(:call) { |*_args| 0 }
    real = NK::MVK
    NK.send(:remove_const, :MVK)
    NK.const_set(:MVK, fake)
    yield
  ensure
    NK.send(:remove_const, :MVK)
    NK.const_set(:MVK, real)
  end

  # The block's value with mkxp-z's data directory a fresh folder holding a keybindings.mkxp1 of [button, source type,
  # code] bindings (no file for nil); System put back as it was and what NativeKeys read forgotten after.
  def with_mkxp(bindings)
    dir = Dir.mktmpdir("v22-keys")
    if bindings
      words = [2, 1, bindings.length]
      bindings.each { |b, t, c| words.concat([t, c, 0, b]) }
      File.binwrite(File.join(dir, "keybindings.mkxp1"), words.pack("V*"))
    end
    made = !defined?(::System)
    Object.const_set(:System, Module.new) if made
    sc = ::System.singleton_class
    was = sc.instance_methods(false).include?(:data_directory) ? ::System.method(:data_directory) : nil
    ::System.define_singleton_method(:data_directory) { dir }
    NK.reset
    yield
  ensure
    if was
      ::System.define_singleton_method(:data_directory, was)
    elsif sc && sc.instance_methods(false).include?(:data_directory)
      sc.send(:remove_method, :data_directory)
    end
    Object.send(:remove_const, :System) if made && defined?(::System)
    FileUtils.rm_rf(dir) if dir
    NK.reset
  end
end
