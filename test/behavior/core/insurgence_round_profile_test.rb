require File.expand_path("../../support/profile_process", File.dirname(__FILE__))

# Insurgence's profile over stand-ins of its classes, in a process of its own: the synergy gauge, the trainer bars, the
# intro's pictures, a legendary's entrance, the speech bubbles, the names of misnamed events and of what a secret base
# holds, and the Safari Zone's and the Delta Turtwig's puzzles.
class InsurgenceRoundProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    module PBSpecies; GARDEVOIR = 282; LUCARIO = 448; MACHAMP = 68; MEWTWO = 150; end
    module PBEffects; SynergyBurstDamage = 169; SynergyBurst = 170; BurstMode = 171; end
    class InsRoundInterpreter
      def initialize(event_id); @event_id = event_id; end
      def running?; !@event_id.nil?; end
    end
    def pbMapInterpreter; $ins_interpreter; end
    def pbCreateMessageWindow(_viewport = nil, _skin = nil); Object.new; end
    def pbDisposeMessageWindow(_window); nil; end
    def doLegendEntrance(_name); $ins_entrances += 1; end
    module FileTest; def self.image_exist?(path); path == "Graphics/Pictures/Alchemical_Lugia"; end; end
    def Kernel.getAllSBMaps; [78]; end
    def Kernel.getAllDeltas; (727..924).to_a; end
    def Kernel.getStringsOfType(type); [["Nurse"], ["Pikachu Plush"], ["Teleporter (1)", "Movement Tile (Right)"]][type]; end
    def Kernel.getNumberForUpgrade(name)
      { "Nurse" => 30, "Pikachu Plush" => 31, "Movement Tile (Right)" => 17, "Teleporter (1)" => 85, "Nuzlocke Trophy" => 91 }[name]
    end
    def Kernel.getPlaceInGame; [1, 45, 251]; end
    class IntroEventScene
      def openPic; nil; end
      def openSplash; :splash; end
    end
  RUBY

  PLAY = <<-'RUBY'
    $game_self_switches ||= {}
    InsMove = Struct.new(:burst) { def isBurstAttack?; burst; end }
    InsPokemon = Struct.new(:species)
    InsBattler = Struct.new(:pokemon, :form, :moves, :effects)
    InsPicture = Struct.new(:name, :opacity)

    def ins_battler(species, form, opts = {})
      fx = { PBEffects::BurstMode => opts[:burst], PBEffects::SynergyBurst => opts[:left] || 0,
             PBEffects::SynergyBurstDamage => opts[:damage] || 0.0 }
      InsBattler.new(InsPokemon.new(species), form, [InsMove.new(opts.fetch(:move, true))], fx)
    end

    def ins_marks(*args); PokeAccess::Battle.shown_marks(ins_battler(*args)); end

    # The bars' picture through a run of [switch 451, opacity] frames, and what they say.
    def ins_bars(frames, name = "trainer_prebattle_warning")
      pictures = Hash.new(InsPicture.new("", 0))
      $game_screen.singleton_class.send(:define_method, :pictures) { pictures }
      said do
        frames.each do |on, opacity|
          $game_switches[451] = on
          pictures[22] = InsPicture.new(name, opacity)
          PokeAccess::InsurgenceTrainerWarning.poll
        end
      end
    end

    # A line the game says, its bubble of this kind on this event (nil: none), as a window opened, spoken and closed.
    def ins_bubble(kind, event_id, line)
      $Bubble = kind
      $talkingEvent = event_id
      pbCreateMessageWindow
      $Bubble = 0
      PokeAccess.say_dialogue(line)
      pbDisposeMessageWindow(nil)
    end

    def ins_talk
      $ins_interpreter = InsRoundInterpreter.new(29)
      $game_player.x = 18
      $game_player.y = 18
      World.event(:id => 14, :x => 16, :y => 17, :name => "damian")
      World.event(:id => 15, :x => 20, :y => 18, :name => "nora")
      World.event(:id => 29, :x => 18, :y => 19, :name => "mayor")
      said { yield }.map { |text, _| text }
    ensure
      $ins_interpreter = nil
      World.clear_events
    end

    # The name and the category of an event with this editor name and sheet.
    def ins_named(name, sheet, id = 5)
      ev = World.event(:id => id, :name => name, :sprite => sheet)
      [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
    ensure
      World.clear_events
    end

    # The name of an event whose page says this line.
    def ins_saying(name, sheet, line)
      ev = World.touch(:id => 5, :trigger => 0, :name => name, :sprite => sheet, :list => [TestCmd.new(101, [line])])
      PokeAccess::Locator.target_name(ev)
    ensure
      World.clear_events
    end

    # The name a battle's page gives an event the editor called something else.
    def ins_fighter(name, script)
      ev = World.touch(:id => 5, :trigger => 0, :sprite => "trchar186", :name => name, :list => [TestCmd.new(355, [script])])
      PokeAccess::Locator.target_name(ev)
    ensure
      World.clear_events
    end

    def ins_place(id, row, own = true)
      $game_map.map_id = 78
      $game_switches[47] = own
      $game_variables[78] = [nil, nil, nil, nil]
      $game_variables[78][id] = row
      ev = World.event(:id => id, :name => "EV00#{id}", :sprite => "151")
      [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev), PokeAccess::Locator.hidden?(ev) ? true : false]
    ensure
      $game_map.map_id = 1
      World.clear_events
    end

    # Whether the routes take terrain that moves the player into account: in a base with nothing placed yet, once its first
    # movement tile is, and on a map that is no base.
    def ins_first_tile
      moves = PokeAccess::Routes::Moves
      $game_switches[47] = true
      [[78, []], [78, [nil, [true, 17, "t", 2, 5, 2]]], [1, []]].map do |map, things|
        moves.forget_map unless things[1]
        $game_map.map_id = map
        $game_variables[78] = things
        World.event(:id => 1, :x => 2, :y => 5, :name => "EV001", :through => true)
        World.next_frame
        moves.ruled_terrain?
      end
    ensure
      $game_map.map_id = 1
      $game_switches[47] = false
      $game_variables[78] = 0
      moves.forget_map
      World.clear_events
    end

    # Where steps onto tiles of a base's floor end, over a movement tile to the right at (2,5) and teleporters at (6,5)
    # and (1,9), with a wall past x 6 and only the first two of them placed when alone.
    def ins_carried(tiles, alone = false)
      $game_map.map_id = 78
      $game_switches[47] = true
      $game_variables[78] = [nil, [true, 17, "t", 2, 5, 2], [true, 85, "t", 6, 5, 2], alone ? nil : [true, 85, "t", 1, 9, 2]]
      [[2, 5], [6, 5], [1, 9]].each_with_index { |(x, y), i| World.event(:id => i + 1, :x => x, :y => y, :name => "EV00#{i + 1}", :through => true) }
      PokeAccess::World::Epoch.dirty!
      probe = PokeAccess::World::Probe
      step = probe.method(:step?)
      probe.define_singleton_method(:step?) { |x, _y, d| d == 6 && x < 6 }
      tiles.map { |x, y| PokeAccess::Routes::Moves.arrive(x, y, 6) }
    ensure
      probe.define_singleton_method(:step?, step) if step
      $game_map.map_id = 1
      World.clear_events
    end

    # The gate of a climb from (4, 9) up to (4, 5), nil when none is offered, by whether the player has the boots, can
    # surf and there is water.
    def ins_climb(boots, surf, water)
      swaps = [[PokeAccess::InsurgenceRockClimb, :landing, [4, 5]], [PokeAccess::FieldMoves, :clear?, boots],
               [PokeAccess::Pathfinder, :surf_allowed?, surf], [PokeAccess::World::Terrain, :water_on_map?, water]]
      kept = swaps.map { |mod, name, _| mod.method(name) }
      swaps.each { |mod, name, value| mod.define_singleton_method(name) { |*_a| value } }
      step = PokeAccess::InsurgenceRockClimb.step(4, 9, [0, -1, 8], 0)
      step && [step.x, step.y, step.gate[:item]]
    ensure
      swaps.each_with_index { |(mod, name, _), i| mod.define_singleton_method(name, kept[i]) } if kept
    end

    # Runs the block on a map of the game, with the assist or without it.
    def ins_on(map, assist)
      was = PokeAccess::Config.puzzle_assist
      $game_map.map_id = map
      PokeAccess::Config.set(:puzzle_assist, assist)
      PokeAccess::World::Epoch.dirty!
      yield
    ensure
      PokeAccess::Config.set(:puzzle_assist, was)
      $game_map.map_id = 1
      World.clear_events
      PokeAccess::World::Epoch.dirty!
    end

    # The name of a rift on one of the Safari Zone's maps, its page running by itself as the game's does.
    def ins_rift(map, id, assist)
      ins_on(map, assist) do
        ev = World.touch(:id => id, :trigger => 4, :name => "Tesseract_Spot_2", :list => [TestCmd.new(108, ["tesseract_back"])])
        PokeAccess::Locator.target_name(ev)
      end
    end

    def ins_round_play
      probe(:gauge) do
        [ins_marks(282, 2, :damage => 0.35), ins_marks(150, 4, :damage => 0.9), ins_marks(68, 1, :burst => true, :left => 4),
         ins_marks(448, 3, :move => false, :damage => 0.4), ins_marks(282, 0, :damage => 0.35), ins_marks(25, 2)]
      end
      probe(:bars) do
        [ins_bars([[false, 0], [true, 20], [true, 254], [false, 200], [false, 0], [true, 20]]), ins_bars([[true, 0]]),
         ins_bars([[true, 254]], "save")]
      end
      probe(:pictures) do
        %w[Picture_BoyBase Picture_BoyDarker Picture_GirlDarker z_0 z_1 save map].map do |name|
          said { PokeAccess::PictureCues.on_picture(name, [name]) }
        end
      end
      probe(:entrance) do
        $ins_entrances = 0
        lines = %w[Lugia Keldeo].map { |name| said { doLegendEntrance(name) } }
        [lines, $ins_entrances]
      end
      probe(:bubbles) do
        [ins_talk { ins_bubble(2, 14, "Uno"); ins_bubble(2, 14, "Dos"); ins_bubble(1, 15, "Tres"); ins_bubble(2, 14, "Cuatro") },
         ins_talk { ins_bubble(2, 29, "Cinco"); ins_bubble(0, 14, "Seis"); ins_bubble(2, 99, "Siete") },
         ins_talk { ins_bubble(2, 14, "Ocho"); ins_bubble(0, 0, "Nueve"); ins_bubble(2, 14, "Diez") }]
      end
      probe(:bubble_holders) do
        holder = Struct.new(:speechbubble_bubble, :speechbubble_talking).new(2, 14)
        begin
          kept, $PokemonTemp = $PokemonTemp, holder
          first = PokeAccess::SpeechBubbles.pending
          $PokemonTemp = kept
          $Bubble, $talkingEvent = 1, 15
          [first, PokeAccess::SpeechBubbles.pending]
        ensure
          $PokemonTemp = kept
          $Bubble = 0
        end
      end
      probe(:scanner_door) do
        page = [TestCmd.new(101, ["The door is locked.\\nInstead of a key lock, a"])]
        name = PokeAccess::Locator.target_name(World.touch(:id => 5, :trigger => 0, :name => "door bottom", :list => page))
        World.clear_events
        name
      end
      probe(:species_sheets) { [ins_named("thunderus", "717")[0], ins_named("wingull", "278_0")[0], ins_named("thunderus", "648_a")[0]] }
      probe(:deltas) do
        [["realone", "899"], ["upperright", "590"], ["delta golett", "907"], ["delta pawniard", "624"], ["EV001", "858_0"],
         ["EV004", "910_p"], ["deltaregiice", "delta regice"], ["EV014", "925"]].map { |name, sheet| ins_named(name, sheet)[0] }
      end
      probe(:labels) do
        ["8row", "rando2", "blockergrunt", "abyssal_ grunt", "calreath_guy", "guy with a thing", "suzey", "Trainer.romantic.romantic",
         "trainers_around_stadium", "prof_weirdo", "suze_Char"].map { |n| ins_named(n, "trchar999")[0] }
      end
      probe(:characters) { [ins_named("rival", "trchar004")[0], ins_named("auidrey", "trchar154")[0], ins_named("notzenith", "trchar162")[0]] }
      probe(:people) do
        [["orion", "trchar076"], ["harmony", "trchar079"], ["harmony", "trchar080"], ["harmony", "trchar081"], ["damian/nora", "trchar153"],
         ["damian/nora", "trchar005"], ["nora_final", "trchar005"], ["nora/gail", "trchar196"], ["TOBY", "trchar096"], ["GRAHM", "trchar097"],
         ["trainers_around_stadium", "trchar004"], ["ZENITH_FINAL", "trchar183_ko"], ["harmony", "trchar078"]].map { |n, s| ins_named(n, s)[0] }
      end
      probe(:strangers) { [["augur", "trchar029"], ["alain", "trchar191"], ["EV009", "trchar154"], ["8row", "trchar075"],
                           ["augur", "trchar016"], ["augur", "trchar171"], ["Elite", "trchar086"]].map { |n, s| ins_named(n, s)[0] } }
      probe(:librarian) do
        [ins_saying("Zenith_Temp", "trchar183_2", "I'm Zachary, the librarian here."), ins_named("EV001", "trchar183_2")[0],
         ins_named("zenith", "trchar183_2")[0], ins_saying("zenith", "trchar183_2", "Mr. Zenith, sir, the kid you asked to see is here.")]
      end
      probe(:left) do
        ["", "trchar035"].map do |sheet|
          ev = World.event(:id => 16, :name => "trainers_around_stadium", :sprite => sheet)
          gone = PokeAccess::Locator.hidden?(ev) ? true : false
          World.clear_events
          gone
        end
      end
      probe(:copied) do
        [ins_fighter("Dawn", 'pbTrainerBattle(PBTrainers::TIMELESS_Cynthia,"Cynthia",_I("Simply spectacular!"),false,0)'),
         ins_fighter("Nora", 'pbTrainerBattle(PBTrainers::GYM,"Otra","x")')]
      end
      probe(:scenery) do
        [ins_named("Top_Left", "New_Pokepon_Top"), ins_named("meloettapillar", ""), ins_named("REWARD", ""), ins_named("Invisible Kecleon", "invisible"), ins_named("Town Map left", ""),
         ins_named("lucariostatue", "sb_lucariostatue"), ins_named("pidgey_statue", "pidgeotto_left"),
         ins_named("EV004", "sb_cresseliastatue"), ins_named("EV002", "augur_statue_soar"), ins_named("statue", "giratina_statue"),
         ins_named("HeartSwap_S1", "manaphy_statue"), ins_named("Entrance", "e4wall"), ins_named("Wall left", "elevatorwall")]
      end
      probe(:secret_base) do
        [ins_place(2, [true, 30, "nurse", 5, 5, 2]), ins_place(3, [true, 31, "plush", 5, 5, 2]), ins_place(3, [true, 85, "teleporter", 5, 5, 2]),
         ins_place(2, [true, "x", 30, 5, 5, 2], false), ins_place(2, []), ins_place(1, nil)]
      end
      probe(:shown) do
        [ins_named("cell", "cell"), ins_named("EV029", "718_3"), ins_named("EV126", "snowmon_eevee"), ins_named("EV130", "snowmon_greninja_complete"),
         ins_named("laser", "laser_0"), ins_named("POKEPON_SPHERE", "Z_Red_1"), ins_named("Particle effect - smokescreen", "big_giratina")]
      end
      probe(:stone) { ins_saying("reshiram", "white_orb", "The Light Stone lies motionless on the ground.") }
      probe(:lamps) do
        [["RegularTone", "streetlightingbig"], ["guard", "trchar035"]].map do |name, sheet|
          gone = PokeAccess::Locator.hidden?(World.event(:id => 16, :name => name, :sprite => sheet)) ? true : false
          World.clear_events
          gone
        end
      end
      probe(:leftovers) do
        [[691, 2], [691, 1], [703, 2], [692, 2]].map do |map, id|
          ins_on(map, false) { PokeAccess::Locator.hidden?(World.touch(:id => id, :name => "Exit", :list => [TestCmd.new(201, [0, 120, 36, 45, 8, 0])])) ? true : false }
        end
      end
      probe(:swap) do
        [[691, false], [691, true], [432, true]].map do |map, assist|
          ins_on(map, assist) { PokeAccess::Locator.target_name(World.event(:id => 6, :name => "HeartSwap_S", :sprite => "manaphy_statue")) }
        end
      end
      probe(:carried) { [ins_carried([[2, 5], [6, 5], [1, 9], [3, 3]]), ins_carried([[2, 5]], true)] }
      probe(:first_tile) { ins_first_tile }
      probe(:climb) { [ins_climb(true, true, true), ins_climb(false, true, true), ins_climb(false, false, true), ins_climb(false, true, false)] }
      probe(:title) { said { IntroEventScene.new.openSplash } }
      probe(:trade) do
        rows = ["Abra", "\342\231\202f0 ", "Lv: 5"].map { |r| r.dup.force_encoding("UTF-8") }
        said { PokeAccess::OnlineTrade.panel(rows, Object.new) }
      end
      probe(:minigames) { PokeAccess::Minigames.early? }
      probe(:safari) { [ins_rift(360, 2, false), ins_rift(360, 2, true), ins_rift(361, 5, true), ins_rift(361, 3, false)] }
      probe(:turtwig) do
        ins_on(488, false) do
          $game_variables[150] = 0
          PokeAccess::Puzzles.tick
          [1, 1, 5, 5].map { |n| said { $game_variables[150] = n; PokeAccess::Puzzles.tick } }
        end
      end
      probe(:turtwig_hint) do
        names = PokeAccess::Locator.method(:map_name)
        PokeAccess::Locator.define_singleton_method(:map_name) { |id| "Map#{id}" }
        lines = [[0, false], [2, false], [5, false], [5, true]].map do |n, fought|
          $game_variables[150] = n
          $game_self_switches[[558, 1, "A"]] = fought
          ins_on(457, true) { PokeAccess::Puzzles.info_line.to_s }
        end
        PokeAccess::Locator.define_singleton_method(:map_name, names)
        lines
      end
    end

    ins_round_play
  RUBY

  profile "insurgence", WORLD, PLAY

  test "loads whole and binds what it declares" do
    assert_equal [], played(:load_errors)
    assert_empty played(:missing_hooks) & %w[Scene_DexNav#update]
  end

  test "the synergy gauge its armoured and Mega forms wear is said with the box's marks, as full as it is painted" do
    gauge = lambda { |key, n| t(key, :n => n, :total => 5) }
    assert_equal [[gauge.call(:ins_synergy, 3)], [gauge.call(:ins_synergy, 5)], [gauge.call(:ins_burst, 4)],
                  [gauge.call(:ins_synergy, 0)], [], []], played(:gauge)
  end

  test "the trainer bars are said once as they come in, and again after they go out" do
    assert_equal [[[t(:trainer_near), false]] * 2, [], []], played(:bars)
  end

  test "the intro's looks are told apart once the three are shown, and its Gengar is said" do
    looks = [[t(:ins_looks), false]]
    assert_equal [[], looks, looks, [[t(:ins_gengar_eyes), false]], [[t(:ins_gengar), false]], [[t(:ins_quick_saved), true]], []],
                 played(:pictures)
  end

  test "a legendary's entrance is said where it has a symbol to show, and runs all the same" do
    assert_equal [[[[t(:ins_legend_entrance), false]], []], 2], played(:entrance)
  end

  test "a line under a bubble is led by where its speaker stands, once per turn" do
    text = PokeAccess::Routes::Text
    west = t(:if_bubble_from, :where => text.and_list([t(:moved_left, :n => 2), t(:moved_up, :n => 1)]))
    east = t(:if_bubble_from, :where => t(:moved_right, :n => 2))
    assert_equal ["#{west}: Uno", "Dos", "#{east}: Tres", "#{west}: Cuatro"], played(:bubbles)[0]
    assert_equal %w[Cinco Seis Siete], played(:bubbles)[1], "the one talked to, no bubble, no such event"
    assert_equal ["#{west}: Ocho", "Nueve", "#{west}: Diez"], played(:bubbles)[2], "a line with no bubble between"
  end

  test "the bubble is read wherever the plugin's version keeps it" do
    assert_equal [[2, 14], [1, 15]], played(:bubble_holders)
  end

  test "a scanner door is one whichever way its text breaks" do
    assert_equal t(:ins_scanner_door), played(:scanner_door)
  end

  test "a Pokemon's sheet names it over the name its event was copied with" do
    assert_equal %w[Especie717 Especie278 Especie648], played(:species_sheets)
  end

  test "a Delta Pokemon's sheet says it is one, and an ordinary one's does not whatever its event is called" do
    delta = lambda { |n| t(:ins_delta, :name => "Especie#{n}") }
    assert_equal [delta[899], "Especie590", delta[907], "Especie624", delta[858], delta[923], delta[921], "Especie925"], played(:deltas)
  end

  test "editor shorthand names no one" do
    assert_equal [t(:loc_person)] * 11, played(:labels)
  end

  test "a character is named by the game's name, and one it has not named by their class or as a stranger" do
    assert_equal ["Damian", "Audrey", t(:msg_speaker_unknown)], played(:characters)
  end

  test "a sheet of one person names them over the name of someone else their event was copied with" do
    assert_equal %w[Xavier Anastasia Diana Calreath Nora Damian Damian Gail Tobias Graham Damian Zenith harmony], played(:people)
  end

  test "a passer-by named for someone else is a stranger, and who nothing names yet a person" do
    assert_equal [t(:msg_speaker_unknown)] * 2 + [t(:loc_person)] * 2, played(:strangers)[0, 4]
    curious, augur, london = played(:strangers)[4, 3]
    refute_match(/augur/i, curious)
    assert_equal %w[augur London], [augur.downcase == "augur" ? "augur" : augur, london]
  end

  test "the librarian is Zachary until the page itself calls him by his other name" do
    assert_equal %w[Zachary Zachary Zachary Zenith], played(:librarian)
  end

  test "the places the students left for the stadium are out of the lists" do
    assert_equal [true, false], played(:left)
  end

  test "a trainer copied from another is named by the battle, others by their own name" do
    assert_equal %w[Cynthia Nora], played(:copied)
  end

  test "scenery is named for what it shows and filed among the objects" do
    statue = lambda { |name| t(:ins_statue, :name => name) }
    assert_equal [t(:ins_pokepon), t(:ins_scroll_pillar), t(:ins_bookshelf), t(:ins_unseen), "Town Map", statue["Especie448"],
                  statue["Pidgeotto"], statue["Cresselia"], statue["Augur"], statue["Giratina"], t(:ins_manaphy_statue),
                  t(:cam_wall), t(:cam_wall)], played(:scenery).map { |row| row[0] }
    assert_equal [:objects], played(:scenery).map { |row| row[1] }.uniq
  end

  test "what the player placed in a secret base has the game's name, and an empty place is out of the lists" do
    nurse, plush, teleporter, visited, emptied, unused = played(:secret_base)
    assert_equal [["Nurse", :people, false], ["Pikachu Plush", :objects, false], ["Teleporter (1)", :objects, false]],
                 [nurse, plush, teleporter]
    assert_equal ["Nurse", :people, false], visited, "someone else's base keeps the number in the next column"
    assert_equal [true, true], [emptied[2], unused[2]]
  end

  test "the Delta Turtwig is said to disappear each time, and the assist says where it stands until it can be fought" do
    gone = [[t(:ins_turtwig_off), false]]
    assert_equal [gone, [], gone, []], played(:turtwig)
    first, third, cave, over = played(:turtwig_hint)
    assert_includes first, t(:ins_turtwig_hint, :map => "Map488", :x => 125, :y => 21, :n => 0)
    under = t(:ins_turtwig_under, :map => "Map488")
    assert_includes third, t(:ins_turtwig_hint, :map => under, :x => 98, :y => 26, :n => 2)
    assert_includes cave, t(:ins_turtwig_cave, :map => "Map488")
    refute_includes over, t(:ins_turtwig_cave, :map => "Map488")
  end

  test "the Safari Zone's rift says what it brings with the puzzle assist alone" do
    assert_equal [t(:ins_o2_rift), t(:ins_safari_rift_hint), t(:ins_safari_rift_hint), t(:ins_u1_tesseract_spot)], played(:safari)
  end

  test "what a sheet shows is named over an editor's label and filed among the objects" do
    snow = lambda { |name| [t(:ins_snowmon, :name => name), :objects] }
    assert_equal [["Zygarde Cell", :objects], ["Zygarde Cell", :objects], snow["Eevee"], snow["Greninja"], ["laser", :objects],
                  ["Pokepon Sphere", :objects], ["Especie487", :people]], played(:shown)
    assert_equal "Light Stone", played(:stone)
  end

  test "the light of a street lamp is out of the lists" do
    assert_equal [true, false], played(:lamps)
  end

  test "the exits left behind in a copied map are out of the lists, on that map alone" do
    assert_equal [true, false, true, false], played(:leftovers)
  end

  test "a Manaphy statue no puzzle tells about says with the assist what Heart Swap does" do
    assert_equal [t(:ins_manaphy_statue), t(:ins_manaphy_statue_hint), t(:ins_manaphy_statue)], played(:swap)
  end

  test "a route steps where a base's movement tiles and teleporters take the player" do
    assert_equal [[1, 9], [1, 9], [6, 5], [3, 3]], played(:carried)[0].map { |l| l && l[0, 2] }
    assert_equal [[6, 5]], played(:carried)[1].map { |l| l && l[0, 2] }, "a teleporter alone keeps the player on it"
  end

  test "a base's routes count on tiles that move the player from before the first one is placed, and no other map's do" do
    assert_equal [true, true, false], played(:first_tile)
  end

  test "a climb without the boots is offered, as wanting them, only where no way by water may do" do
    up = [4, 5, :HIKINGBOOTS]
    assert_equal [up, nil, up, up], played(:climb)
  end

  test "the title says the Pokemon it shows, before the prompt" do
    assert_equal [t(:ins_title_shows, :name => "Especie251"), false], played(:title)[0]
  end

  test "an online trade's panel says the gender sign without what the game paints after it" do
    assert_equal [["Abra \u2642, Lv: 5", false]], played(:trade)
  end

  test "its minigames are the copies before Essentials 16" do
    assert_equal true, played(:minigames)
  end
end
