module PokeAccess
  module Routes
    module Pushes
      # The way to push one piece, moving no other, into its box (RockGoal): a search over where the piece stands and the
      # side the player last pushed it from, the player walking round it between pushes, estimated by the pushes left
      # (RockGoal#own_bound). Far fewer states than one that counts every tile the player walks, which a slow game's Ruby
      # never finishes. The plan found has the fewest pushes of those that take the walks it looked at (planned); they are
      # kept, so each one after the first only has to be walked to and none undoes another.
      class Solo
        # The most tiles a walk round the piece looks at: near it, or all the floor.
        NEAR = 60
        FAR_OFF = 3000
        # What a push weighs against the presses walked, more than any plan walks: these only choose among plans of as few
        # pushes. And what each push left is taken to weigh, with two presses walked, so that the plan furthest on goes first.
        PUSH = 100_000
        LEAST = 100_002

        @kept = nil
        class << self
          attr_accessor :kept
        end

        # The way to goal's next push, walked to as a route on foot goes (Planner.walk): [steps, gate, whether the plan's
        # pushes are as few as can be (fewest?)]; :none when no push of the piece alone gets it there, nil when this cannot
        # tell.
        def self.route(goal)
          return nil unless goal.solo?
          solo = new(goal.afresh)
          few = false
          list = PokeAccess::World::Probe.lend_through([goal.info[0]]) do
            found = solo.planned
            few = solo.fewest?(found.length) if found
            found
          end
          return solo.sure_no? ? :none : nil unless list
          way = solo.known
          way && way.push(few)
        end

        # The next push of the plan kept for goal, as route has it, or nil (known).
        def self.resumed(goal)
          return nil unless kept && goal.solo?
          PokeAccess::Pathfinder.searching { new(goal).known }
        end

        # Forgets the pushes kept (another map).
        def self.forget; @kept = nil; end

        def initialize(goal)
          @goal = goal
          @ev = goal.info[0]
          @memo = {}
          @steps = {}
          @walks = {}
          @warped = false
          @whole = false
          @lvl = PokeAccess::Pathfinder.bridge_level
        end

        # The next push of the plan kept, while the piece stands where that plan had it and the push can be walked to;
        # nil otherwise. Of a tile the plan has it on more than once, the last push that can be walked to.
        def known
          k = Solo.kept
          return nil unless k && k[0] == name
          dirs = k[1].select { |x, y, _d| x == @ev.x && y == @ev.y }.map { |push| push[2] }.reverse.uniq
          dirs.each do |dir|
            way = step(dir)
            return way if way
          end
          nil
        end

        # Plans the pushes afresh and keeps them; nil when none are found. Looked for first from the sides of the piece the
        # player comes to soon, a plan that is not of as few pushes as can be (fewest?) giving way to one from every side
        # they can get to if there is time for it, and with no plan so, by walks round the piece as long as they take.
        def planned
          list = pushes(NEAR, NEAR)
          list = pushes(NEAR, FAR_OFF) || list if @own_cut && going_on? && !(list && fewest?(list.length))
          list ||= pushes(FAR_OFF, FAR_OFF) if going_on?
          Solo.kept = list && [name, list]
          list
        end

        # True while a plan may yet be found: some push was left unlooked at, and there is time.
        def going_on?; !@whole && !PokeAccess::Pathfinder.limits.time_spent?; end

        # RockGoal#fewest? of the goal the plan is for.
        def fewest?(n); @goal.fewest?(n); end

        # True when no push gets the piece there: the search looked at every one, on a map of a single floor, and nothing
        # else there lets the player through somewhere.
        def sure_no?
          fx = Effects
          @whole && !@goal.pulled? && fx.boulder_index.length == 1 && fx.gate_index.empty? && fx.act_index.empty? &&
            !Moves.map_scan[2] && !Moves.assist_here? && !PokeAccess::World::Lens.assisting?
        end

        # What a plan kept answers for: the piece, its box and the map.
        def name; [$game_map.map_id, @ev.id, @goal.box]; end

        # The walk to the push along dir (a DIRS step) and that push, or nil when it cannot be made now, or only by a
        # transfer (walked_to).
        def step(dir)
          bx = @ev.x
          by = @ev.y
          return nil unless pushable?(bx, by, dir)
          way = Planner.walk(bx - dir[0], by - dir[1], true)
          return nil unless way.status == :found && way.route.warps.empty?
          [way.route, Pushes.gate_of(@goal.info, bx, by)]
        end

        # The pushes into the box from where the piece stands, as [x, y, DIRS step], the walks round it looking at cap
        # tiles at most, and the player's own to it at own past the last side they came to; nil when none is found, with
        # @whole true when every push was looked at (not when time ran out).
        def pushes(cap, own)
          @cap = cap
          @own = own
          @own_cut = false
          @whole = !@warped
          pf = PokeAccess::Pathfinder
          price = 1 + pf::GATE_COST
          start = [@ev.x, @ev.y, nil]
          best = { start => 0 }
          came = {}
          done = {}
          heap = []
          pf.heap_push(heap, [0, 0, start])
          until heap.empty?
            if pf.limits.time_spent?
              @whole = false
              return nil
            end
            st = pf.heap_pop(heap)[2]
            next if done[st]
            done[st] = true
            return traced(came, st) if @goal.manhattan(st[0], st[1]) == 0
            reached(st).each do |dir, walked|
              nst = [st[0] + dir[0], st[1] + dir[1], dir]
              cost = best[st] + walked + PUSH
              next if done[nst] || (best[nst] && best[nst] <= cost)
              left = @goal.own_bound([[@goal.rock, nst[0], nst[1], false]])
              next if left >= FAR
              best[nst] = cost
              came[nst] = st
              pf.heap_push(heap, [cost + left / price * LEAST, best.size, nst])
            end
          end
          nil
        end

        # The pushes that led to st, in order, as [the piece's x, y before it, DIRS step].
        def traced(came, st)
          out = []
          while (from = came[st])
            out.unshift([from[0], from[1], st[2]])
            st = from
          end
          out
        end

        # The pushes the piece takes from st (its tile and the last push) that the player gets round to, as [DIRS step,
        # presses walked], kept once the walk has nothing more to look at. A push leaves the player where they made it, two
        # tiles behind the piece.
        def reached(st)
          return @walks[st] if @walks.key?(st)
          x, y, last = st
          wanted = {}
          DIRS.each { |dir| wanted[[x - dir[0], y - dir[1]]] = dir if pushable?(x, y, dir) }
          from = last ? [x - last[0] * 2, y - last[1] * 2] : [$game_player.x, $game_player.y]
          out, cut = walked_to([x, y], from, wanted, last.nil?)
          @whole = false if cut || @warped
          @own_cut = true if cut && last.nil?
          @walks[st] = out unless cut
          out
        end

        # How far from is from each tile of wanted (tile => DIRS step) with the piece on rock, as [[DIRS step, presses],
        # ...], and whether the walk was cut: each press the move the game makes of it (Moves.step), looking at as many
        # tiles as pushes gives at most, those of the player's own walk (own) counted from the last of wanted it came to,
        # and taking no transfer, as the piece may not be left as it was; what is left out for either makes the search no
        # proof (@whole).
        def walked_to(rock, from, wanted, own)
          out = []
          left = {}
          wanted.each { |t, dir| left[Routes.pkey(t[0], t[1])] = dir }
          stone = Routes.pkey(rock[0], rock[1])
          start = Routes.pkey(from[0], from[1])
          dist = { start => 0 }
          queue = [[from[0], from[1], @lvl, start]]
          cap = own ? FAR_OFF : @cap
          head = 0
          while head < queue.length && !left.empty?
            return [out, true] if dist.size > cap
            x, y, lvl, t = queue[head]
            head += 1
            if (dir = left.delete(t))
              out.push([dir, dist[t]])
              cap = [dist.size + @own, FAR_OFF].min if own
            end
            DIRS.each do |step|
              to = pressed(x, y, t, lvl, step, rock)
              next if to.nil?
              n = Routes.pkey(to.x, to.y)
              next if dist[n] || n == stone
              if to.warp
                @warped = true
                next
              end
              dist[n] = dist[t] + to.presses
              queue.push([to.x, to.y, to.level, n])
            end
          end
          [out, false]
        end

        # The move a press from (x,y), key t, at level lvl along dir makes with the piece on rock (Moves.step), or nil. A
        # plain step, and a way that is shut, are the same wherever the piece is, and are kept.
        def pressed(x, y, t, lvl, dir, rock)
          pf = PokeAccess::Pathfinder
          kept = (@steps[lvl] ||= {})
          k = t * 10 + dir[2]
          return kept[k] if kept.key?(k)
          pf.use_level(lvl)
          s = Moves.step(x, y, lvl, dir, pf.replay_mode)
          same = s ? s.kind == :walk && !s.warp && s.x == x + dir[0] && s.y == y + dir[1] : !PokeAccess::World::Terrain.ice?(x + dir[0], y + dir[1])
          return kept[k] = s if same
          Moves.with_rocks(lambda { |tx, ty| tx == rock[0] && ty == rock[1] }) { Moves.step(x, y, lvl, dir, pf.replay_mode) }
        end

        # True when the player, stood behind the piece on (x, y), pushes it along dir as any push is told (Pushes.pushes?),
        # nothing but the piece lent through.
        def pushable?(x, y, dir)
          k = [x, y, dir[2]]
          return @memo[k] if @memo.key?(k)
          sx = x - dir[0]
          sy = y - dir[1]
          rock = @goal.rock
          @memo[k] = !PokeAccess::World::Probe.landing(sx, sy).nil? &&
                     Pushes.pushes?(sx, sy, dir, rock, [[rock, x, y, false]], Effects.push_pieces)
        end
      end
    end
  end
end

PokeAccess::Caches.register(:push_solo) { PokeAccess::Routes::Pushes::Solo.forget }
