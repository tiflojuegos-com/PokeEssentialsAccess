# A screen with a loop of its own (MenuReturn.over, SceneWatcher's :again), once what it opened over itself has closed:
# the entry under its cursor is said again, queued, once, and nothing is when a line was not said over it or the screen
# is leaving. The mechanism, then each plugin's screen, its scene cut down to the loop and the calls the reader hooks.
class LoopReturnsTest < PokeAccessTest
  # A game's scene: each step of its loop runs on a frame of its own, then one more frame passes.
  class Scene
    def frame; Input.update; end

    def play(steps)
      steps.each do |step, *args|
        frame
        return if @leaving
        send(step, *args)
      end
      frame
    end

    # A question the player answers No, and a message: each read as it opens.
    def ask(text = "Sure?")
      PokeAccess.speak(text, true)
      Kernel.pbConfirmMessage(text)
    end

    def tell(text = "No.")
      PokeAccess.speak(text, true)
      Kernel.pbMessage(text)
    end

    def sprites; @sprites ||= {}; end
  end

  # The screens' lists: a command window whose update runs the row reader.
  class List < Window_DrawableCommand
    def initialize(rows); super(rows); self.active = true; end
  end

  test "what a loop opens over itself makes it due once, on the first frame it has the keys again" do
    calls = 0
    over(lambda { calls += 1 }) do
      Input.update
      Kernel.pbFadeOutIn { Kernel.pbMessage("inside"); Input.update } if Kernel.respond_to?(:pbFadeOutIn)
      pbFadeOutIn { Kernel.pbMessage("inside"); Input.update } unless Kernel.respond_to?(:pbFadeOutIn)
      assert_equal 0, calls, "nothing while a screen is up, nor before a frame passes"
      2.times { Input.update }
      assert_equal 1, calls
    end
  end

  test "a loop inside a fade counts from itself, and one inside another gives way to it and has its own return after" do
    heard = []
    pbFadeOutIn do
      over(lambda { heard.push(:outer) }) do
        Kernel.pbMessage("open the inner one")
        over(lambda { heard.push(:inner) }) do
          Input.update
          Kernel.pbMessage("in the inner one")
          Input.update
        end
        Input.update
      end
    end
    Kernel.pbMessage("after both")
    Input.update
    assert_equal [:inner, :outer], heard
  end

  test "a loop that ends in an error is held no more" do
    calls = 0
    assert_raises(RuntimeError) { over(lambda { calls += 1 }) { raise "closed" } }
    Kernel.pbMessage("later")
    Input.update
    assert_equal 0, calls
  end

  test "a line is due again only once said and with another said since, and then it is queued" do
    holder = Object.new
    refute PokeAccess::Cursor.again(holder, :row), "nothing read yet"
    PokeAccess::Cursor.announce(holder, :row, 1) { "Row" }
    refute PokeAccess::Cursor.again(holder, :row), "still the last thing said"
    PokeAccess.speak("Something else", true)
    assert PokeAccess::Cursor.again(holder, :row)
    SpeakCapture.clear
    2.times { PokeAccess::Cursor.announce(holder, :row, 1) { "Row" } }
    PokeAccess::Cursor.announce(holder, :row, 2) { "Next" }
    assert_equal [["Row", false], ["Next", true]], SpeakCapture.log
  end

  # Item Crafting (pbCraftItem): the recipes [item, [ingredient, count]] and the bag's counts behind the adapter; Perseida's
  # copy picks a recipe in a list, which redraws the one picked.
  class Bench < Scene
    def initialize
      @stock = [[1, [2, 1]], [3, [2, 2]]]
      @have = 4
      bench = self
      @adapter = Object.new
      @adapter.define_singleton_method(:getName) { |i| "Item#{i}" }
      @adapter.define_singleton_method(:getNamePlural) { |i| "Items#{i}" }
      @adapter.define_singleton_method(:getQuantity) { |_i| bench.instance_variable_get(:@have) }
      sprites["itemtext"] = Struct.new(:text).new("")
    end

    def pbCraftItem(steps)
      @index = 0
      @volume = 1
      refreshNumbers(@index, @volume)
      pbRedrawItem(@index, @volume)
      play(steps)
    end

    def refreshNumbers(_index, _volume); end

    def pbRedrawItem(index, volume)
      refreshNumbers(index, volume) if @switching
      sprites["itemtext"].text = "About #{index}."
      @switching = false
    end

    def craft; ask("Craft?"); @have -= 1; tell("Put away."); refreshNumbers(@index, @volume); end
    def pick(index); tell("Pick one."); @index = index; @switching = true; pbRedrawItem(@index, @volume); end
  end

  test "the crafting bench says its recipe again after a No, inside the fade it opens in" do
    log = played("item_crafting", :ItemCraft_Scene => Bench) { |k| pbFadeOutIn { k.new.pbCraftItem([[:ask, "Craft?"]]) } }
    assert_equal [["Craft?", true], [recipe(1, 4, 1), false]], log.drop(2), "past its opening"
  end

  test "the crafting bench says a recipe once when crafting changed its counts or the list picked another" do
    log = played("item_crafting", :ItemCraft_Scene => Bench) { |k| k.new.pbCraftItem([[:craft], [:pick, 1]]) }
    assert_equal [["Craft?", true], ["Put away.", true], [recipe(1, 3, 1), true], ["Pick one.", true],
                  [recipe(3, 3, 2), true], ["About 1.", false]], log.drop(2), "past its opening"
  end

  test "the crafting bench says the recipe again when its list is left on it" do
    log = played("item_crafting", :ItemCraft_Scene => Bench) { |k| k.new.pbCraftItem([[:pick, 0]]) }
    assert_equal [["Pick one.", true], [recipe(1, 4, 1), false]], log.drop(2), "past its opening"
  end

  # The wardrobe (pbMain), over its list of outfits.
  class Wardrobe < Scene
    class Outfits
      attr_reader :index
      def initialize; @outfits = %w[Normal Magma]; @outfit_selected = 0; @index = 1; end
    end

    def initialize(*_a); sprites["outfitlist"] = Outfits.new; end
    def pbMain(steps); frame; play(steps); end
  end

  test "the wardrobe says its row again after a No" do
    log = played("wardrobe", :WardrobeScene => Wardrobe) { |k| k.new.pbMain([[:tell, "Go with it?"]]) }
    assert_equal [["Magma", false], ["Go with it?", true], ["Magma", false]], log
  end

  # Anil's starter menu (pbSelectElement).
  class Starters < Scene
    def initialize; @options_to_use = [["Kanto", []], ["Johto", []]]; @index = 0; end
    def cursor_max_opcion; end
    def pbRedrawList; end
    def pbSelectElement(steps); play(steps); end
  end

  test "Anil's starter menu says its region again after a No" do
    log = played("misc_scripts_anil", :StarterMenu_Scene => Starters) { |k| k.new.pbSelectElement([[:tell, "These?"]]) }
    kanto = PokeAccess::I18n.t(:starter_region_only, :region => "Kanto")
    assert_equal [[kanto, false], ["These?", true], [kanto, false]], log
  end

  # The modular Pokemon selection (pbScene), whose card drawPage paints.
  class Carousel < Scene
    def initialize; @pokemon = Struct.new(:name).new("Bulbasaur"); @index = 0; end
    def drawPage; pbDrawTextPositions(nil, [[@pokemon.name, 46, 84, 0]]); end
    def pbScene(steps); drawPage; play(steps); end
  end

  test "the Pokemon carousel says its card again after a No" do
    log = played("modular_pokemon_selection", :ModularSelection_Scene => Carousel) { |k| k.new.pbScene([[:ask, "This one?"]]) }
    assert_equal [["Bulbasaur", false], ["This one?", true], ["Bulbasaur", false]], log
  end

  # The Unown notebook: clearing the word asks, inside clearWord.
  class Notebook < Scene
    def initialize; @selIdx = 1; sprites["form1"] = Object.new; end
    def moveCursor(_idx); end
    def addLetter(_idx); end
    def backspace; end
    def clearWord; ask("Clear it?") if $game_variables[UNOWN_WORD_VARIABLE].length > 0; end
  end

  test "the Unown notebook says its cell again after a No to clearing the word, and nothing with no word to clear" do
    with_unown("AB") do
      assert_equal [["Clear it?", true], ["B", false]], played("bloc_unown", :BlocUnownScene => Notebook) { |k| k.new.clearWord }
    end
    with_unown("") { assert_equal [], played("bloc_unown", :BlocUnownScene => Notebook) { |k| k.new.clearWord } }
  end

  # FL's Roulette (pbMain): a spin's messages, the box painted, then whether to play on.
  class Roulette < Scene
    def pbDrawMultiplier; pbDrawTextPositions(nil, [["x4", 0, 0, 0]]); end
    def pbDrawCredits; end
    def pbMain(steps); play(steps); end
    def pbEndSpin(leaves)
      tell("Lost.")
      pbDrawMultiplier
      ask("Play on?")
      @exit = leaves
    end
  end

  test "the roulette says its bet again when the player plays on, and not when they leave" do
    { false => [["Bet", false]], true => [] }.each do |leaves, after|
      log = played("fl_roulette", :RouletteScene => Roulette) do |k|
        stand_in(PokeAccess::FLRoulette, :bet_text => "Bet", :played_text => nil, :balls_text => nil, :landing => nil) do
          k.new.pbMain([[:pbEndSpin, leaves]])
        end
      end
      assert_equal [["Lost.", true], ["Bet", true], ["Play on?", true]] + after, log, "leaving: #{leaves}"
    end
  end

  # FL's Set the Controls (pbMain): the exit row's question and its refusal.
  class Controls < Scene
    def initialize
      sprites["controlwindow"] = List.new(%w[Up Exit])
      sprites["textbox"] = Struct.new(:text).new("")
    end

    def pbUpdate; sprites["controlwindow"].update; end
    def frame; super; pbUpdate; end
    def pbMain(steps); play(steps); end
  end

  test "the controls screen says its row again after a refusal to leave" do
    log = played("fl_set_controls", :PokemonControlsScene => Controls) { |k| k.new.pbMain([[:tell, "Fill them all."]]) }
    assert_equal [["Up", false], ["Fill them all.", true], ["Up", false]], log
  end

  # The gachapon (update), its three buttons from a stand-in and nothing beside its banner.
  class Gacha < Scene
    def initialize; @sel = 1; @banner_sel = 0; @banners = []; end
    def refresh; end
    def summaryWindow; end
    def rewardAnim(_picture, _stars); end
    def dispose; end
    def update(steps); refresh; play(steps); end
    def pull; tell("Pull?"); rewardAnim("Graphics/Items/POTION", 3); refresh; end
  end

  test "the gachapon says its button again after a No, and once after a pull" do
    log = played("magic_gachapon", :GachaScene => Gacha) do |k|
      gacha = PokeAccess::MagicGachapon
      stand_in(gacha, :buttons => %w[info pull], :button_label => "Pull", :counters => [], :reveal => nil) do
        k.new.update([[:tell, "Sure?"], [:pull]])
      end
    end
    assert_equal [["Pull", true], ["Sure?", true], ["Pull", false], ["Pull?", true], ["Pull", false]], log
  end

  # shiney570's starters: a frame of the choice, whose question a No gives back and a Yes closes the screen on.
  class Balls < Scene
    attr_accessor :takes
    def initialize
      @select = 2
      @data = { "pkmn_2" => Struct.new(:name).new("Chimchar") }
      sprites["select"] = Struct.new(:disposed?).new(false)
    end

    def gettinginput; pressBall if @press; end
    def pressBall; ask("Take it?"); sprites.clear if @takes; end
    def press; @press = true; gettinginput; @press = false; end
    def choose(steps); gettinginput; play(steps); end
  end

  test "the starter under the cursor is said again after a No, and not once one is taken" do
    { nil => [["Chimchar", false]], true => [] }.each do |takes, after|
      log = played("starter_selection", :PokemonStarterSelection => Balls) do |k|
        scene = k.new
        scene.takes = takes
        scene.choose([[:press]])
      end
      assert_equal [["Chimchar", true], ["Take it?", true]] + after, log, "taken: #{takes.inspect}"
    end
  end

  # The gender picker: accept moves @select to the confirm step, and a No puts it back.
  class Gender < Scene
    def initialize; @select = 2; end
    def main_method; end
    def input; return unless @accept; @select = 3; continue; end
    def continue; ask("Sure?"); @select = 2; end
    def pick; input; @accept = true; input; end
  end

  test "the gender under the cursor is said again after a No" do
    log = played("gender_selection", :PokemonGenderSelection => Gender) { |k| k.new.pick }
    boy = PokeAccess::I18n.t(:gsel_boy)
    assert_equal [[boy, true], ["Sure?", true], [boy, false]], log
  end

  # Ashen Frost's raise menu (betscene): a sum refused leaves the menu up, one taken ends it.
  class Poker < Scene
    def initialize; @select = 1; @raisevalue = 0; @betplaced = 0; end
    def updateselect; end
    def betscene(steps); updateselect; play(steps); end
    def bets; tell("Bets 5."); @betplaced = 1; end
  end

  test "the poker table's raise menu says its row again after a refusal, and not once the raise is taken" do
    { :tell => [["Row", false]], :bets => [] }.each do |step, after|
      log = played("poke_poker", :Pokepoker => Poker) do |k|
        stand_in(PokeAccess::PokePoker, :row_words => "Row", :publish => nil) { k.new.betscene([[step]]) }
      end
      assert_equal after, log.drop_while { |line, _i| line !~ /\A(No|Bets 5)\./ }.drop(1), "after #{step}"
    end
  end

  # The secret base's decorating (pbSelectTile), its cursor over the room.
  class Placing < Scene
    def initialize; @cursor_x = 3; @cursor_y = 4; @base = nil; end
    def pbUpdate; end
    def frame; super; pbUpdate; end
    def pbSelectTile(steps); play(steps); end
  end

  test "the decorating cursor says its tile again after a refusal" do
    log = played("secret_bases", :PlaceDecoration_Scene => Placing) { |k| k.new.pbSelectTile([[:tell, "Not here."]]) }
    assert_equal 3, log.length
    assert_equal [["Not here.", true], [log[0][0], false]], log[1..-1]
  end

  # The racecourse (pbStart), on its wager: the reader polled from the watcher.
  class Race < Scene
    def initialize; @process = 7; @continue = true; end
    def pbStart(steps); play(steps); end
  end

  test "the racecourse says its row again after a refusal" do
    log = played("racecourse", :RaceGame => Race) { |k| k.new.pbStart([[:frame], [:tell, "No coins."]]) }
    assert_equal [["No coins.", true], [PokeAccess::I18n.t(:rc_yes), false]], log.last(2)
  end

  private

  # What the block says with a plugin's file evaluated over these scenes, given their classes.
  def played(plugin, scenes)
    fresh = scenes.map { |name, scene| [name, Class.new(scene)] }.to_h
    with_files("plugins/#{plugin}.rb", :named => fresh) do
      SpeakCapture.clear
      yield(*fresh.values)
      SpeakCapture.log.dup
    end
  end

  # Runs the block with these methods of a module answering these values.
  def stand_in(mod, answers)
    was = answers.keys.map { |m| [m, mod.method(m)] }
    answers.each { |m, value| mod.define_singleton_method(m) { |*_a| value } }
    yield
  ensure
    (was || []).each { |m, original| mod.define_singleton_method(m, original) }
  end

  def over(again, &blk); PokeAccess::MenuReturn.over(again, &blk); end

  # A recipe's line: the item it makes and the one ingredient, had of needed.
  def recipe(item, have, need)
    part = PokeAccess::I18n.t(:craft_ingredient, :name => "Item2", :have => have, :need => need)
    PokeAccess::I18n.t(:craft_detail, :head => "Item#{item}", :list => part)
  end

  def with_unown(word)
    vars = $game_variables
    Object.const_set(:UNOWN_SHAPE, "ABCDEFGHIJKLMNOPQRSTUVWXYZ?!") unless Object.const_defined?(:UNOWN_SHAPE)
    Object.const_set(:UNOWN_WORD_VARIABLE, 69) unless Object.const_defined?(:UNOWN_WORD_VARIABLE)
    $game_variables = { UNOWN_WORD_VARIABLE => word }
    yield
  ensure
    $game_variables = vars
  end
end
