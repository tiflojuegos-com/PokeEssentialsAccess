require "rbconfig"
require "tempfile"

# The Insurgence profile loaded whole in a process of its own (its overrides would reach every other test here), over
# stand-ins shaped as Insurgence's own classes: it binds, and each of its readers and rules does its part.
class InsurgenceProfileTest < PokeAccessTest
  # The Insurgence-shaped classes, declared before the profile loads so its hooks find them.
  WORLD = <<-'RUBY'
    class Game_System; attr_accessor :hm7; end
    class CultLandmarkEvent
      attr_reader :map_id, :id, :name, :trigger, :character_name
      def initialize(map_id, id, name, trigger, character_name, list)
        @map_id, @id, @name, @trigger, @character_name, @list = map_id, id, name, trigger, character_name, list
      end
    end
    module FontInstaller; def self.install; :installed; end; end
    class PokemonSummaryScene; def drawPageSix(pk = nil); (@pokemon = pk) if pk; end; end
    class InsBox; attr_accessor :text; def initialize(t = ""); @text = t; end; end
    class InsList
      attr_accessor :index, :active
      def initialize(commands); @commands = commands; @index = 0; end
    end
    class FightMenuDisplay
      attr_reader :window

      def initialize(graphical = true)
        @buttons = Object.new if graphical
        @window = Window_DrawableCommand.new(["Tackle", "Tail Whip", "Bite"])
      end

      def battler=(battler); @battler = battler; end
      def setIndex(index); @index = index; @window.index = index; end
    end
    class PokeBattle_Scene
      def initialize(fight_display)
        @sprites = { "fightwindow" => fight_display }
      end

      def pbFightMenu; :opened; end
    end
    class MoveRelearnerScene
      def pbStartScene(pokemon, moves)
        @pokemon = pokemon
        @moves = moves.dup.push(0)
        @sprites = { "list" => InsList.new(moves.map { |m| "Mov#{m}" }.push("CANCEL")),
                     "msgwindow" => InsBox.new("Teach which move to Pika?") }
        pbRefreshInfo(@moves[0])
      end
      def pbRefreshInfo(move); move; end
      def pbChooseMove
        @sprites["msgwindow"].text = "Teach which move to Pika?"
        Input.update
        pbUpdate
        0
      end
      def pbUpdate; end
    end
    class PokedexFormScene
      def initialize(species); @species = species; @gender = 0; @form = 0; @available = [["Male", 0, 0], ["Female", 1, 0]]; end
      def pbUpdate; nil; end
      def pbChooseForm; @gender = 1; nil; end
    end
    class PokemonMenu
      attr_reader :filed
      def initialize(scene); @scene = scene; end
      def pbStartPokemonMenu; @filed = PokeAccess::Speech.category_of(nil); end
    end
    class Scene_Map
      attr_reader :menu
      def call_menu; @menu = PokemonMenu.new(nil); @menu.pbStartPokemonMenu; end
    end
  RUBY

  # The play, run after the load: each probe prints its outcome as "PROBE name base64(Marshal)", or what it raised.
  # The probes run inside a method, as the profile's files are evaluated at the top level, where a local would be the
  # one their hook blocks assign.
  PLAY = <<-'RUBY'
    def probe(name)
      value = begin
                yield
              rescue StandardError, ScriptError => e
                { :probe_raised => "#{e.class}: #{e.message}" }
              end
      puts "PROBE #{name} #{[Marshal.dump(value)].pack('m0')}"
    end

    # A gen-6 move as a Pokemon knows it.
    InsMove = Struct.new(:id, :pp, :totalpp, :type)

    # What one summary page says, drawn first on a summary of a Pokemon with EVs 1 to 6, no ribbons and these moves
    # (move 33 alone by default).
    def summary_page(page, moves = [InsMove.new(33, 30, 35, 0)])
      pk = Poke.build(:ev => [1, 2, 3, 4, 5, 6], :ribbons => [], :moves => moves)
      scene = PokemonSummaryScene.new(pk)
      SpeakCapture.clear
      scene.send(page, pk)
      SpeakCapture.log.dup
    end

    # Whether the world's probe lets the player step from (4, 4) to the right, surfing or not, over a map whose
    # passable? answers open only from the tile the player stands on, facing the way asked, with (4, 4) water when
    # surfing; and where the player stands afterwards.
    def step_from_afar(surfing)
      $PokemonGlobal.surfing = surfing
      $game_map.set_terrain(4, 4, 7) if surfing
      $game_player.x = 1; $game_player.y = 1; $game_player.direction = 2
      def $game_map.passable?(x, y, d); $game_player.x == x && $game_player.y == y && $game_player.direction == d; end
      PokeAccess::World::Probe.forget
      open = PokeAccess::World::Probe.step?(4, 4, 6)
      [open, [$game_player.x, $game_player.y, $game_player.direction]]
    ensure
      $PokemonGlobal.surfing = false
      $game_map.singleton_class.send(:remove_method, :passable?)
      $game_map.clear_grid
    end

    # Where a planned surf moving down from each tile of a fall at (6, 3) and (6, 4), over water at (6, 5), is carried,
    # by tile; the map's tags are put back afterwards.
    def surf_down_falls
      $game_map.set_terrain(6, 3, 8).set_terrain(6, 4, 8).set_terrain(6, 5, 7)
      [[6, 3], [6, 4]].map do |x, y|
        s = PokeAccess::Routes::Moves.falls_step(x, y, 2, 0)
        [[x, y], s && [s.x, s.y]]
      end.to_h
    ensure
      $game_map.init_ledges
    end

    # What the free camera says of a tile of climbable rocks at (3, 3) and of the plain tile below it.
    def rock_climb_camera
      $game_map.set_terrain(3, 3, PokeAccess::InsurgenceRockClimb::TAG)
      [PokeAccess::Camera.tile_lines(3, 3), PokeAccess::Camera.tile_lines(3, 4)]
    ensure
      $game_map.clear_grid
    end

    def insurgence_play
      probe(:cult_landmarks) do
        original_guidance = PokeAccess::Config.scene_triggers
        begin
          PokeAccess::Config.set(:scene_triggers, true)
          command = Struct.new(:code, :parameters)
          cloak_text = command.new(101, ["A used Darkrai cloak lies on the table."])
          dna_text = command.new(101, ["Obtained DNA of Darkrai Cultist."])
          scanner_text = command.new(101, ["The door is locked, with a fingerprint scanner."])
          note_text = command.new(101, ["Mew is holding a small note!"])
          guard_text = command.new(101, ["Persephone's down there, checking on the prisoner."])
          cloak = CultLandmarkEvent.new(383, 13, "EV013", 0, "darkrai_clothes", [cloak_text, dna_text])
          cloak_used = CultLandmarkEvent.new(383, 13, "EV013", 0, "darkrai_clothes", [cloak_text])
          other_cloak = CultLandmarkEvent.new(71, 13, "EV013", 0, "darkrai_clothes", [cloak_text])
          other_sprite = CultLandmarkEvent.new(383, 13, "EV013", 0, "trchar163", [cloak_text])
          scanner = CultLandmarkEvent.new(70, 9, "door_bottom", 0, "", [scanner_text])
          scanner_open = CultLandmarkEvent.new(70, 9, "door_bottom", 0, "", [])
          guard = CultLandmarkEvent.new(70, 9, "door_bottom", 0, "trchar163", [guard_text])
          notes = (11..14).map { |id| CultLandmarkEvent.new(70, id, "EV0#{id}", 1, "", [note_text]) }
          empty_note = CultLandmarkEvent.new(70, 12, "EV012", 0, "", [])
          same_text_elsewhere = CultLandmarkEvent.new(42, 12, "EV012", 1, "", [note_text])
          ritual_starts = [[34, "tempdark"], [38, "3"]].map do |id, name|
            CultLandmarkEvent.new(42, id, name, 1, "", [command.new(117, [26])])
          end
          route = Struct.new(:list)
          moves = lambda { |codes| route.new(codes.map { |opcode| command.new(opcode, []) }) }
          ritual_approaches = [[39, "EV039", [2, 0]], [40, "EV040", [3, 0]], [51, "EV051", [2, 2, 0]]].map do |id, name, codes|
            CultLandmarkEvent.new(42, id, name, 1, "", [command.new(108, ["comment"]), command.new(209, [-1, moves.call(codes)])])
          end
          wrong_common_event = CultLandmarkEvent.new(42, 38, "3", 1, "", [command.new(117, [27])])
          wrong_neighbor = CultLandmarkEvent.new(42, 51, "EV051", 1, "", [command.new(209, [2, moves.call([2, 2, 0])])])
          wrong_route = CultLandmarkEvent.new(42, 40, "EV040", 1, "", [command.new(209, [-1, moves.call([2, 0])])])
          lower_door = CultLandmarkEvent.new(433, 22, "lower_door", 0, "", [scanner_text, command.new(111, [])])
          scanner_unnamed = CultLandmarkEvent.new(503, 25, "EV025", 0, "", [scanner_text])
          hieroglyphs = CultLandmarkEvent.new(448, 24, "genericruin", 0, "", [command.new(117, [57])])
          taxi = CultLandmarkEvent.new(109, 97, "EV097", 0, "pikataxi", [])
          driver = CultLandmarkEvent.new(109, 98, "EV098", 0, "NPC 16", [command.new(117, [32])])
          shelf = CultLandmarkEvent.new(600, 4, "boringbook", 0, "", [command.new(101, ["This book isn't very interesting."])])
          cultist = CultLandmarkEvent.new(42, 35, "grunty", 0, "trchar163", [command.new(101, ["Don't distract me."])])
          fighter = CultLandmarkEvent.new(523, 7, "Trainer", 2, "trchar163", [command.new(355, ["pbTrainerBattle(PBTrainers::DARKRAI,\"Cultist\")"])])
          darkrai = CultLandmarkEvent.new(284, 1, "darkrai", 0, "trchar163", [command.new(101, ["I'm only here to talk."])])
          other_common = CultLandmarkEvent.new(448, 30, "genericruin", 0, "", [command.new(117, [58])])
          labels = [lower_door, scanner_unnamed, hieroglyphs, taxi, driver, shelf, cultist, fighter, darkrai, other_common]
          name = lambda { |event| PokeAccess::Locator.ruled_name(event) }
          names = [cloak, cloak_used, other_cloak, other_sprite, scanner, scanner_open, guard].map(&name)
          categories = [cloak, cloak_used, other_cloak, other_sprite, scanner, guard].map { |event| PokeAccess::Locator.ruled_category(event) }
          scenes = (notes + [empty_note, same_text_elsewhere] + ritual_starts + ritual_approaches + [wrong_common_event, wrong_neighbor, wrong_route]).map(&name)
          PokeAccess::Config.set(:scene_triggers, false)
          disabled = [notes.first, ritual_starts.first, ritual_approaches.last, cloak, scanner].map(&name)
          [names, categories, scenes, disabled, labels.map(&name), PokeAccess::Locator.ruled_category(taxi)]
        ensure
          PokeAccess::Config.set(:scene_triggers, original_guidance)
        end
      end

      probe(:townsfolk) do
        hello = [TestCmd.new(101, ["\\bHello."])]
        ["NPC 01", "NPC 08", "NPC 12", "HGSS_000", "NPC 16"].map do |sheet|
          PokeAccess::Locator.sheet_name(CultLandmarkEvent.new(14, 6, "EV006", 0, sheet, hello), sheet)
        end
      end

      probe(:telnor_town_hall) do
        locator = PokeAccess::Locator
        triggers = PokeAccess::SceneTriggers
        original_guidance = PokeAccess::Config.scene_triggers
        original_map = $game_map.map_id
        $game_map.map_id = 88
        visitor_text = TestCmd.new(101, ["\\bBuzz off, kid. We're not here to talk to you."])
        visitors = [
          CultLandmarkEvent.new(88, 8, "assassin_abyssal", 0, "trchar044", [visitor_text]),
          CultLandmarkEvent.new(88, 9, "assassin_infernal", 0, "trchar044", [visitor_text])
        ]
        damian = CultLandmarkEvent.new(88, 12, "rival_assignment", 3, "trchar004", [])
        mother = CultLandmarkEvent.new(88, 14, "momma", 0, "trchar050_1", [])
        unrelated = [
          CultLandmarkEvent.new(89, 8, "assassin_abyssal", 0, "trchar044", [visitor_text]),
          CultLandmarkEvent.new(88, 8, "assassin_infernal", 0, "trchar044", [visitor_text]),
          CultLandmarkEvent.new(88, 9, "assassin_infernal", 0, "", []),
          CultLandmarkEvent.new(88, 12, "rival_assignment", 0, "", []),
          CultLandmarkEvent.new(88, 14, "momma", 0, "", [])
        ]
        names = (visitors + [damian, mother] + unrelated).map { |event| locator.ruled_name(event) }

        make_scene = lambda do |map_id, list, trigger|
          event = World.touch(:id => 15, :name => "event_assign", :x => 18, :y => 10,
                              :trigger => trigger, :list => list)
          event.define_singleton_method(:map_id) { map_id }
          event.instance_variable_set(:@map_id, map_id)
          event.define_singleton_method(:over_trigger?) { true }
          event
        end
        commands = [TestCmd.new(101, ["\\bI finished cleaning up the road, is there anything else I can do?"]),
                    TestCmd.new(123, ["A", 0])]
        asked = [TestCmd.new(101, ["\\bI finished cleaning up the road, is there anything else I can do?"]),
                 TestCmd.new(118, ["giftchoice"]), TestCmd.new(101, ["\\bWould you be willing to help him?"]),
                 TestCmd.new(102, [["Yes", "No"], 2]), TestCmd.new(402, [0, "Yes"]),
                 TestCmd.new(101, ["\\bWonderful!"], 1), TestCmd.new(121, [48, 48, 0], 1), TestCmd.new(123, ["A", 0], 1),
                 TestCmd.new(402, [1, "No"]), TestCmd.new(101, ["\\bAre you sure?"], 1),
                 TestCmd.new(119, ["giftchoice"], 1), TestCmd.new(404, [])]
        PokeAccess::Config.set(:scene_triggers, true)
        scene = make_scene.call(88, asked, 1)
        active = [locator.ruled_name(scene), triggers.activation(scene), locator.goal_of(scene).tiles,
                  locator.candidates(:scenes).include?(scene), PokeAccess::Sound::Scene.family_of(scene)]

        PokeAccess::Config.set(:scene_triggers, false)
        disabled = [locator.ruled_name(scene), triggers.activation(scene), locator.candidates(:scenes),
                    PokeAccess::Sound::Scene.family_of(scene)]

        PokeAccess::Config.set(:scene_triggers, true)
        completed = make_scene.call(88, [], 0)
        completed_state = [locator.ruled_name(completed), triggers.activation(completed)]
        other = make_scene.call(89, commands, 1)
        unrelated_state = [locator.ruled_name(other), triggers.activation(other)]
        unread = make_scene.call(89, asked, 1)
        unrelated_state.push(triggers.activation(unread))
        [names, active, disabled, completed_state, unrelated_state]
      ensure
        $game_map.map_id = original_map
        World.clear_events
        PokeAccess::Config.set(:scene_triggers, original_guidance)
      end

      probe(:telnor_professor) do
        [
          CultLandmarkEvent.new(87, 6, "professor", 0, "trainer_sylvan", []),
          CultLandmarkEvent.new(88, 6, "professor", 0, "trainer_sylvan", []),
          CultLandmarkEvent.new(87, 7, "professor", 0, "trainer_sylvan", []),
          CultLandmarkEvent.new(87, 6, "EV006", 0, "trainer_sylvan", []),
          CultLandmarkEvent.new(87, 6, "professor", 0, "", [])
        ].map { |event| PokeAccess::Locator.ruled_name(event) }
      end

      probe(:telnor_starter_balls) do
        balls = [12, 13, 14].map { |id| CultLandmarkEvent.new(87, id, "pokeball", 0, "Object ball", []) }
        unrelated = [
          CultLandmarkEvent.new(85, 12, "pokeball", 0, "Object ball", []),
          CultLandmarkEvent.new(87, 15, "pokeball", 0, "Object ball", []),
          CultLandmarkEvent.new(87, 12, "pokeball", 0, "", []),
          CultLandmarkEvent.new(87, 13, "EV013", 0, "Object ball", [])
        ]
        (balls + unrelated).map { |event| PokeAccess::Locator.ruled_name(event) }
      end

      probe(:midna_fossils) do
        PokeAccess::Config.name_items = true
        call = lambda { |item| [TestCmd.new(355, ["Kernel.pbItemBall(PBItems::#{item})"])] }
        fossil = CultLandmarkEvent.new(111, 6, "kabutops", 0, "", call.call("DOMEFOSSIL"))
        said = [false, true].map do |assist|
          PokeAccess::Config.puzzle_assist = assist
          [fossil, CultLandmarkEvent.new(111, 7, "omastar", 0, "", call.call("HELIXFOSSIL"))].map do |ev|
            PokeAccess::Caches.reset_all
            PokeAccess::Locator.target_name(ev)
          end
        end
        own = [CultLandmarkEvent.new(111, 8, "kabutops", 0, "141", call.call("DOMEFOSSIL")),
               CultLandmarkEvent.new(111, 9, "kabutops", 0, "", [TestCmd.new(355, ["pbWildBattle(1,10)"])])]
        said + [own.map { |ev| PokeAccess::Locator.own_name(ev) }]
      end

      probe(:load_errors) { ERRS }
      probe(:missing_hooks) { PokeAccess::Hooks.missing - CORE_MISSING }
      probe(:overrides) { PokeAccess::Hooks.overrides.select { |o| o.include?("Summary.speak_page") } }
      probe(:battle_weathers) { [5, 6, 7, 9].map { |i| PokeAccess::Battle.weather_name(i) } }
      probe(:field_weathers) { [4, 5].map { |i| PokeAccess::Battle.overworld_weather_name(i) } }

      probe(:hm7) do
        sys = Game_System.new
        sys.hm7 = true
        sys.hm7
      end

      probe(:page_four) { summary_page(:drawPageFour) }
      probe(:page_five) { summary_page(:drawPageFive) }
      probe(:page_five_moveless) do
        { "empty gen-6 slots" => summary_page(:drawPageFive, Array.new(4) { InsMove.new(0, 0, 0, 0) }),
          "slots holding no move" => summary_page(:drawPageFive, [nil, 7]) }
      end
      probe(:page_six) { summary_page(:drawPageSix) }

      probe(:step_afloat) { step_from_afar(true) }
      probe(:step_on_foot) { step_from_afar(false) }

      probe(:fall) { surf_down_falls }
      probe(:rock_climb_camera) { rock_climb_camera }

      probe(:relearner) do
        pk = Poke.build(:name => "Pika")
        SpeakCapture.clear
        scene = MoveRelearnerScene.new
        scene.pbStartScene(pk, [5, 6])
        opened = SpeakCapture.log.dup
        muted = PokeAccess.dedicated?(PokeAccess.sprite(scene, "list"))
        SpeakCapture.clear
        scene.pbChooseMove
        first = SpeakCapture.log.dup
        SpeakCapture.clear
        scene.pbChooseMove
        { :opened => opened, :muted => muted, :first_run => first, :again => SpeakCapture.log.dup }
      end

      probe(:relearner_listless) do
        scene = MoveRelearnerScene.new
        scene.pbStartScene(Poke.build(:name => "Pika"), [5, 6])
        scene.pbChooseMove
        scene.instance_variable_set(:@moves, nil)
        SpeakCapture.clear
        scene.pbChooseMove
        SpeakCapture.log.dup
      end

      probe(:fight_menu_focus) do
        fight = FightMenuDisplay.new
        scene = PokeBattle_Scene.new(fight)
        move = Struct.new(:id, :name, :type, :category, :pp, :totalpp)
        battler = Struct.new(:moves).new([
          move.new(33, "Tackle", 0, 0, 35, 35),
          move.new(39, "Tail Whip", 0, 2, 30, 30),
          move.new(44, "Bite", 0, 0, 25, 25)
        ])

        SpeakCapture.clear
        opened = scene.pbFightMenu
        fight.battler = battler
        fight.setIndex(1)
        fight.window.index = 2
        fight.window.update
        fight.setIndex(2)
        moves = SpeakCapture.log.map { |line, _interrupt| line }

        SpeakCapture.clear
        text_only = FightMenuDisplay.new(false)
        PokeBattle_Scene.new(text_only).pbFightMenu
        text_only.window.index = 1
        text_only.window.update
        commands = Window_DrawableCommand.new(["Fight", "Bag"])
        commands.update
        [opened, moves, SpeakCapture.log.map { |line, _interrupt| line },
         fight.window.instance_variable_get(:@ignore_input)]
      end

      probe(:form_page) do
        SpeakCapture.clear
        f = PokedexFormScene.new(25)
        f.pbUpdate
        f.pbUpdate
        opened = SpeakCapture.log.dup
        SpeakCapture.clear
        f.pbChooseForm
        f.pbUpdate
        [opened, SpeakCapture.log.dup]
      end

      probe(:pause_menu) do
        map = Scene_Map.allocate
        map.call_menu
        [map.menu.filed, PokeAccess::Speech.category_of(nil)]
      end
    end
    insurgence_play
  RUBY

  # The process's share of tools/coverage.rb's measure: the mod's line and branch coverage written beside the test
  # processes' own, as test_helper.rb writes it.
  COVERAGE = <<-'RUBY'
    if ENV["PA_COVERAGE"]
      require "coverage"
      require "json"
      Coverage.setup(:lines => true, :branches => true, :eval => true)
      Coverage.resume
      at_exit do
        root = File.expand_path(Dir.pwd).tr("\\", "/") + "/"
        out = {}
        Coverage.result.each do |path, cov|
          rel = path.tr("\\", "/").sub(root, "")
          next unless rel =~ %r{\A(core|games|plugins|loader)/}
          branches = {}
          (cov[:branches] || {}).each { |cond, targets| targets.each { |t, n| branches["#{cond.inspect}|#{t.inspect}"] = n } }
          out[rel] = { "lines" => cov[:lines], "branches" => branches }
        end
        File.write("#{ENV['PA_COVERAGE']}_insurgence.json", JSON.generate(out))
      end
    end
  RUBY

  test "names the opening landmarks using their live pages and respects optional scene guidance" do
    names, categories, scenes, disabled, = played(:cult_landmarks)
    cloak = t(:ins_cult_cloak)
    scanner = t(:ins_scanner_door)
    note = t(:ins_cult_note)
    ritual = t(:ins_cult_ritual)
    cultist = t(:ins_cultist)
    assert_equal [cloak, cloak, nil, cultist, scanner, nil, cultist], names
    assert_equal [:objects, :objects, :objects, nil, nil, nil], categories, "clothes lying anywhere are a thing"
    assert_equal [note, note, note, note, nil, nil, ritual, ritual, ritual, ritual, ritual, nil, nil, nil], scenes
    assert_equal [nil, nil, nil, cloak, scanner], disabled
  end

  test "names its mappers' labels by what a sighted player sees: scanner doors, hieroglyphs, Pikataxi, shelves, cultists" do
    labels, taxi_category = played(:cult_landmarks)[4, 2]
    assert_equal [t(:ins_scanner_door), t(:ins_scanner_door), t(:ins_hieroglyphs), t(:ins_pikataxi),
                  t(:ins_pikataxi_driver), t(:ins_bookshelf), t(:ins_cultist), nil, nil, nil], labels
    assert_equal :objects, taxi_category
  end

  test "someone nobody names goes by what their sheet of townsfolk draws, and stays a person in a costume" do
    assert_equal [t(:loc_look_guard), t(:loc_look_woman), t(:loc_look_old_man), t(:loc_look_man), t(:loc_person)], played(:townsfolk)
  end

  test "names the Town Hall residents and leads optionally to the assignment scene, read past its question and label" do
    names, active, disabled, completed, unrelated = played(:telnor_town_hall)
    assert_equal [t(:ins_telnor_visitor), t(:ins_telnor_visitor), t(:ins_telnor_damian),
                  t(:ins_telnor_mother), nil, nil, nil, nil, nil], names
    assert_equal [t(:ins_telnor_assignment), :onto, [[18, 10]], true, :scene], active
    assert_equal [nil, [], nil], disabled[1..-1], "scene triggers off: not offered"
    assert_nil completed[1], "the finished page is no scene"
    assert_equal [t(:loc_scene_trigger), :onto, :onto], unrelated, "the core reads the same page as a scene anywhere"
  end

  test "names Professor Sylvan only at her visible original laboratory event" do
    assert_equal [t(:ins_telnor_professor), nil, nil, nil, nil], played(:telnor_professor)
  end

  test "distinguishes the lab's visible starter balls by position across starter modes" do
    assert_equal [t(:starter_ball_left), t(:starter_ball_middle), t(:starter_ball_right),
                  nil, nil, nil, nil], played(:telnor_starter_balls)
  end

  test "the Midna Mine fossils are an object, or the item each gives where it may be told, never the editor's species" do
    plain, told, own = played(:midna_fossils)
    object = t(:loc_object)
    assert_equal [object, object], plain
    item = Regexp.new("\\A#{Regexp.escape(t(:loc_object_named, :name => "%s")).sub("%s", ".+")}\\z")
    assert told.all? { |n| n =~ item && n !~ /kabutops|omastar/i }, told.inspect
    assert_equal %w[kabutops kabutops], own, "a drawn one and a battle keep the name"
  end

  test "loads whole" do
    assert_equal [], played(:load_errors)
  end

  test "binds every hook it declares" do
    assert_equal [], played(:missing_hooks)
  end

  test "takes the override of its summary pages from the six-page summary it declares, not one of its own" do
    assert_includes played(:overrides), "PokeAccess::Summary.speak_page (summary_six_pages)"
    refute_includes played(:overrides), "PokeAccess::Summary.speak_page (game_insurgence)"
  end

  test "names its battle weathers by its own numbers, New Moon at 5" do
    assert_equal [t(:ins_w_new_moon), t(:w_harsh_sun), t(:w_heavy_rain), t(:w_strong_winds)], played(:battle_weathers)
  end

  test "names its overworld sandstorm and sun by its own numbers, over the stock gen-6 ones" do
    assert_equal [t(:w_sandstorm), t(:w_sun)], played(:field_weathers)
  end

  test "reads H-Mode7 off on a map that turns it on" do
    assert_equal false, played(:hm7)
  end

  test "its summary's fourth page is the EV and IV page, in the stock order, with the ability under the rows" do
    rows = [[:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 5], [:st_spdef, 6], [:st_speed, 4]]
    want = "#{t(:sm_eviv)}. " + rows.map { |key, ev| t(:sm_eviv_row, :stat => t(key), :ev => ev, :iv => 31) }.join(". ")
    assert_equal [["#{want}. #{t(:sum_ability, :a => 'Habilidad1')}", false]], played(:page_four)
  end

  test "its summary's fifth page is the moves page" do
    move = "Mov33. #{t(:mv_type, :t => 'Tipo0')}. #{t(:mv_pp, :pp => 30, :tot => 35)}"
    assert_equal [[t(:sm_moves, :list => move), false]], played(:page_five)
  end

  test "its summary's fifth page says there are no moves when no slot holds a real one" do
    none = [[t(:sm_no_moves), false]]
    assert_equal({ "empty gen-6 slots" => none, "slots holding no move" => none }, played(:page_five_moveless))
  end

  test "its summary's sixth page is the ribbons page" do
    assert_equal [[t(:sm_ribbons_none), false]], played(:page_six)
  end

  test "asks the engine's passable? afloat as if the player stood on the water tile asked from, facing the way asked" do
    assert_equal true, played(:step_afloat)[0]
  end

  test "puts the player back where it stood after asking afloat" do
    assert_equal [1, 1, 2], played(:step_afloat)[1]
  end

  test "asks the engine's passable? on foot with the player where it stands" do
    assert_equal [false, [1, 1, 2]], played(:step_on_foot)
  end

  test "carries a planned surf down into a fall with no crest, from a tile with more of the fall below" do
    assert_equal({ [6, 3] => [6, 5], [6, 4] => nil }, played(:fall))
  end

  test "the free camera names climbable rocks, and nothing on the tile beside them" do
    assert_equal [[t(:ins_rock_climb)], []], played(:rock_climb_camera)
  end

  test "reads the graphical fight cursor through the battle reader and leaves other lists readable" do
    opened, moves, other_lists, ignore_input = played(:fight_menu_focus)
    assert_equal :opened, opened
    assert_equal 2, moves.length, "an independently moving list does not announce a third move"
    assert_match(/\ATail Whip\./, moves[0])
    assert_match(/\ABite\./, moves[1])
    assert_equal ["Tail Whip", "Fight"], other_lists
    assert_nil ignore_input, "the auxiliary list still receives the game's input"
  end

  test "the move relearner opens on its question and the first move, queued" do
    assert_equal [["Teach which move to Pika? #{first_move}", false]], played(:relearner)[:opened]
  end

  test "the move relearner mutes its list's generic read" do
    assert_equal true, played(:relearner)[:muted]
  end

  test "the move relearner says nothing more as its choice loop first runs" do
    assert_equal [], played(:relearner)[:first_run]
  end

  test "the move relearner says its question and the focused move again, back from a declined question" do
    assert_equal [["Teach which move to Pika? #{first_move}", false]], played(:relearner)[:again]
  end

  test "the move relearner says its question alone, back from a declined question, on a screen keeping no moves" do
    assert_equal [["Teach which move to Pika?", false]], played(:relearner_listless)
  end

  test "the Pokedex forms page is said once however often it repaints, and again with another form chosen" do
    opened, chosen = played(:form_page)
    head = t(:pdx_forms, :name => "Especie25")
    assert_equal [["#{head}. #{t(:dex_form, :form => 'Male')}", true]], opened, "on show, once"
    assert_equal [["#{head}. #{t(:dex_form, :form => 'Female')}", true]], chosen, "after the chooser"
  end

  test "files a line with no category said in its pause menu as a menu's, and on the map as navigation after" do
    assert_equal [:menu, :nav], played(:pause_menu)
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  # The relearner's first row as the mod words it from the engine's data for move 5: its name, type 0, a status move
  # of power 45 and accuracy 100, 15 of 15 PP.
  def first_move
    "Mov5. #{t(:mv_type, :t => 'Tipo0')}. #{t(:mv_power, :p => 45)}. #{t(:mv_acc, :a => 100)}. " \
      "#{t(:mv_pp, :pp => 15, :tot => 15)}"
  end

  # A probe's outcome in the profile's process; fails the test when the probe raised or was never reached.
  def played(name)
    found = self.class.outcomes
    flunk "the profile's process never reached #{name}: #{self.class.output[0, 400]}" unless found.key?(name.to_s)
    value = found[name.to_s]
    flunk "#{name} raised in the profile's process: #{value[:probe_raised]}" if value.is_a?(Hash) && value.key?(:probe_raised)
    value
  end

  class << self
    # Every probe's outcome by name, the profile's process run once per test process.
    def outcomes
      @outcomes ||= run_profile
    end

    # What the profile's process printed, for a failure's message.
    def output
      outcomes
      @output
    end

    private

    # Runs the world, the load (the core's hooks that do not bind in the stubs noted apart) and the play in a gen-6
    # process, from a file: a script this long does not reach the child whole through a Windows command line.
    def run_profile
      support = File.join(Harness::ROOT, "test", "support")
      script = "#{COVERAGE}\nrequire #{File.join(support, 'harness').inspect}\n#{WORLD}\n" \
               "Harness.load_dir('core')\nCORE_MISSING = PokeAccess::Hooks.missing.dup\n" \
               "Harness.load_dir('games/insurgence')\nERRS = Harness.errors\n" \
               "require #{File.join(support, 'speak_capture').inspect}\n" \
               "require #{File.join(support, 'poke_builder').inspect}\n" \
               "require #{File.join(support, 'world_builder').inspect}\n" \
               "SpeakCapture.install\nPokeAccess::Config.language = :es\n#{PLAY}"
      file = Tempfile.new(["pa_insurgence", ".rb"])
      begin
        file.write(script)
        file.close
        @output = IO.popen([{ "PA_ENGINE" => "gen6" }, RbConfig.ruby, file.path], :err => [:child, :out],
                           :chdir => Harness::ROOT) { |io| io.read }.to_s
      ensure
        file.unlink
      end
      @output.scan(/^PROBE (\S+) (\S*)\r?$/).map { |name, data| [name, Marshal.load(data.unpack1("m0"))] }.to_h
    end
  end
end
