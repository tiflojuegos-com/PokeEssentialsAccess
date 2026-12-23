require File.expand_path("../../support/profile_process", File.dirname(__FILE__))

# Solar Light's profile over stand-ins of its engine, in a process of its own: who speaks by the portrait of each message,
# the names its events are said by, the gentleman with the Big Nugget, the gravestones of Goopool Swamp, and the leaders' bar
# and Amity Wind of its battles.
class SolarlightRoundProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    module PBSpecies; SCROW = 77; end
    class SolarInterpreter
      def initialize(event_id); @event_id = event_id; end
      def running?; true; end
    end
    def pbMapInterpreter; $solar_interpreter; end
    def pbMapInterpreterRunning?; !$solar_interpreter.nil?; end
    def pbCreateMessageWindow(_viewport = nil, _skin = nil); Object.new; end
    def pbDisposeMessageWindow(_window); nil; end
    def Kernel.pbMessageDisplay(_window, _message, *_rest); nil; end
    VS_BAR_SWITCH = 55
    module PBEffects; AmityWind = 90; end
    module PBMoves; AMITYWIND = 33; end
    def pbBattleAnimation(_bgm = nil, _battletype = 0, _foe = nil); yield if block_given?; end
  RUBY

  PLAY = <<-'RUBY'
    # The lines a talk of event 29 says, each as [bubble kind, event it marks, message], the player beside events 14 and 29.
    # param trigger the page's trigger (0, the action button)
    def solar_talk(lines, trigger = 0)
      $solar_interpreter = SolarInterpreter.new(29)
      $game_player.x = 18
      $game_player.y = 18
      World.event(:id => 14, :x => 16, :y => 18, :name => "Rodney", :sprite => "BWRodney")
      World.touch(:id => 29, :x => 18, :y => 19, :trigger => trigger, :sprite => "BWKeira", :list => [])
      said do
        lines.each do |kind, id, message|
          $Bubble = kind
          $talkingEvent = id
          pbCreateMessageWindow
          Kernel.pbMessageDisplay(nil, message)
          $Bubble = 0
          pbDisposeMessageWindow(nil)
        end
      end.map { |text, _| text }
    ensure
      $solar_interpreter = nil
      PokeAccess::Frame.run_pollers
      World.clear_events
    end

    # What the player hears on pressing an event with this editor name and sheet, whose talk opens with these messages
    # under no bubble.
    def solar_pressed(name, sheet, *messages)
      $solar_interpreter = SolarInterpreter.new(34)
      World.touch(:id => 34, :x => 18, :y => 19, :trigger => 0, :name => name, :sprite => sheet, :list => solar_text(messages[0]))
      $Bubble = 0
      said { messages.each { |m| Kernel.pbMessageDisplay(nil, m) } }.map { |text, _| text }
    ensure
      $solar_interpreter = nil
      PokeAccess::Frame.run_pollers
      World.clear_events
    end

    # The name and the category of an event with this editor name and sheet, its page these commands.
    def solar_named(name, sheet, list = [], opts = {})
      $game_map.map_id = opts[:map] || 1
      ev = World.touch({ :id => opts[:id] || 5, :trigger => 0, :name => name, :sprite => sheet, :list => list })
      ev.define_singleton_method(:variable) { opts[:plant] }
      [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev), PokeAccess::Locator.hidden?(ev) ? true : false]
    ensure
      $game_map.map_id = 1
      World.clear_events
    end

    def solar_text(line); [TestCmd.new(101, [line])]; end

    # The gentleman's house: the player faces the plant tub, whose page asks whether he looks left, as he turns.
    def solar_house(turns)
      $game_map.map_id = 37
      $game_player.x = 9
      $game_player.y = 7
      $game_player.direction = 8
      man = World.event(:id => 3, :x => 11, :y => 7, :name => "Gentleman Nugget", :sprite => "BWGentleman")
      tub = World.touch(:id => 12, :x => 9, :y => 6, :trigger => 0, :name => "bIG NuGGET",
                        :list => [TestCmd.new(111, [6, 3, 4]), TestCmd.new(201, [0, 27, 18, 28, 0, 0])])
      heard = turns.map { |d| man.direction = d; said { PokeAccess::Frame.run_pollers } }
      [heard, PokeAccess::Locator.target_name(tub), PokeAccess::Locator.transfer_event?(tub)]
    ensure
      $game_map.map_id = 1
      World.clear_events
    end

    def solar_grave(assist)
      was = PokeAccess::Config.puzzle_assist
      PokeAccess::Config.set(:puzzle_assist, assist)
      solar_named("Scrow gravestone", "", solar_text("Do you choose this gravestone?"), :map => 133, :id => 40)[0]
    ensure
      PokeAccess::Config.set(:puzzle_assist, was)
    end

    # What is heard as a battle against this trainer starts, with the leaders' bar on or off.
    def solar_battle(name, bar)
      $trainername = name
      $game_switches[VS_BAR_SWITCH] = bar
      said { pbBattleAnimation(nil, 1, nil) }
    ensure
      $game_switches[VS_BAR_SWITCH] = false
    end

    # The field key with Amity Wind blowing for these turns.
    def solar_field(turns)
      battle = Struct.new(:field, :weather).new(Struct.new(:effects).new({ PBEffects::AmityWind => turns }), 0)
      PokeAccess::Battle.set_battle(battle)
      said { PokeAccess::Battle.announce_field }.map { |text, _| text }
    ensure
      PokeAccess::Battle.clear_battle
    end

    def solar_round_play
      probe(:bar) { [solar_battle("Dustin", true), solar_battle("Orson", false)] }
      probe(:wind) { [solar_field(3), solar_field(0), PokeAccess::Data.move_name(PBMoves::AMITYWIND)] }
      probe(:shadow) do
        [["Solaran shadow", "BWSkier_Male_standing"], ["Skier", "BWSkier_Male_standing"]].map { |n, s| solar_named(n, s)[2] }
      end
      probe(:scene) do
        solar_talk([[2, 29, '\ff[FaceKeira]One'], [2, 14, '\ff[FaceRodney]Two'], [2, 14, '\ff[FaceRodney]Three'],
                    [2, 29, '\ff[FaceKeira]Four'], [0, 14, "Five"], [2, 29, '\ff[FaceKeira]Six']])
      end
      probe(:own_scene) { solar_talk([[0, 0, '\ff[FaceTSMale]One'], [0, 0, '\ff[FaceKeiraMom]Two']], 3) }
      probe(:name_box) { solar_talk([[2, 29, '\ff[FaceMom]One'], [0, 0, '\ff[FaceRodney]\xn[Rod]Two'], [0, 0, '\ff[FaceRodney]Three']]) }
      probe(:spoken_over) do
        [solar_pressed("Gemmany", "358", '\ff[FaceRocco]You should get the Master Ball at first!'),
         solar_pressed("Master Ball", "BWPokeball", '\ff[FaceRocco]I think it wants to battle you!', '\ff[FaceRocco]So cool!'),
         solar_pressed("Egg choosing 1", "", '\ff[FaceOldWoman]\rYou have to choose from the upper shelf!')]
      end
      probe(:own_words) do
        [solar_pressed("old woman", "BWOldWoman", '\ff[FaceOldWoman]\rHello, dear.'),
         solar_pressed("Man regular", "", '\ff[FaceGatewayMan]\bWe hold Contests here.')]
      end
      probe(:portraits) do
        %w[Pinewood TLFemale KeiraMom OldWoman2 RedRock JamesMrJameson AceTrainerSnowMale AceTrainerSnowfemale].map { |f| PokeAccess::SolarFaces.name_of(f) }
      end
      probe(:people) do
        [["Keira Soltree outside 2", "BWKeira"], ["Prof. after showdwon", "BWProffNew"], ["Man needs a doctor", "BWOldMan"],
         ["TM95 (Snarl)", "BWRancher"], ["Sallys Dad", "BWRancher"], ["Move Tutor (Red)", "BWMan2"], ["Burt", "BWBurt"],
         ["Scientist male", "BWAssistant_male"], ["Nurse", "BWNurse"], ["Man needs help", "BWMan2"],
         ["Red Rock", "BWRedRock"], ["girl 2", "BWGirl"]].map { |n, s| solar_named(n, s)[0, 2] }
      end
      probe(:trainer) do
        battle = [TestCmd.new(355, ['pbTrainerBattle(PBTrainers::LASS,"Mia",_I("Oh!"),false,0)'])]
        [solar_named("Trainer(4)", "BWLass", battle)[0], solar_named("Lass", "BWLass")[0]]
      end
      probe(:things) do
        [solar_named("Driving Taxi TC", "BWCarYellow"), solar_named("left pokéballs", "pokeballs1to3"),
         solar_named("Moon Crystal new pos", "BWPokeball")]
      end
      probe(:town_things) do
        out = [:es, :en].map do |code|
          PokeAccess::Config.language = code
          [solar_named("EV001", "brunnen")[0], solar_named("SolarLunarGate", "SolarLunarGate")[0]]
        end
        PokeAccess::Config.language = :es
        out
      end
      probe(:unseen) do
        [solar_named("garbage", "", solar_text("Empty..."))[0], solar_named("Sign1", "", solar_text("Route 14"))[0],
         solar_named("EV004", "", solar_text("It's a vending machine.\nWould you like a drink?"))[0],
         solar_named("Veteran event", "", solar_text('\ff[FaceVeteranMale]Do you want a battle?'))[0],
         solar_named("Max Revive", "", [], :map => 196, :id => 31)[0],
         solar_named("RAREBONE", "", solar_text("Empty..."), :map => 161, :id => 7)[0],
         solar_named("EV018", "", [TestCmd.new(355, ["$scene = Scene_Credits.new"])], :map => 285, :id => 18)[2]]
      end
      probe(:apricorns) do
        [solar_named("ApricornPlant", "apricorntree021"),
         solar_named("ApricornPlant", "apricorntree021", [], :plant => [2, 21, false, 0, 0, 0]),
         solar_named("ApricornPlant", "", [], :plant => [0, 0, false, 0, 0, 0])]
      end
      probe(:nugget) { solar_house([6, 4, 4, 6]) }
      probe(:graves) { [solar_grave(false), solar_grave(true)] }
    end

    solar_round_play
  RUBY

  profile "solarlight", WORLD, PLAY

  test "a line is led by the portrait's name as the speaker changes, not by the one talked to as they open the talk nor after a line with no portrait" do
    where = t(:if_bubble_from, :where => t(:moved_left, :n => 2))
    assert_equal ["One", "Rodney, #{where}: Two", "Three", "Keira", "Five", "Six"],
                 played(:scene).map { |l| l =~ /\AKeira/ ? "Keira" : l }
  end

  test "a scene that starts by itself names its first speaker too, a grunt by the team and a parent by whose they are" do
    assert_equal ["Team Solar: One", "Keira's Mom: Two"], played(:own_scene)
  end

  test "a name box says the name in the portrait's place, and that speaker is not named again" do
    assert_equal ["One", "Rod: Two", "Three"], played(:name_box)
  end

  test "whoever speaks over a Pokemon, a ball or a shelf the player presses is named" do
    assert_equal [["Rocco: You should get the Master Ball at first!"], ["Rocco: I think it wants to battle you!", "So cool!"],
                  ["#{t(:loc_look_old_woman)}: You have to choose from the upper shelf!"]], played(:spoken_over)
  end

  test "a person the player presses, drawn or behind a counter, is not named as they speak" do
    assert_equal [["Hello, dear."], ["We hold Contests here."]], played(:own_words)
  end

  test "a portrait is said by the name the game gives it, by its file's words, or not at all in a disguise" do
    assert_equal [t(:solar_pinewood), "Team Lunar", "Keira's Mom", t(:loc_look_old_woman), t(:loc_look_woman), nil,
                  "Ace Trainer Male", "Ace Trainer Female"], played(:portraits)
  end

  test "a character is said by name whatever scene the editor copied them for, and a townsperson by who the sheet shows" do
    assert_equal ["Keira", t(:solar_pinewood), t(:loc_look_old_man), "Rancher", "Sally's Dad", t(:ap_ev_move_tutor), "Burt",
                  "Scientist", "Nurse", t(:loc_look_man), t(:loc_look_woman), t(:rv_look_girl)],
                 played(:people).map { |name, _| name }
    assert_equal [:people], played(:people).map { |_, category| category }.uniq
  end

  test "a trainer keeps its mark, so one still to battle is not told as a passer-by of the same sheet" do
    trainer, passer_by = played(:trainer)
    assert_equal "Lass", passer_by
    refute_equal passer_by, trainer
  end

  test "taxis and stones are things, and the healing machine's balls are not listed" do
    assert_equal [["Taxi", :objects, false], ["Moon Crystal", :objects, false]], played(:things).values_at(0, 2)
    assert_equal true, played(:things)[1][2]
  end

  test "the fountain and the gate are said in the player's language, not by their sheets' file names" do
    assert_equal [["Fuente", "Portal"], ["Fountain", "Gate"]], played(:town_things)
  end

  test "an unseen event is what the map draws there, or who answers from behind a counter" do
    assert_equal [t(:loc_sign_bin), t(:loc_sign), "Máquina expendedora", "Veteran Male", t(:loc_hidden_item), t(:loc_sign_bin), true],
                 played(:unseen)
  end

  test "an apricorn tree tells the apricorn it holds and how it grows" do
    ready, planted, bare = played(:apricorns)
    assert_includes ready[0], t(:berry_ready)
    assert_equal :objects, ready[1]
    assert_includes planted[0], t(:berry_sprouted)
    assert_equal "Apricorn Plant", bare[0]
  end

  test "the house with the Big Nugget says whether the gentleman looks at what the player would search, as he turns" do
    heard, tub, way_out = played(:nugget)
    assert_equal [[[t(:solar_nugget_unseen), false]], [[t(:solar_nugget_seen), true]], [], [[t(:solar_nugget_unseen), true]]], heard
    assert_equal [t(:solar_nugget_tub), false], [tub, way_out]
  end

  test "the bar that opens a leader's battle says the name it paints, and no other battle does" do
    assert_equal [[["Dustin", false]], []], played(:bar)
  end

  test "the field key says Amity Wind while it blows" do
    blowing, over, wind = played(:wind)
    assert_equal [wind], blowing
    assert_equal [t(:bt_no_field)], over
  end

  test "the shadows of Sario Town's showdown are not listed as the skier whose sheet draws them" do
    assert_equal [true, false], played(:shadow)
  end

  test "a gravestone keeps its Pokemon to itself without the assist" do
    assert_equal t(:solar_gravestone), played(:graves)[0]
    assert_match(/\A#{t(:solar_gravestone)}, ./, played(:graves)[1])
  end
end
