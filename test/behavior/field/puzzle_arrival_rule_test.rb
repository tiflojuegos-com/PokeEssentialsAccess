# A puzzle room's rule (arrival_hint, such as the trap tiles of Opalo's psychic gym) is a description: said on entering
# only in full, and on the info key at every level until the puzzle is solved, so brief and medium still reach it.

class PuzzleArrivalRuleTest < PokeAccessTest
  ROOM = 36
  LIGHT_SWITCH = 313

  test "says the room's rule on entering in full, queued" do
    entering_room(:full) do
      assert_equal [[PokeAccess::I18n.t(:op_traps_hint), false]], SpeakCapture.log
    end
  end

  test "keeps the rule quiet on entering in brief and medium" do
    [:brief, :medium].each do |level|
      entering_room(level) { assert_equal [], SpeakCapture.log, "at #{level}" }
    end
  end

  test "the info key says the rule after the puzzle's line, and with no end to wait for the usual line after both, at every level" do
    t = PokeAccess::I18n
    expected = "#{t.t(:op_lights)}: #{t.t(:op_lights_off)}. #{t.t(:op_traps_hint)} #{PokeAccess::Info.trainer_info}"
    vb_levels do
      entering_room(PokeAccess::Config.verbosity) do
        PokeAccess::Locator.refresh_info
        SpeakCapture.clear
        PokeAccess::Keys.info_key
        assert_equal [expected], SpeakCapture.lines, "at #{PokeAccess::Config.verbosity}"
      end
    end
  end

  test "the info key says a rule until its puzzle is solved, whatever keeps the puzzle's own line off" do
    { "nothing else declared" => lambda { |_b| nil },
      "a line the assist alone gives" => lambda { |b| b.active { PokeAccess::Puzzles.assist? } },
      "a phase with nothing to say without the assist" => lambda { |b| b.phase(lambda { true }, :hint => "Left") },
      "phases the assist alone opens" => lambda { |b| b.phase(lambda { PokeAccess::Puzzles.assist? }, :hint => "Left") } }.each do |why, rest|
      in_room(lambda { |b| b.solved { $game_switches[LIGHT_SWITCH] }; rest.call(b) }) do
        usual = PokeAccess::Info.trainer_info
        assert_equal "Traps ahead. #{usual}", PokeAccess::Info.map_text, why
        $game_switches[LIGHT_SWITCH] = true
        assert_equal usual, PokeAccess::Info.map_text, "#{why}, solved"
      end
    end
  end

  test "a puzzle's line that ends keeps the usual one off, its rule last" do
    lights = lambda do |b|
      b.watch :switch => LIGHT_SWITCH, :label => "Lights", :on => "on", :off => "off"
      b.solved { $game_switches[LIGHT_SWITCH] }
    end
    in_room(lights) { assert_equal "Lights: off. Traps ahead", PokeAccess::Info.map_text }
  end

  test "the rest of a map's info key goes on after a rule alone, its other owners before the trainer" do
    PokeAccess::Info.map_owner(:rule_test) { "Three steps left" }
    in_room(lambda { |b| b.solved { false } }) { assert_equal "Traps ahead. Three steps left", PokeAccess::Info.map_text }
  ensure
    PokeAccess::Info.instance_variable_get(:@map_owners).reject! { |name, _fn| name == :rule_test }
  end

  test "a rule two parts of the map share is said once, after the lines of both" do
    lights = lambda { |b| b.watch :switch => LIGHT_SWITCH, :label => "Lights", :on => "on", :off => "off" }
    in_room(lambda { |b| b.solved { false } }, lights) do
      assert_equal "Lights: off. Traps ahead. #{PokeAccess::Info.trainer_info}", PokeAccess::Info.map_text
    end
  end

  test "a rule said once is said again on another game loaded" do
    was = $game_system
    in_room(lambda { |b| b.arrival_hint "Traps ahead", :once => true }) do
      arrive = lambda do
        SpeakCapture.clear
        PokeAccess::World::Mechanics.forget
        PokeAccess::Puzzles.tick
        SpeakCapture.lines
      end
      assert_equal [["Traps ahead"], []], [arrive.call, arrive.call]
      $game_system = was.dup
      assert_equal [["Traps ahead"], []], [arrive.call, arrive.call]
    end
  ensure
    $game_system = was
  end

  private

  # Runs the block on a room whose parts each declare the same rule and what their lambda adds, everything put back after.
  def in_room(*parts)
    was_map = $game_map.map_id
    defs = PokeAccess::World::Mechanics.instance_variable_get(:@defs).dup
    parts.each_with_index do |rest, i|
      PokeAccess::World::Mechanics.define(:state, ROOM + 1, :part => i) do
        arrival_hint "Traps ahead"
        rest.call(self)
      end
    end
    $game_switches[LIGHT_SWITCH] = false
    $game_map.map_id = ROOM + 1
    PokeAccess::Caches.reset_all
    yield
  ensure
    $game_switches[LIGHT_SWITCH] = false
    PokeAccess::World::Mechanics.instance_variable_set(:@defs, defs)
    $game_map.map_id = was_map
    PokeAccess::World::Mechanics.forget
    PokeAccess::Caches.reset_all
  end

  def entering_room(level)
    was_map = $game_map.map_id
    PokeAccess::Config.verbosity = level
    PokeAccess::World::Mechanics.define(:state, ROOM) do
      watch :switch => 313, :label => :op_lights, :on => :op_lights_on, :off => :op_lights_off
      arrival_hint :op_traps_hint
    end
    $game_switches[LIGHT_SWITCH] = false
    $game_map.map_id = ROOM
    PokeAccess::Caches.reset_all
    SpeakCapture.clear
    PokeAccess::Puzzles.tick
    yield
  ensure
    PokeAccess::Config.verbosity = :full
    $game_map.map_id = was_map
    PokeAccess::Caches.reset_all
  end
end
