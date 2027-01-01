# The Hero Legacy profile loaded whole, over doubles with the shape of its scripts: the speaker a message's portrait
# shows, the locator's names for its German editor names, the trainer card's medals, the donated eggs, the bag's search
# and the quest page's date. In a process of its own, since its overrides would reach every other test here.
class HerolegacyProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    LANGUAGES = [["English", "english"], ["Deutsch", "deutsch"], ["French", "french"]]
    $PokemonSystem = Struct.new(:language).new(0)
    module MessageTypes; TRAINER_NAMES = 14; end
    def pbGetMessageFromHash(_type, text); { "Hop" => ["Hop", "Hop", "Nabil"] }.fetch(text, [text] * 3)[$PokemonSystem.language]; end

    module HLTrainerMedals
      STORY_MEDALS = [:AOROA_CHAMPION, :HERO_LEGACY, :QUEST_MASTER, :NATIONAL_DEX]
      ACHIEVEMENT_MEDALS = [:STEPS, :DEV_CHALLENGER]
      class << self
        attr_accessor :won, :file
        def story_medal_unlocked?(m); won.include?(m); end
        def achievement_medal_unlocked?(m); won.include?(m); end
        def trainer_card_filename; file; end
      end
    end
    module Achievements; def self.list; { "STEPS" => { "name" => "Walker" } }; end; end

    # The map's interpreter, the main one, takes up each event; a common event it calls gets one of its own.
    class Interpreter
      def initialize(depth = 0, main = false); @depth, @main = depth, main; end
      def setup(list, event_id, map_id = nil); @list, @event_id, @map_id = list, event_id, map_id; end
    end

    class PokemonBag_Scene
      def initialize(text = nil); @search_text = text; end
      def pbRefreshIndexChanged(line = ""); pbDrawTextPositions(nil, [["Items", 94, 180], [line, 6, 4]]); end
      def pbRefreshSearchFilter; end
    end
    BagWindow = Struct.new(:index) do
      def pocket; 1; end
    end
    class BerryPlantWeedSprite; end

    # Arcky's region map: the bottom bar, the species grid, a quest's card and a list over the map.
    def getFormattedText(_bitmap, _x, _y, _w, _h, text, *_a); text; end
    class MapBottomSprite
      attr_reader :mapname, :maplocation, :previewName
      def mapname=(v); @mapname = v; end
      def maplocation=(v); @maplocation = v; end
      def previewName=(v); @previewName = v[0]; end
    end
    class PokemonRegionMap_Scene
      GridIcon = Struct.new(:species, :tone, :color)
      Gray = Struct.new(:gray)
      def initialize
        @sprites = { "mapbottom" => MapBottomSprite.new }
        @list = [:PIKACHU, :MEW]
        @encSprites = [GridIcon.new(:PIKACHU, Gray.new(0)), GridIcon.new(nil, Gray.new(0))]
        @mode = 2
        @mapX = @mapY = 1
      end
      def bar; @sprites["mapbottom"]; end
      def pbStartScene; end
      def updateSpeciesInfo(i, _page = 0); bar.mapname = "Pikachu" if i == 0; end
      def grid(i); updateSpeciesInfo(i); bar.maplocation = "Species #{i + 1}/2"; end
      # A square with several quests: the list's question, the name of the one chosen on the bar, then its card.
      def showQuestInformation(_last)
        getFormattedText(nil, 0, 0, 0, 0, "Which quest would you like to view info about?")
        bar.previewName = ["Quest: Lost Skiddo", 90]
        ["Find it", "Route 24"].each { |text| getFormattedText(nil, 0, 0, 0, 0, text) }
      end
      def showCommandsMap(*_a); bar.maplocation = "Route 9"; end
    end
    GameData::Species.define_singleton_method(:try_get) { |id| new(id) }
  RUBY

  PLAY = <<-'RUBY'
    PokeAccess::GameLang.define_singleton_method(:message_file?) { |_f| true }
    dex = { 672 => :SKIDDO, 609 => :CHANDELURE, 58 => :GROWLITHE, 201 => :UNOWN }
    optional = PokeAccess::Data.method(:optional)
    PokeAccess::Data.define_singleton_method(:optional) do |name, *args|
      name == :national_species ? dex[args[0]] : optional.call(name, *args)
    end
    PokeAccess::Locator.define_singleton_method(:sheet_file?) { |_g| true }
    LANGS = { :en => 0, :de => 1, :fr => 2 }
    def speaking(code)
      $PokemonSystem.language = LANGS[code]
      yield
    ensure
      $PokemonSystem.language = 0
    end
    def cast; PokeAccess::HeroLegacyCast; end
    MAP_INTERPRETER = Interpreter.new(0, true)
    def leads(*messages); talk(40, 1, *messages); end
    def talk(event_id, map_id, *messages)
      MAP_INTERPRETER.setup([], event_id, map_id)
      messages.map { |m| cast.lead(m) }
    end

    def placed(name, sheet, list = [], trigger = 0)
      ev = World.touch(:id => 40, :x => 3, :y => 3, :sprite => sheet, :trigger => trigger,
                       :list => list.map { |s| TestCmd.new(355, [s]) })
      ev.instance_variable_set(:@name, name)
      ev.define_singleton_method(:name) { name }
      ev.define_singleton_method(:trigger) { trigger }
      ev
    end
    def named(name, sheet, list = []); PokeAccess::Locator.own_name(placed(name, sheet, list)); end
    def shown(name, sheet, list = []); PokeAccess::HeroLegacyNaming.name(placed(name, sheet, list)); end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:languages) { LANGS.keys.map { |l| speaking(l) { PokeAccess::GameLang.code } } }
    probe(:leads) { leads('\f[Barry1]Hi!', '\f[Barry2]Again.', '\f[Silber1]Hm.', "No face.", '\f[Silber1]Back.') }
    probe(:talks) { [talk(5, 7, '\f[Barry1]Hi!'), talk(5, 7, '\f[Barry1]Hi!'), talk(5, 8, '\f[Barry1]Hi!')] }
    probe(:common_event) do
      talk(5, 7, '\f[Barry1]Hi!')
      Interpreter.new(1).setup([], 5)
      cast.lead('\f[Barry2]Again.')
    end
    probe(:lead_french) { speaking(:fr) { leads('\f[Barry1]Salut!') } }
    probe(:battle_table) { speaking(:fr) { cast.name("Hop") } }
    probe(:own_led) { leads('\f[Ziva4]???: Be greeted.', '\f[Ziva4]Ziva: My name is Ziva.', '\f[Silber1]\c[1]Silver: Hm.') }
    probe(:intro) { leads('\f[introBoy]Hello.') }

    probe(:notes) { ["Serena 2", "Amalia9", "Roy nach Sieg", "Martin vor Haus", "Rätseltyp Johannes"].map { |n| named(n, "NPC 1") } }
    probe(:cast_names) { speaking(:fr) { ["Silber", "Dr. Schrittritt"].map { |n| named(n, "NPC 1") } } }
    probe(:fillers) { ["Käfertyp", "Vortrainer 2", "Kampfbeginn", "Drachenprofi", "Profi"].map { |n| named(n, "trainer_BUGCATCHER") } }
    probe(:update_note) { PokeAccess::Locator.target_name(placed("Update Erik nach 2.3.2", "NPC 126")) }
    probe(:german_things) do
      speaking(:en) do
        [["Inschrift size(5,1)", ""], ["Schwimmer", "NPC 167"], ["Eigene Tür", "doors1"], ["Arena Tür", "doors6"],
         ["Schiebetür", "doors3"]].map { |name, sheet| PokeAccess::Locator.target_name(placed(name, sheet)) }
      end
    end
    probe(:german_only) { [:en, :de].map { |l| speaking(l) { named("Tochter", "NPC 1") } } }
    probe(:unseen) { ["Kryppuk", "Latias"].map { |n| named(n, "") } }
    probe(:roles) { [["Postbotin", "NPC 1"], ["Mart", "NPC 1"], ["Tausch - Basic", "NPC 1"]].map { |a| shown(*a) } }
    probe(:species) { [["Mähikel", "672"], ["Skelabra", "609s"], ["Koa", "058s"], ["Icognito R", "201_17"]].map { |a| shown(*a) } }
    probe(:things) do
      [["Feuer-Statue", "Object_Statue_Jeanot_Fire"], ["Yveltal Kokon", "statue_yveltalcocon"], ["EV001", "statue_regice"],
       ["EV002", "Statue_Champs"], ["Vending machine 2", ""], ["Alte Krone", "object_relic_objects"], ["EV2", "Item012"]].map { |a| shown(*a) }
    end
    probe(:glitters) { [shown("Sparkle", "Object_Sparkle"), shown("Mew", "Object_Sparkle", ["WildBattle.start(:MEW, 50)"])] }
    probe(:trees) do
      [shown("Aprikoko Blau", "apricorntree_blue_left"), shown("Aprikoko Blau", "apricorntree_black_front")]
    end
    probe(:spots) do
      was = PokeAccess::Config.name_items
      begin
        [[true, true], [true, false], [false, true]].map do |on, assist|
          PokeAccess::Config.name_items = on
          PokeAccess::Config.puzzle_assist = assist
          [["Knolle", :ABSORBBULB], ["Abysszahn", :DEEPSEATOOTH]].map { |n, item| shown(n, "", ["pbReceiveItem(:#{item})"]) }
        end
      ensure
        PokeAccess::Config.name_items = was
        PokeAccess::Config.puzzle_assist = false
      end
    end
    probe(:people) { [["Gegner", "trainer_TRAINER_Barry"], ["EV022", "Professor Oak"], ["EV2", "NPC Sitting 3"]].map { |a| shown(*a) } }
    probe(:townsfolk) do
      ["NPC 49", "NPC 96", "NPC 6", "NPC 06", "NPC Sitting 6", "NPC 126"].map do |sheet|
        PokeAccess::Locator.target_name(placed("EV002", sheet, ["x"]))
      end
    end
    probe(:takes_away) do
      info = Struct.new(:name)
      PokeAccess::Locator.instance_variable_set(:@mapinfos, 481 => info.new("Kampfhalle"))
      leave = [TestCmd.new(101, ["Hop in."]), TestCmd.new(201, [0, 481, 5, 5, 0, 0]), TestCmd.new(0, [])]
      page = TestPage.new(:trigger => 2, :sprite => "NPC 7", :list => leave)
      ev = TestGameEvent.new(:id => 57, :x => 5, :y => 5, :name => "Handwerker", :pages => [page], :active_page => page)
      World.next_frame
      PokeAccess::Locator.clear_verdicts
      PokeAccess::Locator.target_name(ev)
    end
    probe(:strangers) do
      ['\f[Ziva4]\c[1]???: Be greeted.', '\f[Ziva4]Hello.'].map do |text|
        ev = placed("Ziva", "NPC 7")
        ev.instance_variable_set(:@list, [TestCmd.new(101, [text])])
        PokeAccess::Locator.target_name(ev)
      end
    end
    probe(:hidden) do
      naming = PokeAccess::HeroLegacyNaming
      [placed("Kerze", "Object_Candle", ["x"], 4), placed("Wall left", "elevatorwall"), placed("Barry", "NPC 1")].map { |ev| naming.decor?(ev) }
    end
    probe(:parked) do
      was = [$game_map.map_id, $game_map.width]
      $game_map.map_id, $game_map.width = 213, 45
      begin
        [[6, 20, 0], [6, 20, 9], [7, 20, 0]].map do |id, x, y|
          PokeAccess::HeroLegacyNaming.parked?(TestGameEvent.new(:id => id, :x => x, :y => y, :name => "EV", :pages => [TestPage.new(:sprite => "NPC 06")]))
        end
      ensure
        $game_map.map_id, $game_map.width = was
      end
    end

    probe(:card) do
      HLTrainerMedals.won = [:AOROA_CHAMPION, :STEPS, :DEV_CHALLENGER]
      HLTrainerMedals.file = "card_1"
      full = PokeAccess::HeroLegacyCard.line
      HLTrainerMedals.won = []
      HLTrainerMedals.file = "card"
      [full, PokeAccess::HeroLegacyCard.line]
    end

    Egg = Struct.new(:species, :name) do
      def egg?; true; end
      def shiny?; true; end
      def gender; 1; end
      def male?; false; end
      def female?; true; end
    end
    probe(:eggs) do
      temp = $game_temp
      $game_temp = Struct.new(:hero_legacy_egg_preview).new(true)
      begin
        on = PokeAccess::UIV21.party_member(Egg.new(:EEVEE, "Egg"))
        $game_temp.hero_legacy_egg_preview = false
        plain = PokeAccess::UIV21.party_member(Egg.new(:EEVEE, "Egg")) == PokeAccess::Party.egg_word(Egg.new(:EEVEE, "Egg"))
        real = PokeAccess::Data.method(:species_name)
        PokeAccess::Data.define_singleton_method(:species_name) { |*_a| "Nidoran♀" }
        signed = PokeAccess::HeroLegacyEggs.line(Egg.new(:NIDORANfE, "Egg"))
        PokeAccess::Data.define_singleton_method(:species_name, real)
        [on, plain, signed.count("♀")]
      ensure
        $game_temp = temp
      end
    end

    probe(:region_map) do
      scene = PokemonRegionMap_Scene.new
      PokeAccess::TownMap.opened(scene)
      grid = [0, 1].map { |i| said { scene.grid(i) } }
      quest = said { 2.times { scene.bar.previewName = ["Lost Skiddo", 90] } }
      card = said { scene.showQuestInformation(0) }
      [grid, quest, card, said { scene.showCommandsMap }, said { scene.bar.maplocation = "Route 7" }]
    end

    probe(:quest_date) { PokeAccess::QuestUI.time_text(Struct.new(:time).new(Time.local(2026, 3, 5, 7, 8))) }
    probe(:filter) do
      win = BagWindow.new(0)
      win.instance_variable_set(:@filterlist, { 1 => [0, 1] })
      plain = PokeAccess::Menus.bag_filter(win)
      win.instance_variable_set(:@display_filter, { 1 => [4] })
      [plain, PokeAccess::Menus.bag_filter(win)]
    end
    probe(:corner) do
      hinted = said { PokemonBag_Scene.new.pbRefreshIndexChanged("[D] Search / Sort") }
      bag = PokemonBag_Scene.new("pot")
      [hinted, said { 2.times { bag.pbRefreshIndexChanged("Potion in 2 pocket(s)") } }]
    end

    Plant = Struct.new(:planted, :weeds, :pests, :mulch_id) do
      def planted?; planted; end
    end
    probe(:plants) do
      [Plant.new(true, true, true, :GROWTHMULCH), Plant.new(false, false, false, :GROWTHMULCH), Plant.new(true, false, false, nil)].map do |pl|
        PokeAccess::BerryPlanting.marks(pl)
      end
    end
    probe(:plant_name) do
      page = TestPage.new(:sprite => "", :list => [TestCmd.new(355, ["pbBerryPlant"]), TestCmd.new(0, [])])
      plot = TestGameEvent.new(:id => 60, :name => "BerryPlant", :pages => [page])
      plot.define_singleton_method(:variable) { Plant.new(false, false, false, :GROWTHMULCH) }
      PokeAccess::Berry.label(plot)
    end
  RUBY

  profile "herolegacy", WORLD, PLAY, "gamedata"

  test "the profile loads with no error" do
    assert_equal ["herolegacy", []], [played(:profile_name), played(:load_errors)]
    assert_equal [:en, :de, :fr], played(:languages)
  end

  test "a portrait's message is led by its character's name when the speaker changes" do
    assert_equal ["Barry", nil, "Silver", nil, "Silver"], played(:leads)
    assert_equal [["René"], "Nabil"], [played(:lead_french), played(:battle_table)]
  end

  test "each talk names its speaker again, on the same event, on another map's or not, but a common event within it does not" do
    assert_equal [["Barry"], ["Barry"], ["Barry"]], played(:talks)
    assert_nil played(:common_event)
  end

  test "a message that opens with its own name, or keeps the speaker unknown, gets none" do
    assert_equal [nil, nil, nil], played(:own_led)
    assert_equal [nil], played(:intro)
  end

  test "an editor name loses its notes and is said in the game's language" do
    assert_equal %w[Serena Zinnia Raihan Martin Johannes], played(:notes)
    assert_equal ["Silver", "Dr. Pas"], played(:cast_names)
  end

  test "an editor name that names nobody, or in German alone, or of a Pokémon not drawn, is not said" do
    assert_equal [""] * 5, played(:fillers).map(&:to_s)
    assert_equal "persona", played(:update_note)
    assert_equal ["", "Tochter"], played(:german_only).map(&:to_s)
    assert_equal ["", ""], played(:unseen).map(&:to_s)
  end

  test "an inscription, a swimmer and a door that leads nowhere are said in the mod's words, not the editor's German" do
    assert_equal [:hl_inscription, :hl_swimmer, :hl_door, :hl_door, :hl_door].map { |k| t(k) }, played(:german_things)
  end

  test "someone nobody names goes by what their own sheet draws, sitting or not, and stays a person where it leaves it in doubt" do
    assert_equal [t(:loc_look_guard), t(:loc_look_man), t(:loc_look_old_man), t(:loc_look_man), t(:loc_look_woman), t(:loc_person)],
                 played(:townsfolk)
  end

  test "jobs, Pokémon, things and people are named by what the game draws" do
    assert_equal [t(:hl_post_clerk), t(:loc_shopkeeper), t(:hl_trader)], played(:roles)
    assert_equal [t(:hl_fire_statue), t(:hl_cocoon)], played(:things).first(2)
    assert_equal [t(:hl_vending), "ItemRELICCROWN", t(:loc_object)], played(:things).last(3)
    assert_equal ["Barry", "Oak", t(:loc_person)], played(:people)
    assert_equal t(:hl_glitter), played(:glitters)[0]
    assert_match(/MEW/i, played(:glitters)[1])
    assert_equal [t(:hl_apricorn_tree, :name => "ItemBLUEAPRICORN"), t(:hl_apricorn_bare)], played(:trees)
    assert_equal ["SpeciesSKIDDO", "SpeciesCHANDELURE, #{t(:pk_shiny)}", nil, "SpeciesUNOWN R"], played(:species)
  end

  test "someone whose own line hides who they are is unknown until they are met" do
    assert_equal [t(:msg_speaker_unknown), "Ziva"], played(:strangers)
  end

  test "an item spot is named by its item only with the puzzle assist and where the player has items named" do
    named = %w[ABSORBBULB DEEPSEATOOTH].map { |item| t(:loc_object_named, :name => "Item#{item}") }
    assert_equal [named, [t(:loc_object)] * 2, [t(:loc_object)] * 2], played(:spots)
  end

  test "candles that only light themselves and elevator walls are hidden, people are not" do
    assert_equal [true, true, false], played(:hidden)
  end

  test "an actor left on a border nobody gets to see is hidden until a scene moves it, anyone else is not" do
    assert_equal [true, false, false], played(:parked)
  end

  test "the trainer card says its colour and its medals, and nothing without them" do
    full, bare = played(:card)
    assert_equal [t(:hl_card_green), t(:hl_medals_gold, :list => t(:hl_medal_champion)),
                  t(:hl_medals_silver, :list => "Walker, #{t(:hl_medal_creator)}")].join(". "), full
    assert_nil bare
  end

  test "a donated egg is said with the Pokémon its panel draws, any other as an egg" do
    line, plain, signs = played(:eggs)
    assert_equal 1, signs, "a species that ends in the sign"
    assert_match(/SpeciesEEVEE.*#{Regexp.escape(t(:pk_shiny))}/, line)
    assert plain
  end

  test "the region map says the grid's species, a quest's mark and card, and nothing of the square behind a list" do
    grid, quest, card, list, square = played(:region_map)
    assert_equal [1, 1], grid.map(&:length)
    assert_match(/\APikachu.*#{t(:dex_caught)}/, grid[0][0][0])
    assert_match(/\A#{t(:dex_unknown)}/, grid[1][0][0])
    assert_equal [["Lost Skiddo", false]], quest
    assert_equal [["Quest: Lost Skiddo. Find it. Route 24", true]], card
    assert_equal [], list
    assert_equal ["Route 7"], square.map(&:first)
  end

  test "the quest page's date is said as the page writes it" do
    assert_equal "March 05 2026 07:08", played(:quest_date)
  end

  test "the bag's rows under a search are the ones it left, and its corner's line is said once" do
    assert_equal [{ 1 => [0, 1] }, { 1 => [4] }], played(:filter)
    assert_equal [[["[D] Search / Sort", false]], [["Potion in 2 pocket(s)", false]]], played(:corner)
  end

  test "someone who takes the player elsewhere is said with where, under the profile's name" do
    assert_equal "#{t(:hl_craftsman)}, #{t(:loc_takes_to, :map => "Kampfhalle")}", played(:takes_away)
  end

  test "a plot is said with its weeds, its pests and the mulch on bare soil" do
    assert_equal [[t(:berry_weeds), t(:berry_pests)], [t(:berry_mulched)], []], played(:plants)
    assert_equal "#{t(:loc_berry_patch)}, #{t(:berry_mulched)}", played(:plant_name)
  end
end
