# The Pokemon Nightmare profile loaded whole, over doubles with the shape of its scripts and plugins: the pictures its
# events show (the intro's info screens and choice of character, Theodore's machine part, the closing thanks), the
# ferry's two edited Sea Gallop scenes, Zaffre's cable car, the names of its events and its speed key. In a process of its own, since its overrides would reach
# every other test here. Enhanced UI's IV ratings and leaves are enhanced_ui_v1_ratings_gd_test's: every plugin reader
# loads in this process, and Enhanced Pokemon UI would say the same line again.
class NightmareProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The game's own species, items and trainer classes, for the names its sheets and events give.
    module GameData
      class Species
        KNOWN = %w[LEAVANNY ELECTRIKE WOOLOO LYCANROC SWANNA RIOLU]
        def self.try_get(id); KNOWN.include?(id.to_s) ? id : nil; end
      end
    end

    # The ferry's two edited copies of Sea Gallop, down to the method the profile hooks.
    class Seagallop_Scene; def pbStartScene(mirror); mirror; end; end
    class SeagallopSnd_Scene; def pbStartScene(mirror); mirror; end; end

    # Zaffre's cable car: the whole ride runs inside initialize.
    class CableCarScene
      def initialize(going_up, map_id, map_x, map_y, direction = 2, weather = true)
        @ride = [going_up, map_id, map_x, map_y, direction, weather]
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # What showing each picture says, in order, as v20.1 runs the intro: its player already made (load_new_game_values),
    # so the core's own portrait cue stays out of it. :erase forgets the last picture, as erasing one does.
    def nm_shown(names)
      was = $player
      $player = Struct.new(:name, :character_ID).new("Unnamed", 0)
      cues = PokeAccess::PictureCues
      cues.reset_last
      names.map { |n| n == :erase ? cues.reset_last : said { cues.on_picture(n, [n, 0, 0, 0]) } }.compact
    ensure
      $player = was
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:plain) { PokeAccess::World::Probe.plain? }
    probe(:key_hints) { PokeAccess::Config.key_hint_letters }

    probe(:intro) do
      nm_shown(["InfoPicture1", "InfoPicture2", "introbg", "introbase", "introOak", "choosecharacter", :erase, "introBoy",
                "choosecharacter", :erase, "introGirl"])
    end

    probe(:speed_moved) do
      hints = PokeAccess::KeyHints
      was = hints.method(:bound_name)
      hints.define_singleton_method(:bound_name) { |sym| sym == :l ? "E" : nil }
      begin
        nm_shown(["InfoPicture2"])
      ensure
        hints.define_singleton_method(:bound_name, was)
      end
    end

    probe(:theodore) { nm_shown(["TheodoreParts", "thanks"]) }
    probe(:brackets) { nm_shown(%w[scoreboard_1 scoreboard_2_Female scoreboard_3 scoreboard_4]) }

    # What the locator calls an event of the map given, with its category.
    def nm_name(map, id, name, sheet, *texts)
      $game_map.map_id = map
      list = texts.map { |text| TestCmd.new(101, [text]) } + [TestCmd.new(0, [])]
      ev = TestGameEvent.new(:id => id, :name => name, :pages => [TestPage.new(:sprite => sheet, :list => list)])
      $game_map.events[id] = ev
      World.next_frame
      loc = PokeAccess::Locator
      [loc.target_name(ev), loc.event_category(ev), loc.hidden?(ev)]
    end

    probe(:sheets) do
      { :species => nm_name(69, 4, "BAXCALIBUR", "LEAVANNY"), :form => nm_name(102, 28, "Xavier Pkmn", "LYCANROC_2"),
        :leader => nm_name(89, 6, "Guard", "trainer_LEADER_Nix", "Hang in there!"),
        :rival => nm_name(10, 30, "Trainer 4", "trainer_RIVAL_Xavier"),
        :dark => nm_name(87, 4, "Xavier", "trainer_RIVAL_Xavier_Dark"), :professor => nm_name(48, 27, "Prof", "trainer_PROFESSOR"),
        :sailor => nm_name(43, 5, "Swanna", "trainer_SAILOR"), :officer => nm_name(72, 14, "Xavier", "NPC 01"),
        :guard => nm_name(2, 8, "Guard", "NPC 01"), :trainer => nm_name(9, 2, "Trainer(2)", "trainer_LASS"),
        :look => nm_name(66, 24, "MareanieQuest", "NPC_49"), :scientist => nm_name(106, 7, "Quest", "NPC_66"),
        :bundled => nm_name(48, 20, "NPC", "NPC_42"),
        :shop => nm_name(14, 7, "Mart", "NPC_Shopkeeper"), :vendor => nm_name(98, 28, "Prize vendor left", "NPC_Shopkeeper6"),
        :speaker => nm_name(6, 4, "Mega G", "trainer_ACETRAINER_M", "Mega Greninja: *Yawn* Man..."),
        :mystery => nm_name(10, 50, "Mystery Gift Master", "NPC 01"), :starter => nm_name(5, 7, "Fire", "Object ball") }
    end

    probe(:unmet) do
      [[65, 10, 16, "Rival Dad", "NPC 24", "\\c[3]???\\c[0]: Hey... you look familiar."], [98, 18, 9, "Fossil Guy", "Npc Maniac"],
       [120, 66, 33, "Marcella", "trainer_LEADER_Marcella"]].map do |switch, *event|
        [false, true].map { |met| $game_switches[switch] = met; nm_name(*(met ? event.first(4) : event))[0] }
      end
    end

    probe(:things) do
      { :laser => nm_name(132, 5, ".noshadow", "Lazer-1"), :sparkle => nm_name(42, 2, "EV002", "Sparkle-large--ccoa"),
        :wing => nm_name(87, 13, "MoonstoneWing", "LUNARWING"), :console => nm_name(132, 19, "PC .noshadow", "[SL] PC Screen", "A key card is required.") }
    end

    probe(:unseen) do
      [nm_name(131, 2, "Wall left", "elevatorwall"), nm_name(87, 20, "Store pkmn in global ", "", "..."),
       nm_name(48, 17, "Nix", "trainer_LEADER_Nix"), nm_name(48, 29, "Nix2", "trainer_LEADER_Nix")].map { |r| r[2] }
    end

    # What a press of the speed key says, in a battle and on the free map: the game steps $GameSpeed inside Input.update.
    probe(:speed) do
      $GameSpeed = 0
      inner = Input.method(:update__access_orig)
      Input.define_singleton_method(:update__access_orig) { |*_a| $GameSpeed += 1; :updated }
      was = $scene
      begin
        $scene = Scene_Map.new
        PokeAccess::Battle.battle_started
        fight = said { Input.update }
        PokeAccess::Battle.battle_ended
        [fight, said { Input.update }]
      ensure
        $scene = was
        Input.define_singleton_method(:update__access_orig, inner)
      end
    end

    probe(:ferry) { [said { Seagallop_Scene.new.pbStartScene(false) }, said { SeagallopSnd_Scene.new.pbStartScene(true) }] }

    # A quest the events give as one of the story, as they give every one.
    probe(:quest) do
      $quest_data = Object.new
      $quest_data.define_singleton_method(:getName) { |_id| "Trade" }
      list = Object.new
      list.instance_variable_set(:@quests, [Struct.new(:id, :story, :new).new(:Quest3, true, true)])
      PokeAccess::QuestUI.text(list, 0)
    end

    probe(:cable_car) do
      [said { CableCarScene.new(true, 61, 10, 9, 8, true) }, said { CableCarScene.new(false, 60, 10, 6, 2, false) }]
    end
  RUBY

  profile "nightmare", WORLD, PLAY, "gamedata"

  INFO_1 = "The development of this game started during Relic Castle Game Jam #9. Please, before playing the game, " \
           "read the thread at: https://reliccastle.com/threads/7028/ We provided some really useful information " \
           "there, which can have an effect on your playthrough. You can also join our Discord server: " \
           "https://discord.gg/RAr9G5jj"

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "nightmare", played(:profile_name)
    assert played(:plain)
    assert_equal "Q", played(:key_hints).key(:l)
  end

  test "the intro's info screens are said as painted, queued behind what is being said; its backgrounds say nothing" do
    info1, info2, bg, base, oak = played(:intro)
    assert_equal [[INFO_1, false]], info1
    assert_equal [[info_2("Q"), false]], info2
    assert_equal [[], [], []], [bg, base, oak]
  end

  test "the speed key on the info screen is the one the player moved it to" do
    assert_equal [[[info_2("E"), false]]], played(:speed_moved)
  end

  test "both characters are described as they are shown, and each pick said as its sex before the question" do
    choice, boy, again, girl = played(:intro)[5, 4]
    assert_equal [[t(:nmr_choose_character), true]], choice
    assert_equal [[t(:ap_boy), true]], boy
    assert_equal [[t(:nmr_choose_character), true]], again, "shown again after a No"
    assert_equal [[t(:ap_girl), true]], girl
  end

  test "Theodore's machine part is named with its look, and the closing thanks said as painted" do
    part, thanks = played(:theodore)
    assert_equal [[t(:nmr_machine_part, :item => "ItemMACHINEPART"), false]], part
    assert_equal [["Thank you for playing!", false]], thanks
  end

  test "the tournament's bracket says who meets whom in each round, the girl's copy as the boy's" do
    first, second, third, other = played(:brackets)
    assert_equal [[t(:nmr_bracket_1, :player => "Unnamed"), false]], first
    assert_equal [[t(:nmr_bracket_2, :player => "Unnamed"), false]], second
    assert_equal [[t(:nmr_bracket_3, :player => "Unnamed"), false]], third
    assert_equal [], other
  end

  test "a sheet tells who stands there: the species drawn, the character, and whom the editor's word does not name" do
    said = played(:sheets)
    assert_equal ["Species Leavanny", "Species Lycanroc"], [said[:species][0], said[:form][0]]
    assert_equal %w[Nix Xavier Xavier], [said[:leader][0], said[:rival][0], said[:dark][0]]
    assert_equal ["Prof. Parsley", "Sailor"], [said[:professor][0], said[:sailor][0]]
    assert_equal [t(:loc_look_officer), "Guard"], [said[:officer][0], said[:guard][0]], "someone else's name, and a role"
    assert_equal [t(:loc_look_man), t(:nmr_look_scientist), t(:nmr_look_bundled)],
                 [said[:look][0], said[:scientist][0], said[:bundled][0]]
    assert_equal [t(:loc_shopkeeper), "Prize vendor"], [said[:shop][0], said[:vendor][0]]
    assert_equal ["Mega Greninja", "Mystery Man"], [said[:speaker][0], said[:mystery][0]]
    assert_equal "ItemPOKEBALL", said[:starter][0], "not the type of the Pokemon in the ball"
    refute_equal "Trainer(2)", said[:trainer][0], "a trainer's mark is still read as one"
  end

  test "whoever has not said their name yet goes by what the sheet shows, and by it afterwards" do
    curtis, caleb, marcella = played(:unmet)
    assert_equal [t(:loc_look_man), "Curtis"], curtis
    assert_equal %w[Maniac Caleb], caleb
    assert_equal [t(:loc_look_girl), "Marcella"], marcella
  end

  test "lasers, sparkles, the wings and the consoles are things, not people" do
    said = played(:things)
    assert_equal [:objects] * 4, said.values_at(:laser, :sparkle, :wing, :console).map { |r| r[1] }
    assert_equal [t(:nmr_pz_laser), t(:nmr_sparkle), "ItemLUNARWING"], [said[:laser][0], said[:sparkle][0], said[:wing][0]]
  end

  test "the elevator's walls, the test events and Nix waiting in her corner stay out; Nix in her scene does not" do
    assert_equal [true, true, true, false], played(:unseen)
  end

  test "the speed key says the new speed in a battle; on the free map the core's own watch says it" do
    fight, map = played(:speed)
    assert_equal [[t(:turbo_speed, :n => "2"), true]], fight
    assert_equal [], map
  end

  test "each way of the ferry says the crossing, queued, as it starts" do
    assert_equal [[[t(:gallop_sea), false]], [[t(:gallop_sea), false]]], played(:ferry)
  end

  test "the quest log says no quest is the story's, since the game writes them all in bold" do
    assert_equal "Trade, #{t(:quest_new)}", played(:quest)
  end

  test "the cable car says whether it goes up or down, queued, as the ride starts" do
    assert_equal [[[t(:cablecar_up), false]], [[t(:cablecar_down), false]]], played(:cable_car)
  end

  private

  # The second info screen as painted, with the speed key the player has.
  def info_2(key)
    "For example, you can: change the speed of the game using \"#{key}\" button, check useful info during battles " \
      "using \"M\" and \"N\" buttons, learn and forget moves in the summary menu, turn level caps on and off. We hope " \
      "you will enjoy the game!"
  end
end
