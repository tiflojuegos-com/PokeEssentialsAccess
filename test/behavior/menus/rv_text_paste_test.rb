# Ctrl+V in the keyboard fields of Reborn and Rejuvenation (games/rv_common/text_paste_rv.rb), which sets the field's
# text whole: what was pasted, how many characters in a masked field, and the length it was cut to.
Harness.load_common("rv_common")

# A field over its helper, as both games' TextEntry.rb writes them.
class RvPasteField
  Helper = Struct.new(:text, :cursor)

  attr_reader :helper, :maxlength, :active
  attr_accessor :passwordChar

  def initialize(text, max, cursor = text.length)
    @helper = Helper.new(text, cursor)
    @maxlength = max
    @passwordChar = ""
    @active = true
  end

  def text; @helper.text; end
  def text=(value); @helper.text = value; end

  def insert(c)
    return false if text.length >= maxlength
    @helper.text = text[0...@helper.cursor] + c + text[@helper.cursor..-1]
    @helper.cursor += 1
    true
  end
end

# The keyboard field's frame: Ctrl+V pastes over the cursor and cuts what does not fit, then what was typed goes in.
class RvPasteKeyboard < RvPasteField
  attr_accessor :typed

  def update
    if Input.pressex?(:LCTRL) && Input.triggerex?(:V)
      self.text = text[0...helper.cursor] + Input.clipboard + text[helper.cursor..-1]
      helper.cursor += Input.clipboard.length
      if text.length > maxlength
        self.text = text[0...maxlength]
        helper.cursor = [helper.cursor, maxlength].min
      end
    end
    (@typed || "").each_char { |c| insert(c) }
  end
end

class RvTextPasteTest < PokeAccessTest
  test "a paste says the text it put in, cutting in, once" do
    assert_equal [[t(:te_pasted, :t => "Luna"), true]], pasting(RvPasteKeyboard.new("Sol ", 20), "Luna")
  end

  test "a paste in the middle of the text says only what was pasted" do
    assert_equal [[t(:te_pasted, :t => "bc"), true]], pasting(RvPasteKeyboard.new("ad", 20, 1), "bc")
  end

  test "a paste that does not fit says what went in and the length the field was cut to" do
    cut = t(:te_pasted_cut, :n => 6)
    assert_equal [["#{t(:te_pasted, :t => 'Lu')}. #{cut}", true]], pasting(RvPasteKeyboard.new("Sol ", 6), "Luna")
    SpeakCapture.clear
    assert_equal [["#{t(:te_pasted, :t => 'xy')}. #{cut}", true]], pasting(RvPasteKeyboard.new("abcdef", 6, 1), "xy"),
                 "what it pushed out of the end"
  end

  test "a paste into a full field, whose length stays, is not read as a move of its cursor" do
    field = RvPasteKeyboard.new("abcdef", 6, 1)
    PokeAccess::TextEntry.cursor_read(field)
    pasting(field, "xy")
    SpeakCapture.clear
    PokeAccess::TextEntry.cursor_read(field)
    assert_nothing_spoken
  end

  test "a masked field says how many characters were pasted, never which" do
    field = RvPasteKeyboard.new("", 20)
    field.passwordChar = "*"
    assert_equal [[t(:te_pasted_hidden, :n => 7), true]], pasting(field, "secreto")
  end

  test "a paste a full field turns away, and an empty clipboard, say nothing" do
    assert_equal [], pasting(RvPasteKeyboard.new("abc", 3), "de")
    assert_equal [], pasting(RvPasteKeyboard.new("abc", 9), "")
  end

  test "a typed v is no paste, nor is the text the field is given as it opens" do
    opened = lambda { |field| field.text = "ya" }
    typed = lambda { |field| field.typed = "v" }
    assert_equal [], pasting(RvPasteKeyboard.new("", 9), "Luna", [opened, typed])
  end

  private

  # What was said over a frame with Ctrl+V down on a field, with clip in the clipboard, and the one after; or, given
  # steps, over a frame after each, V alone down on the last.
  def pasting(field, clip, steps = nil)
    keys = steps ? {} : { :V => true, :LCTRL => true }
    input = { :triggerex? => lambda { |k| keys[k] ? true : false }, :pressex? => lambda { |k| keys[k] ? true : false },
              :clipboard => lambda { clip } }
    with_files("games/rv_common/text_paste_rv.rb") do
      Harness.named(:Window_TextEntry => RvPasteField, :Window_TextEntry_Keyboard => RvPasteKeyboard) do
        PokeAccess::TextPasteRV.bind
        with_input(input) do
          (steps || []).each do |step|
            step.call(field)
            keys[:V] = step.equal?(steps.last)
            field.update
          end
          field.update unless steps
          keys.clear
          field.typed = nil
          field.update
        end
      end
    end
    SpeakCapture.log.dup
  end

  # Runs the block with these answers of the game's Input in, the ones it had put back after.
  def with_input(answers)
    had = answers.keys.map { |name| [name, Input.respond_to?(name) ? Input.method(name) : nil] }
    answers.each { |name, answer| Input.define_singleton_method(name) { |*args| answer.call(*args) } }
    yield
  ensure
    had.each { |name, m| m ? Input.define_singleton_method(name, m) : Input.singleton_class.send(:remove_method, name) }
  end

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
end
