# The move reminder of Sky's base (core/menus/v21/move_reminder_open_v21.rb and UIV21's rows): its first move read as
# the screen fades in, its egg-move tutor's own main included, the focused one again as the list takes the keys back from
# a declined question, and a machine row's tag said as the relearner paints it, through the game's translation
# (plugins/sky_base.rb).

# The screens down to what their opening reads: the base screen fades in with start_screen, the reminder keeps its
# Pokemon and moves and runs start_screen first in its main, as the game's do; its visuals hold the list's cursor.
module UI
  class BaseScreen
    def start_screen; @faded = true; end unless method_defined?(:start_screen)
  end

  class MoveReminderVisuals < BaseVisuals
    attr_reader :moves

    def initialize(moves)
      super()
      @moves = moves
      @index = 0
    end

    def set_index(value)
      old_index = @index
      @index = value
      refresh_on_index_changed(old_index)
    end

    def refresh_on_index_changed(_old_index); end
    def navigate; end
  end

  class MoveReminder < BaseScreen
    def initialize(pokemon, moves); @pokemon = pokemon; @moves = moves; end
    def main; start_screen; :done; end
  end
end
reminder_open_path = File.join(Harness::ROOT, "core", "menus", "v21", "move_reminder_open_v21.rb")
eval(Harness.source(reminder_open_path), TOPLEVEL_BINDING, reminder_open_path)
ui_v21_path = File.join(Harness::ROOT, "core", "menus", "v21", "ui_v21.rb")
ui_v21_src = Harness.source(ui_v21_path)
reminder_hooks = ui_v21_src.match(/^PokeAccess::Hooks\.after_hook\("UI::MoveReminderVisuals".*?^end\r?\n.*?^end\r?\n/m)
eval(reminder_hooks[0], TOPLEVEL_BINDING, ui_v21_path, ui_v21_src[0, reminder_hooks.begin(0)].count("\n") + 1)

class SkyMoveReminderGdTest < PokeAccessTest
  # Sky's egg-move tutor as far as its opening goes: a reminder with a main of its own, which fades in first too.
  class Tutor < UI::MoveReminder
    def main; start_screen; :taught; end
  end

  MOVES = [[:TACKLE, "Nv. 1"], [:EMBER, "Nv. 5"]]

  test "a reminder reads its first move as it fades in, interrupting" do
    assert_equal :done, UI::MoveReminder.new(nil, MOVES).main, "main's own result"
    assert_equal [[row(MOVES[0], 1), true]], SpeakCapture.log
  end

  test "a reminder says the Pokemon it paints, its species and types, then its first move, queued, and only as it opens" do
    pokemon = Poke.build
    def pokemon.types; [:GRASS, :POISON]; end
    UI::MoveReminder.new(pokemon, MOVES).main
    vis = UI::MoveReminderVisuals.new(MOVES)
    vis.navigate
    vis.set_index(1)
    head = "Species1, #{PokeAccess::I18n.t(:pc_types, :t => "TypeGRASS TypePOISON")}"
    assert_equal [[head, true], [row(MOVES[0], 1), false], [row(MOVES[1], 2), true]], SpeakCapture.log
  end

  test "a reminder with a main of its own, the egg-move tutor, reads its first move as it fades in" do
    assert_equal :taught, Tutor.new(nil, [[:TACKLE, nil], [:EMBER, nil]]).main, "main's own result"
    assert_equal [row([:TACKLE, nil], 1)], SpeakCapture.lines
  end

  test "every opening reads its first move again" do
    reminder = UI::MoveReminder.new(nil, MOVES)
    2.times { reminder.main }
    assert_equal [row(MOVES[0], 1)] * 2, SpeakCapture.lines
  end

  test "the list taking the keys after the opening adds nothing, and after a declined question says its move, queued" do
    UI::MoveReminder.new(nil, MOVES).main
    vis = UI::MoveReminderVisuals.new(MOVES)
    vis.navigate
    vis.set_index(1)
    assert_equal [[row(MOVES[0], 1), true], [row(MOVES[1], 2), true]], SpeakCapture.log
    PokeAccess.speak("Teach MoveEMBER?", false)
    SpeakCapture.clear
    2.times { vis.navigate }
    assert_equal [[row(MOVES[1], 2), false]], SpeakCapture.log
  end

  test "a reminder with no moves opens in silence" do
    [[], nil].each do |moves|
      SpeakCapture.clear
      UI::MoveReminder.new(nil, moves).main
      assert_nothing_spoken "for moves #{moves.inspect}"
    end
  end

  test "a machine row says the word the relearner paints for its tag before the move" do
    bare = row([:TACKLE, ""])
    assert_equal "MT. #{bare}", row([:TACKLE, :TM]), "a TM row"
    assert_equal "MO. #{bare}", row([:TACKLE, :HM]), "an HM row"
  end

  test "a machine row says the words an English build's translation gives" do
    bare = row([:TACKLE, ""])
    with_intl("MT" => "TM", "MO" => "HM") do
      assert_equal "TM. #{bare}", row([:TACKLE, :TM]), "a TM row"
      assert_equal "HM. #{bare}", row([:TACKLE, :HM]), "an HM row"
    end
  end

  test "a level row keeps its label as written" do
    bare = row([:TACKLE, ""])
    assert_equal "Nv. 5. #{bare}", row([:TACKLE, "Nv. 5"])
  end

  private

  # The reminder's spoken row for a [move, label] entry, at its place of the two in MOVES where one is given.
  def row(entry, place = nil)
    PokeAccess::UIV21.move_from_entry(entry, nil, place && [place - 1, MOVES.length])
  end
end
