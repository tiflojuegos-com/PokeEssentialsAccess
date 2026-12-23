# Loops of the GameData-era plugins' screens (loop_returns_test.rb has the mechanism and the older ones): the entry under
# the cursor said again, queued, once, after what the game opened over it, some of it by functions of its own.
class LoopReturnsGdTest < PokeAccessTest
  # A game's scene: each step of its loop runs on a frame of its own, then one more frame passes. tell is a message of
  # the game's, read as it opens, a return of MenuReturn's as it closes.
  class Scene
    def frame; Input.update; end

    def play(steps)
      steps.each do |step, *args|
        frame
        send(step, *args)
      end
      frame
    end

    def tell(text)
      PokeAccess::MenuReturn.enter!
      PokeAccess.speak(text, true)
      frame
    ensure
      PokeAccess::MenuReturn.leave!
    end

    def sprites; @sprites ||= {}; end
  end

  class List < Window_DrawableCommand
    def initialize(rows); super(rows); self.active = true; end
  end

  # The DexNav (pbDexnav), its box painted as the cursor moves.
  class Dexnav < Scene
    def initialize; @active_species = :PIDGEY; @is_grass = true; @cursor = 0; end
    def updateInfoBox; pbDrawTextPositions(nil, [["DexNav", 4, 8], ["Land", 12, 220], ["Water", 12, 44]]); end
    def pbDexnav(steps); updateInfoBox; play(steps); end
    def pbEndScene; end
  end

  test "the DexNav says its species again after its menu, without the captions it opened with" do
    log = played("tamas_dexnav", :PokemonDexNav_Scene => Dexnav) do |k|
      stand_in(PokeAccess::TamasDexNav, :species_lines => ["Pidgey", "Level 3"]) { k.new.pbDexnav([[:tell, "Registered."]]) }
    end
    assert_equal ["DexNav", false], [log[0][0][0, 6], log[0][1]]
    assert_equal [["Registered.", true], ["Pidgey. Level 3", false]], log[1..-1]
  end

  # The bag's party panels: a selection loop whose member has a menu of the scene's own, over a summary at times, and
  # items that change the panel before the message that tells it.
  class Bag < Scene
    Panel = Struct.new(:pokemon, :text)

    def initialize
      @activecmd = 0
      sprites["pokemon0"] = Object.new
      sprites["pokemon0"].instance_variable_set(:@pokemon, Poke.build(:name => "Chispa"))
    end

    def pbChoosePoke(steps); play(steps); end
    def pbChoosePokemon; end
    def pbChooseItem; end
    def pbUpdateAnnotation; end
    def pbShowCommands(text); PokeAccess.speak(text, true); frame; end
    def pbSummary; PokeAccess.speak("Summary", true); frame; end
    def menu; pbShowCommands("Chosen."); pbSummary; pbShowCommands("Chosen."); end
    def use; sprites["pokemon0"].instance_variable_set(:@text, "ABLE"); tell("Healed."); end

    # A level gained: its message, then the two panels of its figures, no frame between them.
    def level_up
      tell("Level 36!")
      pbTopRightWindow("HP +3")
      pbTopRightWindow("HP 90")
    end
  end

  test "the bag's party says the member again after its menu, however many screens it opened" do
    log = bag([[:menu]])
    assert_equal [["Chosen.", true], ["Summary", true], ["Chosen.", true], [log[0][0], false]], log[1..-1]
  end

  test "the bag's party says once a member an item changed under the message that tells it" do
    log = bag([[:use]])
    assert_equal [["Healed.", true], [log.last[0], false]], log[1..-1]
    assert_includes log.last[0], "ABLE"
  end

  test "the bag's party says the member again once a level's two panels are closed, not between them" do
    log = bag([[:level_up]])
    assert_equal [["Level 36!", true], ["HP +3", false], ["HP 90", false], [log[0][0], false]], log[1..-1]
  end

  # The raid database (pbRaidData): a filter's list, shown over the search panel and left as it was.
  class Raids < Scene
    def initialize
      @filter = List.new(%w[Any Fire])
      @filter.visible = false
      sprites["settings"] = List.new(["Search", "Type"])
      sprites["settings"].visible = true
      sprites["filter"] = @filter
    end

    def pbRaidData(steps); play(steps); end
    def filter; @filter.visible = true; frame; PokeAccess.speak("Any", true); @filter.visible = false; end
  end

  test "the raid database says the row a filter's list was opened from as it closes" do
    log = played("zud_raid_database", :RaidDataScene => Raids) { |k| k.new.pbRaidData([[:frame], [:filter]]) }
    assert_equal [["Any", true], ["Search", false]], log.last(2)
  end

  # The lair's map (lair_ChooseRoute), its lit way, and the prizes, their entry under an arrow.
  class Lair < Scene
    def initialize; @player = Struct.new(:x, :y).new(0, 0); sprites["background"] = @player; end
    def lair_ChooseRoute(steps); play(steps); end
    def pbSummary; PokeAccess.speak("Summary", true); frame; end
    def party; tell("What now?"); pbSummary; end
  end

  test "the lair's route says the way lit again after a No, and after its menu and the summary it opens" do
    log = played("zud_max_lair", :LairMapScene => Lair) do |k|
      stand_in(PokeAccess::ZudLairMap, :lit => 0, :ways => [0], :route_opening => "Corner", :path_line => "North",
                                       :publish_route => nil) { k.new.lair_ChooseRoute([[:tell, "This way?"], [:party]]) }
    end
    assert_equal [["Corner", false], ["This way?", true], ["North", false], ["What now?", true], ["Summary", true],
                  ["North", false]], log
  end

  class Tutor < Scene
    def pbTutorSelect(steps); play(steps); end
    def pbDrawTutorScreen(_left, _pk, _move); pbDrawTextPositions(nil, [["Learned all", 300, 80, 0]]); end
    def pbShowCommands(text); PokeAccess.speak(text, true); frame; end
    def draw(pk); pbDrawTutorScreen(1, pk, nil); end

    # A Yes, the wait after it and the message that tells what came of it.
    def teach
      tell("Teach?")
      pbWait(25)
      tell("Learned!")
    end
  end

  test "the lair's tutor keeps quiet in the wait between a Yes and what came of it, and says the panel after" do
    pk = Poke.build(:name => "Chispa")
    log = played("zud_max_lair", :MaxLairEventScene => Tutor) do |k|
      stand_in(PokeAccess::ZudLairMenus, :tutor_opening => nil) { k.new.pbTutorSelect([[:draw, pk], [:teach]]) }
    end
    assert_equal [["Teach?", true], ["Learned!", true], [log[0][0], false]], log[1..-1]
  end

  test "the lair's tutor says the member's panel again after its menu, though it paints none" do
    pk = Poke.build(:name => "Chispa")
    log = played("zud_max_lair", :MaxLairEventScene => Tutor) do |k|
      stand_in(PokeAccess::ZudLairMenus, :tutor_opening => nil) do
        k.new.pbTutorSelect([[:draw, pk], [:pbShowCommands, "Teach"]])
      end
    end
    assert_equal [["Teach", true], [log[0][0], false]], log[1..-1]
    assert_includes log[0][0], "Chispa"
  end

  # Arcky's region map (pbMapScene): the square under the cursor read each frame, and a message of the plugin's own.
  class ArckyMap < Scene
    def pbStartScene; end
    def pbEndScene; end
    def pbGetMapLocation(_x, _y); "Route 1"; end
    def pbGetMapDetails(_x, _y); ""; end
    def messageMap(text); PokeAccess.speak(text, true); Input.update; end
    def frame; super; pbGetMapLocation(1, 2); end
    def pbMapScene(steps); play(steps); end
  end

  test "Arcky's map says its square again after a No to a flight" do
    fresh = Class.new(ArckyMap)
    with_files("core/nav/region_map.rb", "plugins/arcky_region_map.rb", :named => { :PokemonRegionMap_Scene => fresh }) do
      SpeakCapture.clear
      fresh.new.pbMapScene([[:messageMap, "Fly to Route 1?"]])
      assert_equal [["Route 1", false], ["Fly to Route 1?", true], ["Route 1", false]], SpeakCapture.log
    end
  end

  # The radar over the encounter list (EncounterList_Screen): its legend drawn on a bitmap, and a message that repaints it,
  # changed or not, or repaints nothing.
  class LegendBitmap
    def draw_text(*_args); end
  end

  class Radar < Scene
    def initialize
      @sels = [:PIDGEY]
      @selidx = 0
      @index = 0
      @eLength = 1
      @text = "Pidgey"
      sprites["legend"] = Struct.new(:bitmap).new(LegendBitmap.new)
    end

    def update_legend; sprites["legend"].bitmap.draw_text(0, 6, 512, 22, @text); end
    def pin(text); tell("Pinned."); @text = text; update_legend; end
  end

  class RadarScreen
    def initialize(steps); @steps = steps; @scene = Radar.new; end
    def pbStartScreen; @scene.update_legend; @scene.play(@steps); end
  end

  test "the radar says its legend again, once, whether the message repainted it or not" do
    { [:tell, "Not seen."] => ["Not seen.", "Pidgey"], [:pin, "Pidgey"] => ["Pinned.", "Pidgey"],
      [:pin, "Pidgey, pinned"] => ["Pinned.", "Pidgey, pinned"] }.each do |step, (said, legend)|
      log = played("buscasalvaje", :EncounterList_Screen => RadarScreen, :EncounterList_Scene => Radar) do |k, _s|
        k.new([step]).pbStartScreen
      end
      place = log[0][0].sub("Pidgey", "")
      assert_equal [[said, true], ["#{legend}#{place}", false]], log[1..-1], step.inspect
    end
  end

  # PokeSearch's search button: refused with a message, or the search run, which closes the panel.
  class Search < Scene
    def initialize; @index_ver = 1; @index_hor = 0; end
    def drawPresent; end
    def pbStartScene; end
    def startSearch(found); tell("Hm."); @disposed = found; end
  end

  test "PokeSearch says its button again after a refusal, and not after a search" do
    button = PokeAccess::I18n.t(:psrch_search)
    { false => [[button, false]], true => [] }.each do |found, after|
      log = played("pokesearch", :PokeSearch_Scene => Search) do |k|
        scene = k.new
        scene.drawPresent
        scene.startSearch(found)
      end
      assert_equal [[button, true], ["Hm.", true]] + after, log, "found: #{found}"
    end
  end

  # The hacking circuit's question of giving up.
  class Circuit < Scene
    def pbScenePlay(answers); answers.each { |a| pbShowCommandsCustom("Give up?", a) }; end
    def pbShowCommandsCustom(_text, answer); answer; end
  end

  test "the circuit says its node again after a No to giving up" do
    { 1 => ["Node"], 0 => [] }.each do |answer, after|
      log = played("hacking_minigame", :HackingGame_Scene => Circuit) do |k|
        stand_in(PokeAccess::HackingMinigame, :node_line => "Node") { k.new.pbScenePlay([answer]) }
      end
      assert_equal ["Give up?"] + after, log.map { |line, _i| line }, "answer #{answer}"
    end
  end

  # The berry selector (pbChooseItem), called again after each berry's menu.
  class Berries < Scene
    def initialize; sprites["itemlist"] = List.new(["Oran, 3", "Pecha, 1"]); end
    def drawSelectedBerries; end
    def pbChooseItem; sprites["itemlist"].update; end
  end

  test "the berry selector says its row again after a berry's menu" do
    log = played("berrydex", :ChooseBerryMultiple_Scene => Berries) do |k|
      scene = k.new
      scene.pbChooseItem
      PokeAccess.speak("Choose it?", true)
      scene.pbChooseItem
    end
    assert_equal [["Oran, 3", false], ["Choose it?", true], ["Oran, 3", false]], log
  end

  # The Roulette of Consonancia (main), whose box is said only when it changes.
  class Bridge < Scene
    def drawMultiplier; pbDrawTextPositions(nil, [["x4", 0, 0, 0]]); end
    def main(steps); drawMultiplier; play(steps); end
    def spin(leaves); tell("Lost."); drawMultiplier; tell("Play on?"); @exit = leaves; end
  end

  test "Consonancia's roulette says its bet again when the player plays on, and not when they leave" do
    { false => [["Bet", false]], true => [] }.each do |leaves, after|
      mod = Module.new
      mod.const_set(:Scene, Class.new(Bridge))
      with_files("plugins/fl_roulette_bridge.rb", :named => { :Roulette => mod }) do
        SpeakCapture.clear
        stand_in(PokeAccess::FLRouletteBridge, :bet_text => "Bet", :played_text => nil, :balls_text => nil) do
          mod.const_get(:Scene).new.main([[:spin, leaves]])
        end
        assert_equal [["Bet", true], ["Lost.", true], ["Play on?", true]] + after, SpeakCapture.log, "leaving: #{leaves}"
      end
    end
  end

  # The newer controls screen (main): a row's menu runs in the list's own update, and a key may be waited for after it.
  class Controls < Scene
    class Rows < List
      attr_accessor :waiting, :step
      def reading_input?; @waiting; end
      def item_description; ""; end
    end

    def initialize
      sprites["controlwindow"] = Rows.new(%w[Up Down])
      sprites["textbox"] = Struct.new(:text).new("")
    end

    def frame; super; sprites["controlwindow"].update; end
    def main(steps); play(steps); end
    def replace; tell("What to do?"); sprites["controlwindow"].waiting = true; end
    def rebind; tell("What to do?"); PokeAccess::FlSetControlsV2.rebound(sprites["controlwindow"], [[], []]); end
  end

  test "the newer controls screen says its row again after its menu, not while a key is waited for, and once if rebound" do
    { [:tell, "What to do?"] => [["Up", false]], [:replace] => [], [:rebind] => [["Up: W", true]] }.each do |step, after|
      mod = Module.new
      mod.const_set(:Scene, Class.new(Controls))
      with_files("plugins/fl_set_controls_v2.rb", :named => { :SetControls => mod }) do
        SpeakCapture.clear
        stand_in(PokeAccess::FlSetControlsV2, :keys => [[], []], :row => "Up: W") { mod.const_get(:Scene).new.main([step]) }
        assert_equal [["What to do?", true]] + after, SpeakCapture.log.drop(1), step.inspect
      end
    end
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

  def bag(steps)
    played("bag_screen_party", :PokemonBag_Scene => Bag) { |k| k.new.pbChoosePoke(steps) }
  end

  # Runs the block with these methods of a module answering these values.
  def stand_in(mod, answers)
    was = answers.keys.map { |m| [m, mod.method(m)] }
    answers.each { |m, value| mod.define_singleton_method(m) { |*_a| value } }
    yield
  ensure
    (was || []).each { |m, original| mod.define_singleton_method(m, original) }
  end
end
