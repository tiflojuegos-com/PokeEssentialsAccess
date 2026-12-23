# Kanto's Infinite Fusion profile loaded whole: its map events named by what the game draws (games/infinitefusion/
# naming.rb), its sheets named by a Pokemon's national number (infinitefusion_common/species_sheets.rb), the Pinkan
# Berries its screen counts (pinkan_berries.rb) and the contest face the summary opens on in the Saffron Hotel
# (infinitefusion_common/contest_face.rb). In a process of its own, since its overrides would reach every other test here.
class InfinitefusionProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")

    # The game's own numbers for a few species past Johto's, and the national ones their sheets are named by.
    module GameData
      NAT_DEX_MAPPING = { 255 => 429, 279 => 255, 325 => 299 }

      class Species
        [:MANKEY, :TANGELA].each { |s| DATA[s] = s }
        def self.exists?(id); DATA.key?(id); end
        (1..582).each { |n| DATA[n] = n }
      end

      class TrainerType
        NAMES.merge!(:GENTLEMAN => "Gentleman", :TEAMROCKET_M => "Team Rocket Grunt", :POLICE => "Police Officer")
      end
    end

    $pinkan = false
    def isOnPinkanIsland; $pinkan; end
    def updatePinkanBerryDisplay; :drawn; end
  RUBY

  PLAY = <<-'RUBY'
    Loc = PokeAccess::Locator

    # An event with an editor name and a sheet, the frame it shows and its page's commands.
    def ev(name, sheet, direction = 2, pattern = 0, list = [])
      page = TestPage.new(:trigger => 0, :sprite => sheet, :pattern => pattern, :list => list)
      e = TestGameEvent.new(:id => 9, :x => 3, :y => 3, :name => name, :pages => [page], :active_page => page)
      e.instance_variable_set(:@direction, direction)
      e.define_singleton_method(:pattern) { pattern }
      e.instance_variable_set(:@list, list)
      Loc.clear_verdicts
      e
    end

    def named(*args)
      e = ev(*args)
      [Loc.event_name_of(e), Loc.event_category(e)]
    end

    def Loc.event_name_of(e); ruled_name(e) || event_name(e); end

    def text(line); [TestCmd.new(101, [line])]; end
    def script(line); [TestCmd.new(355, [line])]; end

    probe(:falls) do
      extend TileWorldHelpers
      with_tile_world(['#####', '#@~.#', '#.W.#', '#.W.#', '#.~.#', '#####'], OpenFallsWorld) { pressed(2, 1, 2, true) }
    end

    probe(:contest_face) do
      pk = TestPoke.build(:name => "Zigzagoon", :level => 12)
      { :cool => 254, :beauty => 0, :cute => 0, :smart => 0, :tough => 255 }.each { |k, v| pk.define_singleton_method(k) { v } }
      [true, false].map do |face|
        scene = PokemonSummary_Scene.new(pk)
        scene.instance_variable_set(:@contestpage, face)
        PokeAccess::SummaryGameData.page_text(scene, 3)
      end
    end

    probe(:people) do
      [["EV005", "BW (55)"], ["EV005", "BW037"], ["EV001", "BW (39)"], ["gruntD", "BW2_rocket(male)"],
       ["police_beforeGym", "BW (80)"], ["petrel_disguised", "petrel_disguised"], ["Nurse", "BW_koga"], ["Nurse", "BWNurse"],
       ["archer", "BW2_rocket(male)"], ["exotic pokemon Quests", "traveller_johto"], ["EV003", "walk_1"],
       ["Update Man", "BW (92)"], ["EV001", "BW (999)"], ["EV003", "BW (77)"], ["EV002", "BW062"],
       ["EV001", "BW (40)"]].map { |a| named(*a) }
    end
    probe(:robots) { [["red", "trchar000"], ["blue", "trchar010"], ["Blue", "BW (55)"]].map { |a| named(*a) } }
    probe(:characters) do
      $game_variables[12] = 0
      first = named("Blue", "gary_oak_overworld_bw_completed_by_malice936-d5ruwuc")
      $game_variables[12] = "Gary"
      [first, named("mt.silver - Blue", "gary_oak_overworld_bw_completed_by_malice936-d5ruwuc"),
       named("mt.silver - Oak", "BW_Blaine"), named("mt.silver - Oak", "BW-oak"), named("N", "BW096"),
       named("Rocket admin on ground", "rocket_archer - fainted"), named("Grunt fainted", "rocket_archer - fainted")]
    end
    probe(:pokemon) do
      [["pk1", "174_0"], ["kazam", "065"], ["starter feu", "255_0"], ["EV003", "299"], ["EV002", "314"], ["EV004", "382_0"],
       ["snorlax", "BW (14)", 4], ["tangela", "fusion_mankey_tangela"], ["beast", "243_245"], ["mewtwo", "144_145_146"],
       ["EV006", "518", 2, 0, text("The Pokémon appears to be sleeping softly...")],
       ["Rock Smash Boss", "pinkboss1", 2, 0, text("Graugh! Rarr!")], ["pidgeyIdle", "pidgey-flying"], ["articno", "132"]].map { |a| named(*a) }
    end
    # On sight: the Sprout Tower's Pokemon, which send the player down, and Navel Rock's birds, which attack.
    probe(:on_sight) do
      out = script("pbWildBattle(:PIDGEOTTO,35,1,false,false)") + [TestCmd.new(0, [])]
      down = text("Sprout!") + [TestCmd.new(201, [0, 536, 7, 6, 2, 0]), TestCmd.new(0, [])]
      PokeAccess::MapNames.set(536, "Sprout Tower 1F")
      [["sprot", "069", down], ["Trainer(2)", "017", out]].map do |name, sheet, list|
        page = TestPage.new(:trigger => 2, :sprite => sheet, :list => list)
        e = TestGameEvent.new(:id => 9, :x => 3, :y => 3, :name => name, :pages => [page], :active_page => page)
        e.instance_variable_set(:@list, list)
        Loc.clear_verdicts
        Loc.target_name(e)
      end
    end
    probe(:of_the_day) do
      [["poke", "Overworld\\407"], ["poke", "Followers\\TANGELA"], ["poke", ""], ["poke", "Overworld/025"]].map { |a| named(*a) }
    end
    probe(:things) do
      [["EV026", "BWObjects", 8, 2], ["EV026", "BWObjects", 6, 2], ["EV010", "BW (8)", 8, 2], ["EV006", "BW (8)", 6, 3],
       ["EV036", "food", 2, 1], ["EV036", "food", 2, 3], ["nest", "nests", 6, 0], ["nest", "nests", 8, 0],
       ["lilypad", "lilypad"], ["EV005", "BW157"], ["trainerCardBackground", ""]].map { |a| named(*a) }
    end
    probe(:holding) do
      [named("Dropped Berry 2", "BWObjects", 8, 2, script("Kernel.pbItemBall(:PINKANBERRY)")),
       named("StrengthBoulder", "BW (8)", 2, 1), named("EV074", "", 2, 0, text("It's a Pinkan Berry bush."))]
    end
    probe(:varying) do
      two = lambda { |a, b| script("Kernel.pbItemBall(PBItems::#{a})").concat(script("Kernel.pbItemBall(PBItems::#{b})")) }
      [named("EV005", "BW (8)", 2, 3, two.call("ROSEINCENSE", "SEAINCENSE")),
       named("EV005", "BW (8)", 2, 3, two.call("SEAINCENSE", "SEAINCENSE"))]
    end

    def tile(id, list)
      e = ev("EV016", "", 2, 0, list)
      e.define_singleton_method(:tile_id) { id }
      Loc.event_name_of(e)
    end

    probe(:woods) do
      mushrooms = script("Kernel.pbItemBall(PBItems::TINYMUSHROOM)").concat(script("Kernel.pbItemBall(PBItems::BIGMUSHROOM)"))
      either = script("Kernel.pbItemBall(PBItems::RELICSTATUE)").concat(script("Kernel.pbItemBall(PBItems::NUGGET)"))
      %w[Outdoor2 Indoor].map do |tileset|
        $game_map.define_singleton_method(:tileset_name) { tileset }
        [tile(2695, mushrooms), tile(534, either)]
      end
    end
    probe(:spoken_of) do
      drinks = script("Kernel.pbReceiveItem(:FRESHWATER)").concat(script("Kernel.pbReceiveItem(:SODAPOP)"))
      ["\\GWhat would you like to buy?", "\\PN inspected the web...", "It's a meteor that fell from the sky! Investigate?"].map do |line|
        tile(0, text(line).concat(drinks))
      end
    end
    probe(:keepers) do
      was = $game_map.map_id
      cut = text("I can give you a quick trim").concat(script("hairShop(list,true)"))
      $game_variables[12] = "Gary"
      out = [[43, 3, "ashmom"], [76, 2, "BW (37)"], [308, 1, "BW038"], [43, 4, "BW016"]].map do |map, id, sheet|
        $game_map.instance_variable_set(:@map_id, map)
        e = ev("EV003", sheet, 2, 0, cut)
        e.instance_variable_set(:@id, id)
        Loc.clear_verdicts
        Loc.event_name_of(e)
      end
      $game_map.instance_variable_set(:@map_id, was)
      out
    end
    probe(:icon) do
      $game_map.events.clear
      who = ev("Mom", "BW (37)")
      over = ev("questIndicator", "symbols")
      over.instance_variable_set(:@id, 10)
      over.instance_variable_set(:@y, 2)
      [who, over].each { |e| $game_map.events[e.id] = e }
      [Loc.name_marks(who), Loc.hidden?(who), Loc.hidden?(over)]
    end
    probe(:hidden) do
      [["EV002", "hide_ugly_transitions"], ["diglettController", ""], ["EV005", "BW (55)"]].map { |a| Loc.hidden?(ev(*a)) }
    end
    probe(:traps) do
      %w[EV013 EV026].map { |n| named(n, "BWObjects", 8, 2, script(n == "EV013" ? "pbWildBattle(:VOLTORB,25)" : "obtainHat(1)")) }
    end
    probe(:pinkan) do
      held = 0
      $PokemonBag = Object.new
      $PokemonBag.define_singleton_method(:pbQuantity) { |item| item == :PINKANBERRY ? held : 99 }
      off = said { updatePinkanBerryDisplay }
      $pinkan = true
      on = [0, 1, 1, 3, 0].map { |n| held = n; said { updatePinkanBerryDisplay } }
      [off, on, updatePinkanBerryDisplay]
    end
  RUBY

  profile "infinitefusion", WORLD, PLAY, "gamedata"

  test "loads whole" do
    assert_equal [], played(:load_errors)
  end

  test "the summary's third page reads the conditions on its contest face, and what the core reads off it" do
    contest, stock = played(:contest_face)
    assert_equal t(:pbk_conditions, :list => "Cool 254, Beauty 0, Cute 0, Smart 0, Tough 255 #{t(:cnd_max)}"), contest
    refute_includes stock.to_s, "Tough"
  end

  test "a fall with no crest carries a surfer down" do
    assert_equal [2, 4], played(:falls)
  end

  test "people are said by their class or look, an editor's note, code or copied name left out" do
    wanted = ["Gentleman", "Gentleman", t(:if_old_man), "Team Rocket Grunt", "Police Officer", t(:loc_shopkeeper), "Koga",
              "Nurse", "Team Rocket Grunt", t(:if_traveller), t(:loc_person), "Update Man", t(:loc_person),
              t(:if_old_man), t(:if_old_man), t(:if_old_woman)]
    assert_equal wanted.map { |n| [n, :people] }, played(:people)
  end

  test "the robot in blue keeps the editor's name, as its companions do, and nobody else called so" do
    assert_equal ["red", "blue", "Gentleman"], played(:robots).map { |name, _cat| name }
  end

  test "who cuts hair or sells something besides is said as who they are, not as a shopkeeper" do
    assert_equal [t(:if_mom), t(:if_rival_mom, :name => "Gary"), t(:if_day_care_woman), t(:loc_shopkeeper)], played(:keepers)
  end

  test "an icon of the symbols sheet is said with who stands below, by its drawing, and is no target of its own" do
    assert_equal [[t(:if_icon_dialog)], false, true], played(:icon)
  end

  test "the game's characters go by their name, the rival by the one the player gave" do
    names = ["Blue", "Gary", "Blaine", "Professor Oak", "N", "Archer", "Team Rocket Grunt"]
    assert_equal names.map { |n| [n, :people] }, played(:characters)
  end

  test "a Pokemon is its sheet's species by the game's own number, or the ones its fusion joins, whatever the editor wrote" do
    fused = lambda { |list, last| t(:if_ka_fusion, :names => list, :last => last) }
    names = ["Species174", "Species65", "Species279", "Species325", "SpeciesWAILORD", nil, "SpeciesSNORLAX",
             fused.call("SpeciesMANKEY", "SpeciesTANGELA"), fused.call("Species243", "Species245"),
             fused.call("Species144, Species145", "Species146"), t(:if_ka_musharna), t(:if_ka_pink_fusion), "SpeciesPIDGEY", "Species132"]
    got = played(:pokemon)
    assert_equal names, got.each_with_index.map { |(name, _cat), i| i == 5 ? nil : name }
    assert_equal t(:loc_person), got[5][0], "a species the game does not have"
    assert_equal [:people], got.map { |_name, cat| cat }.uniq
  end

  test "a Pokemon that takes the player elsewhere says so, and one that attacks on sight is said as wild" do
    down, bird = played(:on_sight)
    assert_equal "Species69, #{t(:loc_takes_to, :map => "Sprout Tower 1F")}", down
    assert_equal t(:loc_wild, :name => "Species17"), bird
  end

  test "the clubs' Pokemon of the day are said by the sheet their map gives them, numbered as the game does" do
    assert_equal [["Species407", :people], ["SpeciesTANGELA", :people], [t(:loc_object), :objects], ["Species25", :people]],
                 played(:of_the_day)
  end

  test "things are said as what their frame draws, among the objects" do
    keys = [:if_ka_ball, :if_ka_trophy, :if_ka_ball, :if_ka_cone, :if_ka_plate, :if_ka_plate_empty, :if_nest_egg,
            :if_nest_empty, :if_lilypad, :if_jo_web_plain, :if_ka_card_printer]
    got = played(:things)
    assert_equal keys.map { |k| t(k) }, got.map { |name, _cat| name }
    assert_equal [:objects] * 10, got[0, 10].map { |_name, cat| cat }
  end

  test "a ball that gives an item says it as the core does, a boulder stays the core's and a bush says what it is" do
    berry, boulder, bush = played(:holding).map { |name, _cat| name }
    assert_equal [t(:loc_object_named, :name => "ItemPINKANBERRY"), t(:loc_big_rock), t(:if_ka_pinkan_bush)],
                 [berry, boulder, bush]
  end

  test "what may give one of several items says none of them, but what is drawn" do
    assert_equal [t(:if_ka_ball), t(:loc_object_named, :name => "ItemSEAINCENSE")], played(:varying).map { |name, _cat| name }
    assert_equal [[t(:if_mushroom), t(:if_ka_shadow)], [t(:loc_object)] * 2], played(:woods)
    assert_equal [t(:if_ka_vending), t(:if_jo_web_plain), t(:if_meteorite)], played(:spoken_of)
  end

  test "a ball that hides a wild Pokemon reads as one that holds a hat" do
    assert_equal [[t(:if_ka_ball), :objects]] * 2, played(:traps)
  end

  test "what only the mapper sees stays out of the lists" do
    assert_equal [true, true, false], played(:hidden)
  end

  test "the Pinkan Berries held are said as their number changes on the island, queued" do
    off, on, ret = played(:pinkan)
    count = lambda { |n| [[t(:if_ka_pinkan_held, :name => "ItemPINKANBERRY", :n => n), false]] }
    assert_equal [], off
    assert_equal [[], count.call(1), [], count.call(3), count.call(0)], on
    assert_equal :drawn, ret
  end
end
