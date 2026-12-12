# Rejuvenation 14's scenes told only by pictures, map events and keys, with its whole profile loaded: the chapter cards
# (chapter 16's six titles on one sheet), the tutorials painted in pictures, the bars painted as pictures and as map
# events, the Oblitus Gym's banners, the keys its timed sequences wait for and the SEC bots knocked away. In a process
# of its own, since its Interpreter stand-in would reach every other test here.
class RejuvenationSequencesTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The engine's data cache, by which rv_common knows its engine.
    class RvCache
      def pkmn; {}; end
      def moves; {}; end
      def abil; {}; end
    end
    $cache = RvCache.new

    # The interpreter as far as the cues hook it: a Conditional Branch and an Erase Event, run on an event.
    class Interpreter
      def initialize(event_id, parameters = []); @event_id = event_id; @parameters = parameters; end
      def command_111; true; end
      def command_116; true; end
    end

    # The quest log as the game keeps it: the active quests, in the order they were started.
    RjQuest = Struct.new(:id)
    RjQuests = Struct.new(:active_quests)
  RUBY

  PLAY = <<-'RUBY'
    # The frame count the pictures' readers time a showing again by.
    module Graphics
      @frames = 0
      def self.frame_count; @frames; end
      def self.frame_count=(n); @frames = n; end
    end

    def quests(*ids)
      $PokemonGlobal.instance_variable_set(:@rj_quests, RjQuests.new(ids.map { |i| RjQuest.new(i) }))
      def $PokemonGlobal.quests; @rj_quests; end
    end

    def show(name, x = 0, y = 0); Game_Picture.new(1).show(name, 0, x, y); end

    def lines(log); log.map { |l| l[0] }; end

    def branch(map, event, params)
      $game_map.map_id = map
      Interpreter.new(event, params).command_111
    end

    def bar_event(id, var)
      pages = [TestPage.new] + [1, 51, 101, 151, 201, 251, 301].map do |v|
        TestPage.new(:condition => { :variable_valid => true, :variable_id => var, :variable_value => v })
      end
      ev = TestGameEvent.new(:id => id, :pages => pages)
      $game_map.events[id] = ev
      ev
    end

    def fill(ev, step); ev.instance_variable_set(:@active, ev.instance_variable_get(:@event).pages[step]); end

    probe(:chapter_card) do
      quests(:Chapter14, :Chapter15)
      lines(said { %w[Chapter15_0 Chapter15_1 Chapter15_2 Chapter15_3].each { |n| show(n) } })
    end
    probe(:flashback) do
      quests(:Chapter15)
      lines(said { %w[Chapter01_0 Chapter06_0 Chapter12_0].each { |n| show(n) } })
    end
    probe(:all_cards) do
      PokeAccess::RejuvChapters::TITLES.keys.map do |id|
        quests(:Chapter16Part1, id)
        n = id.to_s[/\AChapter(\d+)/, 1].to_i
        [PokeAccess::RejuvChapters::TITLES[id], lines(said { show(format("Chapter%02d_0", n)) })]
      end
    end
    probe(:chapter16) do
      quests(:Chapter16RenePart1, :Chapter16RenePart2)
      lines(said { [[0, 0], [-512, 0], [0, -768]].each { |x, y| show("Chapter16_0", x, y) } })
    end

    probe(:zygarde) do
      lines(said { [[0, -384], [0, -384], [-512, -384], [-512, 0]].each { |x, y| show("tutorial_zygarde", x, y) } })
    end
    probe(:zygarde_back) do
      PokeAccess::Caches.reset_all
      lines(said { 2.times { show("tutorial_zygarde", 0, 0); Graphics.frame_count += 30 } })
    end
    probe(:fields_keys) do
      PokeAccess::Config.rebinds = { :l => 0x4B }
      out = lines(said { show("tutorial_fields", -512, 0) })
      PokeAccess::Config.rebinds = {}
      out
    end
    probe(:ruthless) { lines(said { show("tutorial_ruthless3") }) }

    probe(:picture_bars) do
      PokeAccess::Caches.reset_all
      lines(said { show("v14ZedHealth", -1024, 0); show("V13Healthbar_1"); show("V13Healthbar_2"); show("V13Healthbar_3") })
    end
    probe(:motivation) do
      lines(said { %w[MotivationBar1 MotivationBar2 MotivationBar3 MotivationBar4 MotivationBar5 MotivationBar4
                      MotivationBar5 MotivationBar1 MotivationBar5].each { |n| show(n); Graphics.frame_count += 30 } })
    end
    probe(:up_arrow) { said { show("helpUpArrowkey") } }

    probe(:oblitus) do
      $game_variables[610] = 80
      $game_variables[860] = 4
      $game_variables[518] = 1
      said { %w[player_phase_S enemy_phase_S wave_clear_S].each { |n| show(n) } }
    end

    probe(:hold) do
      PokeAccess::Caches.reset_all
      said { 2.times { branch(636, 9, [11, 14]) } }
    end
    probe(:hold_rebound) do
      PokeAccess::Caches.reset_all
      PokeAccess::Config.rebinds = { :x => 0x4A }
      out = lines(said { branch(668, 24, [11, 14]) })
      PokeAccess::Config.rebinds = {}
      out
    end
    probe(:not_a_button) do
      PokeAccess::Caches.reset_all
      lines(said { branch(636, 9, [1, 14]); branch(636, 10, [11, 14]); branch(1, 9, [11, 14]) })
    end
    probe(:laser) do
      PokeAccess::Caches.reset_all
      $game_variables[840] = 3
      out = lines(said { branch(653, 119, [11, 13]) })
      $game_variables[840] = 2
      [out, lines(said { branch(653, 119, [11, 13]) })]
    end
    probe(:real_time) do
      PokeAccess::Caches.reset_all
      [[569, 5], [136, 117], [645, 133]].map { |m, e| lines(said { branch(m, e, [11, 8]) }) }
    end
    probe(:switcharoo) { PokeAccess::Caches.reset_all; lines(said { branch(667, 47, [11, 4]) }) }
    probe(:parry) { PokeAccess::Caches.reset_all; lines(said { branch(193, 11, [11, 14]) }) }

    probe(:secbot) do
      $game_map.map_id = 164
      $game_map.events[65] = TestGameEvent.new(:id => 65, :name => "SEC BOT")
      $game_map.events[66] = TestGameEvent.new(:id => 66, :name => "EV066")
      said { Interpreter.new(65).command_116; Interpreter.new(66).command_116 }
    end

    probe(:event_bars) do
      $game_map.map_id = 569
      $game_map.events.clear
      PokeAccess::Caches.reset_all
      hp = bar_event(6, 610)
      gauge = bar_event(8, 820)
      first = said { PokeAccess::Frame.pulse }
      fill(hp, 3)
      fill(gauge, 2)
      moved = said { PokeAccess::Frame.pulse }
      still = said { PokeAccess::Frame.pulse }
      [first, moved, still]
    end

    probe(:odd_page_bar) do
      $game_map.map_id = 645
      $game_map.events.clear
      PokeAccess::Caches.reset_all
      hp = bar_event(130, 610)
      after = TestPage.new(:condition => { :variable_valid => true, :variable_id => 810, :variable_value => 123 })
      hp.instance_variable_get(:@event).pages.push(after)
      said { PokeAccess::Frame.pulse }
      fill(hp, 3)
      steps = said { PokeAccess::Frame.pulse }
      fill(hp, 8)
      [steps, said { PokeAccess::Frame.pulse }]
    end

    probe(:foe_gauge) do
      $game_map.map_id = 569
      $game_map.events.clear
      PokeAccess::Caches.reset_all
      gauge = bar_event(10, 821)
      said { PokeAccess::Frame.pulse }
      fill(gauge, 3)
      partway = said { PokeAccess::Frame.pulse }
      fill(gauge, 7)
      [partway, said { PokeAccess::Frame.pulse }]
    end
  RUBY

  profile "rejuvenation", WORLD, PLAY

  test "a chapter card says its title once, as its first picture shows" do
    assert_equal ["Chapter 15. Vague Clarity"], played(:chapter_card)
  end

  test "a chapter's pictures shown in a flashback, their quest done, say nothing" do
    assert_equal [], played(:flashback)
  end

  test "every chapter card says the title it paints, the newest active quest of its chapter deciding chapter 16's" do
    out = played(:all_cards)
    assert_equal 21, out.length
    out.each { |title, said| assert_equal [title], said }
    assert_equal "Chapter 1. Crossroads of Destiny", out[0][0]
    assert_equal "Chapter 16, Part 2. End of Act 2. All in Vain", out[16][0]
    assert_equal "Chapter 16, Part 3. End of Act 2. Final Banquet", out[20][0]
  end

  test "chapter 16's sheet says its title at its first cell only, not again as the event shifts it" do
    assert_equal ["Chapter 16, Part 2. End of Act 2. Core Corruption"], played(:chapter16)
  end

  test "Zygarde's tutorial says each page as the event shifts the sheet to it, once while it stays" do
    out = played(:zygarde)
    assert_equal 3, out.length
    assert_match(/\AZygarde has bent itself to your will\. Devour Maria\./, out[0])
    assert_match(/new Hellhound form\./, out[1])
    assert_match(/new Phoenix form\./, out[2])
  end

  test "a page shown again after a while is said again" do
    assert_equal 2, played(:zygarde_back).length
  end

  test "the Fields tutorial names the inspect keys as the player has them" do
    assert_match(/By clicking \[K\] or \[W\]/, played(:fields_keys)[0])
  end

  test "a Ruthless report is transcribed with its heading and signature" do
    assert_match(/\AReport 1\. Shields: When HP drops to 0, a shield is broken\..* Melia\z/, played(:ruthless)[0])
  end

  test "the bars painted as pictures say their fill, a hit's flash nothing" do
    pair = t(:rj_bar_pair, :a => "Spacea", :b => "Tiempa")
    assert_equal [t(:rj_bar_level, :bar => t(:pdx_unknown_short), :n => 2, :total => 4),
                  t(:rj_bar_percent, :bar => pair, :pct => 38),
                  t(:rj_bar_percent, :bar => pair, :pct => 0)], played(:picture_bars)
  end

  test "the motivation bar says its words once a filling, as it maxes out" do
    assert_equal ["Motivation maxed!!!", "Motivation maxed!!!"], played(:motivation)
  end

  test "the up arrow of a hold-up sequence says to hold it, cutting in" do
    assert_equal [[t(:rj_hold_up), true]], played(:up_arrow)
  end

  test "the Oblitus Gym's banners are said, the player's with the gate and the troops still to move" do
    assert_equal [["Player Phase. #{t(:rj_obl_status, :gate => 80, :left => 3)}", false], ["Enemy Phase", false],
                  ["Wave Cleared!", false]], played(:oblitus)
  end

  test "a listed event checking its key says it once a visit, cutting in" do
    assert_equal [[t(:rj_key_hold, :key => "A"), true]], played(:hold)
  end

  test "the key said is the one the player bound" do
    assert_equal [t(:rj_key_hold, :key => "J")], played(:hold_rebound)
  end

  test "another branch, another event or another map says nothing" do
    assert_equal [], played(:not_a_button)
  end

  test "the laser's key is said only while the laser runs" do
    assert_equal [[], [t(:rj_key_laser, :key => "C")]], played(:laser)
  end

  test "the real-time battles say their keys: Map569 its costs and list of moves, Map645 its pause, Map136 neither" do
    full = t(:rj_rta_keys, :arrows => t(:rj_rta_arrows_all), :key => "A")
    costs = t(:rj_rta_costs, :list => "#{t(:dir_up)} 2, #{t(:dir_down)} 3, #{t(:dir_left)} 5, #{t(:dir_right)} 4")
    moves = t(:rj_rta_moves_list, :key => "X")
    pause = t(:rj_rta_pause, :key => "X")
    assert_equal [["#{full} #{costs} #{moves}"], [full],
                  ["#{t(:rj_rta_keys, :arrows => t(:rj_rta_arrows_updown), :key => 'A')} #{pause}"]],
                 played(:real_time)
  end

  test "the switcharoo and the parry say their keys" do
    assert_equal [t(:rj_key_switcharoo)], played(:switcharoo)
    assert_equal [t(:rj_key_parry, :key => "A")], played(:parry)
  end

  test "a SEC bot erasing itself is said knocked away, another event nothing" do
    assert_equal [[t(:rj_secbot_down), true]], played(:secbot)
  end

  test "an event bar says its fill as it changes, health cutting in, a gauge partway nothing, nothing on first sight" do
    first, moved, still = played(:event_bars)
    assert_equal [], first
    assert_equal [[t(:rj_bar_level, :bar => t(:rj_bar_you_hp), :n => 3, :total => 7), true]], moved
    assert_equal [], still
  end

  test "a page of a bar's event waiting on another variable is no step of the bar, and showing leaves the bar unread" do
    steps, other = played(:odd_page_bar)
    assert_equal [[t(:rj_bar_level, :bar => t(:rj_bar_you_hp), :n => 3, :total => 7), true]], steps
    assert_equal [], other
  end

  test "a gauge is said only once full, queued" do
    assert_equal [[], [[t(:rj_bar_level, :bar => t(:rj_bar_foe_gauge), :n => 7, :total => 7), false]]],
                 played(:foe_gauge)
  end
end
