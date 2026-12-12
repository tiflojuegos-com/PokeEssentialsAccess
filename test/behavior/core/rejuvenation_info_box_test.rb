# Rejuvenation's info box (games/rejuvenation/info_box.rb), with its whole profile loaded in a process of its own: the
# lines pbInfoBox lists, the moves of a battle fought in real time among them, are said whole as it opens; a list
# window the editors open is not.
class RejuvenationInfoBoxTest < ProfileProcessTest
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

    # The list window the game builds, with the lines it lists, its cursor on the first.
    class ListWin
      attr_reader :cmds
      def initialize(cmds); @cmds = cmds; @commands = cmds; @index = 0; end
    end
    def pbListWindow(cmds, width = 256); ListWin.new(cmds); end

    # The info box of Map569's battle (clue 3): a blank line, then the moves and the keys that use them, a ruled row
    # among them; the pause (clue 8) alone. The window it opened is kept to look at.
    def pbInfoBox(number)
      lines = number == 3 ? ["", "Up - Sword Swipe. Dmg: 30 (Fairy Aura: 60)", "----", "A - Geomancy (Ult). Increases Gauge Gen"] : ["Paused."]
      $info_win = pbListWindow(lines, 512)
    end
  RUBY

  PLAY = <<-'RUBY'
    probe(:battle) { said { pbInfoBox(3) } }
    probe(:pause) { said { pbInfoBox(8) } }
    probe(:editor) { said { pbListWindow(["Anim 1", "Anim 2"], 320) } }
    probe(:first_row_read) do
      pbInfoBox(8)
      PokeAccess::Cursor.current($info_win, :cmd_focus).nil? ? false : true
    end
  RUBY

  profile("rejuvenation", WORLD, PLAY, "gen6")

  test "the info box's lines are said whole as it opens, its blank and ruled ones left out" do
    battle = "Up - Sword Swipe. Dmg: 30 (Fairy Aura: 60). A - Geomancy (Ult). Increases Gauge Gen"
    assert_equal [[battle, true]], played(:battle)
    assert_equal [["Paused.", true]], played(:pause)
  end

  test "the info box marks its first row as said, so the generic menu reader says rows only as the arrows move" do
    assert_equal true, played(:first_row_read)
  end

  test "a list window an editor opens is left alone" do
    assert_equal [], played(:editor)
  end
end
