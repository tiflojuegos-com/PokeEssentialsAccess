# The Pokemon Nightmare profile loaded whole, over doubles with the shape of its scripts and plugins: the pictures its
# events show (the intro's info screens and choice of character, Theodore's machine part, the closing thanks), the
# ferry's two edited Sea Gallop scenes and Zaffre's cable car. In a process of its own, since its overrides would reach
# every other test here. Enhanced UI's IV ratings and leaves are enhanced_ui_v1_ratings_gd_test's: every plugin reader
# loads in this process, and Enhanced Pokemon UI would say the same line again.
class NightmareProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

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

    probe(:mom_name) do
      original_map = $game_map
      $game_map = Game_Map.new
      [[3, 3, "MOM(Placeholder)", "NPC 28"],
       [4, 3, "MOM(Placeholder)", "NPC 28"],
       [3, 4, "MOM(Placeholder)", "NPC 28"],
       [3, 3, "MOM(Placeholder)", "NPC 29"],
       [3, 3, "Aunt", "NPC 28"]].map do |map_id, id, label, sheet|
        $game_map.map_id = map_id
        page = TestPage.new(:trigger => 0, :sprite => sheet)
        ev = TestGameEvent.new(:id => id, :name => label, :pages => [page])
        PokeAccess::Locator.ruled_name(ev)
      end
    ensure
      $game_map = original_map
    end

    probe(:theodore) { nm_shown(["TheodoreParts", "thanks"]) }

    probe(:ferry) { [said { Seagallop_Scene.new.pbStartScene(false) }, said { SeagallopSnd_Scene.new.pbStartScene(true) }] }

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

  test "reads Mom in the first house and leaves other events to their own names" do
    assert_equal [t(:nmr_mom), nil, nil, nil, nil], played(:mom_name)
  end

  test "Theodore's machine part is named with its look, and the closing thanks said as painted" do
    part, thanks = played(:theodore)
    assert_equal [[t(:nmr_machine_part, :item => "ItemMACHINEPART"), false]], part
    assert_equal [["Thank you for playing!", false]], thanks
  end

  test "each way of the ferry says the crossing, queued, as it starts" do
    assert_equal [[[t(:gallop_sea), false]], [[t(:gallop_sea), false]]], played(:ferry)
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
