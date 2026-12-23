# The Pokemon Platinum Dawn profile loaded whole, over doubles with the shape of its scripts: the events its Sinnoh maps
# misname, the badge row its trainer card draws, the water one can only fish in and the speed drop of its fishing. In
# a process of its own, since its overrides would reach every other test here. The IVs and EVs of its summary are
# summary_full_gd_test's.
class PlatinumDawnProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The species the maps' sprites wear, under the names the game's data gives them, and Zoey's trainer type, by her
    # sheet's number.
    module GameData
      class Species
        NAMES = { :SPINDA => "Spinda", :SKITTY => "Skitty", :STANTLER => "Stantler", :BIDOOF => "Bidoof",
                  :DIALGA => "Dialga", :TOGEKISS => "Togekiss", :CHIMCHAR => "Chimchar" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class TrainerType
        def self.try_get(id); id == 242 ? new(:POKEMONCOORDINATOR_Zoey) : nil; end
        def id; @i; end
      end
    end

    # The region the current map's town map position names, as the game's Utilities answer it.
    def pbGetCurrentRegion(default = -1)
      $pd_region.nil? ? default : $pd_region
    end

    # The game's pbFishing cut down to its speed handling: it lowers the speed, runs a frame, restores it, runs a frame.
    def pbFishing(_has_encounter, _rod = 1)
      saved = $GameSpeed
      $GameSpeed = 1
      PokeAccess::Turbo.tick
      $GameSpeed = saved
      PokeAccess::Turbo.tick
      true
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event of map wearing sprite on its one action page, which shows text.
    def pd_event(map, id, name, sprite)
      page = TestPage.new(:trigger => 0, :sprite => sprite, :list => [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
      event = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page])
      event.instance_variable_set(:@map_id, map)
      event
    end

    def pd_names(rows)
      PokeAccess::Config.language = :en
      rows.map { |row| PokeAccess::Locator.target_name(pd_event(*row)) }
    ensure
      PokeAccess::Config.language = :es
    end

    # The info key's badge part for a trainer holding the badges at these indexes, in region (nil: a map off the town
    # map).
    def pd_badges(region, held)
      $pd_region = region
      tr = Struct.new(:badges).new(Array.new(48) { |i| held.include?(i) })
      PokeAccess::Info.trainer_part(:badges, tr)
    ensure
      $pd_region = nil
    end

    # What the notice of the water ahead gives facing (6, 5) and (7, 5), of which only the first can be fished in, with
    # the player's tile open toward them or shut.
    def pd_water(open)
      terrain = PokeAccess::World::Terrain
      had = [terrain.method(:flag?), $game_map, $game_player]
      terrain.define_singleton_method(:flag?) { |x, y, name| name == :can_fish && [x, y] == [6, 5] }
      $game_map = Object.new
      $game_map.define_singleton_method(:passable?) { |*_args| open }
      $game_map.define_singleton_method(:valid?) { |*_args| true }
      $game_map.define_singleton_method(:terrain_tag) { |*_args| nil }
      $game_map.define_singleton_method(:map_id) { 506 }
      $game_player = Struct.new(:x, :y, :direction).new(5, 5, 6)
      moves = PokeAccess::Routes::Moves
      surf = moves.method(:surf_water?)
      moves.define_singleton_method(:surf_water?) { |*_args| false }
      [[6, 5], [7, 5]].map { |x, y| PokeAccess::Surfaces.water_ahead_kind(x, y) }
    ensure
      moves.define_singleton_method(:surf_water?, surf) if surf
      terrain.define_singleton_method(:flag?, had[0])
      $game_map, $game_player = had[1], had[2]
    end

    # What the block says on the map at speed index speed, the announcer synced to it first.
    def pd_at_speed(speed)
      had = [$scene, $GameSpeed]
      Object.const_set(:SPEED_SETTING_FILE, "Data/GameSpeedSetting.dat") unless Object.const_defined?(:SPEED_SETTING_FILE)
      $scene = Scene_Map.new
      $GameSpeed = speed
      PokeAccess::Turbo.tick
      said { yield }
    ensure
      $scene, $GameSpeed = had
      PokeAccess::Turbo.quietly { }
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:plain) { PokeAccess::World::Probe.plain? }

    probe(:misnamed) do
      pd_names([[538, 112, "Johanna", "trchar242"], [630, 26, "Barry", "trchar242"], [574, 10, "Dawn", "NPC 15"],
                [563, 29, "Stantler", "SPINDA"], [594, 26, "Stantler", "SKITTY"]])
    end

    probe(:guarded) do
      pd_names([[514, 16, "Johanna", "NPC 28"], [538, 112, "Johanna", "trchar038"], [574, 10, "Maylene", "NPC 15"]])
    end

    probe(:fillers) do
      pd_names([[512, 27, "Pokemon", "BIDOOF"], [970, 8, "Encouter Pokemon", "DIALGA"],
                [587, 29, "Encounter Pok\xC3\xA9mon", "TOGEKISS"], [563, 30, "Ball", "CHIMCHAR"],
                [512, 28, "Pok\xC3\xA9mon", "SPINDA"], [506, 18, "Ash", "trchar000_3"]])
    end

    probe(:badges) { [pd_badges(3, [1, 2, 5, 24, 25]), pd_badges(nil, [1, 2, 5, 24, 25]), pd_badges(3, [1, 2])] }
    probe(:water) { [pd_water(true), pd_water(false)] }
    probe(:fishing) { pd_at_speed(3) { pbFishing(true); PokeAccess::Turbo.tick } }
    probe(:speed_key) { pd_at_speed(3) { pbFishing(true); $GameSpeed = 1; PokeAccess::Turbo.tick } }
  RUBY

  profile "platinumdawn", WORLD, PLAY, "gamedata"

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    refute_includes played(:absent_functions), "pbFishing"
    assert_equal "platinumdawn", played(:profile_name)
    assert played(:plain)
  end

  test "Zoey, the gym's doorman and the copied Stantlers are said as who they are" do
    assert_equal ["Zoey", "Zoey", "person", "Spinda", "Skitty"], played(:misnamed)
  end

  test "an event moved, given another sprite or renamed by an update keeps its own name" do
    assert_equal ["Johanna", "Johanna", "Maylene"], played(:guarded)
  end

  test "Pokemon, the encounters' misspelt names and Ball are said by the sprite, a real name as written" do
    assert_equal ["Bidoof", "Dialga", "Togekiss", "Chimchar", "Spinda", "Ash"], played(:fillers)
  end

  test "the info key counts the badges of the region the trainer card draws, contest ribbons apart" do
    assert_equal [t(:tr_badges, :n => 2), t(:tr_badges, :n => 3), t(:tr_badges, :n => 0)], played(:badges)
  end

  test "the water ahead is said where a rod can be cast, never as water to surf" do
    assert_equal [[:water, nil], [nil, nil]], played(:water)
  end

  test "a cast of the rod says neither the drop to normal speed nor the restore" do
    assert_equal [], played(:fishing)
  end

  test "a press of the speed key after the cast is still said" do
    assert_equal [[t(:turbo_speed, :n => 1), true]], played(:speed_key)
  end
end
