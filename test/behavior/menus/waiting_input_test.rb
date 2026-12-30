# What an event waits for with nothing written about it, through the game's own calls: a button (Interpreter#command_105)
# and a number entered digit by digit (pbChooseNumber).
class WaitingInputTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    class Interpreter
      attr_accessor :index
      def command_105
        return false if @buttonInput
        @buttonInput = true
        $during.call(self)
        @buttonInput = false
        true
      end
    end

    class DigitEntry
      attr_accessor :number, :index
      def initialize; @number = 5; @index = 0; @digits_max = 2; end
    end

    def pbChooseNumber(_msgwindow, _params)
      win = DigitEntry.new
      PokeAccess::NumberEntry.on_digit_window(win)
      $during.call(win)
      win.number
    end
  RUBY

  PLAY = <<-'RUBY'
    def keys; [PokeAccess::Info.info_text, PokeAccess::Info.row_text]; end

    probe(:button) do
      event = Interpreter.new
      event.index = 4
      seen = nil
      $during = lambda { |i| i.command_105; seen = keys }
      lines = said { event.command_105 }
      [lines, seen]
    end

    probe(:number) do
      seen = nil
      $during = lambda { |_w| seen = keys }
      [PokeAccess::Info.while_shown("How many?", :message) { pbChooseNumber(nil, nil) }, seen]
    end

    probe(:owned) do
      PokeAccess::Info.map_owner(:waiting_test) { "Your hand: #{$hand}" }
      $hand = 1
      seen = []
      $during = lambda { |_w| seen.push(keys); $hand = 2; seen.push(keys) }
      PokeAccess::Info.while_shown("How many?", :message) { pbChooseNumber(nil, nil) }
      seen
    end
  RUBY

  profile "rejuvenation", WORLD, PLAY

  test "a wait for a button is on both keys and said once, behind what is being said" do
    line = PokeAccess::I18n.t(:ne_button_wait)
    assert_equal [[[line, false]], [line, line]], played(:button)
  end

  test "a number entered by digits is on T with its question, and with its column on Ctrl+T" do
    number, (info, row) = played(:number)
    assert_equal [5, "How many? 5"], [number, info]
    assert row.start_with?("How many? 5") && row.length > info.length, row
  end

  test "who holds T under the question goes on holding it, as it stands, and Ctrl+T has the question" do
    (first, row), (later, _row) = played(:owned)
    assert_equal ["Your hand: 1", "Your hand: 2"], [first, later]
    assert_includes row, "How many? 5"
  end
end
