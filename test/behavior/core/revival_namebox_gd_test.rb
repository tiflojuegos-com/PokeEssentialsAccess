# Revival's NameBox (games/revival/namebox.rb), with the profile loaded whole in a process of its own: each message is
# led by the speaker's name while the box the event loaded shows (Réfiro, Tunia and others), and by none once disposed.
class RevivalNameboxGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # The name's window NameBox.load builds (a Window_AdvancedTextPokemon in the game).
    class RevNameWindow
      attr_accessor :text
      def initialize(text); @text = text; @disposed = false; end
      def dispose; @disposed = true; end
      def disposed?; @disposed; end
    end

    # 0426_Mostrar nombres NPCs.rb cut down to what the reader reads: load puts the name in a window of its own,
    # kept until dispose.
    module NameBox
      def self.load(name, number = nil)
        @namebox.dispose if @namebox
        @namebox = RevNameWindow.new(name)
      end
      def self.dispose
        @namebox.dispose if @namebox
        @namebox = nil
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    probe(:talk) do
      said do
        NameBox.load('Réfiro')
        pbMessageDisplay(nil, "Bienvenido a la isla.")
        NameBox.dispose
        pbMessageDisplay(nil, "Has llegado a Tunia.")
      end
    end
  RUBY

  profile("revival", WORLD, PLAY, "gamedata")

  test "a message is led by the name the event's box shows, and by none once the box is disposed" do
    assert_equal [["Réfiro: Bienvenido a la isla.", false], ["Has llegado a Tunia.", false]], played(:talk)
  end
end
