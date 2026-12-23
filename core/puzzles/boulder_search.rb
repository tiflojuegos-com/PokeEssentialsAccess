module PokeAccess
  module Puzzles
    # The pushes that take a room of boulders to a goal, searched over its floor (BoulderFloor) from any state: the
    # tiles of the boulders, the player's and, as a set of bits, the obstacles broken and the boulders left pressed
    # against another (pressed). The ground at hand tells one state from another by the sum of its tiles' marks: with a
    # ledge, two grounds may share their lowest tile. What a goal's search learns is kept in it, so each state is worked
    # out once and a player who does what it answers gets nearer with every push.
    class BoulderSearch
      # The tiles a search looks at before it gives up: led by the way to its goal, which finds it soon where there is
      # one, and going through every state in turn, each at a fraction of that cost, to tell there is none.
      LED = 40000
      ALL = 60000
      # Those it is led for toward the goal of a room whose way out is already found, before that is told in its place.
      FULL = 100000
      # Those it looks at first for each of two goals either of which will do, and for a way nearer than one known.
      SOON = 5000
      # What a boulder on the player's way costs in the order of a search, by how it can be got past: pushed straight
      # on, aside, or not as things stand.
      ON = 1
      BESIDE = 3
      STUCK = 6
      # What a push of a boulder off that way costs: one beside another on it, and any other.
      NEAR = 12
      FAR = 36

      # What a search is for, with what is known of its states: the next push of those with a way (:known) and those
      # with none (:dead) or not found before the limit (:unsure).
      class Goal
        attr_reader :aim, :known, :dead, :unsure
        # The last search for it that has not ended (Hunt), to go on with.
        attr_accessor :hunt

        def initialize
          @known = {}
          @dead = {}
          @unsure = {}
        end

        # What tells a state's boulders from another's: where any of them stand, whichever.
        def key(rocks); rocks.sort.pack("S*"); end

        # What the pushes still to make weigh against those made.
        def weight; 1; end

        # The goals it is met by any of, each looked for by itself first; none for a plain one.
        def parts; []; end

        # True where the player has to walk to a tile of aim for it.
        def walked?; !@aim.nil?; end
      end

      # The player walks to one of some tiles, by number: any boulder may be pushed.
      class Walk < Goal
        def initialize(tiles)
          super()
          @aim = {}
          tiles.each { |t| @aim[t] = true }
        end

        def weight; 5; end

        # The price of the way to it, 0 once it is open; nil for none.
        def left(_search, _rocks, price); price; end

        def moves?(_i); true; end
      end

      # The boulder at a place of the list goes to one of some ends, [its tile, the tile the player walks to then or
      # nil, the tile no other boulder may be on then or nil], with no other pushed or, unless alone, any other pushed
      # out of its way.
      class Roll < Goal
        def initialize(floor, shut, stuck, i, ends, alone = true)
          super()
          @i = i
          @alone = alone
          @ends = ends
          @far = BoulderSearch.distances(floor, shut, stuck, ends.map { |tile, _stand, _free| tile })
        end

        def key(rocks); [rocks[@i]].concat(rocks).pack("S*"); end

        def weight; @alone ? 1 : 3; end

        def left(search, rocks, _price)
          far = @far[rocks[@i]]
          return far unless far == 0
          met = @ends.any? do |tile, stand, free|
            tile == rocks[@i] && !(free && rocks.include?(free)) && (stand.nil? || search.near?(stand))
          end
          met ? 0 : 1
        end

        def moves?(i); !@alone || i == @i; end
      end

      # A tile is left clear for the player to step onto or, across, to go over it straight on.
      class Clear < Goal
        def initialize(floor, shut, tile, across)
          super()
          @tile = tile
          @ways = (0..3).map { |k| [floor.behind[tile * 4 + k], floor.steps[tile * 4 + k], k] }
          @ways = @ways.select do |from, past, k|
            from && floor.steps[from * 4 + k] == tile && (!across || (past && !shut[past]))
          end
          @across = across
        end

        def left(search, rocks, _price)
          return 1 if rocks.include?(@tile)
          @ways.any? { |from, past, _k| search.near?(from) && !(@across && rocks.include?(past)) } ? 0 : 1
        end

        def moves?(_i); true; end
      end

      # Some of a few tiles are under a boulder each, those of stay (places in the list) left where they are; with by, only
      # the boulders at those places count.
      class Cover < Goal
        def initialize(floor, shut, stuck, tiles, need, stay, by = nil)
          super()
          @need = need
          @stay = stay
          @by = by
          @far = tiles.map { |t| BoulderSearch.distances(floor, shut, stuck, [t]) }
        end

        def key(rocks)
          return super unless @by
          rest = (0...rocks.length).reject { |i| @by.include?(i) }
          rocks.values_at(*@by).sort.concat(rocks.values_at(*rest).sort).pack("S*")
        end

        def weight; 3; end

        def left(_search, rocks, _price); fewest(rocks, 0, @need, []); end

        def moves?(i); !@stay.include?(i); end

        private

        # The fewest pushes that put boulders not yet taken on that many of the tiles from one on; nil for none.
        def fewest(rocks, tile, need, taken)
          return 0 if need == 0
          return nil if @far.length - tile < need
          best = fewest(rocks, tile + 1, need, taken)
          rocks.each_with_index do |at, i|
            far = taken.include?(i) || (@by && !@by.include?(i)) ? nil : @far[tile][at]
            next if far.nil? || (far > 0 && @stay.include?(i)) || (best && far >= best)
            rest = fewest(rocks, tile + 1, need - 1, [i] | taken)
            best = far + rest if rest && (best.nil? || far + rest < best)
          end
          best
        end
      end

      # One goal or the tiles of another the player walks to, whichever is met first.
      class Either < Goal
        def initialize(goal, walk)
          super()
          @goal = goal
          @walk = walk
          @aim = walk.aim
        end

        def parts; [@goal, @walk]; end

        def key(rocks); @goal.key(rocks); end

        def weight; @goal.weight; end

        def left(search, rocks, price); parts.map { |goal| goal.left(search, rocks, price) }.compact.min; end

        def moves?(_i); true; end

        def walked?; false; end
      end

      # Tile => the pushes a lone boulder needs from there to one of some tiles.
      def self.distances(floor, shut, stuck, ends)
        left = {}
        ends.each { |t| left[t] = 0 }
        from = {}
        floor.rolls.each_with_index do |to, i|
          stand = floor.behind[i]
          (from[to] ||= []).push(i / 4) if to && stand && !stuck[to] && !shut[stand]
        end
        todo = ends.dup
        until todo.empty?
          at = todo.shift
          (from[at] || []).each do |was|
            next if left[was]
            left[was] = left[at] + 1
            todo.push(was)
          end
        end
        left
      end

      attr_reader :looked

      # param shut the tiles closed to the player, as {number => true}, and stuck those closed to a boulder
      # param breaks the tiles of the obstacles the player can break, as {number => bit}
      # param doors the tiles that take the player elsewhere: a walk may end on one, not go on
      def initialize(floor, shut, stuck, breaks, doors = {})
        @floor = floor
        n = floor.size
        @steps = floor.steps.map { |to| shut[to] ? nil : to }
        @rolls = floor.rolls.map { |to| stuck[to] ? nil : to }
        @hops = floor.hops
        @behind = floor.behind
        @doors = doors
        @bits = Array.new(n) { |t| breaks[t] }
        @breaks = breaks.length
        @rock = Array.new(n)
        @fixed = Array.new(n)
        @seen = Array.new(n, 0)
        @cost = Array.new(n, 0)
        @back = Array.new(n)
        @stamp = 0
        @looked = 0
        last = 0
        @mark = Array.new(n) { last = (last * 25173 + 13849) % 65536 }
      end

      # The bit of the boulder at a place of the list left trying to go along way k, where another boulder stops it.
      def pressed(i, k); 1 << (@breaks + i * 4 + k); end

      # Answers the block once it is worked out, looking at about so many tiles each time: nil while it needs more, to be
      # asked again.
      def slice(tiles)
        @until = @looked + tiles
        catch(:later) { yield }
      ensure
        @until = nil
      end

      # Leaves the block of a slice for the next one with its tiles looked at.
      def pause; throw(:later) if @until && @looked >= @until; end

      # Where a room stands in a state: [:goal, plan's answer] while pushes, or none, lead to its goal; else [:out,
      # plan's answer] while they lead to its way out, the goal looked for further than that first; else [:lost], or
      # [:unsure] where a limit came before the answer. Either is the goal and the way out as one.
      def judge(goal, out, either, rocks, from, broken)
        ahead = plan(goal, rocks, from, broken)
        return [:goal, ahead] if way?(ahead)
        back = plan(out, rocks, from, broken)
        unless way?(back)
          return [:lost] if ahead == :none && back == :none
          back = plan(either, rocks, from, broken, 0, ALL)
          return [back == :none ? :lost : :unsure] unless way?(back)
          return [:goal, back] unless ends_met?(out, either, rocks, from, broken)
        end
        ahead = plan(goal, rocks, from, broken, FULL) if ahead == :unsure
        way?(ahead) ? [:goal, ahead] : [:out, back]
      end

      # What is told of a goal after a push (as pushes gives it): :none when nothing meets it any more, :unsure when that is
      # as far as the limits tell, nil while something does.
      def spoilt(goal, rocks, push, broken)
        i, k, from = push
        after, broken = pushed(rocks, i, k, broken)
        parts = goal.parts
        return nil if !parts.empty? && (asked(goal, after, from, broken)[0] || led_to?(parts, after, from, broken))
        way = plan(goal, after, from, broken, parts.empty? ? LED : 0, ALL)
        way?(way) ? nil : way
      end

      # True when a search led to one of some goals finds a way, a short one for each tried before a whole one.
      def led_to?(goals, rocks, from, broken)
        [SOON, LED].any? do |led|
          goals.any? { |goal| way?(plan(goal, rocks, from, broken, led)) }
        end
      end

      # True when plan answers a way, or that there is none left to make.
      def way?(told); told != :none && told != :unsure; end

      # The next push toward a goal from a state, as [the boulder's tile, way, how many that way in a row]; :there where
      # it is met, :none where no push meets it and :unsure where the limits came first: the tiles the search is led for
      # and those it goes through every state for.
      def plan(goal, rocks, from, broken, led = LED, all = 0)
        met, key, _broken = asked(goal, rocks, from, broken)
        return :there if met
        return goal.known[key] if goal.known[key]
        return :none if goal.dead[key]
        return :unsure if goal.unsure[key].to_i >= led + all
        hunt = hunting(goal, key, rocks, from, broken)
        found = hunt ? search(goal, hunt, led, led + all) : :none
        goal.dead[key] = true if found == :none
        goal.unsure[key] = led + all if found == :unsure
        found
      end

      # Where the boulders stand after a push along way k of the one at a place of the list, and the bits then: one pressed
      # against it goes at once to the tile it leaves, one pressed against that to its own, and so on.
      def pushed(rocks, i, k, broken)
        rocks = rocks.dup
        left = rocks[i]
        rocks[i] = @rolls[left * 4 + k]
        while broken >> @breaks > 0
          broken &= ~(pressed(i, 0) * 15)
          i = (0...rocks.length).find { |j| (way = trying(j, broken)) && @rolls[rocks[j] * 4 + way] == left }
          break unless i
          left, rocks[i] = rocks[i], left
        end
        [rocks, broken]
      end

      # Takes into a goal a way to it known beforehand, the pushes in turn as [the boulder's place in the list, its tile,
      # way], each boulder starting where the way first finds it and the rest on their tiles of rocks: a state on it has
      # its next push then, and a search ends as it meets one. Nothing is kept of a way that cannot be made to the end.
      def teach(goal, rocks, broken, way)
        rocks = rocks.dup
        way.reverse.each { |i, t, _k| rocks[i] = t }
        node = Node.new(rocks, @behind[way[0][1] * 4 + way[0][2]], broken, nil, nil, 0, 0)
        way.each do |i, t, k|
          node.key, node.broken = key(goal, node.rocks, node.from, node.broken)
          at_hand = pushes(node.rocks, node.from, node.broken).any? { |push| push[0, 2] == [i, k] }
          return unless at_hand && node.rocks[i] == t
          rocks, broken = pushed(node.rocks, i, k, node.broken)
          node = Node.new(rocks, @behind[t * 4 + k], broken, node, [t, k, rocks[i]], 0, 0)
        end
        learnt(goal, node, nil) if asked(goal, node.rocks, node.from, node.broken)[0]
      end

      # True when the pushes known toward one goal end where another is met.
      def ends_met?(other, goal, rocks, from, broken)
        while (push = plan(goal, rocks, from, broken, 0)).is_a?(Array)
          broken = key(goal, rocks, from, broken)[1]
          from = @behind[push[0] * 4 + push[1]]
          rocks, broken = pushed(rocks, rocks.index(push[0]), push[1], broken)
        end
        asked(other, rocks, from, broken)[0]
      end

      # What tells a state from the others for a goal, and its obstacles once the player has broken those at hand.
      def key(goal, rocks, from, broken)
        _met, key, all = asked(goal, rocks, from, broken, true)
        [key, all]
      end

      # Every push the player can make in a state, as [boulder's place in the list, way, tile it is pushed from].
      def pushes(rocks, from, broken)
        lay(rocks)
        _price, _ground, broken = look(from, broken, nil)
        out = []
        rocks.each_with_index { |t, i| 4.times { |k| out.push([i, k, @behind[t * 4 + k]]) if push?(t, k, broken) } }
        lift(rocks)
        out
      end

      # The obstacles still whole the player gets to in a state, by tile, the nearest first.
      def whole(rocks, from, broken)
        lay(rocks)
        look(from, broken, nil)
        lift(rocks)
        @whole
      end

      # The first obstacle to break on the way to the tiles of a goal the player walks to; nil where one is open
      # without.
      def barrier(goal, rocks, from, broken)
        list = whole(rocks, from, broken)
        list.each { |t| @fixed[t] = true }
        lay(rocks)
        open = look(from, broken, goal.aim)[0] == 0
        list.each { |t| @fixed[t] = nil }
        look(from, broken, goal.aim)
        lift(rocks)
        t = open ? nil : @end
        first = nil
        while t
          first = t if list.include?(t)
          t = @back[t]
        end
        first
      end

      # How many of the pushes that go on one way are made before the player gets to an obstacle still whole.
      def run(rocks, push, broken)
        t, k, n = push
        return n if @bits.compact.empty?
        1.upto(n - 1) do |made|
          rocks = rocks.map { |at| at == t ? @rolls[t * 4 + k] : at }
          t = @rolls[t * 4 + k]
          return made unless whole(rocks, @behind[t * 4 + k], broken).empty?
        end
        n
      end

      # True when the state looked at last lets the player walk to a tile.
      def near?(tile); @seen[tile] == @stamp && @cost[tile] == 0; end

      private

      def lay(rocks); rocks.each { |t| @rock[t] = true }; end

      def lift(rocks); rocks.each { |t| @rock[t] = nil }; end

      # The way the boulder at a place of the list is left trying to go (pressed), or nil.
      def trying(i, broken); (0..3).find { |k| broken & pressed(i, k) != 0 }; end

      # Whether a state meets a goal, its key and its obstacles then.
      def asked(goal, rocks, from, broken, whole = false)
        lay(rocks)
        price, ground, all = look(from, broken, whole ? nil : goal.aim)
        met = !whole && goal.left(self, rocks, price) == 0
        lift(rocks)
        [met, met ? nil : "#{goal.key(rocks)} #{ground} #{all}", all]
      end

      # Whether a boulder on tile t can be pushed along way k by the player of the state looked at last.
      def push?(t, k, broken)
        from = @behind[t * 4 + k]
        from && near?(from) && (from == @start || !@doors[from]) && free?(@rolls[t * 4 + k], broken)
      end

      # Whether a boulder can go onto a tile: no other on it, nor an obstacle still whole.
      def free?(to, broken)
        to && !@rock[to] && (@bits[to].nil? || broken & @bits[to] != 0)
      end

      # Walks from a tile over the state laid, the ground at hand first and then past boulders at a price, to the
      # nearest tile of aim, or no further than that ground with near or without one. Answers the price of the way to it
      # (nil: none), the mark of the ground at hand and the obstacles broken, those at hand included.
      def look(from, broken, aim, near = false)
        stamp = (@stamp += 1)
        steps = @steps
        hops = @hops
        rock = @rock
        seen = @seen
        cost = @cost
        rows = [[from]]
        seen[from] = stamp
        cost[from] = 0
        @back[from] = nil
        mark = @mark
        ground = 0
        @start = from
        @end = nil
        @whole = []
        d = 0
        while (row = rows[d] || (d < rows.length ? [] : nil))
          i = 0
          while (t = row[i])
            i += 1
            next if cost[t] != d
            @looked += 1
            if d == 0
              ground += mark[t]
              if @bits[t] && broken & @bits[t] == 0
                broken |= @bits[t]
                @whole.push(t)
              end
            end
            if aim && aim[t]
              @end = t
              return [d, ground, broken]
            end
            next if @doors[t] && t != from
            k = t * 4
            stop = k + 4
            while k < stop
              if (to = steps[k])
                c = d
                c += past(to, k & 3, broken) if rock[to]
                c += STUCK if hops[k] && rock[hops[k]]
                if (c == 0 || (aim && !near)) && (seen[to] != stamp || c < cost[to]) && !@fixed[to]
                  seen[to] = stamp
                  cost[to] = c
                  @back[to] = t
                  (rows[c] ||= []).push(to)
                end
              end
              k += 1
            end
          end
          return [nil, ground, broken] if near || aim.nil?
          d += 1
        end
        [nil, ground, broken]
      end

      # The price of going on along way k through the boulder on tile t.
      def past(t, k, broken)
        return ON if free?(@rolls[t * 4 + k], broken)
        4.times do |j|
          next if j / 2 == k / 2
          from = @behind[t * 4 + j]
          return BESIDE if from && !@rock[from] && free?(@rolls[t * 4 + j], broken)
        end
        STUCK
      end

      # A state in the search: its boulders, the player's tile, its bits, the one it comes from, the push that led to it
      # as [tile, way, tile it ends on], the pushes made, the price of those off the way, its key once told and whether it
      # was put back for a price higher than thought.
      Node = Struct.new(:rocks, :from, :broken, :was, :push, :made, :aside, :key, :again)

      # A search not ended, from the state of a key: the boulders that never move in it, its states still to look at by
      # their turn, those told already, the turn it is at, one with a way known put back (spare) with its key, and the tiles
      # it has looked at.
      Hunt = Struct.new(:key, :stay, :open, :told, :turn, :spare, :spent)

      # The search for a goal from a state, the one left there or a new one; nil where the player could not get to the
      # goal with every boulder that can be pushed gone.
      def hunting(goal, key, rocks, from, broken)
        return goal.hunt if goal.hunt && goal.hunt.key == key
        loose = loosened(goal, rocks, from, broken)
        first = Node.new(rocks, from, broken, nil, nil, 0, 0)
        goal.hunt = loose && Hunt.new(key, rocks.reject { |t| loose[t] }, [[first]], {}, 0, nil, 0)
      end

      # Goes on with a best-first search over the states, each looked at as its turn comes: the pushes made, those a goal
      # takes to be left at its weight, and what the pushes off the player's way cost. A state with a way known ends it as
      # well, in its own turn or once SOON tiles have found nothing nearer. Answers as plan does, once it has looked at led
      # tiles by the way to the goal and at stop in all; a slice is left (pause) after one state at least.
      def search(goal, hunt, led, stop)
        hunt.stay.each { |t| @fixed[t] = true }
        start = hunt.spent - @looked
        began = @looked
        open = hunt.open
        told = hunt.told
        f = hunt.turn
        while f < open.length
          node = open[f] && open[f].pop
          (f += 1) && next unless node
          spent = start + @looked
          return learnt(goal, *hunt.spare) if hunt.spare && spent > SOON
          if spent > stop || (@until && @looked >= @until && @looked > began)
            open[f].push(node)
            return :unsure if spent > stop
            pause
          end
          lay(node.rocks)
          near = spent > led
          price, ground, broken = look(node.from, node.broken, goal.aim, near)
          price ||= 1 if near
          left = goal.left(self, node.rocks, price)
          key = "#{goal.key(node.rocks)} #{ground} #{broken}"
          real = left && node.made + left * goal.weight + node.aside
          if left == 0 || (goal.known[key] && (node.again || real <= f))
            lift(node.rocks)
            return learnt(goal, node, key)
          elsif left.nil? || told[key] || goal.dead[key]
            lift(node.rocks)
          elsif real > f && !node.again
            node.again = true
            hunt.spare ||= [node, key] if goal.known[key]
            lift(node.rocks)
            (open[real] ||= []).push(node)
          else
            told[key] = true
            node.key = key
            node.broken = broken
            low = opened(goal, node, left, open)
            lift(node.rocks)
            f = low if low && low < f
          end
        end
        told.each_key { |k| goal.dead[k] = true }
        goal.hunt = nil
        :none
      ensure
        hunt.stay.each { |t| @fixed[t] = nil }
        hunt.turn = f
        hunt.spent = start + @looked
      end

      # Puts in the queue the states a push leads to from the one looked at last; answers the lowest price among them.
      def opened(goal, node, left, open)
        on = goal.aim ? on_way : nil
        lowest = nil
        node.rocks.each_with_index do |t, i|
          next if @fixed[t] || !goal.moves?(i)
          side = node.aside + (on.nil? || on[t] == ON ? 0 : (on[t] ? NEAR : FAR))
          guess = on.nil? || on[t] == ON ? [left - 1, on ? 1 : 0].max : left
          f = node.made + 1 + guess * goal.weight + side
          4.times do |k|
            next unless push?(t, k, node.broken)
            rocks, broken = pushed(node.rocks, i, k, node.broken)
            from = @behind[t * 4 + k]
            (open[f] ||= []).push(Node.new(rocks, from, broken, node, [t, k, rocks[i]], node.made + 1, side))
            lowest = f if lowest.nil? || f < lowest
          end
        end
        lowest
      end

      # The boulders on the way last looked at (ON) and those they would be pushed against or from (BESIDE), by tile.
      def on_way
        on = {}
        t = @end
        while t
          on[t] = ON if @rock[t]
          t = @back[t]
        end
        on.keys.each do |at|
          4.times do |k|
            [@rolls[at * 4 + k], @behind[at * 4 + k]].each { |by| on[by] ||= BESIDE if by && @rock[by] }
          end
        end
        on
      end

      # Keeps the next push of every state on the way found to a node; answers the first one's.
      def learnt(goal, node, key)
        goal.hunt = nil
        ahead = goal.known[key]
        while node.was
          t, k, to = node.push
          run = ahead && ahead[0] == to && ahead[1] == k ? ahead[2] + 1 : 1
          node = node.was
          ahead = goal.known[node.key] = [t, k, run]
        end
        ahead
      end

      # The boulders that could ever move, by tile, each one that can taken for gone; nil where the player could not walk
      # to the goal even so.
      def loosened(goal, rocks, from, broken)
        going = {}
        rocks.each_with_index { |t, i| (k = trying(i, broken)) && going[t] = @rolls[t * 4 + k] }
        stays = {}
        rocks.each_with_index { |t, i| stays[t] = goal.moves?(i) }
        loose = {}
        here = { from => true }
        todo = [from]
        more = true
        while more
          while (t = todo.pop)
            @looked += 1
            next if @doors[t] && t != from
            k = t * 4
            stop = k + 4
            while k < stop
              to = @steps[k]
              if to && !here[to] && !stays.key?(to) && !(@hops[k] && stays.key?(@hops[k]))
                here[to] = true
                todo.push(to)
              end
              k += 1
            end
          end
          freed = stays.keys.select do |at|
            (going[at] && !stays.key?(going[at])) ||
              (stays[at] && (0..3).any? { |k| here[@behind[at * 4 + k]] && (to = @rolls[at * 4 + k]) && !stays.key?(to) })
          end
          more = !freed.empty?
          freed.each do |at|
            stays.delete(at)
            loose[at] = true
          end
          todo = here.keys if more
        end
        !goal.walked? || goal.aim.keys.any? { |t| here[t] } ? loose : nil
      end
    end
  end
end
