# The Fame Checker plugin (plugins/fame_checker.rb): the list of people says who it rests on and how many of their facts are
# found, the page of facts each caption or that it is still to find, and the message box its line once. Over stand-ins with
# the plugin's own order of calls, in a process of its own, as the hooks bind to its classes while the mod loads.
class FameCheckerGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    module FameChecker
      DATA = {
        :ADAMANT => { :Name => "Adamant", :FameInfo => [
          { :MiddleScreenText => ["BLIZZARD BAY", "Mordecai"], :HoverText => "The silent type." },
          { :MiddleScreenText => ["", ""], :HoverText => "" }, { :MiddleScreenText => ["ROUTE ONE"], :HoverText => "Secret." }] },
        :PRIYA => { :Name => "Priya" }
      }
      def self.compiledData; DATA; end

      def messageDisplay(_window, message, *_rest); yield if block_given?; message; end

      class InfoList
        attr_reader :currentPosition, :currentInfoPerson
        def setFamousPerson(person, all_clear = false)
          return 0 unless DATA[person] && DATA[person][:FameInfo]
          @currentInfoPerson = person
          changePosition(0, all_clear)
          1
        end
        def changePosition(position, _all_clear = false)
          return -1 if position < 0 || position >= DATA[@currentInfoPerson][:FameInfo].length
          @currentPosition = position
          0
        end
        def currentElement; @currentPosition; end
      end

      class RuntimeHandler
        include FameChecker
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    PokeAccess::Config.language = :en
    module FameWorld
      def self.people; @people ||= { :ADAMANT => { :Name => nil, :Complete => [2, 3], :FameInfo => [true, true, false] },
                                     :PRIYA => { :Name => "Priya!", :Complete => [0, 0] } }; end
    end
    $PokemonGlobal = Object.new
    def $PokemonGlobal.FamousPeople; FameWorld.people; end
    def texts; said { yield }.map { |text, _interrupt| text }; end

    probe(:list) do
      info, screen = FameChecker::InfoList.new, FameChecker::RuntimeHandler.new
      [[:ADAMANT, ""], [:PRIYA, "PRIYA!"], [:CANCEL, "The Fame Checker will be closed"]].map do |person, box|
        texts { info.setFamousPerson(person, true); screen.messageDisplay(nil, box) { true } }
      end
    end
    probe(:toggled) do
      info, screen = FameChecker::InfoList.new, FameChecker::RuntimeHandler.new
      info.setFamousPerson(:ADAMANT, true)
      screen.messageDisplay(nil, "")
      texts { screen.messageDisplay(nil, "ADAMANT") }
    end
    probe(:facts) do
      info, screen = FameChecker::InfoList.new, FameChecker::RuntimeHandler.new
      opened = texts { info.setFamousPerson(:ADAMANT); screen.messageDisplay(nil, "The silent type.") }
      [opened, texts { info.changePosition(1) }, texts { info.changePosition(2) }, texts { info.changePosition(3) }]
    end
  RUBY

  profile "ashenfrost", WORLD, PLAY, "gamedata"

  test "the list says who it rests on with the facts found, and the message box is not said when it repeats the name" do
    assert_equal [["Adamant, 2 of 3 facts found"], ["Priya!"], ["The Fame Checker will be closed"]], played(:list)
  end

  test "the name the box writes as the portrait slides in is said" do
    assert_equal ["ADAMANT"], played(:toggled)
  end

  test "each fact is said once by its caption, or as still to find, with its place, and then its line" do
    opened, plain, unknown, past = played(:facts)
    assert_equal ["BLIZZARD BAY Mordecai, 1 of 3", "The silent type."], opened
    assert_equal [["fact found, 2 of 3"], ["unknown, 3 of 3"], []], [plain, unknown, past]
  end
end
