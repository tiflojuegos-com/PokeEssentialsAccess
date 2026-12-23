# What Golden Crown's maps are said by, with the profile loaded whole over events shaped like the game's: a Pokemon by
# the species its sheet draws, a character by the name they fight or introduce themselves under, and what the map draws,
# its own grounds among it, as what it is; and what its summary and the PC's panel paint. In a process of its own, since
# its overrides would reach every other test here.
class GoldencrownProfileLoadedGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The species, trainer types and trainers the maps show, under the names and numbers the game's data gives them.
    module GameData
      class Species
        NAMES = { :VOLTORB => "Voltorb", :MEOWTH => "Meowth", :PERSIAN => "Persian", :RATICATE => "Raticate", :FLABEBE => "Flab\xC3\xA9b\xC3\xA9" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class TrainerType
        IDS = { 3 => :POKEMONTRAINER_May, 4 => :RIVAL1, 5 => :RIVAL2, 60 => :LEADER_Misty, 68 => :ELITEFOUR_Bruno, 15 => :FISHERMAN, 72 => :TRAINER, 73 => :ROCKETTRAINER_Jessie, 74 => :ROCKETTRAINER_James,
                131 => :LEADER_Tate_and_Liza, 232 => :BARON, 262 => :ILIMA }
        TITLES = { :RIVAL1 => "Rival", :RIVAL2 => "Rival", :FISHERMAN3 => "Fisherman", :FISHERMAN => "Fisherman", :TRAINER => "Trainer",
                   :LEADER_Tate_and_Liza => "Gym Leader", :BARON => "Baron", :SCIENTIST => "Scientist", :ILIMA => "Trial Captain",
                   :ROCKETTRAINER1 => "Team Rocket Trainer" }
        def self.try_get(id)
          key = id.is_a?(Integer) ? IDS[id] : id
          key && (TITLES[key] || IDS.value?(key)) ? new(key) : nil
        end
        def id; @i; end
        def name; TITLES.fetch(@i, @i.to_s); end
      end

      class Trainer
        Row = Struct.new(:trainer_type, :real_name)
        ROWS = [[:FISHERMAN, "Sherman"], [:FISHERMAN, "Oliver"], [:TRAINER, "Ash"], [:TRAINER, "Ash"], [:RIVAL1, "Blue"], [:RIVAL1, "Gary"],
                [:RIVAL2, "Gary"], [:RIVAL2, "Gary"], [:POKEMONTRAINER_May, "May"], [:LEADER_Misty, "Misty"],
                [:ELITEFOUR_Bruno, "Bruno"],
                [:ROCKETTRAINER_Jessie, "Jessie"], [:ROCKETTRAINER_James, "James"], [:LEADER_Tate_and_Liza, "Tate & Liza"],
                [:BARON, "Pavel"], [:ILIMA, "Ilima"], [:ROCKETTRAINER1, "James"]]
        def self.each; ROWS.each { |type, name| yield Row.new(type, name) }; end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event wearing sprite on its one page, which runs list (a line of text, unless given).
    def gc_event(name, sprite, list = nil, opts = {})
      list = [TestCmd.new(101, [list || "..."])] unless list.is_a?(Array)
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sprite, :pattern => opts[:pattern] || 0,
                          :direction => opts[:direction] || 2, :list => list.dup.push(TestCmd.new(0, [])))
      event = TestGameEvent.new(:id => opts[:id] || 5, :x => 5, :y => 5, :name => name, :pages => [page])
      event.instance_variable_set(:@map_id, opts[:map] || 33)
      event
    end

    def gc_script(*lines); lines.map { |line| TestCmd.new(355, [line]) }; end

    def gc_battle(klass, name); gc_script("pbTrainerBattle(:#{klass},\"#{name}\")"); end

    def gc_names(rows)
      PokeAccess::Config.language = :en
      PokeAccess::Locator.clear_verdicts
      rows.map { |row| PokeAccess::Locator.target_name(gc_event(*row)) }
    ensure
      PokeAccess::Config.language = :es
    end

    wild = gc_script("pbWildBattle(:PERSIAN_1,35)")
    probe(:pokemon) do
      gc_names([["meowth", "PERSIAN_1", wild], ["Raticate Totem", "RATICATE_1", wild], ["RaticateTotem", "RATICATE_1", wild],
                ["FLABEBE", "FLABEBE", wild], ["EV005", "MEOWTH", "Shut up."]])
    end

    probe(:filed) do
      [["meowth", "PERSIAN_1", wild], ["EV005", "MEOWTH", "Shut up."], ["EV006", "trchar015", wild]].map do |row|
        PokeAccess::Locator.event_category(gc_event(*row))
      end
    end

    probe(:trainers) do
      gc_names([["Trainer(5)", "trchar262", gc_battle("ILIMA", "Ilima"), { :trigger => 2 }],
                ["Trainer(5)", "trchar015", gc_battle("FISHERMAN", "Sherman"), { :trigger => 2 }],
                ["Trainer(5)", "trchar107", gc_battle("BARON", "Pavel"), { :trigger => 2 }],
                ["Trainer(10)", "trchar004", gc_battle("RIVAL1", "Gary"), { :trigger => 2 }],
                ["Trainer(6)", "trchar073", gc_battle("ROCKETTRAINER1", "James"), { :trigger => 2, :pattern => 1 }],
                ["Trainer(6)", "trchar073", gc_battle("ROCKETTRAINER1", "James"), { :trigger => 2, :pattern => 2 }],
                ["Trainer(6)", "trchar080", gc_battle("ROCKETTRAINER1", "James"), { :trigger => 2, :direction => 6 }]])
    end

    # An event of several pages, each [sheet, list or line, self switch it waits for], on the one numbered live.
    def gc_paged(name, live, pages)
      made = pages.map do |sprite, list, letter|
        list = [TestCmd.new(101, [list])] unless list.is_a?(Array)
        TestPage.new(:sprite => sprite, :list => list.dup.push(TestCmd.new(0, [])), :trigger => 0,
                     :condition => letter ? { :self_switch_valid => true, :self_switch_ch => letter } : {})
      end
      event = TestGameEvent.new(:id => 9, :x => 5, :y => 5, :name => name, :pages => made, :active_page => made[live])
      event.instance_variable_set(:@map_id, 33)
      event
    end

    def gc_said(events)
      PokeAccess::Config.language = :en
      PokeAccess::Locator.clear_verdicts
      events.map { |event| PokeAccess::Locator.target_name(event) }
    ensure
      PokeAccess::Config.language = :es
    end

    # The branch a league's battle is in: won, self switch A; lost, self switch B.
    def gc_match(klass, name)
      [TestCmd.new(111, [12, "pbTrainerBattle(:#{klass},\"#{name}\")"], 0), TestCmd.new(123, ["A", 0], 1), TestCmd.new(0, [], 1),
       TestCmd.new(411, [], 0), TestCmd.new(123, ["B", 0], 1), TestCmd.new(0, [], 1), TestCmd.new(412, [], 0)]
    end

    probe(:beaten) do
      bruno = [["trchar068", gc_match("ELITEFOUR_Bruno", "Bruno")], ["trchar068", "Maybe I should use somebody stronger...", "A"]]
      gary = [["trchar004", gc_match("RIVAL2", "Gary")], ["trchar004", "Better luck for me next time.", "A"],
              ["trchar004", "Better luck for me next time.", "B"]]
      gc_said([gc_paged("Trainer(5)", 0, bruno), gc_paged("Trainer(5)", 1, bruno), gc_paged("Trainer(10)", 1, gary),
               gc_paged("Trainer(10)", 2, gary)])
    end

    probe(:stand_ins) do
      may = [["NPC 01", "I can't let you go unless you talk to prof. Birch."], ["trchar003", gc_battle("POKEMONTRAINER_May", "May")]]
      misty = [["trchar060", gc_battle("LEADER_Misty", "Misty")], ["NPC 01", "Whirl Cup has ended. Come back next year.", "B"]]
      nun = [["NPC 16", gc_battle("FISHERMAN", "Sister Mary Eunice")], ["MEOWTH", "We'll see each other again.", "A"]]
      gc_said([gc_paged("EV030", 0, may), gc_paged("EV030", 1, may), gc_paged("Trainer(5)", 1, misty),
               gc_paged("Trainer(4)", 1, nun)])
    end

    probe(:strangers) do
      gc_names([["EV001", "BW056", gc_battle("FISHERMAN3", "Oliver")], ["EV056", "BW056", "What a day."],
                ["NPC", "NPC 30", "Congratz, you've done so well during the league."], ["EV002", "trchar004", "Talk to the professor!"]])
    end

    probe(:balls) do
      ball = lambda { |id, *lines| gc_event("EV#{id}", "Object ball", gc_script(*lines), { :id => id }) }
      real = ball.call(3, "pbItemBall(:HEALBALL)")
      fake = ball.call(2, "pbWildBattle(:VOLTORB,40)")
      said = [[real, fake], [real]].map do |events|
        shown = events.each_with_object({}) { |event, all| all[event.id] = event }
        $game_map.define_singleton_method(:events) { shown }
        [false, true].map do |assist|
          PokeAccess::Config.puzzle_assist = assist
          World.next_frame
          gc_said(events)
        end
      end
      PokeAccess::Config.puzzle_assist = false
      $game_map.singleton_class.send(:remove_method, :events)
      said
    end

    probe(:people) do
      gc_names([["Norman", "trchar131", gc_battle("LEADER_Tate_and_Liza", "Tate & Liza")], ["EV013", "trchar072"],
                ["NPC", "NPC 30", "Hello, my name is prof. Elm. I am the general professor of Johto."],
                ["EV010", "NPC 02", "\\bMy name is Thaddeus, can I bite you?"], ["EV022", "NPC 05", "I am Morty's fan."],
                ["EV023", "BW067"], ["EV024", "BW007"],
                ["Professor", "phone001", "\\bOak: You should battle."], ["EV013", "phone001", "You are great."],
                ["Rotom basic", "NPC 05"], ["Trader - Basic", "NPC 05"], ["Drake(10)", "trchar015"]])
    end

    tree = [TestCmd.new(111, [12, "$PokemonBag.pbHasItem?(:NECTAR)"]), TestCmd.new(101, ["Do you want to put nectar on the tree?"])]
    honey = [["", [TestCmd.new(111, [12, "$PokemonBag.pbHasItem?(:HONEY)"])]], ["", "No Pokemon has arrived so far.", "A"]]
    probe(:honey) { gc_said([gc_paged("HoenTree", 0, honey), gc_paged("HoenTree", 1, honey)]) }
    probe(:drawn) do
      gc_names([["HoenTree", "", tree], ["", "", gc_script("pbBerryPlant")], ["size(9,1)", "", gc_script("pbBerryPlant")],
                ["EV015", "", gc_script("pbEncounterListUI"), { :map => 44, :id => 15 }],
                ["EV011", "", gc_script("ContestHall.event_transfer"), { :map => 689, :id => 11 }],
                ["Defense meteor", "", "Deoxys is reacting to the meteor..."]])
    end

    probe(:tree_filed) do
      event = gc_event("HoenTree", "", tree)
      [:signs, :extras].map { |cat| PokeAccess::Locator.in_category?(event, cat) }
    end

    # The map's encounters, by the kinds it rolls.
    class GcEncounters
      def initialize(*kinds); @kinds = kinds; end
      def has_encounter_type?(kind); @kinds.include?(kind); end
    end

    probe(:ground) do
      was = $PokemonEncounters
      terrain = PokeAccess::World::Terrain
      ground = PokeAccess::GoldenCrownTerrain
      $PokemonEncounters = GcEncounters.new(:DarkGrassNight, :Caves)
      rules = terrain.instance_variable_get(:@wild_rules)
      grass = [17, 20, 40, 2].map { |tag| [ground.wild?(tag), terrain.ruled_by?(rules, tag)] }
      labels = [17, 20, 26, 28, 2].map { |tag| ground.label(tag) }
      $PokemonEncounters = GcEncounters.new(:RedFlower)
      seen = [ground.label(20), ground.wild?(17)]
      $PokemonEncounters = was
      [grass, labels, seen]
    end

    GcBoxed = Struct.new(:alpha) do
      def alpha?; alpha; end
    end
    probe(:boxed) { [true, false].map { |alpha| PokeAccess::Party.pc_details(GcBoxed.new(alpha))[0] } }

    probe(:panel) { [true, false].map { |alpha| PokeAccess::Party.panel_marks(GcBoxed.new(alpha)) } }

    probe(:described) { PokeAccess::SummaryGameData.described_move(:ember, :max_flare) }

    # What a press of the speed key says in a battle: the game steps $GameSpeed inside Input.update.
    probe(:speed) do
      $GameSpeed = 0
      inner = Input.method(:update__access_orig)
      Input.define_singleton_method(:update__access_orig) { |*_a| $GameSpeed += 1; :updated }
      begin
        PokeAccess::Battle.battle_started
        SpeakCapture.clear
        Input.update
        SpeakCapture.lines
      ensure
        PokeAccess::Battle.battle_ended
        Input.define_singleton_method(:update__access_orig, inner)
      end
    end

    probe(:edges) do
      ["Too far away!", "Too deep", "Too far to walk"].map do |line|
        PokeAccess::Locator.hidden?(gc_event("size(73,1)", "", line))
      end
    end
  RUBY

  profile "goldencrown", WORLD, PLAY, "gamedata"

  test "a wild Pokemon is said by the species its sheet draws, and a totem keeps its word" do
    assert_equal ["Persian", "Raticate Totem", "Raticate Totem", "Flab\u00E9b\u00E9", "Meowth"], played(:pokemon)
  end

  test "wild Pokemon are filed with the objects, one that only talks and everyone else with the people" do
    assert_equal [:objects, :people, :people], played(:filed)
  end

  test "a trainer whose class belongs to one character is said by their name, any other by the class" do
    assert_equal ["Ilima", "Fisherman", "Baron", "Gary", "Jessie", "James", "James"], played(:trainers)
  end

  test "a character is said beaten once their battle is won, by name, and not after the player loses it" do
    beaten = lambda { |name| PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) }
    PokeAccess::Config.language = :en
    assert_equal ["Bruno", beaten.call("Bruno"), beaten.call("Gary"), "Gary"], played(:beaten)
  ensure
    PokeAccess::Config.language = :es
  end

  test "someone else on a fighter's event is said by what they are, before the fighter comes and after" do
    assert_equal ["Police officer", "May", "Police officer", "Meowth"], played(:stand_ins)
  end

  test "a stranger who fights is said by the class, else by their look, and a professor and Gary by their sheets" do
    assert_equal ["Fisherman", "Man", "Prof. Elm", "Gary"], played(:strangers)
  end

  test "the balls beside one that is a Pokemon are all an object; with the assist the false one is told" do
    PokeAccess::Config.language = :en
    ball = PokeAccess::I18n.t(:loc_object)
    real, fake = played(:balls)[0][1]
    assert_equal [ball, ball], played(:balls)[0][0]
    assert_equal t(:loc_false_item, :look => ball, :name => "Voltorb"), fake
    refute_equal ball, real
    assert_equal [[real], [real]], played(:balls)[1]
  ensure
    PokeAccess::Config.language = :es
  end

  test "a character is said by their battle, their sheet or their own line, anyone else by what their sheet shows" do
    assert_equal ["Tate & Liza", "Ash", "Prof. Elm", "Thaddeus", "Boy", "Scientist", "person", "Oak", "Oak", "Boy", "Trader",
                  "Drake"], played(:people)
  end

  test "the trees, plots, posts, desks and meteors the map draws are said as what they are" do
    PokeAccess::Config.language = :en
    words = [:gcr_nectar_tree, :loc_berry_patch, :loc_berry_patch, :loc_sign, :gcr_contest_desk, :rbe_meteor]
    assert_equal words.map { |key| t(key) }, played(:drawn)
    assert_equal [t(:perseida_honey_tree)] * 2, played(:honey)
    assert_equal [false, true], played(:tree_filed)
  ensure
    PokeAccess::Config.language = :es
  end

  test "a step on the game's own ground counts as grass where its map rolls that ground's Pokemon, a cave's floor never" do
    assert_equal [[true, true], [false, false], [false, false], [false, false]], played(:ground)[0]
  end

  test "each of its grounds is said as it is drawn, the red flowers' tag only where those flowers grow" do
    assert_equal [:gcr_dark_grass, nil, :gcr_purple_flowers, nil, nil], played(:ground)[1]
    assert_equal [:gcr_red_flowers, false], played(:ground)[2]
  end

  test "the PC's panel says the Alpha symbol it paints" do
    assert_equal [t(:bt_m_alpha), :full], played(:boxed)[0]
    refute_equal t(:bt_m_alpha), played(:boxed)[1].to_a[0]
  end

  test "the party panel, which paints no symbol for an Alpha, says none" do
    assert_equal [[], []], played(:panel)
  end

  test "the summary describes the Max Move it paints in a move's place" do
    assert_equal :max_flare, played(:described)
  end

  test "the speed key is said in a battle too" do
    assert_equal [t(:turbo_speed, :n => "2")], played(:speed)
  end

  test "the unseen edges of the sea are not listed" do
    assert_equal [true, true, false], played(:edges)
  end
end
