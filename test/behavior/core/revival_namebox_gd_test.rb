# Who speaks in Revival, with the profile loaded whole in a process of its own: each message is led once by the speaker's
# name while the box NameBox.load put up shows, and by none once disposed; a box that hides the name behind question
# marks says that it is unknown; and a name the message itself writes in bold, as nearly all do, is said once with no
# box.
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
        NameBox.load('???')
        pbMessageDisplay(nil, "Nunca escuchan...")
        NameBox.dispose
        pbMessageDisplay(nil, "<ac><b>Tunia:</b> ¡He encontrado los códigos!")
      end
    end
  RUBY

  profile("revival", WORLD, PLAY, "gamedata")

  test "a message says who speaks once, by the box while it shows or by the name it writes itself" do
    assert_equal [["Réfiro: Bienvenido a la isla.", false], ["Has llegado a Tunia.", false],
                  ["Desconocido: Nunca escuchan...", false], ["Tunia: ¡He encontrado los códigos!", false]], played(:talk)
  end
end
