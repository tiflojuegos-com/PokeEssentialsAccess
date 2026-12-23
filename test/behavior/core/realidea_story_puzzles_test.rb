# Realidea's puzzles of its later story, loaded with its whole profile: the Gastly photos of the Abandoned Mansion (map
# 206), the volcano's jets of lava (270), the lights and bolts of the last fight (269) and the engraved paper of the
# sunken ship. In a process of its own, since its overrides would reach every other test here.
class RealideaStoryPuzzlesTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    class TestGameEvent
      attr_accessor :opacity, :character_hue, :interpreter
    end

    Showing = Struct.new(:wait_count)
    Member = Struct.new(:name, :status)

    module PBItems
      PAPEL1 = 901
    end

    def examinarobj(_item); end

    # The game's draw of who a miss or a bolt paralyses (Minijuegos).
    def paralizarpoke; $struck.status = 4 if $struck; end
  RUBY

  PLAY = <<-'RUBY'
    # Puts the player on a map of these events, with every cache forgotten.
    def on_map(id, events = [])
      $game_map.map_id = id
      $game_map.events.clear
      events.each { |ev| $game_map.events[ev.id] = ev }
      PokeAccess::Caches.reset_all
      PokeAccess::World::Mechanics.forget
      World.next_frame
      SpeakCapture.clear
    end

    def event(id, sheet, opts = {})
      TestGameEvent.new({ :id => id, :name => sheet, :pages => [TestPage.new(:sprite => sheet)] }.merge(opts))
    end

    def frame
      World.next_frame
      PokeAccess::Frame.run_pollers
      PokeAccess::Puzzles.tick
    end

    def words(lines)
      lines.map { |l| l[0] }
    end

    def with_assist
      PokeAccess::Config.set(:puzzle_assist, true)
      yield
    ensure
      PokeAccess::Config.set(:puzzle_assist, false)
    end

    # The mansion's room with its two Gastly hidden and the event that shows them so many frames from the next.
    def photo_room(left = 0)
      shower = event(7, "")
      shower.instance_variable_set(:@interpreter, Showing.new(left).tap { |i| i.instance_variable_set(:@wait_count, left) })
      ghosts = [event(5, "092"), event(4, "092")]
      ghosts.each { |g| g.opacity = 0 }
      on_map(206, ghosts.dup.push(shower))
      $game_switches[252] = true
      [ghosts, shower.instance_variable_get(:@interpreter)]
    end

    def gastly_play
      probe(:rule) do
        photo_room
        [words(said { frame }), words(said { frame })]
      end
      probe(:ticks) do
        ghosts, = photo_room
        frame
        cues do
          2.times { frame }
          ghosts[0].opacity = 40
          3.times { frame }
          ghosts[0].opacity = 0
          frame
          ghosts[1].opacity = 40
          frame
        end
      end
      probe(:lead) do
        with_assist do
          _ghosts, shower = photo_room(60)
          frame
          cues { 60.downto(1) { |n| shower.instance_variable_set(:@wait_count, n); frame } }.map { |c| c[2] }
        end
      end
      probe(:no_lead) do
        _ghosts, shower = photo_room(60)
        frame
        cues { 60.downto(1) { |n| shower.instance_variable_set(:@wait_count, n); frame } }
      end
      probe(:count) do
        photo_room
        $game_variables[95] = 4
        $game_variables[96] = 3
        with_assist { PokeAccess::Puzzles.info_line }
      end
      $game_switches[252] = false
    end

    # What coming onto the volcano says, twice.
    def arrivals
      on_map(270)
      first = words(said { frame })
      on_map(270)
      [first, words(said { frame })]
    end

    # The volcano with a jet of lava two tiles from the player, and a rock.
    def volcano(map = 270)
      $game_variables[128] = 0
      $game_player.x = 5
      $game_player.y = 5
      on_map(map, [event(2, "LAVITA", :x => 7, :y => 5), event(3, "rock", :x => 6, :y => 6)])
      frame
    end

    # The way along a passage of the volcano with a jet leaping across it, its page only taking the flames through their
    # frames, as every one of the game's does.
    def lava_way
      volcano
      flames = TestMoveRoute.new([[15, [2]], [41, ["LAVITA", 0, 4, 1]], [0, []]].map { |c, a| TestMoveCmd.new(c, a) })
      flames.define_singleton_method(:repeat) { true }
      flames.define_singleton_method(:skippable) { false }
      page = TestPage.new(:sprite => "LAVITA", :move_type => 3, :move_route => flames)
      $game_map.load_grid(["###########"].concat(["###########"] * 4).push("#.........#").push("###########"))
      on_map(270, [event(2, "LAVITA", :x => 7, :y => 5, :pages => [page])])
      $game_map.events[2].blocking = true
      World.next_frame
      PokeAccess::Pathfinder.invalidate_cache(true)
      r = PokeAccess::Routes::Planner.walk(9, 5, true)
      [r.status, r.route && r.route.to_a]
    ensure
      $game_map.clear_grid
    end

    def lava_play
      probe(:lava_rule) { arrivals }
      probe(:walkers) do
        out = [270, 5].map { |id| volcano(id); PokeAccess::World::Events.walkers.map { |e| e.id } }
        volcano
        $game_map.events[2].through = true
        World.next_frame
        out.push(PokeAccess::World::Events.walkers.map { |e| e.id })
      end
      probe(:lava_names) do
        volcano
        high = PokeAccess::Locator.target_name($game_map.events[2])
        $game_variables[128] = 2
        World.next_frame
        [high, PokeAccess::Locator.target_name($game_map.events[2])]
      end
      probe(:lava_told) do
        volcano
        [2, 2, 0].map { |level| $game_variables[128] = level; said { frame } }
      end
      probe(:lava_far) do
        volcano
        $game_player.x = 20
        $game_variables[128] = 2
        words(said { frame })
      end
      $game_player.x = 5
      probe(:lava_way) { lava_way }
    end

    def fight(on)
      lights = [[3, 240], [8, 240], [10, 20], [11, 20], [13, 170], [15, 170]].map do |id, hue|
        ev = event(id, "BolaLUZ", :x => id, :y => 3, :name => "bola roja")
        ev.character_hue = hue
        ev
      end
      [474, 476, 480, 482, 484].each { |s| $game_switches[s] = on.include?(s) }
      $game_self_switches = {}
      on_map(269, lights)
    end

    def fight_play
      probe(:lights) do
        fight([])
        [3, 10, 13].map { |id| PokeAccess::Locator.target_name($game_map.events[id]) }
      end
      probe(:rounds) do
        [476, 482, 480].map { |s| fight([s]); PokeAccess::Puzzles.info_line.to_s }
      end
      probe(:bolts) do
        fight([476])
        frame
        $game_switches[474] = true
        told = words(said { frame })
        info = PokeAccess::Puzzles.info_line.to_s
        $game_switches[474] = false
        frame
        $game_switches[474] = true
        $game_self_switches[[269, 3, "A"]] = true
        again = words(said { frame })
        [told, info, again, PokeAccess::Puzzles.info_line.to_s]
      end
      probe(:struck) do
        was = $Trainer
        $Trainer = Struct.new(:party).new([Member.new("Pikachu", 0), Member.new("Eevee", 4)])
        fight([474])
        $struck = $Trainer.party[0]
        both = words(said do
          3.times { paralizarpoke; frame }
          $struck = $Trainer.party[1]
          $struck.status = 0
          2.times { paralizarpoke; frame }
          2.times { frame }
        end)
        again = words(said { paralizarpoke; 3.times { frame } })
        on_map(306)
        $struck.status = 0
        out = [both, again, words(said { paralizarpoke })]
        $Trainer = was
        out
      end
    end

    def paper_play
      probe(:paper) { [said { examinarobj(PBItems::PAPEL1) }, said { examinarobj(1) }] }
    end

    gastly_play
    lava_play
    fight_play
    paper_play
  RUBY

  profile "realidea", WORLD, PLAY

  test "the photo game says its rule once, as it starts" do
    first, later = played(:rule)
    assert_equal 1, first.length
    assert_match(/Fotos a los Gastly/, first[0])
    assert_equal [], later
  end

  test "each Gastly that shows sounds one tick, and nothing sounds between them" do
    ticks = played(:ticks)
    assert_equal 2, ticks.length
    assert_equal 1, ticks.uniq.length
  end

  test "three rising ticks lead up to a Gastly with the assist alone" do
    pitches = played(:lead)
    assert_equal 3, pitches.length
    assert_equal pitches.uniq.sort, pitches
    assert_equal [], played(:no_lead)
  end

  test "with the assist the info key tells the photos taken and the good ones" do
    assert_includes played(:count).to_s, t(:rea_gastly_count, :n => 4, :hits => 3)
  end

  test "a high jet stands aside by itself for the routes, on the volcano's maps alone and only while it blocks" do
    assert_equal [[2], [], []], played(:walkers)
  end

  test "the volcano's rule is said the first time alone" do
    assert_equal [[t(:rea_lava_rule)], []], played(:lava_rule)
  end

  test "a passage a jet of lava leaps across keeps its route, as the jet lies low by itself" do
    assert_equal [:found, [6, 6, 6, 6]], played(:lava_way)
  end

  test "a jet of lava is named by how it stands" do
    assert_equal [t(:rea_lava_high), t(:rea_lava_low)], played(:lava_names)
  end

  test "a jet near the player is told as it falls, cutting in, and as it rises, queued, and a far one is not" do
    assert_equal [[[t(:rea_lava_falls), true]], [], [[t(:rea_lava_rises), false]]], played(:lava_told)
    assert_equal [], played(:lava_far)
  end

  test "the lights of the last fight go by the colour their page draws" do
    assert_equal [t(:rea_light_yellow), t(:rea_light_blue), t(:rea_light_red)], played(:lights)
  end

  test "each round tells the colour of the flashes" do
    titles = [:rea_flash_blue, :rea_flash_yellow, :rea_flash_red].map { |k| t(k) }
    played(:rounds).zip(titles).each { |line, title| assert_includes line, title }
  end

  test "the bolts are told as they first start, not after each light, and by the info key while they fall" do
    told, info, again, later = played(:bolts)
    assert_equal [t(:rea_faemie_bolts)], told
    assert_equal [], again
    [info, later].each { |line| assert_includes line, t(:rea_faemie_bolts) }
    refute_includes played(:rounds)[0], t(:rea_faemie_bolts)
  end

  test "a bolt is told once it is over, with everyone it paralysed, and not as a missed letter" do
    assert_equal [[t(:rea_bolt_hit, :names => "Pikachu, Eevee", :n => 2)], [t(:rea_bolt_miss)],
                  [t(:rea_ray_hit, :name => "Eevee")]],
                 played(:struck)
  end

  test "the paper's rows are said as they are engraved, queued, and nothing for another object" do
    dot, dash = t(:rea_dot), t(:rea_dash)
    rows = ["#{dash} #{dash}", "#{dot} #{dash}", "#{dash} #{dot}", "#{dot} #{dash}"]
    assert_equal [[[t(:rea_paper_rows, :list => rows.join("; ")), false]], []], played(:paper)
  end
end
