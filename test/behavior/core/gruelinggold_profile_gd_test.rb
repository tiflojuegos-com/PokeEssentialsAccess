# The Pokemon Grueling Gold profile loaded whole, over doubles with the shape of its scripts: its keys, the Rock Climb of
# its HM Catalogue, the summary's STATS and MOVES pages, the Pokedex entry's moves, the windows beside the pause menu and
# the party's, and the events its editor misnames. In a process of its own, since its overrides would reach every other
# test here and it defines classes other games' tests do.
class GruelingGoldProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    SPEEDUP_STAGES = [1, 3]
    $GameSpeed = 0

    # The six main stats as GameData::Stat walks them, and the bag's items as GameData::Item walks them: two that teach
    # Scald, the last the one pbFindTM gives.
    module GameData
      class Stat
        MAIN = [:HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]
        def self.each_main; MAIN.each { |s| yield new(s) }; end
        def id; @i; end
      end

      class Item
        def self.each; [:POTION, :TM12, :TM55, :TM60].each { |i| yield new(i) }; end
        def move; [:TM12, :TM55].include?(@i) ? :SCALD : :THUNDERBOLT; end
      end
    end

    # The summary as the game's pages paint it: Modular UI Scenes' page id beside the number drawPage takes.
    class PokemonSummary_Scene
      attr_accessor :painted_ability
      def draw(page, id)
        @page_id = id
        @on_draw = lambda { |_p| pbDrawTextPositions(nil, @painted_ability) if @painted_ability }
        drawPage(page)
      end
    end

    # A text window: its text as set, whether it shows and whether it was disposed.
    GgWindow = Struct.new(:text, :visible)
    GgViewport = Struct.new(:gone) do
      def disposed?; gone ? true : false; end
    end

    class PokemonPauseMenu_Scene
      def open_with(cap, quest)
        @sprites = { "cmdwindow" => nil, "levelcapwindow" => GgWindow.new(cap, false), "questwindow" => GgWindow.new(quest, true) }
        @frames = [0]
        pbShowLevelCap
        pbShowCommands([])
      end

      def pbShowLevelCap; @sprites["levelcapwindow"].visible = true; :shown; end
    end

    class PokemonParty_Scene
      def pbShowCommands(_help, _commands, _index = 0); :chosen; end
    end

    # The game's item calls, silent on what they do as it left them, but for a use that writes its own message; the Bag
    # opens the party to use one or to give one.
    module ItemHandlers
      def self.triggerUseOnPokemon(item, _qty, pkmn, _scene)
        pkmn.hp = 40 unless item == :DUD
        PokeAccess.speak("Its HP was restored.", false) if item == :LOUD
        item != :DUD
      end
    end

    def pbUseItem(_bag, item, pkmn); ItemHandlers.triggerUseOnPokemon(item, 1, pkmn, nil); end

    def pbGiveItemToPokemon(item, pkmn, _scene, _id = 0)
      pkmn.item = item
      true
    end

    class PokemonPartyScreen
      def pbPokemonGiveScreen(item, pkmn); pbGiveItemToPokemon(item, pkmn, self); end
    end

    # The switch the DexNav's panel turns on.
    module NavNums; Dispose = 900; end
  RUBY

  PLAY = <<-'RUBY'
    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:keys) do
      labels = PokeAccess::Config.rebind_labels
      [labels[:l], labels[:r], labels[:y], PokeAccess::Remap.extras.find { |row| row[0] == :gg_save },
       PokeAccess::Config.key_hint_letters["S"]]
    end

    # What the speed key says off the free map when an Input.update steps the speed, and when it does not.
    probe(:speed) do
      was = $scene
      $scene = nil
      step = lambda { |n| said { PokeAccess::Turbo.around_key { $GameSpeed = n } } }
      out = [step.call(1), step.call(1), step.call(0)]
      $scene = was
      out
    end

    # Runs the block with the tiles given as the map's only climbable rock.
    def gg_rocks(rocks)
      terrain = PokeAccess::World::Terrain
      was = terrain.method(:flag?)
      terrain.define_singleton_method(:flag?) { |x, y, name| name == :rock_climb && rocks.include?([x, y]) }
      yield
    ensure
      terrain.define_singleton_method(:flag?, was)
    end

    # Where a Rock Climb from (x, y) facing d lands, and the assisted route's step up from (5, 10).
    probe(:climbs) do
      gg_rocks([[5, 9], [5, 8], [5, 7], [5, 11], [6, 10]]) do
        step = PokeAccess::Routes::Moves.assisted(5, 10, [0, -1, 8], 0)
        lands = [[5, 10, 8], [5, 10, 2], [5, 10, 6], [3, 10, 8]].map { |a| PokeAccess::GgRockClimb.landing(*a) }
        [lands, [step.x, step.y, step.presses, step.gate], PokeAccess::Camera.tile_lines(5, 9)]
      end
    end

    # Two cliffs climbed down: one to a tile with water on both sides and below, one to a tile shut in by walls.
    probe(:climbs_to_water) do
      extend TileWorldHelpers
      was = $PokemonGlobal
      $PokemonGlobal = Struct.new(:surfing, :bridge, :bicycle).new(false, 0, false)
      rows = ["########", "#.@....#", "##%##%##", "##%##%##", "#~.~#.##", "#~~~####"]
      lands = with_tile_world(rows) do
        gg_rocks([[2, 2], [2, 3], [5, 2], [5, 3]]) { [2, 5].map { |x| PokeAccess::GgRockClimb.landing(x, 1, 2) } }
      end
      $PokemonGlobal = was
      lands
    end

    probe(:summary) do
      stats = { :HP => 31, :ATTACK => 20, :DEFENSE => 5, :SPECIAL_ATTACK => 31, :SPECIAL_DEFENSE => 12, :SPEED => 0 }
      pk = Poke.build(:iv => stats, :ev => stats.merge(:HP => 252))
      scene = PokemonSummary_Scene.new(pk)
      values = said { scene.draw(4, :page_moves) }
      moves = said { scene.draw(5, :page_ribbons) }
      pk.ability = nil
      scene.painted_ability = [["No Ability", 362, 290], ["Try changing with Min Grinding", 224, 322]]
      [values, moves, said { scene.draw(4, :page_moves) }, PokeAccess::Summary.moves_text(pk)]
    end

    probe(:dex) do
      scene = PokemonPokedexInfo_Scene.new
      rows = [["Level", 26, 56], ["Move", 172, 56], ["1", 26, 72], ["Tackle", 86, 72], ["15", 26, 88], ["Leer", 86, 88],
              ["Level", 266, 56], ["Move", 412, 56], ["40", 266, 72], ["Surf", 326, 72]]
      scene.instance_variable_set(:@paint, lambda { pbDrawTextPositions(nil, rows) })
      [said { scene.drawPage(2) }, said { scene.drawPage(1) }]
    end

    probe(:pause) do
      menu = PokemonPauseMenu_Scene.new
      [said { menu.open_with("Level Cap: 15", "Head to Elm's lab.") }, said { menu.open_with("Level Cap: 15", "Head to Elm's lab.") },
       said { menu.open_with("Level Cap: 18", "Head to Elm's lab.") }]
    end

    probe(:party) do
      scene = PokemonParty_Scene.new([])
      $viewport_stats = GgViewport.new(false)
      $pkmn_info = GgWindow.new("HP: 45\nAttack: 49")
      out = [said { scene.pbChoosePokemon }, said { scene.pbChoosePokemon }]
      $viewport_stats = GgViewport.new(true)
      $viewport_min = GgViewport.new(false)
      $pkmn_info = GgWindow.new("Nature: Hardy\nAbility: Blaze")
      out.push(said { scene.pbShowCommands("", []) })
      $pkmn_info.text = "Nature: Bold\nAbility: Blaze"
      out.push(said { scene.pbShowCommands("", []) })
      $viewport_min = GgViewport.new(true)
      $pkmn_info.text = "Nature: Calm\nAbility: Blaze"
      out.push(said { scene.pbShowCommands("", []) })
    end

    probe(:items) do
      held = 1
      $bag.define_singleton_method(:quantity) { |_i| held }
      heal = lambda { |item, via| said { via.call(item, Poke.build(:name => "Pika", :hp => 5, :totalhp => 40)) } }
      bag = lambda { |i, pk| pbUseItem(nil, i, pk) }
      last = [:POTION, :LOUD, :DUD].map { |i| heal.call(i, bag) }
      alone = heal.call(:POTION, lambda { |i, pk| ItemHandlers.triggerUseOnPokemon(i, 1, pk, nil) })
      held = 3
      out = last + [alone, heal.call(:POTION, bag)]
      $bag.singleton_class.send(:remove_method, :quantity)
      out
    end

    probe(:gives) do
      pk = Poke.build(:name => "Pika")
      memo = PokemonSummary_Scene.new(pk)
      memo.instance_variable_set(:@page_id, :page_memo)
      info = PokemonSummary_Scene.new(pk)
      info.instance_variable_set(:@page_id, :page_info)
      give = lambda { |scene| said { pbGiveItemToPokemon(:ORANBERRY, pk, scene) } }
      [said { PokemonPartyScreen.new.pbPokemonGiveScreen(:ORANBERRY, pk) }, give.call(memo), give.call(info),
       give.call(PokemonPartyScreen.new)]
    end

    probe(:dexnav_closed) do
      open = lambda { said { PokemonPauseMenu_Scene.new.pbStartScene }.map { |l| l[0] } }
      $game_switches[900] = true
      closed = open.call
      $game_switches[900] = false
      [closed, open.call]
    end

    # The event id of a map as the locator says it, over the sheet, text or script given.
    def gg_event(map, id, editor, opts = {})
      $game_map.map_id = map
      list = []
      list.push(TestCmd.new(101, [opts[:text]])) if opts[:text]
      list.push(TestCmd.new(355, [opts[:script]])) if opts[:script]
      page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => opts.fetch(:sprite, ""), :list => list,
                          :condition => opts.fetch(:condition, {}))
      ev = TestGameEvent.new(:id => id, :name => editor, :pages => opts.fetch(:before, []) + [page], :active_page => page,
                             :tile_id => opts.fetch(:tile_id, 0))
      PokeAccess::Locator.clear_verdicts
      ev
    end

    def gg_name(*args); PokeAccess::Locator.target_name(gg_event(*args)); end
    def gg_hidden(*args); PokeAccess::Locator.hidden?(gg_event(*args)); end

    probe(:people) do
      [gg_name(55, 1, "Brock", :sprite => "trainer_LEADER_Clair"), gg_name(39, 7, "Dojo Master", :sprite => "trainer_LEADER_Janine"),
       gg_name(51, 1, "Lt. Surge", :sprite => "trainer_LEADER_Surge"), gg_name(215, 1, "EV001", :sprite => "trainer_LEADER_Bugsy"),
       gg_name(5, 1, "Occifer", :sprite => "NPC 01"), gg_name(30, 1, "Mart", :sprite => "NPC 19"),
       gg_name(41, 5, "Cashier top", :sprite => "NPC 19"), gg_name(230, 18, "Voltorb Flip man", :sprite => "NPC 17"),
       gg_name(242, 4, "Contestant 1", :sprite => "trainer_BUGCATCHER", :text => 'Josh: \bI study a lot')]
    end

    probe(:rivals) do
      names = lambda { ["trainer_RIVAL3", "trainer_RIVAL"].map { |s| gg_name(221, 7, "Rival", :sprite => s) } }
      before = names.call
      $game_switches[103] = $game_switches[61] = true
      after = names.call
      $game_switches[103] = $game_switches[61] = false
      before + after
    end

    probe(:beaten) do
      fight = TestPage.new(:sprite => "trainer_STEVEN", :list => [TestCmd.new(355, ['TrainerBattle.start(:STEVEN, "Steven")'])])
      [gg_name(7, 4, "Trainer(3)", :sprite => "trainer_STEVEN", :script => 'TrainerBattle.start(:STEVEN, "Steven")', :trigger => 2),
       gg_name(7, 4, "Trainer(3)", :sprite => "trainer_STEVEN", :text => "Good luck!", :before => [fight],
                                   :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
    end

    probe(:things) do
      machine = lambda { gg_name(208, 13, "EV013", :sprite => "Object ball", :script => "pbFindTM(:SCALD)") }
      stone = lambda { gg_name(3, 1, "MegaStone", :sprite => "MEGASTONE", :script => "pbItemBall(:AMPHAROSITE,1)") }
      by_id = gg_name(377, 7, "EV007", :sprite => "Object ball", :script => "pbItemBall(:TM60,1)")
      named = [machine.call, by_id, stone.call]
      PokeAccess::Config.name_items = false
      plain = [machine.call, stone.call]
      PokeAccess::Config.name_items = true
      named + plain + [gg_name(1, 15, "HeartScale", :script => "pbItemBall(:HEARTSCALE,1)")]
    end

    probe(:places) do
      line = "You hear a slight breeze coming from under this stove..."
      [gg_name(278, 3, "Stairs up", :tile_id => 702, :text => line), gg_name(280, 11, "size(1,2)", :tile_id => 576, :text => "You need"),
       gg_name(184, 9, "size(1,2)", :text => "Would you like"), gg_name(184, 3, "Grass ball", :sprite => "Object ball"),
       gg_name(184, 4, "Fire ball", :sprite => "Object ball"), gg_name(184, 6, "Grass ball", :sprite => "Object ball")]
    end

    probe(:hidden) do
      [gg_hidden(279, 11, "Grunt", :text => "Ugh."), gg_hidden(181, 7, "Home door", :trigger => 1, :text => "You need"),
       gg_hidden(47, 3, "Wall left", :sprite => "elevatorwall"), gg_hidden(279, 11, "Grunt", :sprite => "trainer_TEAMROCKET_M"),
       gg_hidden(182, 7, "Home door", :trigger => 1, :text => "You need")]
    end
  RUBY

  profile "gruelinggold", WORLD, PLAY, "gamedata"

  test "loads whole and binds what it declares" do
    assert_equal [], played(:load_errors)
    assert_equal "gruelinggold", played(:profile_name)
  end

  test "names its speed, QOL and DexNav buttons and its V key on the remap screen, and reads its texts' key letters" do
    assert_equal [:ap_btn_l, :ap_btn_r, :gg_btn_dexnav, [:gg_save, :V, :gg_key_v], :y], played(:keys)
  end

  test "the speed key says the new multiplier off the map too, and nothing when the speed stays" do
    assert_equal [[[t(:turbo_speed, :n => 3), true]], [], [[t(:turbo_speed, :n => 1), true]]], played(:speed)
  end

  test "a Rock Climb lands past the rock up and down, and nowhere sideways or without rock" do
    lands, step, camera = played(:climbs)
    assert_equal [[5, 6], [5, 12], nil, nil], lands
    assert_equal [5, 6, 1, { :kind => :field, :label => :loc_rock_climb, :move => :ROCKCLIMB, :x => 5, :y => 9 }], step
    assert_equal [t(:loc_rock_climb)], camera
  end

  test "a Rock Climb down to the water's edge lands there, where the player surfs on, and not in a walled hole" do
    assert_equal [[2, 4], nil], played(:climbs_to_water)
  end

  test "the summary's STATS page says the values and the ability, and its MOVES page the moves" do
    values, moves, bare, moves_text = played(:summary)
    rows = { "HP" => [252, 31], "ATTACK" => [20, 20], "DEFENSE" => [5, 5], "SPECIAL_ATTACK" => [31, 31],
             "SPECIAL_DEFENSE" => [12, 12], "SPEED" => [0, 0] }
    rows.each { |s, (ev, iv)| assert_includes values[0][0], t(:sm_eviv_row, :stat => "Stat#{s}", :ev => ev, :iv => iv) }
    assert_includes values[0][0], t(:sum_ability, :a => "Ability1")
    refute_includes values[0][0], moves_text
    assert_equal [[moves_text, true]], moves
    assert_match(/No Ability\. Try changing with Min Grinding\z/, bare[0][0])
  end

  test "the Pokedex entry's moves page says each level with its move, and no place; the info page is core's" do
    moves, info = played(:dex)
    list = [[1, "Tackle"], [15, "Leer"], [40, "Surf"]].map { |l, m| t(:ap_dex_move, :level => l, :move => m) }
    assert_equal [[t(:ap_dex_moves, :name => "Species25", :list => list.join("; ")), true]], moves
    refute_equal moves, info
  end

  test "the pause menu says the level cap and the main quest after its command, then only what changed" do
    first, again, raised = played(:pause)
    assert_equal ["Level Cap: 15. Head to Elm's lab.", false], first.last
    assert_equal ["Level Cap: 18", false], raised.last
    refute_includes again.map(&:first).join, "Level Cap"
  end

  test "the party's panels are said whole as they open, then the lines that change, and not once closed" do
    stats, stats_again, grinding, changed, closed = played(:party)
    assert_includes stats, ["HP: 45. Attack: 49", false]
    assert_equal [[], []], [stats_again, closed]
    assert_equal [["Nature: Hardy. Ability: Blaze", false]], grinding
    assert_equal [["Nature: Bold", false]], changed
  end

  test "the last medicine used from the Bag says the HP it leaves, unless the game says it or the list goes on" do
    silent, loud, dud, alone, more = played(:items)
    assert_equal [[t(:pty_member_nolv, :name => "Pika", :sex => "", :hp => 40, :tot => 40), false]], silent
    assert_equal [["Its HP was restored.", false]], loud
    assert_equal [[], [], []], [dud, alone, more]
  end

  test "an item given says who holds it where neither the game nor the screen does" do
    from_bag, memo, info, party = played(:gives)
    line = ["Pika. #{t(:sum_item, :i => 'ItemORANBERRY')}", false]
    assert_equal [[line], [line], [], []], [from_bag, memo, info, party]
  end

  test "the menu key that closes a DexNav search's panel says so, and a menu that opens does not" do
    closed, opened = played(:dexnav_closed)
    assert_equal [t(:gg_dexnav_closed)], closed
    refute_includes opened, t(:gg_dexnav_closed)
  end

  test "a character is said by their own sheet, a role by the look or the name their lines give" do
    assert_equal ["Clair", "Janine", "Lt. Surge", "Bugsy", t(:loc_look_officer), t(:loc_shopkeeper), "Cashier", "Mr. Game",
                  "Josh"], played(:people)
  end

  test "the rivals keep a plain word until their first battle names them" do
    assert_equal [t(:loc_look_girl), t(:loc_look_boy), "Kris", "Silver"], played(:rivals)
  end

  test "a character who watches the way is named, and as beaten once their battle is over" do
    fresh, beaten = played(:beaten)
    assert_includes fresh, "Steven"
    refute_equal t(:loc_trainer_beaten, :name => "Steven"), fresh
    assert_equal t(:loc_trainer_beaten, :name => "Steven"), beaten
  end

  test "a machine on the floor is said with its move and a Mega Stone by its item, where items are named; a heart scale is hidden" do
    machine, by_id, stone, plain_machine, plain_stone, scale = played(:things)
    assert_equal t(:loc_object_named, :name => "ItemTM55 MoveSCALD"), machine
    assert_equal t(:loc_object_named, :name => "ItemTM60 MoveTHUNDERBOLT"), by_id
    assert_equal t(:loc_object_named, :name => "ItemAMPHAROSITE"), stone
    assert_equal [t(:loc_object), t(:gg_mega_stone)], [plain_machine, plain_stone]
    assert_equal t(:loc_hidden_item), scale
  end

  test "the stove tells no stairs, the password doors are doors, and Elm's balls are told apart by place" do
    assert_equal [:gg_stove, :loc_sign_locked, :loc_sign_computer, :gg_ball_left, :gg_ball_middle, :gg_ball_right].map { |k| t(k) },
                 played(:places)
  end

  test "what nobody sees is left out, and no one drawn or unlisted is" do
    assert_equal [true, true, true, false, false], played(:hidden)
  end
end
