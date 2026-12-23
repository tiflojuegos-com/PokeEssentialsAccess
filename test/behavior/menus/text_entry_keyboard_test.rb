# TextEntry.with_keyboard_input: a modern mkxp-z starts with text input off, so a naming screen runs with
# Input.text_input on and the switch is turned back off after, raise or not; a switch already on, or none, is left alone.
# And the keyboard field's echo: a character the field takes, and the one a deletion takes away; and what the free-text
# field over a message already holds as it opens. A sign is said by its name, and nothing of a password box's text
# reaches the voice, the history, the painted strings or the session recording.

# The game's free-text field over a message, down to what it answers: the text it opened with, or what a test runs while
# it is up. The rest is the stock (passwordbox, maxlength, width) or Rejuvenation's (maxlength, width, past_texts,
# passwordbox).
def pbFreeText(_msgwindow, currenttext, *rest)
  up = TextEntryKeyboardTest.while_up
  up ? up.call(currenttext, rest) : currenttext
end

# The reader's wrap of the field, which core's own load made before the function existed.
eval(Harness.source(File.join(Harness::ROOT, "core", "menus", "text_entry.rb"))
            .match(/^PokeAccess::Hooks\.wrap_kernel\("pbFreeText".*?^end\n/m)[0], TOPLEVEL_BINDING, "text_entry.rb free text")

class TextEntryKeyboardTest < PokeAccessTest
  # The reader's file, whose keyboard field hooks a test binds to a stand-in field.
  ENTRY = File.join(Harness::ROOT, "core", "menus", "text_entry.rb")

  class << self
    # What runs while pbFreeText's field is up, given its text and its other arguments; nil answers the text at once.
    attr_accessor :while_up
  end

  test "echoes a character the field takes, not one a full field turns away" do
    with_field("1234", 5) do |field|
      field.insert("5")
      field.insert("7")
      assert_equal ["12345", [["5", true]]], [field.helper.text, SpeakCapture.log]
    end
  end

  test "names the character a deletion takes, the one before the cursor, a space as a space" do
    with_field("12 4", 5) do |field|
      field.helper.left
      field.delete
      field.delete
      assert_equal ["14", [[t(:te_deleted_char, :c => t(:te_space)), true], [t(:te_deleted_char, :c => "2"), true]]],
                   [field.helper.text, SpeakCapture.log]
    end
  end

  test "says a sign typed, deleted or gone over by its name, and a letter as itself" do
    with_field("", 9) do |field|
      ["a", ".", "(", "\u2026", "\u2665"].each { |c| field.insert(c) }
      field.update
      4.times { field.helper.left; field.update }
      field.delete
      assert_equal [["a", true], [t(:key_period), true], [t(:sgn_paren_open), true], [t(:sgn_ellipsis), true],
                    [t(:mk_heart), true], [t(:mk_heart), true], [t(:sgn_ellipsis), true], [t(:sgn_paren_open), true],
                    [t(:key_period), true], [t(:te_deleted_char, :c => "a"), true]], SpeakCapture.log
    end
  end

  test "says the end of the text where the caret has nothing under it, and nothing while it stays" do
    with_field("ab", 9) do |field|
      field.update
      field.update
      field.helper.left
      field.update
      field.helper.right
      field.update
      assert_equal [["b", true], [t(:te_end), true]], SpeakCapture.log
    end
  end

  test "names every sign of the letter grids in each language" do
    signs = PokeAccess::TextEntry::SIGNS.values.concat([:te_space, :key_asterisk])
    PokeAccess::I18n.available_languages.each do |code|
      missing = signs.reject { |k| PokeAccess::I18n.table(code)[k.to_s].to_s =~ /\A\p{L}/ }
      assert_empty missing, "in #{code}"
    end
  end

  test "a masked field says asterisks for what is typed, gone over and deleted" do
    with_field("Clave", 9) do |field|
      field.passwordChar = "*"
      field.insert("7")
      field.update
      field.helper.left
      field.update
      field.delete
      star = t(:key_asterisk)
      assert_equal [[star, true], [star, true], [t(:te_deleted_char, :c => star), true]], SpeakCapture.log
    end
  end

  test "a password box lets none of its text reach the voice, the history, the painted strings or the recording" do
    with_field("", 9) do
      { "the stock order" => [true, 32], "Rejuvenation's" => [32, 240, [], true] }.each do |order, rest|
        assert_empty places_kept(rest), order
      end
    end
  end

  test "a field that is no password box is kept in all of them" do
    with_field("", 9) do
      assert_equal [:history, :painted, :press, :recording, :voice], places_kept([false, 32]).sort
    end
  end

  test "a password box no longer hides once it closes, raise or not" do
    TextEntryKeyboardTest.while_up = lambda { |_text, _rest| raise "field blew up" }
    assert_raises(RuntimeError) { pbFreeText(nil, "", true, 20) }
    refute PokeAccess::TextEntry.hiding?
    PokeAccess::PaintCapture.note_shadow("Ruta 1")
    assert_includes PokeAccess::PaintCapture.recent, "shadow:Ruta 1"
  ensure
    TextEntryKeyboardTest.while_up = nil
  end

  test "a free-text field says what it already holds as it opens, queued behind the question" do
    assert_equal "Ruta del Lago", pbFreeText(nil, "Ruta del Lago", false, 20)
    assert_equal [[t(:nm_current, :t => "Ruta del Lago"), false]], SpeakCapture.log
  end

  test "an empty free-text field, or a password box, says nothing as it opens" do
    pbFreeText(nil, "", false, 20)
    pbFreeText(nil, "secreto", true, 20)
    assert_nothing_spoken
  end

  test "Rejuvenation's field, its password flag last, says what it holds unless it is a password box" do
    pbFreeText(nil, "Ruta del Lago", 20, 240, [], false)
    pbFreeText(nil, "secreto", 20, 240, [], true)
    assert_equal [[t(:nm_current, :t => "Ruta del Lago"), false]], SpeakCapture.log
  end

  test "says nothing for a deletion that takes nothing" do
    with_field("", 5) { |field| field.delete }
    assert_nothing_spoken
  end

  test "runs the screen untouched where the runtime has no text input switch" do
    assert_equal :named, PokeAccess::TextEntry.with_keyboard_input { :named }
  end

  test "turns text input on for the screen, where the runtime starts with it off" do
    with_text_input_switch(false) do |switch|
      assert_equal true, PokeAccess::TextEntry.with_keyboard_input { switch[:on] }
    end
  end

  test "turns text input back off after the screen, with one write each way" do
    with_text_input_switch(false) do |switch|
      PokeAccess::TextEntry.with_keyboard_input { :named }
      assert_equal [true, false], switch[:writes]
    end
  end

  test "hands back the screen's own value" do
    with_text_input_switch(false) do
      assert_equal :named, PokeAccess::TextEntry.with_keyboard_input { :named }
    end
  end

  test "leaves a switch the game already turned on as it is" do
    with_text_input_switch(true) do |switch|
      PokeAccess::TextEntry.with_keyboard_input { :named }
      assert_equal [[], true], [switch[:writes], switch[:on]], "no write, and the switch stays on"
    end
  end

  test "turns the switch back off when the screen raises" do
    with_text_input_switch(false) do |switch|
      assert_raises(RuntimeError) { PokeAccess::TextEntry.with_keyboard_input { raise "screen blew up" } }
      assert_equal [true, false], switch[:writes]
    end
  end

  test "takes a switch it cannot read, or one with no getter, as off" do
    [:raising, :none].each do |getter|
      with_text_input_switch(true, getter) do |switch|
        PokeAccess::TextEntry.with_keyboard_input { :named }
        assert_equal [true, false], switch[:writes], "a getter that is #{getter}"
      end
    end
  end

  private

  # The text the free-text field opens with and the letter typed into it, in letters nothing else of the mod writes.
  HELD = "\u0436\u044e"
  TYPED = "\u044f"

  # Where the mod kept any of the letters of a player's visit to the free-text field opened with HELD and the given
  # other arguments: the voice, the history, the painted strings, the session recording, or the press the recording
  # makes of a letter whose key also confirms.
  def places_kept(rest)
    recorder = PokeAccess::Recorder
    PokeAccess::PaintCapture.recent.clear
    SpeakCapture.clear
    history = PokeAccess::History.instance_variable_get(:@lines)
    history.clear
    recorder.start
    TextEntryKeyboardTest.while_up = lambda { |held, more| visit(held, more.include?(true)) }
    pbFreeText(nil, HELD, *rest)
    recorder.stop
    recording = File.read(recorder.path, :encoding => "UTF-8")
    kept = { :voice => SpeakCapture.lines, :history => history.map { |m| m.text }, :recording => [recording],
             :painted => PokeAccess::PaintCapture.recent }
    places = kept.keys.select { |place| kept[place].any? { |s| s =~ /[#{HELD}#{TYPED}]/ } }
    places.push(:press) if recording =~ /\tin\tconfirm$/
    places
  ensure
    recorder.stop
    File.delete(recorder.path) if recorder.path && File.exist?(recorder.path)
    TextEntryKeyboardTest.while_up = nil
  end

  # What a player does in the field as the games open it: its text painted before the mask goes on, a letter typed whose
  # key also confirms, a dump taken, the caret back over that letter, and a letter deleted.
  def visit(held, password)
    win = Window_TextEntry.new(held, 9)
    held.scan(/./m).each { |c| pbDrawShadowText(nil, 0, 0, 0, 0, c) }
    win.passwordChar = "*" if password
    confirming { PokeAccess::Recorder.sample }
    win.insert(TYPED)
    win.update
    PokeAccess::Recorder.snapshot([:diag_scene], "scene")
    win.helper.left
    win.update
    win.delete
    win.helper.text
  end

  # Runs the block with the game's confirm button pressed.
  def confirming
    was = Input.method(:trigger?)
    Input.define_singleton_method(:trigger?) { |b| b == Input::C }
    yield
  ensure
    Input.define_singleton_method(:trigger?, was)
  end

  # Runs the block with a stand-in keyboard field (field_class) holding text, at most max characters, bound by the
  # field's insert, delete and update hooks as boot binds them; yields it.
  def with_field(text, max)
    src = Harness.source(ENTRY)
    from = src.index(/^PokeAccess::Hooks\.after_hook\("Window_TextEntry", :insert\)/)
    hooks = src[from..-1][/\A.*?(?=^module PokeAccess)/m]
    Isolation.within do
      Harness.named(:Window_TextEntry => field_class) do
        eval(hooks, TOPLEVEL_BINDING, "text_entry.rb field hooks", src[0, from].count("\n") + 1)
        yield Window_TextEntry.new(text, max)
      end
    end
  end

  # The keyboard field as the game writes it: Window_TextEntry over a CharacterEntryHelper, whose insert turns a
  # character away (false) once the text holds max, and whose delete takes the character before the cursor.
  def field_class
    helper = Class.new do
      attr_reader :text, :cursor
      attr_accessor :passwordChar
      def initialize(text, max); @text = text; @cursor = text.scan(/./m).length; @max = max; @passwordChar = ""; end
      def left; @cursor -= 1; end
      def right; @cursor += 1; end

      def insert(ch)
        chars = @text.scan(/./m)
        return false if chars.length >= @max
        @text = chars.insert(@cursor, ch).join
        @cursor += 1
        true
      end

      def delete
        chars = @text.scan(/./m)
        return false if chars.empty? || @cursor <= 0
        chars.delete_at(@cursor - 1)
        @text = chars.join
        @cursor -= 1
        true
      end
    end
    Class.new do
      attr_reader :helper
      define_method(:initialize) { |text, max| @helper = helper.new(text, max) }
      def passwordChar; @helper.passwordChar; end
      def passwordChar=(value); @helper.passwordChar = value || ""; end
      def active; true; end
      def update; end
      def insert(ch); @helper.insert(ch) ? true : false; end
      def delete; @helper.delete ? true : false; end
    end
  end

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # Runs the block with the stub Input given a text input switch that starts at initial and records each write;
  # yields its state ({:on, :writes}). The getter answers the switch, raises (:raising) or is absent (:none).
  def with_text_input_switch(initial, getter = :plain)
    switch = { :on => initial, :writes => [] }
    added = [:text_input=]
    Input.define_singleton_method(:text_input=) { |v| switch[:writes].push(v); switch[:on] = v }
    unless getter == :none
      added.push(:text_input)
      Input.define_singleton_method(:text_input) { getter == :raising ? raise("no switch to read") : switch[:on] }
    end
    yield switch
  ensure
    (added || []).each { |m| Input.singleton_class.send(:remove_method, m) }
  end
end
