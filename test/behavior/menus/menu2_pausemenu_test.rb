# PokéLiberty's icon pause menus (plugins/menu2_pausemenu.rb, Menu2): entries [icon, label, function] drawn as icons
# only; the focused one named by its icon (the grid's label fields are copies), the circular menu's by the formula it
# confirms with, and said again, queued and once, when the menu takes the keys back from what an entry opened.
class Menu2PausemenuTest < PokeAccessTest
  ITEMS = [["bag", "Mochila", "openBag"], ["pokeball", "Equipo", "openParty"], ["trainer", "Mochila", "openTrainerCard"],
           ["save", "Mochila", "openSave"], ["exit", "Mochila", "exitMenu"]]

  test "the grid names the focused entry by its icon, not its copied label" do
    PokeAccess::Menu2Pause.focus(menu(2))
    assert_equal [[PokeAccess::I18n.t(:m2_trainer), true]], SpeakCapture.log
  end

  test "the circular menu names the entry it would confirm, also before the index wraps" do
    { 1 => :m2_exit, 0 => :m2_bag, -1 => :m2_party, 5 => :m2_bag }.each do |sel, key|
      SpeakCapture.clear
      PokeAccess::Menu2Pause.focus(menu(sel, :@angle_per_item => 72))
      assert_equal [PokeAccess::I18n.t(key)], SpeakCapture.lines, "@selected_item #{sel}"
    end
  end

  test "an icon the table does not know is named by its label" do
    PokeAccess::Menu2Pause.focus(World.stub_scene(:@items => [["quests", "Misiones", "openQuests"]], :@selected_item => 0))
    assert_equal ["Misiones"], SpeakCapture.lines
  end

  test "the same entry is said once until the cursor moves" do
    m = menu(0)
    2.times { PokeAccess::Menu2Pause.focus(m) }
    m.instance_variable_set(:@selected_item, 1)
    PokeAccess::Menu2Pause.focus(m)
    assert_equal [PokeAccess::I18n.t(:m2_bag), PokeAccess::I18n.t(:m2_party)], SpeakCapture.lines
  end

  # The grid's loop: a frame, the entry chosen in it, and the cursor redrawn unless the entry closed the menu.
  class Grid
    def initialize(selected = 1); @items = ITEMS; @selected_item = selected; end
    def redrawSelector; end
    def drawIcons; end

    def pbUpdate(entries)
      redraw
      entries.each do |entry, *args|
        Input.update
        send(entry, *args)
        return if @exit
        redraw
      end
      Input.update
      redraw
    end

    def redraw; redrawSelector; end
    def still; end

    def tell(text)
      PokeAccess.speak(text, true)
      Kernel.pbMessage(text)
    end

    # A talk of several messages, a wait and a window with a loop of its own between them.
    def talk
      tell("One.")
      tell("Two.")
      pbWait(4)
      tell("Three.")
      own_window
      tell("Four.")
    end

    def own_window
      PokeAccess.speak("Its own window", true)
      2.times { Input.update }
    end

    def save; tell("Saved."); @exit = true; Input.update; end

    # A screen held on its own, opened with no fade, with a message in it.
    def screen
      PokeAccess::MenuReturn.over(lambda { PokeAccess.speak("Its row", false) }) do
        tell("Inside.")
        Input.update
      end
    end
  end

  # The circular menu's loop, which redraws only as the ring turns.
  class Ring < Grid
    def initialize; super(0); @angle_per_item = 72; end
    def redraw; end
  end

  TALK = [["One.", true], ["Two.", true], ["Three.", true], ["Its own window", true], ["Four.", true]]

  test "after a talk of several messages the grid says its entry once, queued, and not between them" do
    assert_equal [[party, true]] + TALK + [[party, false]], run_menu(Grid) { |k| k.new.pbUpdate([[:talk]]) }
  end

  test "the grid says its entry after each entry that returns to it, and nothing once one closed it" do
    log = run_menu(Grid) { |k| k.new.pbUpdate([[:tell, "No."], [:still], [:tell, "No."], [:still], [:save], [:tell, "Never."]]) }
    assert_equal [[party, true], ["No.", true], [party, false], ["No.", true], [party, false], ["Saved.", true]], log
  end

  test "a screen held over the menu says its own row after a message in it, not the menu's entry" do
    log = run_menu(Grid) { |k| k.new.pbUpdate([[:screen]]) }
    assert_equal [[party, true], ["Inside.", true], ["Its row", false]], log
  end

  test "the circular menu, which does not redraw a still ring, says its entry too, unless the entry closed it" do
    bag = PokeAccess::I18n.t(:m2_bag)
    log = run_menu(Ring) { |k| k.new.tap(&:drawIcons).pbUpdate([[:tell, "No."]]) }
    assert_equal [[bag, true], ["No.", true], [bag, false]], log
    assert_equal [[bag, true], ["Saved.", true]], run_menu(Ring) { |k| k.new.tap(&:drawIcons).pbUpdate([[:save]]) }
  end

  private

  def party; PokeAccess::I18n.t(:m2_party); end

  # What the block says with the reader's file evaluated over this menu, given its class.
  def run_menu(scene)
    fresh = Class.new(scene)
    with_files("plugins/menu2_pausemenu.rb", :named => { :Menu2 => fresh }) do
      SpeakCapture.clear
      yield(fresh)
      SpeakCapture.log.dup
    end
  end

  # A Menu2 with its cursor on sel and any extra ivars.
  def menu(sel, extra = {})
    World.stub_scene({ :@items => ITEMS, :@selected_item => sel }.merge(extra))
  end
end
