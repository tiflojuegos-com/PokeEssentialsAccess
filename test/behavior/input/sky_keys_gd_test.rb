# La Base de Sky 1.3's engine: its keybindings.mkxp1 in format 4, with the names of its extra actions after the
# header, read as the older format's bindings (core/input/native_keys.rb); and its turbo, Input::TURBO, an action of
# the engine on Alt, answered as the game's Alt by the remapper's Alt row and its Ctrl+Alt gestures (core/input/remap.rb).
class SkyKeysGdTest < PokeAccessTest
  NK = PokeAccess::NativeKeys
  Remap = PokeAccess::Remap
  KB = PokeAccess::Keyboard
  ALT = KB::VK_ALT
  Q = 0x51
  K = 0x4B

  # Input::TURBO as the engine numbers its first extra action under RGSS1 (64 on).
  TURBO = 64

  # Bindings as [button, source type, code]: A on G, B on Escape, C on Space and E, the turbo (extra action 64) on
  # the left Alt, a pad button on A; and the keys they give the standard buttons.
  BINDINGS = [[11, 1, 10], [12, 1, 41], [13, 1, 44], [13, 1, 8], [64, 1, 226], [11, 2, 3]].freeze
  KEYS = { :a => [0x47], :b => [0x1B], :c => [0x20, 0x45] }.freeze

  # The engine's Input methods the hooks fall back on, scripted to the rig's answer.
  ENGINE_KEYS = [:trigger__access_orig, :press__access_orig, :repeat__access_orig]

  test "a format 4 file is read past its extra actions' names, to the same keys of the standard buttons" do
    assert_equal KEYS, us_layout { NK.parse(sky_file(BINDINGS, %w[TURBO SEARCH]), nil) }
  end

  test "a format 4 file with no extra action, and one cut short within the names, are read too" do
    full = sky_file(BINDINGS, [])
    assert_equal [KEYS, {}], us_layout { [NK.parse(full, nil), NK.parse(sky_file(BINDINGS, %w[TURBO])[0, 60], nil)] }
  end

  test "an older file is still read from right after its header" do
    words = [3, 1, BINDINGS.length]
    BINDINGS.each { |b, t, c| words.concat([t, c, 0, b]) }
    assert_equal KEYS, us_layout { NK.parse(words.pack("V*"), nil) }
  end

  test "Sky's turbo is the Alt row's button, and an engine without it keeps the rows as they were" do
    before = Remap.chord_buttons.dup
    turbo = with_turbo { [Remap.sym_for_button(TURBO), Remap.sym_for_button(Input::ALT), Remap.chord_buttons - before] }
    assert_equal [[:alt, :alt, [TURBO]], nil, before], [turbo, Remap.sym_for_button(TURBO), Remap.chord_buttons]
  end

  test "while Ctrl and Alt are held for one of the mod's gestures, Sky's turbo reads as up, and the Alt left held too" do
    with_turbo do
      with_keys(:camera => nil) do
        engine_answers(true)
        key_frame(KB::VK_CONTROL, ALT)
        chord = [:trigger?, :press?, :repeat?].map { |m| Input.send(m, TURBO) }
        key_frame(ALT)
        held = Input.trigger?(TURBO)
        engine_answers(false)
        key_frame
        assert_equal [[false] * 3, false, false], [chord, held, Input.trigger?(TURBO)]
      end
    end
  end

  test "with an action on Alt plus a letter, as the free camera is, Sky's turbo waits for Alt let go alone" do
    with_turbo do
      with_keys(:camera => nil) do
        PokeAccess::Config.rebinds = { :x => KB.with_alt(K) }
        reads = [[[ALT], true], [[ALT, K], true], [[], false], [[ALT], true], [[], false]].map do |keys, engine|
          engine_answers(engine)
          key_frame(*keys)
          [Input.trigger?(TURBO), Input.trigger?(Input::ALT)]
        end
        assert_equal [[false, false], [false, false], [false, false], [false, false], [true, true]], reads
      end
    end
  end

  test "Sky's turbo follows the key the player gives the Alt row" do
    with_turbo do
      with_keys(:camera => nil) do
        PokeAccess::Config.rebinds = { :alt => Q }
        engine_answers(true)
        key_frame(ALT)
        on_alt = Input.trigger?(TURBO)
        key_frame
        key_frame(Q)
        assert_equal [false, true], [on_alt, Input.trigger?(TURBO)]
      end
    end
  end

  private

  # A keybindings.mkxp1 as Sky 1.3's engine writes it, format 4: the header, the count of extra actions and their
  # names in 32 bytes each, then [source type, code, unused, button] per binding, from [button, source type, code].
  def sky_file(bindings, names)
    words = [4, 1, bindings.length, names.length]
    entries = []
    bindings.each { |b, t, c| entries.concat([t, c, 0, b]) }
    words.pack("V*") + names.map { |n| n.ljust(32, "\0") }.join + entries.pack("V*")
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

  # Runs the block with the engine's Input holding TURBO, as Sky 1.3's engine declares it, and the remapper's lookups
  # built anew with it; without it, and built anew, after.
  def with_turbo
    Input.const_set(:TURBO, TURBO)
    forget_lookups
    yield
  ensure
    Input.send(:remove_const, :TURBO) if Input.const_defined?(:TURBO)
    forget_lookups
  end

  # Drops the remapper's memoised Input lookups.
  def forget_lookups
    [:@btn_int_map, :@int_sym_map, :@chord_buttons].each { |iv| Remap.instance_variable_set(iv, nil) }
  end

  # Runs the block with the keyboard and the engine's answers scripted (hold, engine_answers), the mod's keys changed
  # by changes (a nil key left out) and nothing rebound; all put back after.
  def with_keys(changes = {})
    @down = []
    @engine = false
    keys = PokeAccess::Config.keys
    PokeAccess::Config.keys = keys.merge(changes).reject { |_sym, code| code.nil? }
    rig = self
    KB::GAKS.define_singleton_method(:call) { |vk| rig.down?(vk) ? 0x8000 : 0 }
    sc = Input.singleton_class
    ENGINE_KEYS.each do |orig|
      sc.send(:alias_method, "pa_sky_real_#{orig}", orig)
      sc.send(:define_method, orig) { |*_args| rig.engine }
    end
    release_all
    yield
  ensure
    release_all
    [:@alt_was, :@alt_tap, :@alt_used].each { |state| Remap.instance_variable_set(state, nil) }
    ENGINE_KEYS.each do |orig|
      sc.send(:alias_method, orig, "pa_sky_real_#{orig}")
      sc.send(:remove_method, "pa_sky_real_#{orig}")
    end
    KB::GAKS.singleton_class.send(:remove_method, :call)
    PokeAccess::Config.keys = keys
  end

  public

  # Whether the scripted keyboard holds this virtual key down.
  def down?(vk)
    @down.include?(vk)
  end

  # What the engine's own button queries answer.
  attr_reader :engine

  private

  # What the engine's own button queries answer from now on.
  def engine_answers(value)
    @engine = value
  end

  # One frame with exactly these keys down: the keyboard's picture taken and the remapper's poll run.
  def key_frame(*vks)
    @down = vks
    KB.snapshot
    Remap.update
  end

  # Empties the rebinds and runs a frame, which releases every key the remapper holds.
  def release_all
    @down = []
    PokeAccess::Config.rebinds = {}
    KB.snapshot
    Remap.update
  end
end
