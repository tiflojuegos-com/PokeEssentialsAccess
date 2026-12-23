# Runs a page's commands as the interpreter of every game does (command_355), for the tests of what is typed in: the
# script commands in a row run as one, the index left on the last, and each opens the text entries it holds.
module TypedEntries
  # What a script opens a text entry with.
  OPENS = /pbStartScreen\(|pbTextEntry\(|pbEnterText\(/

  # The map's interpreter while a page runs.
  class Page
    def initialize(list, id); @list, @event_id, @index = list, id, 0; end
    def running?; true; end

    # Yields as each text entry opens.
    def run
      while @index < @list.length
        open = false
        while [355, 655].include?(@list[@index].code)
          open ||= !(@list[@index].parameters[0] =~ OPENS).nil?
          break unless @list[@index + 1] && [355, 655].include?(@list[@index + 1].code)
          @index += 1
        end
        yield if open
        @index += 1
      end
    end
  end

  # The commands the games open a text entry screen into a global with, its letters made capitals by a script of its own.
  def entry_screen(global, title = "Code")
    [TestCmd.new(355, ["pbFadeOutIn(99999){"]), TestCmd.new(655, ["sscene=PokemonEntryScene.new"]),
     TestCmd.new(655, ["sscreen=PokemonEntry.new(sscene)"]),
     TestCmd.new(655, ["#{global}=sscreen.pbStartScreen(_INTL(\"#{title}\"),1,12,\"\")"]), TestCmd.new(655, ["}"]),
     TestCmd.new(355, ["#{global} = #{global}.upcase()"])]
  end

  # The branches a page compares a global with each of some texts in.
  def compared(global, *texts)
    texts.map { |w| TestCmd.new(111, [12, "#{global} == \"#{w}\" "]) }
  end

  # What is heard, in Spanish, as each text entry of a page of event id opens.
  def heard(list, id = nil)
    was = [$game_system.instance_variable_get(:@i), PokeAccess::Config.language]
    page = Page.new(list.dup.push(TestCmd.new(0, [])), id)
    $game_system.instance_variable_set(:@i, page)
    PokeAccess::Config.language = :es
    PokeAccess::Puzzles::Answers.forget
    SpeakCapture.clear
    page.run { PokeAccess::Puzzles::Answers.say_scripted }
    SpeakCapture.lines
  ensure
    $game_system.instance_variable_set(:@i, was[0])
    PokeAccess::Config.language = was[1]
  end
end
