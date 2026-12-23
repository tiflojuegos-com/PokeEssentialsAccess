# Soulstones' profile loaded whole in a process of its own (its overrides would reach every other test here), over
# stand-ins shaped as the game's own classes: its events' names, terrain tags, bag, party panels and trainer card.
class Soulstones1ProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    # The game's own terrain tags and encounter types (0107_PBTerrain.rb, 0116_PField_Encounters.rb).
    module PBTerrain
      { :Desert => 17, :Beach => 18, :Snow => 19, :IcyCave => 20 }.each { |n, v| const_set(n, v) unless const_defined?(n) }
    end
    module EncounterTypes
      { :Desert => 13, :Beach => 14, :Snow => 15 }.each { |n, v| const_set(n, v) unless const_defined?(n) }
    end
    module PBTypes; FIRE = 10 unless const_defined?(:FIRE); end
    module PBItems; CHERIBERRY = 389 unless const_defined?(:CHERIBERRY); end
    # The quest log's own table (0144_Easy Questing Interface by Marin.rb), by id and giver.
    SsQuest = Struct.new(:id, :npc)
    QUESTS = [SsQuest.new(12, "Danny")]
    # The bag's item choice: a pass per pressed key, each of which sorts and repaints as its D does, or only repaints.
    class PokemonBag_Scene
      def pbStartScene(*_args); nil; end
      def pbEndScene; nil; end
      def pbRefresh; :painted; end
      def pbChooseItem
        $ss_keys.each { |key| $ss_pressed = key; pbRefresh }
        $ss_pressed = nil
        :chosen
      end
    end
    module Input
      class << self
        alias_method :ss_world_trigger?, :trigger?
        def trigger?(b); $ss_pressed == b || ss_world_trigger?(b); end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    def ss_event(name, sheet, list = nil, trigger = 0, id = 5)
      list ||= [TestCmd.new(101, ["..."])]
      page = TestPage.new(:trigger => trigger, :sprite => sheet, :list => list + [TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page], :active_page => page)
      $game_map.events[id] = ev
      PokeAccess::Locator.clear_verdicts
      ev
    end

    def ss_name(*args); PokeAccess::Locator.target_name(ss_event(*args)); end

    def ss_hidden?(*args); PokeAccess::Locator.hidden?(ss_event(*args)); end

    $game_map.map_id = 900
    probe(:profile_name) { PokeAccess::Game.profiles.last }
    probe(:things) do
      ["Deception", "False Mushroom", "Hidden Mushroom Pokemon", "Buried Treasure", "Jumpluff Leaves", "Scrap Pokemon",
       "Scrap Metal", "Banette Booby Trap", "Pot 3"].map { |n| ss_name(n, "") }
    end
    probe(:people) do
      ken = [TestCmd.new(101, ["<b>Linda:</b> Zzz..."])]
      [ss_name("Sleeper2", "trchar020", ken), ss_name("Murderer", "trchar021"),
       ss_name("Baby Staryu Quest", "trchar047", [TestCmd.new(355, ["pbAddQuest(12)"])]),
       ss_name("Alexis Wraith", "trchar214")]
    end
    probe(:seen) do
      out = [ss_name("Rogue Epoch Aron", ""), ss_name("Rogue Epoch Lairon", ""), ss_name("Blood", "object_blood"),
             ss_name("Zombie Blood", "object_blood1"), ss_name("Choose Fire Starter", ""), ss_name("Lost Bracelet", ""),
             ss_name("Gardening Tools", ""), ss_name("Book", ""), ss_name("Map to Shaymin's Shrine", ""),
             ss_name("Marcus or Tyrone", "trchar125")]
      $game_switches[74] = true
      out.push(ss_name("Marcus or Tyrone", "trchar126"))
      $game_switches[74] = false
      out
    end
    probe(:hues) do
      [["Christina", 170], ["Parasite 1", 180], ["Servant 1", 0]].map do |name, hue|
        ev = ss_event(name, "object_blood")
        ev.instance_variable_set(:@character_hue, hue)
        PokeAccess::Locator.target_name(ev)
      end
    end
    probe(:mounds) do
      $game_map.map_id = 385
      out = [ss_name("Clam", "", nil, 0, 23), ss_name("Lost Possession", "", nil, 0, 20)]
      $game_map.map_id = 83
      out.push(ss_name("Log for River1", "", [TestCmd.new(201, [0, 83, 56, 16, 0, 0])], 0, 77))
      $game_map.map_id = 900
      out
    end
    probe(:scenes) do
      go = TestCmd.new(201, [0, 900, 9, 9, 0, 0])
      say = TestCmd.new(101, ["<b>Cara:</b> Manaphy!"])
      wrap = TestCmd.new(401, ["What happened here?"])
      ask = TestCmd.new(102, [["Yes", "No"], 2])
      { :scene => ss_hidden?("Story", "", [say, wrap, go], 1), :scene_that_asks_later => ss_hidden?("Story", "", [say, say, ask, go], 1),
        :scene_on_the_spot => ss_hidden?("Story", "", [say], 1), :someone => ss_hidden?("Story", "trchar001", [say, go], 1),
        :way_out => ss_hidden?("Story", "", [go], 1), :way_out_then_words => ss_hidden?("Story", "", [go, say], 1),
        :asks_to_leave => ss_hidden?("Story", "", [say, wrap, ask, go], 1), :exit => ss_hidden?("Exit", "", [say, go], 1) }
    end
    probe(:marts) do
      call = [TestCmd.new(117, [13])]
      [ss_name("Mart", "NPC 19", call), ss_name("Mart", "object_ludibot", call), ss_name("Mart", "trchar082", call)]
    end
    # The berries of the maps (102, and the farmers' of 126): ripe, picked and planted again, the farmers' with words of
    # their own.
    probe(:berries) do
      pick = [TestCmd.new(355, ["pbPickBerry(:CHERIBERRY,2)"])]
      plant = [TestCmd.new(355, ["pbBerryPlant"])]
      warn_off = [TestCmd.new(101, ["<i>Why steal berries from the farmers?</i>"])]
      out = [ss_name("BerryPlant", "berrytreeCHERIBERRY", pick), ss_name("BerryPlant", "invisible", plant),
             ss_name("BerryPlant", "berrytreeCHERIBERRY", warn_off), ss_name("BerryPlant", "invisible", warn_off)]
      grown = ss_event("BerryPlant", "berrytreeplanted", plant)
      grown.define_singleton_method(:variable) { [1, 389, 0, 0, 100, 0, 0, 0] }
      out.push(PokeAccess::Locator.target_name(grown))
    end
    # A hidden item and the coins of the Game Corner under the same name, which speak.
    probe(:hidden_items) do
      [[TestCmd.new(355, ["Kernel.pbItemBall(:REPEL)"])], [TestCmd.new(101, ["<i>You found 80 coins!</i>"])]].map do |list|
        ss_name("HiddenItem", "", list)
      end
    end
    probe(:tutors) do
      teach = [TestCmd.new(101, ["Hello, I am a Move Tutor!"])]
      toph = [TestCmd.new(101, ["<b>Toph</b>: Greetings. My name is Toph."])]
      [ss_name("Money Move Tutor", "NPC 22", teach), ss_name("Drill Run Move Tutor", "trchar080", toph)]
    end

    probe(:wild) do
      rolls = [13]
      $PokemonEncounters = Object.new
      $PokemonEncounters.define_singleton_method(:hasEncounter?) { |type| rolls.include?(type) }
      t = PokeAccess::World::Terrain
      wild = lambda { [17, 18, 19, 20, 0].map { |tag| t.tag_bits(tag) & t::WILD != 0 } }
      PokeAccess::World::Epoch.touch(:tiles)
      desert = wild.call
      rolls.replace([14, 15])
      PokeAccess::World::Epoch.touch(:tiles)
      [desert, wild.call]
    end
    probe(:sand) { [17, 18, 19].map { |tag| PokeAccess::Soulstones1Terrain.sand?(tag) } }

    probe(:registered) do
      bag = Object.new
      def bag.pbIsRegistered?(item); item == 5; end
      def bag.registered?(item); item == 5; end
      m = PokeAccess::Menus
      [m.bag_registered_mark?(bag, 5), m.bag_registered_mark?(bag, 6), m.bag_registrable?(bag, 6)]
    end
    probe(:sorted) do
      $ss_keys = [nil, Input::Z, nil]
      during = said { PokemonBag_Scene.new.pbChooseItem }
      $ss_pressed = Input::Z
      outside = said { PokemonBag_Scene.new.pbRefresh }
      $ss_pressed = nil
      [during, outside]
    end

    probe(:shiny) do
      def pbPokemonIconFile(pk); "Graphics/Icons/icon#{pk.species}"; end
      [true, false].map { |shiny| PokeAccess::Party.member_line(Poke.build(:shiny => shiny)) }
    end
    probe(:card) do
      was = $Trainer.badges
      text = lambda do |n|
        $Trainer.badges = (0...10).map { |i| i < n }
        [PokeAccess::TrainerCard.badge_line(nil, n), PokeAccess::Info.trainer_part(:badges, $Trainer)]
      end
      out = [text.call(0), text.call(3), text.call(10)]
      $Trainer.badges = was
      out
    end
  RUBY

  profile "soulstones1", WORLD, PLAY

  test "loads whole, with every plugin it declares" do
    assert_equal [], played(:load_errors)
    assert_equal "soulstones1", played(:profile_name)
  end

  test "what hides something is named as what is drawn there, whatever the editor called it" do
    mound = t(:ss1_mound)
    assert_equal [t(:loc_object), t(:ss1_mushroom), t(:ss1_mushroom), mound, t(:ss1_leaves), t(:ss1_train_car),
                  t(:ss1_train_car), t(:ss1_jade_pot), t(:ss1_jade_pot)], played(:things)
    assert_equal [mound, mound, t(:ss1_log)], played(:mounds)
  end

  test "people under a plot role, a quest or a code are named as the game's own words name them" do
    assert_equal ["Linda", "Victor", "Danny", "Time Wraith"], played(:people)
  end

  test "what a quest leaves to find, a stain, a shelf of first Pokemon and whoever won the war are named as they are seen" do
    assert_equal [t(:ss1_burrow), t(:ss1_burrow), t(:ss1_blood), t(:ss1_blood), t(:ss1_starters, :type => "Tipo10"),
                  t(:ss1_leaves), t(:ss1_glint), t(:ss1_book), t(:ss1_book), "Marcus", "Tyrone"], played(:seen)
  end

  test "the blood sheet in another hue is what a Vessel or a parasite leaves behind, not blood" do
    assert_equal [t(:ss1_remains), t(:ss1_remains), t(:ss1_blood)], played(:hues)
  end

  test "a scene that starts on a bare floor is left out, but not a way out under a scene's name" do
    hidden = played(:scenes)
    assert_equal [:scene, :scene_that_asks_later, :scene_on_the_spot], hidden.keys.select { |k| hidden[k] }
  end

  test "whoever sells through a common event is a shopkeeper, person or robot" do
    assert_equal [t(:loc_shopkeeper)] * 3, played(:marts)
  end

  test "a berry plant is said with its berry and stage, and the ground it leaves as bare, the farmers' included" do
    plant, patch = t(:loc_berry_plant), t(:loc_berry_patch)
    assert_equal ["#{plant}, Item389", patch, "#{plant}, Item389", patch,
                  "#{plant}, #{t(:berry_planted)}, Item389, #{t(:berry_wet)}"], played(:berries)
  end

  test "coins on the floor are a hidden item too, though they speak" do
    assert_equal [t(:loc_hidden_item)] * 2, played(:hidden_items)
  end

  test "a move tutor who gives no name is one in the player's language, another by their name" do
    assert_equal [t(:ap_ev_move_tutor), "Toph"], played(:tutors)
  end

  test "desert, beach and snow count as wild ground on the maps that roll encounters there, and sand is said as sand" do
    assert_equal [[true, false, false, false, false], [false, true, true, false, false]], played(:wild)
    assert_equal [true, true, false], played(:sand)
  end

  test "the bag says any registered item, as its icon goes on all of them, and none as registrable" do
    assert_equal [true, false, false], played(:registered)
  end

  test "the bag's sort key is said once, and only while choosing an item" do
    assert_equal [[[t(:ss1_bag_sorted), true]], []], played(:sorted)
  end

  test "the party says no shiny, as its panels draw no star and it ships no shiny icon" do
    shiny, plain = played(:shiny)
    assert_equal plain, shiny
  end

  test "the trainer card and the trainer line say the clearance level and the cap of its last badge" do
    level = lambda { |n| t(:ss1_clearance, :n => n) }
    cap = lambda { |n| t(:ss1_level_cap, :n => n) }
    assert_equal [level.call(0), "#{level.call(3)}, #{cap.call(65)}", "#{level.call(10)}, #{cap.call(175)}"].map { |x| [x, x] },
                 played(:card)
  end
end
