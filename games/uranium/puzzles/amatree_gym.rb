# Amatree Town's gym (map 69): seven boulders, each with its own tile. A boulder writes its tile into variables 113 and 114
# and, only when it stands exactly on its own, turns its switch on (a push past it turns it off); each switch lights some
# rows of torches and puts others out. Not all seven have to stay: boulder 1 on its tile opens the way up to boulder 69 and
# closes the ones to boulders 26 and 2, and boulder 2 shuts the player in the east until boulder 69 is on its own. Entering
# the gym (map 151, event 39) puts the switches out. Switch 94 marks the leader's defeat.
module PokeAccess
  module UraniumAmatree
    # Each boulder's event, its switch and the tile it belongs on, in the order the game numbers them (Gym 5 Puzzle 1 to 7).
    def self.boulders
      [[9, 87, [17, 29]], [1, 88, [11, 24]], [26, 89, [6, 29]], [69, 90, [12, 14]], [2, 91, [24, 24]], [111, 92, [24, 9]],
       [123, 93, [6, 8]]]
    end

    # The next boulder on the way to the leader and whether it goes on its tile or off it, from those that stand on theirs;
    # nil with none left. After boulder 69 two orders lead there: boulder 2 on its tile and 1 off it or, where 2 cannot
    # get to its own (spare), 1 on it and 26 off.
    def self.next_step(on, spare = false)
      return [9, true] unless on[9]
      return to_fourth(on) unless on[69]
      if spare
        return on[1] ? [1, false] : [26, false] if on[26]
        return [1, true] unless on[1]
      elsif !on[2]
        return on[1] ? [1, false] : [2, true]
      end
      last = [111, 123].find { |event| !on[event] }
      last && [last, true]
    end

    # The next one until boulder 69 is on its tile: 26 goes before 1, whose torches close the way to it.
    def self.to_fourth(on)
      return [2, false] if on[2]
      return on[1] ? [1, false] : [26, true] unless on[26]
      on[1] ? [69, true] : [1, true]
    end

    # The gym's boulders, the leader and the way out.
    def self.room
      @room ||= PokeAccess::UraniumTorches.new({ :goal => [[18, 6], [17, 5], [19, 5]], :out => [[17, 33]],
                                                 :rocks => lambda { boulders.map { |b| b[0] } } }, boulders)
    end

    # What the hint is about: the way to the leader (UraniumTorches#way), or [:over, push] when the gym has to be left and
    # entered again, the push being the one that opens the way out, if any; nil without the assist and until the floor is
    # read. Kept while nothing moves.
    # param now reads the floor whole, for a key pressed before it has been
    def self.state(now = false)
      return nil unless PokeAccess::Puzzles.assist? && (now ? room.answer : room.ready?)
      at = [PokeAccess::World::Events.gen, $game_player.x, $game_player.y]
      return @state if @at == at
      @at = at
      way = room.way(false) { |on| next_step(on) } || room.way(true) { |on| next_step(on, true) }
      @state = way || [:over, way_out]
    end

    # The push that opens the way out: boulders 1 and 2 shut it with their torches while on their tile.
    def self.way_out
      shut = [1, 2].find { |event| $game_switches[boulders.assoc(event)[1]] }
      shut ? room.off(shut) : room.answer.push
    end

    # The hint of the state.
    def self.hint
      words = PokeAccess::RockRoom
      what = state(true) || []
      push = what.last
      first = push.is_a?(PokeAccess::Puzzles::Boulders::Push) ? words.strength(push.at) : nil
      PokeAccess.sentences([first, told(*what)])
    end

    def self.told(what = nil, event = nil, push = nil)
      words = PokeAccess::RockRoom
      case what
      when :goal then words.push_words(push)
      when :off then words.push_words(push, :ura_pz_boulder_off)
      when :over then over(event)
      when :open then PokeAccess::I18n.t(:ura_pz_amatree_open)
      else ""
      end
    end

    # How to start over, after the push that opens the way out if there is one to make; with no way out, what is left.
    def self.over(push)
      words = PokeAccess::RockRoom
      push || room.answer.state != :lost ? words.away(push, :ura_pz_boulder_leave) : words.shut
    end
  end
end

PokeAccess::Game.define("uranium") do
  gym = PokeAccess::UraniumAmatree

  mechanic(:state, 69) do
    auto
    arrival_hint :ura_pz_amatree_rule
    solved(nil) { $game_switches[94] }
    count :ura_pz_boulders, :switches => gym.boulders.map { |b| b[1] }, :of => 7, :reset => ""
    rocks = gym.boulders.map { |b| { :event => b[0], :label => :ura_pz_boulder } }
    gym.boulders.each do |event, _switch, (x, y)|
      phase lambda { (gym.state || [])[0, 2] == [:goal, event] }, :quiet => true, :hint => lambda { gym.hint },
            :spots => rocks.reject { |spot| spot[:event] == event },
            :track => { :event => event, :label => :ura_pz_boulder, :goal => [x, y, x, y],
                        :goal_label => :ura_pz_boulder_goal }
    end
    phase lambda { true }, :quiet => true, :hint => lambda { gym.hint }, :spots => rocks
  end
end
