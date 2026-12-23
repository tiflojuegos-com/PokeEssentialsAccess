# What only Platinum Dawn has: the count of battles its Pokedex entry swaps in for the size, the crowd and the judges of
# its contest halls and the events of Sinnoh whose editor name gives something away or holds for one page alone. The
# profile loaded whole over doubles with the shape of its scripts, in a process of its own.
class PlatinumDawnSinnohGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    module GameData
      class Species
        NAMES = { :RHYPERIOR => "Rhyperior", :PIKACHU => "Pikachu" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class TrainerType
        CLASSES = { 23 => ["POKEMONBREEDER", "Breeder"], 209 => ["TEAMGALACTIC_M", "Team Galactic"],
                    :SCIENTIST => ["SCIENTIST", "Scientist"] }
        def self.try_get(id); CLASSES[id] ? new(id) : nil; end
        def id; CLASSES[@i][0].to_sym; end
        def name; CLASSES[@i][1]; end
      end
    end

    # The halls' tables: the tiles the game reads as counters.
    class Game_Map
      attr_accessor :counters
      def counter?(x, y); (@counters || []).include?([x, y]); end
    end

    # The info page as drawPageInfo paints it, C swapping the count in for the size.
    class PokemonPokedexInfo_Scene
      attr_accessor :battled
      def species=(id); @species = id; end
      def press_c; @checkingNumberBattled = !@checkingNumberBattled; drawPage(1); end

      def drawPage(page)
        rows = [["#{@species} 007", 246, 36, 0]]
        if @checkingNumberBattled
          rows.push(["Number Battled:", 314, 152, 0], [battled, 472, 184, 1])
        else
          rows.push(["Height", 314, 152, 0], ["Weight", 314, 184, 0], ["0.4 m", 470, 152, 1], ["6.0 kg", 482, 184, 1])
        end
        rows.push(["Mouse Pokemon", 246, 68, 0])
        drawTextEx(nil, 40, 244, 432, 4, "It keeps its tail raised.")
        pbDrawTextPositions(nil, rows)
        page
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # The info page of a species, open, whose count reads battled, at a verbosity level.
    def pd_page(level, battled = "003")
      PokeAccess::Config.verbosity = level
      scene = PokemonPokedexInfo_Scene.new
      scene.species = :PIKACHU
      scene.battled = battled
      scene.drawPage(1)
      scene
    end

    # An event of map with these pages, each [sheet, message or nil], the live one by index.
    def pd_event(map, id, name, pages, live = 0, x = 5, y = 5)
      built = pages.map do |sheet, text|
        TestPage.new(:sprite => sheet, :list => (text ? [TestCmd.new(101, [text])] : []).push(TestCmd.new(0, [])))
      end
      event = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => built, :active_page => built[live])
      event.instance_variable_set(:@map_id, map)
      $game_map.map_id = map
      event
    end

    # [hidden, name] of an event of a hall, with a table at (29, 20).
    def pd_hall(*args)
      $game_map.counters = [[29, 20]]
      ev = pd_event(*args)
      [PokeAccess::Locator.hidden?(ev), PokeAccess::Locator.target_name(ev)]
    end

    def pd_name(*args); PokeAccess::Locator.target_name(pd_event(*args)); end

    probe(:swap) { [:brief, :medium, :full].map { |level| s = pd_page(level); [said { s.press_c }, said { s.press_c }] } }
    probe(:unknown) { s = pd_page(:brief, "???"); said { s.press_c } }
    probe(:kept) { s = pd_page(:brief); s.press_c; PokeAccess::Info.info_text }
    probe(:next_species) { s = pd_page(:full); s.press_c; s.species = :MEW; said { s.drawPage(1) }.length }
    probe(:other_page) { s = pd_page(:full); said { s.drawPage(1) } }

    probe(:crowd) do
      [pd_hall(180, 24, "Person", [["RHYPERIOR", nil]], 0, 22, 20), pd_hall(591, 15, "Person", [["trchar011", nil]], 0, 31, 19)]
    end
    probe(:judges) do
      [pd_hall(180, 9, "Person", [["NPC 06", nil]], 0, 29, 19),
       pd_hall(180, 13, "Dr Footstep", [["NPC 07", "\\bFor the Performance Stage I'll be judging."]], 0, 29, 35)]
    end
    probe(:speaking) do
      [pd_hall(180, 1, "Person", [["NPC 16", "\\rWelcome."]], 0, 5, 3),
       pd_hall(536, 7, "Kenny", [["trchar037", nil]], 0, 5, 5), pd_hall(180, 5, "Person", [["NPC 16", nil], ["NPC 16", "Hi."]])]
    end
    # The same Pokemon of the crowd where a rule on names leaves it none, as the common's does with a sheet that belies it.
    probe(:unnamed) do
      loc = class << PokeAccess::Locator; self; end
      loc.send(:alias_method, :pd_own_name, :own_name)
      loc.send(:define_method, :own_name) { |_ev| "" }
      begin
        pd_hall(180, 30, "Person", [["RHYPERIOR", nil]], 0, 23, 22)[0]
      ensure
        loc.send(:alias_method, :own_name, :pd_own_name)
      end
    end
    probe(:elsewhere) { pd_hall(506, 24, "Person", [["RHYPERIOR", nil]], 0, 22, 20) }

    probe(:people) do
      [pd_name(591, 102, "Jessie", [["", nil], ["trchar006", "\\rJessilina: This festival is already mine."]], 1),
       pd_name(562, 23, "Trade - Advanced", [["trchar000_3", "\\bAsh: Hi \\PN. I'm wondering if you can help me out."]]),
       pd_name(551, 34, "Trainer", [["NPC 15", "\\bThe Gym Leader is currently away."]]),
       pd_name(557, 2, "League", [["NPC 16", "\\rHello. Here you can register for the tournament."]]),
       pd_name(514, 17, "Places", [["", "Ash: Sandgem Town\\n"]])]
    end

    # A gym's guide where Ash stood, who is not him; the same townsperson where no page shows a character, or where the
    # line says it is them.
    probe(:stand_ins) do
      ash = ["trchar000_3", "\\bAsh: Hey, it's \\PN."]
      guide = ["NPC 15", "\\bCrasher Wake uses Water type Pokemon."]
      [pd_name(594, 15, "Ash", [ash, guide], 1), pd_name(594, 15, "Ash", [ash, guide], 0),
       pd_name(514, 16, "Johanna", [["NPC 28", "\\rGood morning."], ["NPC 28", "\\rTake care."]]),
       pd_name(607, 12, "Cynthia", [["trchar198", "\\rCynthia: Hi."], ["NPC 11", "\\rCynthia: I am in disguise."]], 1),
       pd_name(628, 18, "Gate", [["", nil], ["trchar209", "\\bTeam Galactic will return."]], 1)]
    end
    probe(:notes) do
      offer = "\\rI'm looking for a Electabuzz."
      [pd_name(626, 2, "Trade", [["trchar023", offer]]), pd_name(542, 26, "Trader - Basic", [["NPC 05", offer]]),
       pd_name(527, 3, "Fossil reviver", [["trainer_SCIENTIST", "\\bOh, hello. I'm a scientist."]])]
    end
    probe(:counted) do
      [["Slot Machine 10, size(1,5)", ""], ["Voltorb Flip 2", ""], ["Voltorb Flip man 4", "NPC 17"], ["Contestant 1", "trchar010"]].map do |name, sheet|
        pd_name(162, 9, name, [[sheet, "\\bGo ahead and play my Coin game!"]])
      end
    end
    # An item ball whose page only hands TM10 over, and one that says what it holds first.
    probe(:gift_balls) do
      gift = lambda { |said| said.concat([TestCmd.new(111, [12, "pbReceiveItem(:TM10)"]), TestCmd.new(0, [])]) }
      [[], [TestCmd.new(101, ["This ball contain a Phione."])]].map do |said|
        ev = TestGameEvent.new(:id => 1, :x => 5, :y => 5, :name => "Item", :pages => [TestPage.new(:sprite => "Object ball", :list => gift.call(said))])
        $game_map.map_id = 512
        PokeAccess::Locator.target_name(ev)
      end
    end
    probe(:berry) { pd_name(538, 15, "HiddenItem", [["berrytreeORANBERRY", nil], ["", nil]]) }
  RUBY

  profile "platinumdawn", WORLD, PLAY, "gamedata"

  test "C on the entry's page says only what it swapped, at every level" do
    swap = [[["Number Battled: 003", true]], [["Height, 0.4 m, Weight, 6.0 kg", true]]]
    assert_equal [swap, swap, swap], played(:swap)
  end

  test "the count of a species not owned is said as unknown" do
    assert_equal [["Number Battled: #{t(:pdx_unknown_short)}", true]], played(:unknown)
  end

  test "the info key keeps the whole page with the count" do
    assert_equal "PIKACHU 007, Mouse Pokemon, Number Battled: 003, It keeps its tail raised.",
                 played(:kept).sub(/, #{Regexp.escape(t(:pdx_type, :t => ""))}[^,]*/, "").sub(", #{t(:dex_caught)}", "")
  end

  test "another species is read whole with the count still in, and a page redrawn as it was says nothing" do
    assert_equal [1, []], [played(:next_species), played(:other_page)]
  end

  test "the crowd of a contest hall is left out of the list, its judges and everyone who speaks are not" do
    judge = [false, t(:pd_contest_judge)]
    assert_equal [true, true, true], played(:crowd).map(&:first).push(played(:unnamed))
    assert_equal [judge, judge], played(:judges)
    assert_equal [false, false, false], played(:speaking).map(&:first)
    assert_equal [false, "Rhyperior"], played(:elsewhere)
  end

  test "people and things of Sinnoh are said by their own lines, not by what the editor calls them" do
    person = t(:loc_person)
    assert_equal ["Jessilina", "Ash", person, person, t(:loc_sign)], played(:people)
  end

  test "a townsperson in a character's place is not said as them, unless their own line says so" do
    assert_equal [t(:loc_look_man), "Ash", "Johanna", "Cynthia", "Team Galactic"], played(:stand_ins)
  end

  test "who trades or revives fossils is said by their sheet, not by the editor's note" do
    assert_equal ["Breeder", t(:loc_look_boy), "Scientist"], played(:notes)
  end

  test "the machines of the Game Corner lose the count the editor keeps, a contestant does not" do
    assert_equal ["Slot Machine", "Voltorb Flip", "Voltorb Flip man", "Contestant 1"], played(:counted)
  end

  test "an item ball that hands its item over as a present names it, one that speaks first does not" do
    assert_equal [t(:loc_object_named, :name => "ItemTM10"), t(:loc_object)], played(:gift_balls)
  end

  test "a berry tree the map draws is a berry plant with its berry, never a hidden item" do
    assert_equal "#{t(:loc_berry_plant)}, ItemORANBERRY", played(:berry)
  end
end
