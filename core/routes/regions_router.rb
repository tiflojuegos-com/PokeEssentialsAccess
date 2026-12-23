module PokeAccess
  module Routes
    # The regions as a router (path_algorithm :regions, the default): once every state is walked, an A* over the moves
    # the walk kept, priced by the route style as the search prices its own, without asking the engine. The same moves
    # give the fewest presses from the player to any tile (presses_to), which the locator orders by, and what the search
    # that moves boulders starts from: the presses from any tile to its goal (presses_back) and how far boulders that
    # can move let the player get (past_boulders).
    class Regions
      # The index in DIRS of each direction.
      DIR_INDEX = DIRS.inject({}) { |h, s| h[s[2]] = DIRS.index(s); h }
      NONE = [].freeze
      # The states a route takes with the estimate it is given before it counts the presses left (rest_to), and those it
      # takes looking for the best of its style before it hurries: the presses left then weigh WEIGHT times.
      GUESSED = 500
      EXACT = 3000
      WEIGHT = 2

      # The route to goal by cost and est over the regions walked with the moves of mode, as a SearchResult replayed to
      # check it ends on goal. When it ends elsewhere, for someone who walks about and stands in its way now (standing), the
      # route round them all, or no way: with one who fills the only passage, no search has to go over the map to tell so.
      # nil, for the search to answer, when the router cannot tell or a route ends elsewhere still (a boulder the regions
      # let through).
      def self.searched(goal, cost, mode, est)
        variant = VARIANTS.keys.find { |v| VARIANTS[v][0] == mode }
        return nil unless variant
        reg = self.for(variant)
        taken = 0
        [nil, true].each do |round|
          shut = round && standing
          return nil if round && shut.empty?
          route, n, g = round && !reg.way_round?(goal, shut) ? [:none, 0] : reg.route(goal, est, cost, shut)
          return nil unless route
          taken += n
          return(reg.sure_no? ? SearchResult.new(:exhausted, nil, taken, :regions) : nil) if route == :none
          return SearchResult.new(:found, route, taken, :regions, g) if ends?(route, goal, mode)
        end
        nil
      end

      # Whether route, replayed from the player with the moves of mode as the engine lets them now, ends on goal.
      def self.ends?(route, goal, mode)
        return true if route.empty?
        last = Moves.trace($game_player.x, $game_player.y, PokeAccess::Pathfinder.bridge_level, route, mode).last
        last && (goal.hit?(last.x, last.y, nil, last.level) || (last.entry && last.entry == goal.entry)) ? true : false
      end

      # The tiles (pkey => true) of those the regions take for no wall (lendable_walkers) and the engine does now, as they are
      # not lent through.
      def self.standing
        events = PokeAccess::World::Events
        lendable_walkers.inject({}) do |h, ev|
          events.stopped(events.tiles_of(ev), (ev.name rescue nil)).each do |x, y|
            h[Routes.pkey(x, y)] = true unless PokeAccess::World::Probe.lent_at?(x, y)
          end
          h
        end
      end

      # The route from the player's state to goal by cost and est, as [route, states taken, cost], route :none when
      # there is none; nil when the regions cannot tell. A long one is steered by the presses left (GUESSED), and past
      # EXACT it may take more turns than it needs, in the shortest style never more presses. Its states close, prune and
      # pay the tiles they cross (Moves.costed?) as Search.run's, so costs match, and a move onto the goal's entry ends a
      # route as there (Search.pressed prices the press through a doorway after its end). No move of it lands on a tile of
      # shut (pkey => true).
      def route(goal, est, cost, shut = nil)
        return nil if @dropped || !done? || $game_player.nil?
        pf = PokeAccess::Pathfinder
        src = @id[pf.skey($game_player.x, $game_player.y, pf.bridge_level)]
        return nil unless src
        out = moves_out
        enter = entering(goal.entry)
        priced = Moves.costed?
        unit = cost.turn_unit
        start = src * 5 + 4
        least = { start => 0 }
        came = {}
        closed = {}
        settled = {}
        heap = []
        taken = 0
        rest = nil
        weight = 1
        pf.heap_push(heap, [cost.least(presses_left(goal, est, src)), 0, start])
        until heap.empty?
          cur = pf.heap_pop(heap)
          g = -cur[1]
          s = cur[2]
          next if closed[s] || g > least[s]
          return [path_back(came, s), taken, g] if s < 0
          i = s / 5
          seen = settled[i]
          next if seen && g >= seen + unit
          closed[s] = true
          first = seen.nil? || g < seen
          if first
            taken += 1
            settled[i] = g
            if taken == GUESSED || taken == EXACT
              rest ||= rest_to(goal)
              weight = WEIGHT if taken == EXACT
              heap = reordered(heap, rest, cost, weight)
            end
          end
          t = @keys[i] >> 2
          x = t / PKEY_STRIDE
          y = t % PKEY_STRIDE
          from = s % 5
          if goal.hit?(x, y, nil, (@keys[i] & 2) == 0 ? 0 : pf::FLOOR)
            d = goal.press(x, y)
            return [path_back(came, s), taken, g] unless d
            b = DIR_INDEX[d]
            ng = g + cost.step(1, from != 4 && from != b, false, 0)
            if least[-1].nil? || ng < least[-1]
              least[-1] = ng
              came[-1] = [s, b, 0, false]
              pf.heap_push(heap, [ng, -ng, -1])
            end
          end
          ins = enter[i]
          e = 0
          while ins && e < ins.length
            b = ins[e]; presses = ins[e + 1]; j = ins[e + 2]
            e += 3
            next unless first || b == from
            tj = @keys[j] >> 2
            extra = priced ? Moves.crossed_extra(x, y, tj / PKEY_STRIDE, tj % PKEY_STRIDE, DIRS[b], @keys[j] & 1, true) : 0
            ng = g + cost.step(presses, from != 4 && from != b, false, extra)
            next unless least[-1].nil? || ng < least[-1]
            least[-1] = ng
            came[-1] = [s, b, presses, false]
            pf.heap_push(heap, [ng, -ng, -1])
          end
          specials = out[i]
          k = 0
          last = specials ? 4 + specials.length : 4
          while k < last
            if k < 4
              b = k
              k += 1
              next if (@mask[i] & (1 << b)) == 0 || !(first || b == from)
              j = @step[i * 4 + b]
              presses = 1
              warp = false
              landed = false
              pick = nil
              gated = false
            else
              j, b, presses, warp, landed, pick, gated = specials[k - 4]
              k += 1
              next unless first || b == from
            end
            ns = j * 5 + b
            next if closed[ns] || (shut && shut[@keys[j] >> 2])
            extra = 0
            if priced
              tj = @keys[j] >> 2
              extra = Moves.crossed_extra(x, y, tj / PKEY_STRIDE, tj % PKEY_STRIDE, DIRS[b], @keys[j] & 1, landed)
            end
            ng = g + cost.step(presses, from != 4 && from != b, gated, extra)
            s2 = settled[j]
            next if s2 && ng >= s2 + unit
            old = least[ns]
            next unless old.nil? || ng < old
            left = rest ? rest[j] : presses_left(goal, est, j)
            next unless left
            least[ns] = ng
            came[ns] = pick ? [s, b, presses, warp, pick] : [s, b, presses, warp]
            pf.heap_push(heap, [ng + weight * cost.least(left), -ng, ns])
          end
        end
        [:none, taken, nil]
      end

      # Whether the player gets to goal with no move landing on a tile of shut (pkey => true): every state gone to in turn,
      # with no prices, far cheaper than the route that looks for it in vain.
      def way_round?(goal, shut)
        src = root
        return true unless src
        out = moves_out
        ends = entering(goal.entry)
        aims = goal.tiles.inject({}) { |h, t| h[Routes.pkey(t[0], t[1])] = true; h }
        seen = Array.new(@keys.length)
        seen[src] = true
        queue = [src]
        k = 0
        while k < queue.length
          i = queue[k]
          k += 1
          return true if ends[i] || aims[@keys[i] >> 2]
          m = @mask[i]
          b = 0
          while b < 4
            j = (m & (1 << b)) == 0 ? nil : @step[i * 4 + b]
            b += 1
            next if j.nil? || seen[j] || shut[@keys[j] >> 2]
            seen[j] = true
            queue.push(j)
          end
          (out[i] || NONE).each do |mv|
            j = mv[0]
            next if seen[j] || shut[@keys[j] >> 2]
            seen[j] = true
            queue.push(j)
          end
        end
        false
      end

      # The presses left to goal from each state the walk reached, by state index (nil with no way there), which no
      # estimate betters.
      def rest_to(goal)
        spread(links(true), states_on(goal.tiles), EMPTY, 0, entry_presses(goal.entry))
      end

      # The frontier of route ordered afresh by the presses left (rest) weighed, the states with no way to the goal left
      # out.
      def reordered(heap, rest, cost, weight)
        out = []
        heap.each do |_f, back, s|
          left = s < 0 ? 0 : rest[s / 5]
          PokeAccess::Pathfinder.heap_push(out, [weight * cost.least(left) - back, back, s]) if left
        end
        out
      end

      # The fewest presses from the player's state to any of tiles (on either bridge level), or onto entry's tile by a
      # move that is taken on elsewhere (entering), by the walk's moves; nil where the walk reached none of them, or
      # while the regions cannot tell (see presses_from_player).
      def presses_to(tiles, entry = nil)
        return Regions.for(@variant).presses_to(tiles, entry) if @dropped
        best = presses_from_player
        return nil unless best
        got = states_on(tiles).map { |i| best[i] }.compact.min
        entry_presses(entry).each do |i, p|
          got = best[i] + p if best[i] && (got.nil? || best[i] + p < got)
        end
        got
      end

      # The fewest presses from the player's state to each state the walk reached, by state index (nil if unreached),
      # after walking on within the allowance, kept while the walk and the player's state stand; nil if it cannot tell.
      def presses_from_player
        src = root
        return nil unless src
        ask unless done?
        return nil unless done?
        key = [@version, src]
        return @dist if @dist_key == key
        @dist_key = key
        @dist = spread(links(false), [src], {}, 0)
      end

      # The fewest presses from the player's state to each tile the walk reached (on either bridge level), by tile key
      # (Routes.pkey), for a question about many tiles at once; nil while the regions cannot tell (presses_from_player).
      def presses_by_tile
        return Regions.for(@variant).presses_by_tile if @dropped
        best = presses_from_player
        return best && @by_tile if best.nil? || @by_tile_of.equal?(best)
        @by_tile_of = best
        @by_tile = {}
        best.each_with_index do |d, i|
          k = d && @keys[i] >> 2
          @by_tile[k] = d if k && (@by_tile[k].nil? || d < @by_tile[k])
        end
        @by_tile
      end

      # The fewest presses from each state the walk reached to any of tiles, or onto entry's tile by a move that is
      # taken on elsewhere (entering), by state key, along its moves taken backward; stepping onto a tile of dear costs
      # price more, or with no price is not done. A state with no way there is FAR once a whole walk tells so
      # (sure_no?), else left out. nil while the regions cannot tell.
      def presses_back(tiles, dear, price, entry = nil)
        return Regions.for(@variant).presses_back(tiles, dear, price, entry) if @dropped
        return nil unless root
        ask unless done?
        return nil unless done?
        none = sure_no? ? FAR : nil
        best = spread(links(true), states_on(tiles), dear, price, entry_presses(entry))
        out = {}
        best.each_index do |i|
          d = best[i] || none
          out[@keys[i]] = d if d
        end
        out
      end

      # Goes from the player's state along the walk's moves, the boulders of rocks (by tile key) walls but for those in
      # open: nil once on one of tiles or a state that steps onto entry's tile (entering), else the boulders it saw could
      # move, by tile key. The block says whether boulder rock moves from (x,y) along dir; with grow, one that does joins
      # open and the way goes on past it.
      def past_boulders(tiles, rocks, open, grow, entry = nil)
        pf = PokeAccess::Pathfinder
        goals = {}
        states_on(tiles).each { |i| goals[i] = true }
        entering(entry).each_key { |i| goals[i] = true }
        sides = boulder_sides(rocks)
        specials = moves_out
        src = root
        seen = { src => true }
        stack = [src]
        bumped = {}
        movable = {}
        until stack.empty?
          i = stack.pop
          return nil if goals[i]
          t = @keys[i] >> 2
          shut = 0
          (sides[t] || NONE).each do |rock, way|
            next if open[rock]
            shut |= 1 << way
            (bumped[rock] ||= []).push(i)
            next if movable[rock] || !block_given?
            pf.use_level(@levels[i])
            next unless yield(rock, t / PKEY_STRIDE, t % PKEY_STRIDE, DIRS[way])
            movable[rock] = true
            next unless grow
            open[rock] = true
            stack.concat(bumped[rock])
          end
          b = 0
          while b < 4
            if (@mask[i] & (1 << b)) != 0 && (shut & (1 << b)) == 0
              j = @step[i * 4 + b]
              unless seen[j]
                seen[j] = true
                stack.push(j)
              end
            end
            b += 1
          end
          (specials[i] || NONE).each do |to, way, _presses, _warp|
            next if seen[to] || (shut & (1 << way)) != 0
            tile = @keys[to] >> 2
            next if rocks[tile] && !open[tile]
            seen[to] = true
            stack.push(to)
          end
        end
        movable
      end

      # The tile beside each of the boulders of rocks and the way to it from there: tile key => [[boulder's key, index in
      # DIRS], ...].
      def boulder_sides(rocks)
        out = {}
        rocks.each_key do |rock|
          x = rock / PKEY_STRIDE
          y = rock % PKEY_STRIDE
          DIRS.each_index { |b| (out[Routes.pkey(x - DIRS[b][0], y - DIRS[b][1])] ||= []).push([rock, b]) }
        end
        out
      end

      # The states the walk reached on tiles (on either bridge level), as indices.
      def states_on(tiles)
        pf = PokeAccess::Pathfinder
        out = []
        tiles.each do |x, y|
          pf::LEVELS.each do |l|
            i = @id[pf.skey(x, y, l)]
            out.push(i) if i
          end
        end
        out
      end

      # The fewest presses along links from the states of first, and those of later (index => presses) from as many, to
      # each state, by state index (nil if unreached); going on from a state on a tile of dear costs price more, or with
      # no price ends there.
      def spread(links, first, dear, price, later = EMPTY)
        best = Array.new(@keys.length)
        first.each { |i| best[i] = 0 }
        buckets = [first]
        later.each do |i, d|
          next if best[i] && best[i] <= d
          best[i] = d
          (buckets[d] ||= []).push(i)
        end
        d = 0
        while d < buckets.length
          list = buckets[d]
          k = 0
          while list && k < list.length
            i = list[k]
            k += 1
            next unless best[i] == d
            adj = links[i]
            next unless adj
            held = dear[@keys[i] >> 2]
            next if held && price.nil?
            base = held ? d + price : d
            e = 0
            while e < adj.length
              j = adj[e]
              nd = base + adj[e + 1]
              e += 2
              next unless best[j].nil? || nd < best[j]
              best[j] = nd
              (buckets[nd] ||= []).push(j)
            end
          end
          d += 1
        end
        best
      end

      # The moves by state index as [state, presses, ...]: those out of each state, or with back those into it; kept
      # while the walk stands.
      def links(back)
        unless @links_version == @version
          @links_version = @version
          @links = {}
        end
        @links[back] ||= begin
          out = Array.new(@keys.length)
          @keys.each_index do |i|
            b = 0
            while b < 4
              if (@mask[i] & (1 << b)) != 0
                j = @step[i * 4 + b]
                (out[back ? j : i] ||= []).push(back ? i : j, 1)
              end
              b += 1
            end
          end
          m = @moves
          k = 0
          while k < m.length
            (out[back ? m[k + 1] : m[k]] ||= []).push(back ? m[k] : m[k + 1], m[k + 3])
            k += 5
          end
          out
        end
      end

      # The fewest presses from state i to goal the estimate allows (0 with none).
      def presses_left(goal, est, i)
        return 0 if est.nil?
        t = @keys[i] >> 2
        x = t / PKEY_STRIDE
        y = t % PKEY_STRIDE
        est.is_a?(Bound) ? est.at(x, y) : (goal.bound(x, y) + est - 1) / est
      end

      # The moves other than plain steps, by the state they leave: i => [[to, index in DIRS, presses, transfer, landed
      # without a walk, the menu option it takes or nil, assisted], ...], kept while the walk stands.
      def moves_out
        return @moves_out if @moves_out_version == @version
        out = {}
        m = @moves
        k = 0
        while k < m.length
          (out[m[k]] ||= []).push([m[k + 1], DIR_INDEX[m[k + 2]], m[k + 3], (m[k + 4] & 1) == 1, (m[k + 4] & 2) != 0,
                                   @picks[k], (m[k + 4] & 4) != 0])
          k += 5
        end
        @moves_out_version = @version
        @moves_out = out
      end

      # The key presses back to state s along came, with the transfers on the way as its rooms and warps, and the menu
      # options it takes as its choices.
      def path_back(came, s)
        path = PokeAccess::Pathfinder::Route.new
        tails = []
        picks = []
        while (link = came[s])
          tails.push(path.length) if link[3]
          picks.push([path.length, link[4]]) if link[4]
          link[2].times { path.unshift(DIRS[link[1]][2]) }
          s = link[0]
        end
        path.rooms = tails.length
        path.warps = tails.reverse.map { |tail| path.length - tail - 1 }
        path.choices = Search.choices_at(picks, path.length) unless picks.empty?
        path
      end
    end
  end
end
