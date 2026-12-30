# The mart's quantity prompt up to v19 (core/menus/shops.rb): the count in the bag pbChooseNumber writes as it opens,
# shown only when buying, is said once, queued after the amount the prompt starts on, itself queued behind the question.
class MartInBagTest < PokeAccessTest
  # Clears the prompt and the amount the number entry spoke last, module state the per-test reset leaves alone.
  def setup
    super
    PokeAccess::Shops.prompt_close
    PokeAccess::NumberEntry.forget
  end

  test "says the count in the bag after the prompt's first amount, queued" do
    in_prompt do |scene|
      PokeAccess.sprite(scene, "helpwindow").text = "How many Potions would you like?"
      window("In Bag:<r>5  ")
      window("x1<r>$ 200")
    end
    assert_equal [[amount(1, 200), false], ["In Bag: 5", false]], SpeakCapture.log
  end

  test "says the next amount alone" do
    in_prompt do
      window("In Bag:<r>5  ")
      num = window("x1<r>$ 200")
      SpeakCapture.clear
      num.text = "x2<r>$ 400"
    end
    assert_equal [[amount(2, 400), true]], SpeakCapture.log
  end

  test "the amount line is not taken for the count" do
    in_prompt do
      num = window("x1<r>$ 200")
      window("In Bag:<r>5  ")
      SpeakCapture.clear
      num.text = "x2<r>$ 400"
    end
    assert_equal [[amount(2, 400), true], ["In Bag: 5", false]], SpeakCapture.log
  end

  test "only the first window the prompt makes is the count" do
    in_prompt do
      window("In Bag:<r>5  ")
      window("Otra ventana")
      window("x1<r>$ 200")
    end
    assert_equal [[amount(1, 200), false], ["In Bag: 5", false]], SpeakCapture.log
  end

  test "a window left blank by its markup is not taken for the count" do
    in_prompt do
      window("<r>  ")
      window("In Bag:<r>5  ")
      window("x1<r>$ 200")
    end
    assert_equal [[amount(1, 200), false], ["In Bag: 5", false]], SpeakCapture.log
  end

  test "while selling the hidden count window is not said" do
    in_prompt do
      window("In Bag:<r>5  ", false)
      window("x1<r>$ 100")
    end
    assert_equal [[amount(1, 100), false]], SpeakCapture.log
  end

  test "a count no amount followed is dropped when the prompt closes" do
    in_prompt { window("In Bag:<r>5  ") }
    in_prompt { window("x1<r>$ 100") }
    assert_equal [[amount(1, 100), false]], SpeakCapture.log
  end

  test "outside the prompt no window is taken for the count" do
    window("In Bag:<r>5  ")
    window("x1<r>$ 100")
    assert_equal [[amount(1, 100), false]], SpeakCapture.log
  end

  test "once the prompt has closed no window is taken for the count" do
    in_prompt { window("x1<r>$ 100") }
    SpeakCapture.clear
    window("In Bag:<r>5  ")
    window("x2<r>$ 200")
    assert_equal [[amount(2, 200), false]], SpeakCapture.log
  end

  # The mart asks these questions in the scene's own loop over the item list.
  class Mart
    def pbConfirm(question); yield; false; end
    def pbDisplay(message, brief = false); yield; brief; end
    def pbDisplayPaused(message); yield; message; end

    def pbChooseNumber(question, item, maximum)
      count = Window_AdvancedTextPokemon.new("")
      count.text = "In Bag:<r>2"
      price = Window_AdvancedTextPokemon.new("")
      price.text = "x1<r>$ 300"
      yield
      price.text = "x5<r>$ 1500"
      yield
      0
    end
  end

  test "the info keys read the full confirmation and return to the item on No" do
    with_mart do |scene|
      question = "Potion, and you want 5. That will be $1500. OK?"
      answer = scene.pbConfirm(question) do
        assert_equal question, PokeAccess::Info.info_text
        assert_equal question, PokeAccess::Info.row_text
      end
      assert_equal false, answer
      assert_equal ["Potion", "Potion, $ 300"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
      assert_spoken_once(/and you want 5/)
    end
  end

  test "the info keys follow the current quantity and restore the row on cancel" do
    with_mart do |scene|
      prompt = "How many Potions?"
      step = 0
      result = scene.pbChooseNumber(prompt, 1, 5) do
        step += 1
        line = "#{prompt} #{step == 1 ? amount(1, 300) : amount(5, 1500)}"
        assert_equal line, PokeAccess::Info.info_text
        assert_equal "#{line}. In Bag: 2", PokeAccess::Info.row_text
      end
      assert_equal 2, step
      assert_equal 0, result
      assert_equal ["Potion", "Potion, $ 300"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
  end

  test "a count written after the first amount joins Ctrl+T too" do
    with_mart do |scene|
      PokeAccess::Info.while_shown("How many?") do
        PokeAccess::Shops.prompt_open(scene, "How many?")
        window("x1<r>$ 300")
        window("In Bag:<r>2")
        assert_equal "How many? #{amount(1, 300)}. In Bag: 2", PokeAccess::Info.row_text
      end
    end
  end

  test "each notice and question of the shop is on the info keys while it waits" do
    with_mart do |scene|
      [:pbConfirm, :pbDisplay, :pbDisplayPaused].each do |meth|
        scene.send(meth, "You have no more room.") do
          assert_equal ["You have no more room."] * 2, [PokeAccess::Info.info_text, PokeAccess::Info.row_text], meth.to_s
        end
      end
    end
  end

  test "a raised prompt restores the original item and does not keep watching later numbers" do
    with_mart do |scene|
      assert_raises(RuntimeError) { scene.pbChooseNumber("How many?", 1, 5) { raise "closed" } }
      window("x1<r>$ 100")
      assert_equal ["Potion", "Potion, $ 300"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
  end

  test "a points shop result replaces the selected row while visible" do
    with_files("core/menus/screen_messages.rb", "core/menus/shops.rb", named: { BattlePointShop_Scene: Mart }) do
      PokeAccess::Info.set_info(:text, "Potion", "Potion, 10 BP")
      result = "Here you are!"
      answer = Mart.new.pbDisplayPaused(result) do
        assert_equal result, PokeAccess::Info.info_text
        assert_equal result, PokeAccess::Info.row_text
      end
      assert_equal result, answer
      assert_equal "Potion, 10 BP", PokeAccess::Info.row_text
      assert_spoken_once(/Here you are/)
    end
  end

  test "the points shop's quantity is on the info keys with its question" do
    with_files("core/menus/screen_messages.rb", "core/menus/shops.rb", named: { BattlePointShop_Scene: Mart }) do
      PokeAccess::Info.set_info(:text, "Potion", "Potion, 10 BP")
      rows = []
      Mart.new.pbChooseNumber("How many?", 1, 5) { rows.push(PokeAccess::Info.info_text) }
      assert_equal ["How many? #{amount(1, 300)}", "How many? #{amount(5, 1500)}"], rows
      assert_equal ["Potion", "Potion, 10 BP"], [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
  end

  private

  def with_mart
    with_files("core/menus/screen_messages.rb", "core/menus/shops.rb", named: { PokemonMartScene: Mart }) do
      PokeAccess::Info.set_info(:text, "Potion", "Potion, $ 300")
      yield Mart.new
    end
  end

  # Runs the block with the mart's prompt open over a scene whose question goes to its helpwindow, as the hook on
  # pbChooseNumber holds it, and closes it after.
  def in_prompt
    scene = World.stub_scene(:@sprites => { "helpwindow" => Window_AdvancedTextPokemon.new("") })
    PokeAccess::Shops.prompt_open(scene)
    yield scene
  ensure
    PokeAccess::Shops.prompt_close
  end

  # A new engine text window (Window_AdvancedTextPokemon, whose text= the reader hooks) given text, hidden when shown
  # is false (the stub has no visible flag, so it counts as shown).
  def window(text, shown = true)
    w = Window_AdvancedTextPokemon.new("")
    def w.visible; false; end unless shown
    w.text = text
    w
  end

  # The amount line as the number entry says it.
  def amount(n, price)
    "#{n}, #{PokeAccess::I18n.t(PokeAccess::Config.money_label, :n => price)}"
  end
end
