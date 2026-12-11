# A switch or variable named "s:<script>" is read by running the script in its place: switches wherever Game_Event
# answers them (switchIsOn?), variables from Essentials 22 and La Base de Sky on (variableIsLessThan?, and the
# Conditional Branch alike). The mod reads them as the engine does: a page's condition on the event whose page asks, a
# Conditional Branch in that event's interpreter, compared as the script answers, and everything else (Control
# Variables, a transfer, a script reading $game_switches or $game_variables) by the value stored. A script that fails is
# read as stored, and each script runs once a frame.

class ScriptedFlagsTest < PokeAccessTest
  Flags = PokeAccess::World::Flags
  EventPages = PokeAccess::EventPages
  Answers = PokeAccess::Puzzles::Answers
  Epoch = PokeAccess::World::Epoch

  # $data_system as the flags' names read it.
  System = Struct.new(:switches, :variables)

  # A map event as Pokémon Z's Game_Event answers its scripts: temp switches (tsOn?) and a berry's own test (ripe?),
  # counting the scripts run on it.
  class ZEvent
    attr_accessor :id, :ripe, :runs
    def initialize(id); @id = id; @tempSwitches = {}; @ripe = true; @runs = 0; end
    def tsOn?(c); @runs += 1; @tempSwitches && @tempSwitches[c] == true; end
    def setTempSwitchOn(c); @tempSwitches[c] = true; end
    def ripe?; ripe; end
    def boom; @runs += 1; raise "boom"; end
  end

  # Pokémon Z's Interpreter as far as a branch's script reads it (InterpreterFieldMixin): the temp switches of the
  # event it runs, through get_character(0); and a Safari check that answers nil, as the game's does out of the Safari
  # Zone.
  class ZInterpreter
    def get_character(parameter); parameter == 0 ? $game_map.events[@event_id] : nil; end
    def tsOn?(c); get_character(0).tsOn?(c); end
    def pbInSafari?; nil; end
  end

  # Pokémon Z's own scripted switches (Data/System.rxdata), and a variable named like a v22 one.
  DAY = 14
  TEMP_A = 21
  COOLED = 23
  SAFARI = 25
  BOOM = 27
  RIPE = 7
  VAR = 5
  Z_NAMES = { DAY => "s:PBDayNight.isDay?", TEMP_A => "s:tsOn?(\"A\")", COOLED => "s:cooledDown?(86400)",
              SAFARI => "s:pbInSafari?", RIPE => "s:ripe?", BOOM => "s:boom" }

  test "a scripted variable reads its script's answer on a page and in a branch, and as stored anywhere else" do
    with_engine(:v22) do
      $game_variables[VAR] = 1
      ev = berry
      assert_equal [5, 1], [Flags.variable(VAR, ev), Flags.variable(VAR)]
      assert_equal [true, false], [EventPages.variable_condition([1, VAR, 0, 5, 0], {}, ev),
                                   EventPages.variable_condition([1, VAR, 0, 5, 0], {}, nil)]
      assert_equal [1, [1, 1, 1]], [EventPages.variable(VAR, {}), EventPages.transfer_dest([1, VAR, VAR, VAR])]
    end
  end

  test "a scripted variable reads as stored where the engine has no such variables" do
    with_engine(:v21) do
      $game_variables[VAR] = 1
      ev = berry
      assert_equal 1, Flags.variable(VAR, ev)
      assert_equal false, EventPages.variable_condition([1, VAR, 0, 5, 0], {}, ev)
    end
  end

  test "a page's scripted switch runs on the event whose page asks" do
    with_engine(:v21) do
      cond = TestCondition.new(:switch1_valid => true, :switch1_id => RIPE)
      ev = berry
      assert_equal true, EventPages.shown_with?(cond, ev, "A")
      ev.ripe = false
      Epoch.dirty!
      assert_equal false, EventPages.shown_with?(cond, ev, "A")
    end
  end

  test "a page's scripted variable runs on its event too" do
    with_engine(:v22) do
      cond = TestCondition.new(:variable_valid => true, :variable_id => VAR, :variable_value => 6)
      assert_equal false, EventPages.shown_with?(cond, berry, "A")
    end
  end

  test "Z's temp switch on a page and in a branch reads the event's own, and the walk goes on past the branch" do
    with_engine(:v21) do
      ev = berry
      cond = TestCondition.new(:switch1_valid => true, :switch1_id => TEMP_A)
      off = [EventPages.shown_with?(cond, ev, "B"), walked(TEMP_A, 0, ev)]
      ev.setTempSwitchOn("A")
      Epoch.dirty!
      on = [EventPages.shown_with?(cond, ev, "B"), walked(TEMP_A, 0, ev)]
      assert_equal [[false, [false, false]], [true, [true, false]]], [off, on], "[shown, [changes, unknown]]"
    end
  end

  test "a branch whose script fails reads the switch as stored, and the walk goes on" do
    with_engine(:v21) do
      ev = berry
      before = walked(COOLED, 0, ev)
      $game_switches[COOLED] = true
      Epoch.dirty!
      assert_equal [[false, false], [true, false]], [before, walked(COOLED, 0, ev)], "[changes, unknown]"
    end
  end

  test "where the game's branch reads switches as stored, a branch on a scripted one reads it as stored" do
    with_engine(:v21) do
      ev = berry
      ev.setTempSwitchOn("A")
      begin
        Flags.raw_branches!
        PokeAccess::World.reset!
        assert_equal [false, false], walked(TEMP_A, 0, ev), "the script says ON, the stored switch is OFF"
      ensure
        Flags.instance_variable_set(:@raw_branches, nil)
      end
    end
  end

  test "a branch compares the script's answer as it comes, as the engine does" do
    with_engine(:v21) do
      ev = berry
      assert_equal [false, false], [walked(SAFARI, 0, ev)[0], walked(SAFARI, 1, ev)[0]], "nil is neither ON nor OFF"
    end
  end

  test "a script reading $game_switches gets the stored value, not the switch's script" do
    with_engine(:v21) do
      ev = berry
      ev.setTempSwitchOn("A")
      st = { :face => 2, :x => 0, :y => 0, :at => nil, :act => false, :vars => {} }
      assert_equal [false, true], [EventPages.condition([12, "$game_switches[#{TEMP_A}]"], st, ev),
                                   EventPages.condition([0, TEMP_A, 0], st, ev)]
    end
  end

  test "a scripted switch whose script fails is read as stored from then on, its script not run again" do
    with_engine(:v21) do
      ev = berry
      $game_switches[BOOM] = true
      Flags.switch(BOOM, ev)
      Epoch.dirty!
      again = Flags.switch(BOOM, ev)
      assert_equal [1, true], [ev.runs, again]
    end
  end

  test "a scripted switch's script runs once a frame, however often it is read" do
    with_engine(:v21) do
      ev = berry
      3.times { Flags.switch(TEMP_A, ev) }
      once = ev.runs
      Epoch.dirty!
      Flags.switch(TEMP_A, ev)
      assert_equal [1, 2], [once, ev.runs]
    end
  end

  test "a menu's answer is never read off a branch on a scripted variable" do
    branch = TestCmd.new(111, [1, VAR, 0, 1, 0])
    with_engine(:v22) { assert_equal false, Answers.comparison_of?(branch, VAR) }
    with_engine(:v21) { assert_equal true, Answers.comparison_of?(branch, VAR) }
  end

  private

  # Event 3 on the map, a ZEvent.
  def berry
    $game_map.events[3] = ZEvent.new(3)
  end

  # [changes, unknown] of a walk of event ev through a branch on switch id being ON (state 0) or OFF (1) that turns a
  # switch on inside it.
  def walked(id, state, ev)
    list = [TestCmd.new(111, [0, id, state], 0), TestCmd.new(121, [9, 9, 0], 1), TestCmd.new(0, [], 1),
            TestCmd.new(412, [], 0), TestCmd.new(0, [], 0)]
    o = EventPages.walk(list, 2, ev)
    [o.changes, o.unknown]
  end

  # An engine whose Game_Event reads scripted switches (:v21) or scripted variables as well (:v22), with Z's switch
  # names (Z_NAMES) and variable VAR named "s:2 + 3", and Z's Interpreter.
  def with_engine(era)
    made = !defined?(::Game_Event)
    Object.const_set(:Game_Event, Class.new) if made
    prior_interpreter = Object.const_defined?(:Interpreter) ? Object.send(:remove_const, :Interpreter) : nil
    Object.const_set(:Interpreter, ZInterpreter)
    ::Game_Event.send(:define_method, :switchIsOn?) { |_id| false }
    ::Game_Event.send(:define_method, :variableIsLessThan?) { |_id, _v| false } if era == :v22
    was_system = $data_system
    was_events = $game_map.events.dup
    $data_system = System.new([], [])
    Z_NAMES.each { |id, name| $data_system.switches[id] = name }
    $data_system.variables[VAR] = "s:2 + 3"
    PokeAccess::World.reset!
    yield
  ensure
    ::Game_Event.send(:remove_method, :switchIsOn?)
    ::Game_Event.send(:remove_method, :variableIsLessThan?) if era == :v22
    Object.send(:remove_const, :Game_Event) if made
    Object.send(:remove_const, :Interpreter) if Object.const_defined?(:Interpreter)
    Object.const_set(:Interpreter, prior_interpreter) if prior_interpreter
    $data_system = was_system
    $game_map.events.replace(was_events)
    $game_variables.delete(VAR)
    $game_switches.delete(COOLED)
    PokeAccess::World.reset!
  end
end
