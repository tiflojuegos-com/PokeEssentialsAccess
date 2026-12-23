# The Soulstones 2 profile loaded whole, over the engine's stubs: what it declares binds, and its edited Speed Up 2.0's
# two keys say the speed in a battle, where the core's own watch keeps quiet, and its rules name its events. In a process
# of its own, since its overrides would reach every other test here.
class Soulstones2ProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    SPEEDUP_STAGES = [1, 2, 3, 4, 5]
  RUBY

  PLAY = <<-'RUBY'
    probe(:profile_name) { PokeAccess::Game.profile_name }

    # What each press says in a battle: the game steps $GameSpeed inside Input.update, up with AUX1 and down with AUX2.
    probe(:speed) do
      $GameSpeed = 0
      steps = [1, 1, 0, -1]
      inner = Input.method(:update__access_orig)
      Input.define_singleton_method(:update__access_orig) { |*_a| $GameSpeed += steps.shift.to_i; :updated }
      was = $scene
      begin
        $scene = Scene_Map.new
        PokeAccess::Battle.battle_started
        fight = (1..4).map { said { Input.update } }
        PokeAccess::Battle.battle_ended
        steps.push(1)
        [fight, said { Input.update }]
      ensure
        $scene = was
        Input.define_singleton_method(:update__access_orig, inner)
      end
    end

    probe(:names) do
      [["NPC", "trainer_MOM"], ["NPC", "trainer_DJ_MARY"], ["NPC", "trainer_DAISY_OAK"], ["EV013", "trainer_MOM"],
       ["EV014", "trainer_INFANTRY_M - Dead2"], ["Fireflies 2", "Fireflies"]].each_with_index.map do |(name, sheet), i|
        PokeAccess::Locator.target_name(World.event(:id => i + 1, :name => name, :sprite => sheet))
      end
    end
  RUBY

  profile "soulstones2", WORLD, PLAY, "gamedata"

  test "loads whole" do
    assert_equal [], played(:load_errors)
    assert_equal "soulstones2", played(:profile_name)
  end

  test "either speed key says the new speed in a battle, and is left to the map's own watch out of it" do
    fight, map = played(:speed)
    x = lambda { |n| [[PokeAccess::I18n.t(:turbo_speed, :n => n), true]] }
    assert_equal [x.call(2), x.call(3), [], x.call(2)], fight
    assert_equal [], map
  end

  test "strangers in a character's sheet are said in the player's language, and a number the editor gave names nobody" do
    woman = PokeAccess::I18n.t(:rv_look_woman)
    assert_equal [woman, woman, PokeAccess::I18n.t(:if_ka_young_woman), woman, "Dead Body", "Fireflies"], played(:names)
  end
end
