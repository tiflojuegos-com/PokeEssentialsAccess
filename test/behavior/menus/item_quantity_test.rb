# The party and storage scenes use UIHelper's own quantity window, which paints x001 and updates the same window
# while the question is open. The mart's quantity prompt has its own lifecycle.
class ItemQuantityTest < PokeAccessTest
  Info = PokeAccess::Info
  Entry = PokeAccess::NumberEntry

  module Chooser
    def self.pbChooseNumber(_help, _text, _maximum)
      yield
    end
  end
  PokeAccess::UIHelperWrap.wrap(["pbChooseNumber"], "ItemQuantityTest::Chooser")

  test "both keys follow the quantity and return to the prior sheet and row on cancel" do
    Info.set_info(:text, "Pika", "Pika, level 8")
    Info.add_to_row("2 HP", :hp)
    window = Object.new
    question = "How many Potions do you want to use?"
    result = Chooser.pbChooseNumber(nil, question, 3) do
      assert_readback(question)
      Entry.on_text(window, "x001")
      assert_readback("#{question} 1")
      Entry.on_text(window, "x002")
      assert_readback("#{question} 2")
      Entry.on_text(window, "Pika")
      assert_readback("#{question} 2")
      0
    end
    assert_equal 0, result
    assert_equal "Pika", Info.info_text
    assert_equal "Pika, level 8. 2 HP", Info.row_text
    Entry.on_text(window, "x003")
    assert_equal "Pika, level 8. 2 HP", Info.row_text
  end

  test "a nested question and an exceptional exit restore the enclosing focus" do
    Info.set_info(:text, "Party", "Member")
    Chooser.pbChooseNumber(nil, "¿Cuántas?", 2) do
      assert_raises(RuntimeError) do
        Chooser.pbChooseNumber(nil, "How many?", 3) do
          Entry.on_text(Object.new, "x003")
          assert_readback("How many? 3")
          raise "Closed"
        end
      end
      Entry.on_text(Object.new, "x002")
      assert_readback("¿Cuántas? 2")
    end
    assert_equal "Party", Info.info_text
    assert_equal "Member", Info.row_text
  end

  private

  def assert_readback(line)
    assert_equal line, Info.info_text
    assert_equal line, Info.row_text
  end
end
