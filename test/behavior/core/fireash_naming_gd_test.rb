# The names Fire Ash's events are said by, with the profile loaded whole over events shaped like the game's: a Pokemon by the
# species its sheet draws, a character by theirs, and the editor's own words and notes left out. In a process of its own,
# since its overrides would reach every other test here.
class FireashNamingGdTest < ProfileProcessTest
  T = PokeAccess::I18n

  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The game's own graphics lookup: it lacks one numbered sheet.
    def pbResolveBitmap(path); path =~ /trchar352\z/ ? nil : path; end

    # The species and trainer types the maps' sheets wear, under the names and numbers the game's data gives them.
    module GameData
      class Species
        NAMES = { :MEOWTH => "Meowth", :WOBBUFFET => "Wobbuffet", :POPPLIO => "Popplio", :MRMIME => "Mr. Mime",
                  :GEODUDE => "Geodude", :CHANSEY => "Chansey", :VULPIX => "Vulpix", :KROKOROK => "Krokorok",
                  :NIDORANmA => "Nidoran\xE2\x99\x82" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class TrainerType
        IDS = { 20 => :LADY, 7 => :BEAUTY, 105 => :PALACEMAVEN_Spenser, 108 => :POKEMONCOORDINATOR_Dawn,
                223 => :POKEMONPERFORMER_Serena1, 224 => :POKEMONTRAINER_Goh, 113 => :LEADER_CrasherWake,
                239 => :TEAMROCKET1, 210 => :TEAMGALACTIC_Saturn,
                61 => :LEADER_Surge, 352 => :SECRET_Chili, 26 => :RUINMANIAC, 27 => :SAILOR, 123 => :LEADER_Chili,
                124 => :LEADER_Cress }
        TITLES = { :LADY => "Lady", :BEAUTY => "Beauty", :LEADER_Cilan => "Gym Leader", :MASKEDROYAL => "Masked",
                   :TAMER => "Tamer", :SCIENTIST => "Scientist", :RUINMANIAC => "Ruin Maniac", :SAILOR => "Sailor",
                   :GENTLEMAN => "Gentleman", :SECRET_N => "Secret", :COOLCOUPLE => "Cool Couple", :POKEMONTRAINER_Shauna => "Pokemon Trainer" }
        def self.try_get(id)
          key = id.is_a?(Integer) ? IDS[id] : id
          key && (TITLES[key] || IDS.value?(key)) ? new(key) : nil
        end
        def id; @i; end
        def name; TITLES.fetch(@i, "Class of #{@i}"); end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event of map wearing sprite on its one action page, which runs list.
    def fa_event(name, sprite, list = nil, opts = {})
      list ||= [TestCmd.new(101, ["..."])]
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sprite, :pattern => opts[:pattern] || 0,
                          :list => list.dup.push(TestCmd.new(0, [])))
      event = TestGameEvent.new(:id => opts[:id] || 5, :x => 5, :y => 5, :name => name, :pages => [page])
      event.instance_variable_set(:@map_id, opts[:map] || 33)
      event
    end

    def fa_script(*lines); lines.map { |line| TestCmd.new(355, [line]) }; end

    def fa_names(rows)
      PokeAccess::Config.language = :en
      rows.map { |row| PokeAccess::Locator.target_name(fa_event(*row)) }
    ensure
      PokeAccess::Config.language = :es
    end

    battle = lambda { |klass, name| fa_script("pbTrainerBattle(:#{klass},\"#{name}\")") }

    probe(:pokemon) do
      fa_names([["Pokemon", "MEOWTH"], ["Encouter Pokemon", "WOBBUFFET"], ["Team Rocket", "MEOWTH"], ["Primarina", "POPPLIO"],
                ["Mr Mime", "MRMIME"], ["Pokemon", "CHANSEY Shiny"], ["Snowy", "VULPIX_1"], ["Pokemon", "NIDORANmA"],
                ["Vendor", "MEOWTH", fa_script("pbPokemonMart([:POTION])")],
                ["Encouter Pokemon", "Pokemon 39", nil, { :pattern => 3 }], ["Alolan Geodude", "GEODUDE_1"],
                ["Alolan Vulpix", "MEOWTH"]])
    end

    probe(:characters) do
      fa_names([["Person", "trchar105"], ["Person", "trchar223"], ["Person", "trchar020"], ["Team Rocket", "trchar072"],
                ["Person", "trchar110"], ["Dawn", "trchar105"], ["Gauntlet 1", "SECRET_CrasherWake"],
                ["Team Galactic", "trchar210"], ["Mayhem3", "SECRET_TateandLiza"], ["Person", "trchar000_7"],
                ["HIT", "SECRET_Hitsu"], ["Luc-ker", "SECRET_Luc"], ["Lt. Surge", "trchar061"], ["Brock", "trchar352"],
                ["Cilan", "trchar122"], ["Cilan", "trchar123"]])
    end

    # Someone whose name is one letter, or one the editor's word holds by chance, and who stands under the word for a place.
    probe(:letters) do
      fa_names([["Mayhem2", "SECRET_N"], ["Gauntlet10", "SECRET_N"], ["Mayhem2", "SECRET_May"], ["LUC DESPAIR", "SECRET_Luc"],
                ["Trainer(7)", "SECRET_N", battle.call("SECRET_N", "N"), { :trigger => 2 }], ["Gate", "trchar026"], ["Gate", ""]])
    end

    # [hidden, name] of an event of map whose page wears sprite and says line, or does nothing.
    fa_seen = lambda do |map, id, name, sprite, line|
      was = $game_map.map_id
      $game_map.map_id = map
      event = fa_event(name, sprite, line ? [TestCmd.new(101, [line])] : [], { :map => map, :id => id })
      seen = [PokeAccess::Locator.hidden?(event), PokeAccess::Locator.target_name(event)]
      $game_map.map_id = was
      seen
    end

    probe(:sisters) do
      [[4, "Misty", "Daisy"], [6, "Psyduck", "Lily"], [7, "Azurill", "Violet"]].map do |id, editor, name|
        fa_seen.call(95, id, editor, "trchar007", "#{name}: We run the Gym here.")[1]
      end
    end

    probe(:desk) { fa_seen.call(557, 2, "League", "NPC 16", "\\rHello. Here you can register for the tournament.")[1] }

    probe(:stands) do
      crowd = [274, 972, 980, 636, 483, 33].map { |map| fa_seen.call(map, 9, "Person", "trchar037", nil) }
      others = [fa_seen.call(972, 9, "Person", "trchar037", "Hi."), fa_seen.call(972, 1, "Bea", "trchar037", nil)]
      crowd.concat(others).map { |hidden, _name| hidden }
    end

    # The man of the Glitter Lighthouse's lift, on the page where a gentleman fought and on his own.
    probe(:lift) do
      was = $game_map.map_id
      $game_map.map_id = 312
      fought = fa_event("Trainer(1)", "trchar017", battle.call("GENTLEMAN", "Alfred"), { :trigger => 2, :map => 312, :id => 2 })
      own = fa_event("Trainer(1)", "trchar027", [TestCmd.new(101, ["\\bDo you want to go up?"])])
      pages = [fought, own].map { |event| event.instance_variable_get(:@event).pages[0] }
      names = pages.map do |page|
        event = TestGameEvent.new(:id => 2, :x => 5, :y => 5, :name => "Trainer(1)", :pages => pages, :active_page => page)
        event.instance_variable_set(:@map_id, 312)
        PokeAccess::Locator.target_name(event)
      end
      $game_map.map_id = was
      names
    end

    probe(:trainers) do
      fa_names([["Trainer(4)", "trchar120", battle.call("LEADER_Cilan", "Cilan"), { :trigger => 2 }],
                ["Trainer(2)", "trchar188", battle.call("MASKEDROYAL", "Royal"), { :trigger => 2 }],
                ["Trainer(4)", "NPC 73", battle.call("POKEMONTRAINER_Shauna", "Shauna"), { :trigger => 2 }],
                ["League Battle", "trchar030", battle.call("TAMER", "Devin"), { :trigger => 2 }],
                ["Double trainer F", "trchar036", battle.call("COOLCOUPLE", "Ty and Sue"), { :trigger => 2 }],
                ["Trainer1)", "trchar020", battle.call("LADY", "Zalta"), { :trigger => 2 }]])
    end

    probe(:words) do
      fa_names([["Item", "trchar020"], ["Mart", "NPC 19", fa_script("pbPokemonMart([:POTION])")], ["Cashier top", "NPC 19"],
                ["Trader - Basic", "NPC 05"], ["Top 16 Cop", "NPC 20"], ["Sign", "trchar020"],
                ["Heal", "NPC 22", [TestCmd.new(314, [0])]], ["Healing, size(2,1)", "", [TestCmd.new(314, [0])]], ["Hyper Trainer Fix", "NPC 05"], ["VENDING MACH", "VEND"], ["Egg", "Object egg"],
                ["Pokemon", "Object egg"], ["Brodie", "trchar007", nil, { :map => 430, :id => 14 }],
                ["Brodie", "NPC 05", nil, { :map => 430, :id => 14 }],
                ["Snivy", "Object ball", fa_script("pbWildBattle(:FOONGUS,30)")], ["Fire ball", "Object ball"]])
    end

    probe(:speakers) do
      says = lambda { |line| [TestCmd.new(101, [line])] }
      fa_names([["Person", "trchar020", says.call("\\rYolanda: Hello.")], ["Heal", "NPC 16", says.call("\\rNurse Joy: Rest.")],
                ["HealM", "NPC GC 05", says.call("\\rNurse Joy: Rest.")], ["Professor", "NPC 38", says.call("\\bSycamore: Hi.")],
                ["Person", "trchar020", says.call("Rotom Dex: A call.")], ["Person", "trchar105", says.call("\\bGoh: Hi.")],
                ["Vendor", "NPC 19", says.call("\\bBob: Hi.")]])
    end

    probe(:looks) do
      fa_names([["Person", "NPC 10"], ["Person", "NPC 03"], ["NPC", "NPC 19"], ["Item", "NPC 09"], ["Person", "NPC 41"],
                ["Bill", "NPC 25"], ["Counter(3)", "NPC 65"]])
    end

    probe(:lounge) do
      fa_names([["Heal", "NPC GC 14"], ["UNLOCK", "NPC GC 02"], ["NPC11", "NPC GC 09"], ["NPC7", "NPC GC 16"],
                ["PRACTICE", "NPC GC 01"], ["NPC4", "NPC GC 01"]])
    end

    probe(:unseen) do
      way_out = [TestCmd.new(201, [0, 34, 5, 5, 2, 0])]
      [["Entrance", "e4wall", []], ["Wall left", "elevatorwall", []], ["Controlling event", ""], ["Event", ""],
       ["Event", "", way_out, { :trigger => 1 }], ["Controlling event", "NPC 05"], ["Sign", ""]].map do |row|
        PokeAccess::Locator.hidden?(fa_event(*row))
      end
    end

    probe(:placed) do
      was = $game_map.map_id
      gone = [515, 516].map do |map|
        $game_map.map_id = map
        PokeAccess::Locator.hidden?(fa_event("Kecleon", "", nil, { :map => map, :id => 27 }))
      end
      $game_map.map_id = was
      potion = fa_event("Max Potion", "", nil, { :map => 412, :id => 17 })
      gone + [PokeAccess::Locator.target_name(potion), PokeAccess::Locator.event_category(potion)]
    end

    probe(:machine) { PokeAccess::Locator.event_category(fa_event("VENDING MACH", "VEND")) }
  RUBY

  profile "fireash", WORLD, PLAY, "gamedata"

  test "a Pokemon is said by the species its sheet draws, whatever the editor called it, but for a nickname or its form" do
    assert_equal ["Meowth", "Wobbuffet", "Meowth", "Popplio", "Mr. Mime", "Chansey, shiny", "Snowy", "Nidoran\xE2\x99\x82",
                  "Meowth, shopkeeper", "Krokorok", "Alolan Geodude", "Meowth"], played(:pokemon)
  end

  test "a character is said by their name, each sheet read by the trainer type it was drawn for, one the game lacks by none" do
    assert_equal ["Dawn", "Goh", "Lady", "Jessie", "Crasher Wake", "Dawn", "Crasher Wake", "Saturn", "Tate and Liza",
                  "person", "Hitsu", "Luc-ker", "Lt. Surge", "Brock", "Chili", "Cress"], played(:characters)
  end

  test "N and May are said by their names where the editor's word only holds their letters, a Gate's visitor by their class" do
    assert_equal ["N", "N", "May", "Luc Despair", "N", "Ruin Maniac", "Gate"], played(:letters)
  end

  test "Misty's sisters are said by the names they give, and the desk of the Tag Battle is no League" do
    assert_equal [%w[Daisy Lily Violet], T.t(:loc_person)], [played(:sisters), played(:desk)]
  end

  test "a sailor who works the lift where a gentleman fought is not said as the gentleman" do
    assert_equal %w[Gentleman Sailor], played(:lift)
  end

  test "the crowd in the stands of the stadiums is not listed, whoever speaks or has a name there is" do
    assert_equal [true, true, true, true, true, false, false, false], played(:stands)
  end

  test "a trainer whose class belongs to one character is said by their name, any other by the class" do
    assert_equal ["Cilan", "Masked Royal", "Shauna", "Tamer", "Cool Couple", "Lady"], played(:trainers)
  end

  test "the editor's words that name nobody and the notes after a name are left out" do
    assert_equal ["Lady", "shopkeeper", "Cashier", "Boy", "Cop", "Lady", "healing attendant", "Healing spot",
                  "Hyper Trainer", "Vending Machine", "Egg", "Egg", "Beauty", "Brodie", "object", "Fire ball"], played(:words)
  end

  test "someone under no name or a role is said by the name their own line gives, never a device's" do
    assert_equal ["Yolanda", "Nurse Joy", "Nurse Joy", "Sycamore", "Lady", "Dawn", "Vendor"], played(:speakers)
  end

  test "a townsperson with no name at all is said by what their sheet shows" do
    assert_equal ["Old man", "Little girl", "shopkeeper", "Cook", "person", "Bill", "Eusine"], played(:looks)
  end

  test "a guest of the Grandeur Club is said by what their own sheet shows, one noted as a healer who heals nobody too" do
    assert_equal ["Man", "Guard", "Cook", "Scientist", "Practice", "person"], played(:lounge)
  end

  test "the walls that do nothing and the calls that draw nothing are not listed, an exit under the same word is" do
    assert_equal [true, true, true, true, false, false, false], played(:unseen)
    assert_equal :objects, played(:machine)
  end

  test "a Kecleon gone unseen is not listed, and an item with no picture is said to be hidden" do
    assert_equal [true, false, T.t(:loc_hidden_item), :extras], played(:placed)
  end
end
