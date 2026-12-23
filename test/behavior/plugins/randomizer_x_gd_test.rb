# Randomizer X (plugins/randomizer_x.rb): the list of modes to tick says first what the message window over it asks, once
# however often a tick opens the list again. Over a stand-in with the plugin's own order of calls, in a process of its own, as
# the hook binds to its module while the mod loads.
class RandomizerXGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # Randomizer X's Script.rb: the message window is filled by hand, and each choice made opens a list of its own. keys
    # holds, for each list, the row the player moves to and confirms.
    module Randomizer
      class << self; attr_accessor :keys; end

      def self.commandWindow(commands, index = 0, msgwindow = nil)
        cmdwindow = Window_CommandPokemonColor.new(commands)
        cmdwindow.index = index
        cmdwindow.active = true
        cmdwindow.update
        cmdwindow.index = keys.shift
        cmdwindow.update
        cmdwindow.index
      end

      def self.randomizerSelection
        desc = ["Randomize Trainer parties", "Randomize Wild encounters"]
        added = []
        cmd = 0
        msgwindow = Window_AdvancedTextPokemon.new
        msgwindow.text = "Select the Randomizer Modes you wish to apply."
        loop do
          commands = (0..1).map { |i| "#{added.include?(i) ? '[X]' : '[  ]'} #{desc[i]}" }.push("Done")
          cmd = self.commandWindow(commands, cmd, msgwindow)
          break if cmd >= 2
          added.include?(cmd) ? added.delete(cmd) : added.push(cmd)
        end
        added
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    probe(:picked) do
      Randomizer.keys = [1, 2]
      chosen = nil
      log = said { chosen = Randomizer.randomizerSelection }
      [log, chosen]
    end
    probe(:no_window) do
      Randomizer.keys = [0]
      said { Randomizer.commandWindow(["Done"]) }
    end
  RUBY

  profile "soulstones2", WORLD, PLAY, "gamedata"

  test "what the list is for is said once, queued ahead of its first row, and the choice goes back to the game" do
    log, chosen = played(:picked)
    assert_equal [1], chosen
    assert_equal [["Select the Randomizer Modes you wish to apply.", false], ["Randomize Trainer parties, #{t(:val_off)}", false],
                  ["Randomize Wild encounters, #{t(:val_off)}", true], ["Randomize Wild encounters, #{t(:val_on)}", false],
                  ["Done", true]], log
  end

  test "a list with no message window over it says its rows alone" do
    assert_equal [["Done", false]], played(:no_window)
  end
end
