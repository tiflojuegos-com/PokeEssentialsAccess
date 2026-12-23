# The battle menus of Zeta and Omicron, and of Insurgence, whose command list and move list are hidden under the buttons
# and take the arrows on their own: what is said is the command and the move the game would use, walked with one to four
# moves, by every arrow from every place, over displays and menu loops shaped as the games' own.
module HiddenBattleLists
  WORLD = <<-'RUBY'
    module Input
      class << self
        attr_accessor :frames, :keys
        def update; self.keys = (frames || []).shift || []; end
        def trigger?(b); (keys || []).include?(b); end
        def repeat?(b); (keys || []).include?(b) || (keys || []).include?([:held, b]); end
      end
    end

    class SpriteWindow_Selectable
      attr_accessor :columns
      def update(*_a)
        max = (@commands || []).length
        return @index unless @active && max > 0 && @index >= 0
        even = max % @columns == 0
        if Input.repeat?(Input::DOWN) && ((Input.trigger?(Input::DOWN) && even) || @index < max - @columns)
          @index = (@index + @columns) % max
        end
        if Input.repeat?(Input::UP) && ((Input.trigger?(Input::UP) && even) || @index >= @columns)
          @index = (@index - @columns + max) % max
        end
        @index += 1 if Input.repeat?(Input::RIGHT) && @columns >= 2 && @index < max - 1
        @index -= 1 if Input.repeat?(Input::LEFT) && @columns >= 2 && @index > 0
        @index
      end
    end

    class Window_CommandPokemon < Window_DrawableCommand
      def self.two_columns; win = new([]); win.columns = 2; win; end
    end

    class CommandMenuDisplay
      attr_accessor :mode
      def initialize; @window = Window_CommandPokemon.two_columns; @buttons = Object.new; end
      def index; @window.index; end
      def index=(value); @window.index = value; end
      def setTexts(value); @window.commands = [1, 3, 2, 4].map { |i| value[i] }.compact; end
      def update; @window.update; end
    end

    class FightMenuDisplay
      attr_reader :battler, :index
      attr_accessor :megaButton
      def initialize; @window = Window_CommandPokemon.two_columns; @buttons = Object.new; @index = 0; end
      def battler=(value); @battler = value; refresh; end
      def setIndex(value)
        return if @battler.moves[value].id == 0
        @index = value
        @window.index = value
        refresh
        true
      end
      def update; @window.update; end
      def refresh; @window.commands = @battler.moves.reject { |m| m.id == 0 }.map { |m| m.name }; end
    end

    class PokeBattle_Scene
      attr_accessor :lastcmd, :lastmove
      # Each place the fight menu's button has been on, in turn.
      attr_reader :trail
      def initialize(battler)
        @battler = battler
        @lastcmd = [0]
        @lastmove = [0]
        @trail = []
        @sprites = { "commandwindow" => CommandMenuDisplay.new, "fightwindow" => FightMenuDisplay.new }
      end

      def pbCommandMenu(index)
        pbCommandMenuEx(index, ["What will\nPika do?", "Fight", "Pokémon", "Bag", "Run"])
      end

      def pbFightMenu(index)
        cw = @sprites["fightwindow"]
        cw.battler = @battler
        cw.setIndex(@battler.moves[@lastmove[index]].id != 0 ? @lastmove[index] : 0)
        cw.megaButton = 0
        loop do
          @trail.push(cw.index) unless @trail.last == cw.index
          Input.update
          cw.update
          choose_move(cw)
          return cw.index if Input.trigger?(Input::C)
        end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    MOVE = Struct.new(:id, :name, :type, :category, :pp, :totalpp)
    ARROWS = [Input::LEFT, Input::RIGHT, Input::UP, Input::DOWN]

    # A battler with the first count of four moves, the empty places a move of no id as the games keep them.
    def with_moves(count)
      moves = %w[Tackle Growl Ember Bite].each_with_index.map { |name, i| MOVE.new(i < count ? i + 1 : 0, name, 0, 0, 9, 9) }
      Struct.new(:moves).new(moves)
    end

    # A menu opened and driven by a key list per frame, C on the last: the lines said, what the game takes and where the
    # button has been.
    def drive(count, menu, frames)
      scene = PokeBattle_Scene.new(with_moves(count))
      yield scene
      SpeakCapture.clear
      Input.frames = [[]] + frames + [[], [Input::C]]
      taken = scene.send(menu, 0)
      [SpeakCapture.log.map { |line, cut| [line[/\A[^.]+/], cut] }, taken, scene.trail]
    end

    def moves_walked(count, frames)
      (0...count).map do |from|
        [frames, from] + drive(count, :pbFightMenu, frames) { |s| s.lastmove = [from] }
      end
    end

    probe(:moves) do
      (1..4).map { |count| [count, ARROWS.map { |a| moves_walked(count, [[a]]) }.flatten(1)] }
    end
    probe(:long_walks) do
      pairs = ARROWS.map { |a| ARROWS.map { |b| [[a], [], [b]] } }.flatten(1)
      held = ARROWS.map { |a| [[a], [[:held, a]], [[:held, a]]] }
      (1..4).map { |count| [count, (pairs + held).map { |frames| moves_walked(count, frames) }.flatten(1)] }
    end
    probe(:commands) do
      ARROWS.map { |a| (0..3).map { |from| [a, from] + drive(4, :pbCommandMenu, [[a]]) { |s| s.lastcmd = [from] } } }.flatten(1)
    end
  RUBY

  # The move menu's loop of each game: how it takes an arrow.
  ZETA = <<-'RUBY'
    class PokeBattle_Scene
      def pbNextIndex(curindex)
        return curindex - 1 if Input.trigger?(Input::LEFT) && (curindex & 1) == 1
        return curindex + 1 if Input.trigger?(Input::RIGHT) && (curindex & 1) == 0
        return curindex - 2 if Input.trigger?(Input::UP) && (curindex & 2) == 2
        return curindex + 2 if Input.trigger?(Input::DOWN) && (curindex & 2) == 0
        curindex
      end

      def choose_move(cw)
        nextindex = pbNextIndex(cw.index)
        cw.setIndex(nextindex) if cw.index != nextindex
      end

      def pbCommandMenuEx(index, texts, mode = 0)
        cw = @sprites["commandwindow"]
        cw.setTexts(texts)
        cw.index = [0, 2, 1, 3][@lastcmd[index]]
        cw.index = 0 if @lastcmd[index] == 1
        cw.mode = mode
        loop do
          Input.update
          cw.update
          return [0, 2, 1, 3][cw.index] if Input.trigger?(Input::C)
          nextindex = pbNextIndex(cw.index)
          cw.index = nextindex if cw.index != nextindex
        end
      end
    end
  RUBY
  INSURGENCE = <<-'RUBY'
    class PokeBattle_Scene
      def choose_move(cw)
        if Input.trigger?(Input::LEFT) && (cw.index & 1) == 1 then cw.setIndex(cw.index - 1)
        elsif Input.trigger?(Input::RIGHT) && (cw.index & 1) == 0 then cw.setIndex(cw.index + 1)
        elsif Input.trigger?(Input::UP) && (cw.index & 2) == 2 then cw.setIndex(cw.index - 2)
        elsif Input.trigger?(Input::DOWN) && (cw.index & 2) == 0 then cw.setIndex(cw.index + 2)
        end
      end

      def pbCommandMenuEx(index, texts, mode = 0)
        cw = @sprites["commandwindow"]
        cw.setTexts(texts)
        cw.index = [0, 2, 1, 3][@lastcmd[index]]
        cw.index = 0 if @lastcmd[index] == 1
        cw.mode = mode
        loop do
          Input.update
          cw.update
          if Input.trigger?(Input::LEFT) && (cw.index & 1) == 1 then cw.index = 2
          elsif Input.trigger?(Input::RIGHT) && (cw.index & 1) == 0 then cw.index = 1
          elsif Input.trigger?(Input::UP) && (cw.index & 2) == 2 then cw.index -= 2
          elsif Input.trigger?(Input::DOWN) && (cw.index & 2) == 0 then cw.index += 2
          end
          return [0, 2, 1, 3][cw.index] if Input.trigger?(Input::C)
        end
      end
    end
  RUBY

  MOVES = %w[Tackle Growl Ember Bite]
  COMMANDS = %w[Fight Pokémon Bag Run]

  # Declares the checks for a profile whose menus run the given loop.
  def self.check(klass, profile, loops)
    klass.profile(profile, WORLD + loops, PLAY)
    klass.class_eval do
      test "names the move the game would use, whatever the arrow and the place, with one to four moves" do
        played(:moves).each { |count, walks| assert_moves(count, walks, 4 * count) }
      end

      test "still names the move the game would use after two arrows, and while one is held" do
        played(:long_walks).each { |count, walks| assert_moves(count, walks, 20 * count) }
      end

      test "names the command the game would run, its menu's opening once and queued" do
        walks = played(:commands)
        assert_equal 16, walks.length
        walks.each do |arrow, from, said, taken|
          first = from == 1 ? "Fight" : COMMANDS[from]
          want = [[first, false]]
          want.push([COMMANDS[taken], true]) unless COMMANDS[taken] == first
          assert_equal want, said, "arrow #{arrow} from #{COMMANDS[from]}"
        end
      end

      private

      # Every walk names the moves its button was on, in turn, the last one the move the game takes.
      def assert_moves(count, walks, total)
        assert_equal total, walks.length
        walks.each do |frames, from, said, taken, trail|
          named = said.map { |line, _cut| line }
          where = "#{count} moves, #{frames.inspect} from #{MOVES[from]}"
          assert_equal trail.map { |i| MOVES[i] }, named, where
          assert_equal MOVES[taken], named.last, where
        end
      end
    end
  end
end

class ZetaomicronBattleTest < ProfileProcessTest
  include HiddenBattleLists
  HiddenBattleLists.check(self, "zetaomicron", HiddenBattleLists::ZETA)
end

class InsurgenceBattleTest < ProfileProcessTest
  include HiddenBattleLists
  HiddenBattleLists.check(self, "insurgence", HiddenBattleLists::INSURGENCE)
end
