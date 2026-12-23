module PokeAccess
  # The words for a room of rolling boulders (Puzzles::Boulders) with the assist: the next thing to do toward its goal
  # from where the boulders stand; with no way to it, how to start again, or first the pushes that open the way out;
  # with none either, what still leaves the room. A push that would shut both is told before it is made, and Strength asked
  # for first where the boulder moves by it.
  class RockRoom
    attr_reader :room

    # param room what Puzzles::Boulders takes, or what answers as one of its rooms does
    # param open what is said once the goal can be walked to, and again how the room starts again, labels both
    # param test when the room is the player's concern
    def initialize(room, open, again, &test)
      @room = room.is_a?(Hash) ? PokeAccess::Puzzles::Boulders.new(room) : room
      @open = open
      @again = again
      @test = test
    end

    # The phase a profile declares for the room, as phase takes it: its hint said on coming in, and again as the way
    # opens, is lost, or a push at hand would shut the room.
    def phase
      [lambda { live? }, { :hint => lambda { line }, :again => lambda { news } }]
    end

    # The hint of the mechanic itself, for a key pressed before the room is read.
    def hint; lambda { concerned? ? line : "" }; end

    # The listed point: where to stand for the next push.
    def spot
      { :assist => true, :onto => true, :label => :ins_push_spot, :at => lambda { stand } }
    end

    # What the hint says now.
    def line
      a = @room.answer
      return "" unless a
      warned = [:goal, :out].include?(a.state) ? @room.fatal : []
      @told = standing(a, warned)
      first = a.push && a.obstacle.nil? ? self.class.strength(a.push.at) : nil
      PokeAccess.sentences([first, step(a)].concat(self.class.warnings(warned)))
    end

    # That Strength comes first for the boulder on a tile, where it moves by it and the move is not in use, as entering a
    # map turns it off; nil for any other.
    def self.strength(tile)
      info = PokeAccess::Routes::Effects.boulder_index[PokeAccess::Routes.pkey(*tile)]
      asked = info && PokeAccess::Routes::Pushes.move_for(info) == :STRENGTH
      asked ? PokeAccess::I18n.t(:ins_rocks_strength) : nil
    end

    # A push in words: the boulder where it stands and its way from there.
    def self.push_words(push, key = :ins_rocks_push)
      dx, dy = PokeAccess::DIR_DELTA[push.dir]
      way = PokeAccess::Puzzles.offset_phrase(dx * push.n, dy * push.n)
      PokeAccess::I18n.t(key, :x => push.at[0], :y => push.at[1], :way => way)
    end

    # The pushes that shut the room, proven or not.
    def self.warnings(pushes)
      pushes.map { |push| push_words(push, push.sure ? :ins_rocks_fatal : :ins_rocks_risky) }
    end

    # With no way to the goal: the push that opens the way out, or with none to make how the room starts again.
    def self.away(push, again)
      act = push && !again.is_a?(String) ? push_words(push, :ins_rocks_push_out) : PokeAccess::Puzzles.label_of(again)
      PokeAccess.sentences([PokeAccess::I18n.t(:ins_rocks_away), act])
    end

    # With neither: what still leaves the room.
    def self.shut
      PokeAccess.sentences([PokeAccess::I18n.t(:ins_rocks_shut), PokeAccess::I18n.t(last_way)])
    end

    # What still leaves a room the boulders shut: a move that flies off, one that goes back to the way in, or neither.
    def self.last_way
      return :ins_rocks_fly if PokeAccess::MapMeta.outdoor?($game_map.map_id)
      (($PokemonGlobal.escapePoint rescue nil) || []).empty? ? :ins_rocks_save : :ins_rocks_dig
    end

    private

    def concerned?; @test.nil? || @test.call; end

    # Whether the room's phase is open: from the first time all is known of it on, and while the next answer is worked out,
    # until the player is out of it.
    def live?
      return @live = false unless PokeAccess::Puzzles.assist? && concerned? && @room.ready?
      @live ||= !known.nil?
    end

    # Where the room stands and the pushes at hand that would shut it, asked frame by frame: nil until both are known.
    def known
      a = @room.answer(false)
      risks = a && [:goal, :out].include?(a.state) ? @room.fatal(false) : []
      a && risks && [a, risks]
    end

    # What is said by itself as it changes, unless the hint has told it already: anything but a way to the goal with no
    # push to fear, which only the key asks for. Nothing while it is not known.
    def news
      a, risks = known
      return nil unless a
      now = standing(a, risks)
      @told = nil if now.nil?
      now == @told ? nil : now
    end

    # What there is to tell of the room as it stands besides its next push; nil for nothing.
    def standing(a, risks)
      return nil if a.state == :goal && a.push && risks.empty?
      [a.state, a.push.nil?, risks.map { |push| [push.id, push.dir] }.sort]
    end

    def step(a)
      return self.class.shut if a.state == :lost
      return PokeAccess::I18n.t(:ins_rocks_unsure) if a.state == :unsure
      first = a.obstacle && PokeAccess::I18n.t(:ins_rocks_break, :x => a.obstacle[0], :y => a.obstacle[1])
      return self.class.away(a.push, first || @again) if a.state == :out
      first || (a.push ? self.class.push_words(a.push) : PokeAccess::Puzzles.label_of(@open))
    end

    def stand
      a = concerned? ? @room.answer : nil
      a && a.push && a.obstacle.nil? ? a.push.from : nil
    end
  end
end
