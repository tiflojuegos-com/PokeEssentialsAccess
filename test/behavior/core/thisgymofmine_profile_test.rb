# The Pokemon This Gym of Mine profile loaded whole under the gen-6 engine, over doubles with the shape of its stock
# Essentials 18.1 scripts: its name, its passability, and the list of Pokedexes the pause menu opens when two are
# viable, whose row is said again each time a Pokedex closes back onto it, and the locator's names its maps need
# (games/thisgymofmine/naming.rb). In a process of its own, its overrides would reach every other test here.
class ThisGymOfMineProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # 0204_PScreen_PokedexMenu.rb: the list (a command window with each dex's seen, owned and length) and the scene
    # whose pbScene the screen runs once for every Pokedex it opens.
    class Window_DexesList < Window_DrawableCommand
      def initialize(commands, commands2, _width); super(commands); @commands2 = commands2; end
    end
    # The game's species and trainer classes the locator's names read, by number as its PB tables keep them.
    module PBSpecies
      PIKACHU = 25
      NIDORANmA = 32
      def self.getName(id); { 25 => "Pikachu", 32 => "Nidoran♂" }[id]; end
    end
    module PBItems
      ICYROCK = 282
      def self.getName(id); { 282 => "Icy Rock" }[id]; end
    end
    module PBTrainers
      RIDERGANG = 70
      def self.getName(id); { 70 => "Rider Gang", 20 => "Lady", 32 => "Rough Rider", 39 => "Pok\u00E9mon Ranger" }[id]; end
    end
    module PBStatuses; POISON = 2; end unless defined?(PBStatuses)
    class PokemonPokedexMenu_Scene
      attr_reader :sprites
      def pbStartScene(commands, commands2)
        @sprites = { "commands" => Window_DexesList.new(commands, commands2, 428) }
        @sprites["commands"].update
      end
      def pbScene
        @sprites["commands"].update
        @sprites["commands"].index
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:plain_passability) { PokeAccess::World::Probe.plain? }
    probe(:poison) do
      foe = Struct.new(:status, :statusCount)
      [foe.new(2, 0), foe.new(2, 1), foe.new(1, 3)].map { |b| PokeAccess::Battle.shown_status(b) }
    end
    probe(:dex_list) do
      scene = PokemonPokedexMenu_Scene.new
      opened = said { scene.pbStartScene(["Armonie Pokédex", "National Pokédex", "Exit"], [[10, 5, 150], [12, 5, 721]]) }
      first = said { scene.pbScene }
      back = said { scene.pbScene }
      [opened, first, back]
    end

    require File.join(Harness::ROOT, "test", "support", "world_builder")
    filed = lambda do |map, id, editor, sprite, list|
      $game_map.map_id = map
      page = TestPage.new(:trigger => 0, :sprite => sprite, :list => list + [TestCmd.new(0, [])])
      event = TestGameEvent.new(:id => id, :name => editor, :pages => [page], :active_page => page)
      $game_map.events.clear
      $game_map.events[id] = event
      World.next_frame
      locator = PokeAccess::Locator
      [locator.hidden?(event) ? :hidden : locator.target_name(event)] +
        [:people, :objects, :signs, :extras, :exits].select { |c| locator.in_category?(event, c) }
    end
    say = lambda { |text| [TestCmd.new(101, [text])] }
    shop = [TestCmd.new(355, ["pbPokemonMart([:POTION])"])]
    lookouts = 'pbTrainerBattle(:RIDERGANG,"Lookouts")'
    probe(:quest_item) do
      quest = say.call("This is the item your Gym Guide wanted!")
      [false, true].map do |on|
        PokeAccess::Config.name_items = on
        filed.call(91, 5, "Item", "Object ball", quest)
      end
    end
    PokeAccess::Config.name_items = true
    probe(:naming) do
      {
        :desiree => filed.call(32, 34, "EV034", "trchar007", say.call("Oh! \\PN, its me, Desiree!")),
        :jacob => filed.call(32, 35, "EV035", "NPC 19", say.call("Man, what am I going to say?")),
        :liz => filed.call(32, 36, "EV036", "NPC 26", say.call("Oh! Hey ya, \\PN. It's me, Liz.")),
        :amanda => filed.call(31, 2, "EV002", "trchar023", say.call("Oh! Hi, there! My name is Amanda.") + shop),
        :shane => filed.call(45, 1, "Dev", "trchar073", say.call("Hello, \\PN!")),
        :lillith => filed.call(77, 1, "EV001", "NPC 04", say.call("Oh, hello.")),
        :mr_fish => filed.call(88, 1, "EV001", "NPC 12", say.call("They call me Mr. Fish.") + shop),
        :kim => filed.call(3, 4, "EV004", "trchar032", say.call("CrushGirl Kim: Give them everything you've got and")),
        :davy => filed.call(20, 1, "EV001", "trchar039", say.call("Camper Davy: My sister has always wanted a Vulpix")),
        :visitor => filed.call(4, 20, "EV020", "trchar020", say.call("Love what your doing with the place, \\PN.")),
        :friendship => filed.call(16, 3, "EV003", "trchar032", say.call("Hey! I can see if your Pokemon like you or not. Would")),
        :candy_man => filed.call(84, 4, "Mart", "NPC 07", say.call("I'm the Rare Candy Man.") + shop),
        :clerk => filed.call(18, 2, "Mart", "NPC 19", shop),
        :not_a_shop => filed.call(18, 9, "Mart", "NPC 19", say.call("Welcome!")),
        :crying => filed.call(81, 14, "EV014", "phone009", say.call("...")),
        :pikachu => filed.call(46, 8, "EV008", "Pokemon 01", say.call("Pik! A!")),
        :nidoran => filed.call(46, 9, "EV009", "Pokemon 04", say.call("Ni do!")),
        :lookout => filed.call(95, 4, "Other", "trchar036", [TestCmd.new(355, [lookouts])]),
        :rr => filed.call(94, 2, "RR1", "trchar013", []),
        :goon => filed.call(32, 41, "Goon_2", "trchar013", []),
        :regular => filed.call(4, 1, "EV001", "BuildingNormal", []),
        :neo => filed.call(32, 19, "EV019", "BuildingNeo", say.call("Would you like to remove this building?")),
        :quirky => filed.call(4, 17, "EV017", "BuildingEyeCatching", []),
        :plot => filed.call(32, 19, "EV019", "trchar014",
                            say.call("A new building is set to be constructed here, but we")),
        :builder_off_plot => filed.call(32, 33, "EV033", "trchar014", say.call("The city is looking great!")),
        :type => filed.call(1, 3, "EV003", "", say.call("Do you chose Fire?")),
        :other_sign => filed.call(1, 3, "EV003", "", say.call("Welcome!")),
        :bed => filed.call(43, 12, "EV012", "", say.call("Advance the day?")),
        :mailbox => filed.call(32, 27, "EV027", "", say.call("There are three applications here.")),
        :shut_house => filed.call(32, 8, "Home door", "doors4", say.call("You can't just let yourself in!")),
        :open_house => filed.call(32, 8, "Home door", "doors4", [TestCmd.new(201, [0, 43, 7, 8, 0, 0])]),
        :quick_start => filed.call(1, 2, "Quick start intro", "", [TestCmd.new(355, ["pbTrainerName(\"Red\")"])]),
        :elsewhere => filed.call(2, 2, "Quick start intro", "", say.call("Hi."))
      }
    end
  RUBY

  profile "thisgymofmine", WORLD, PLAY

  test "a bad poisoning is said apart from a plain one, as the box draws it" do
    plain, bad, asleep = played(:poison)
    assert_equal t(:st_toxic), bad
    refute_includes [plain, asleep], bad
  end

  test "the profile loads whole under its engine, every hook of it bound or optional" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
  end

  test "it stamps its name and keeps the probe's answers past an event" do
    assert_equal "thisgymofmine", played(:profile_name)
    assert_equal true, played(:plain_passability)
  end

  test "the list of Pokedexes says its row as it opens, not again as its loop starts, and again back from a Pokedex" do
    opened, first, back = played(:dex_list)
    assert_equal 1, opened.length, "the opening row"
    assert_match(/Armonie/, opened[0][0])
    assert_equal [], first, "the loop's first run"
    assert_equal [opened[0][0]], back.map { |text, _cut| text }, "back from a Pokedex"
  end

  test "people the dialogue names are said by their names, not as a person or by the editor's word" do
    names = played(:naming)
    expected = { :desiree => "Desiree", :jacob => "Jacob", :liz => "Liz", :amanda => "Amanda", :shane => "Shane",
                 :lillith => "Lillith", :mr_fish => "Mr. Fish", :candy_man => "Rare Candy Man" }
    expected.each { |key, name| assert_equal [name, :people], names[key], key.to_s }
  end

  test "a challenger on a trainer's sheet is said by the name they give, not by the class the game renamed to its gang" do
    names = played(:naming)
    assert_equal [["Crush Girl Kim", :people], ["Camper Davy", :people], ["Lady", :people]],
                 [names[:kim], names[:davy], names[:visitor]]
    assert_equal [t(:loc_look_girl), :people], names[:friendship]
  end

  test "a clerk the editor calls Mart is a shopkeeper, and a Mart that sells nothing keeps its name" do
    names = played(:naming)
    assert_equal [t(:loc_shopkeeper), :people], names[:clerk]
    assert_equal ["Mart", :people], names[:not_a_shop]
  end

  test "the goons said by their editor codes are Goon, and the second lookout is its trainer class" do
    names = played(:naming)
    assert_equal [["Goon", :people], ["Goon", :people]], [names[:rr], names[:goon]]
    assert_equal ["Rider Gang", :people], names[:lookout]
  end

  test "by sheet, the crying girl is a person and the classroom Pokemon their species" do
    names = played(:naming)
    assert_equal [t(:loc_person), :people], names[:crying]
    assert_equal [["Pikachu", :people], ["Nidoran\u2642", :people]], [names[:pikachu], names[:nidoran]]
  end

  test "a plot's building says the look its plans gave it, and an empty plot is one, said by its builder's words" do
    names = played(:naming)
    assert_equal [[t(:tgom_building_regular), :objects], [t(:tgom_building_neo), :objects],
                  [t(:tgom_building_quirky), :objects]], [names[:regular], names[:neo], names[:quirky]]
    assert_equal [t(:tgom_plot), :objects], names[:plot]
    assert_equal [t(:loc_person), :people], names[:builder_off_plot]
  end

  test "the Intro's choices say their type, the shut house door, bed and mailbox their thing; the quick start hides" do
    names = played(:naming)
    assert_equal [t(:tgom_type_choice, :type => "Fire"), :signs], names[:type]
    assert_equal [t(:loc_sign), :signs], names[:other_sign]
    assert_equal [t(:tgom_bed), :signs], names[:bed]
    assert_equal t(:tgom_mailbox), names[:mailbox][0]
    assert_equal [t(:loc_sign_locked), :exits], names[:shut_house]
    refute_equal t(:loc_sign_locked), names[:open_house][0]
    assert_equal :hidden, names[:quick_start][0]
    refute_equal :hidden, names[:elsewhere][0]
  end

  test "the quest's Icy Rock ball says its item only while items are named, as any other ball" do
    off, on = played(:quest_item)
    assert_equal [t(:loc_object), :objects], off
    assert_equal [t(:loc_object_named, :name => "Icy Rock"), :objects], on
  end
end
