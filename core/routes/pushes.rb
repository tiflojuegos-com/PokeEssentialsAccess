module PokeAccess
  module Routes
    # Routes that move boulders out of the way, cut at their first push, pull or other assisted step: a search over
    # where the player stands and where each moved boulder was left, a state packed into one Integer. Boulders move as
    # the game would move them: a push of one tile (on over ice where they slide), a pull, or a long push that sends
    # them off, the last the boulder makes if it sets anything that stays (Effects.push_facet).
    module Pushes
      # How many boulders a route may move with the puzzle assist on, and how many states it may look at.
      LIMIT = 12
      NODES = 8000
      # By effort, how many times a search's tiles (astar_max) it may look at, and for how many seconds: the states of a slow
      # game's Ruby would hold the game for seconds.
      WIDER = 4
      SECONDS = 0.5
      # What part of a search's budget, one in so many, the one that holds a way against what stands gets (held), when the way
      # it has already may be begun.
      FIRM_SHARE = 4
      # How many states are looked at first for a piece that can be pulled too (soon): so few that any machine looks at them
      # all.
      SHORT = 300
      # How far from where a boulder starts, in tiles and in line with it, an obstacle is remembered once cleared (firmly).
      NEAR = 2
      # How many states a search stays exact for, the cheapest plan first, and what the estimate weighs past them against
      # the presses already made: a hard room's route comes in far fewer states, a little longer at times.
      EXACT = 500
      WEIGHT = 3
      # What facing a boulder with a short press that must not push it adds to a pull's price.
      TAP_COST = 3
      # The bits a moved boulder takes in a packed state: its starting tile's key over the key of where it is now, with
      # whether it is spent.
      BITS = 32
      # Where a state has a boulder a long push left stopping nobody: off any map, its key within BITS.
      GONE = [9999, 9999]

      # A goal for the player estimated by the presses left walking (Regions#presses_back), and as goal has it on a state
      # the walk does not tell.
      class WalkedGoal
        def initialize(goal, left)
          @goal = goal
          @left = left
        end

        def hit?(x, y, moved = nil, lvl = nil); @goal.hit?(x, y, moved, lvl); end

        def entry; @goal.entry; end

        def floor; @goal.floor; end

        def floor_ok?(lvl); @goal.floor_ok?(lvl); end

        def bound(x, y, moved = nil, lvl = nil)
          @left[PokeAccess::Pathfinder.skey(x, y, lvl)] || @goal.bound(x, y, moved)
        end
      end

      # A goal for a boulder rather than the player: the one starting on (x, y) (rock its tile's key, info its
      # boulder_index entry) inside the box [x0, y0, x1, y1], and each of others, events its pushes move along as [key
      # of its tile, its box, x, y], inside its own; estimated off a field walked back from the box (the Manhattan
      # distance where it was cut, FAR for no way), with others by the pushes all of them need (Pairs).
      class RockGoal
        FIELD_CAP = 4000

        def initialize(rock, x, y, box, info = nil, others = [])
          @rock = rock
          @x = x
          @y = y
          @box = box
          @info = info
          @others = others
        end

        # The boulder's key, its box and its boulder_index entry.
        attr_reader :rock, :box, :info

        # The same goal with nothing of it walked yet: what it keeps (field, pairs) holds only for the events lent through
        # as it was walked.
        def afresh; RockGoal.new(@rock, @x, @y, @box, @info, @others); end

        # True for a boulder a push moves a tile and no more, alone: what Solo plans.
        def solo?
          return false unless @info && @others.empty?
          [6, 7, 8].all? { |i| @info[i].nil? } && !Pushes.sliding?
        end

        # True for a boulder that can be pulled as well.
        def pulled?; @info && @info[3] ? true : false; end

        # No tile a move steps onto ends it (Goal#entry): its end is where the boulder is.
        def entry; nil; end

        # The boulder's place is got to on either floor (Goal#floor).
        def floor; nil; end

        def floor_ok?(_lvl); true; end

        # True when the boulder, where the moved boulders have it, is inside the box, and so is each of the others.
        def hit?(_cx, _cy, moved = [], _lvl = nil)
          bx, by = where(moved)
          manhattan(bx, by) == 0 && @others.all? { |k, box, x, y| off_box(box, *placed(k, x, y, moved)) == 0 }
        end

        # The fewest presses the pushes and pulls into the boxes may take from where the moved boulders have them: the
        # boulder's (own_bound); with others, the pushes all of them need (Pairs), else at least a push for each tile an
        # other is still off its box.
        def bound(cx, cy, moved = [], _lvl = nil)
          return own_bound(moved) if @others.empty?
          price = 1 + PokeAccess::Pathfinder::GATE_COST
          n = pairs ? pairs.left(positions(moved), cx, cy) : nil
          return FAR if n == Pairs::NEVER
          return n * price if n
          own = own_bound(moved)
          return own if own >= FAR
          @others.inject(own) { |b, (k, box, x, y)| [b, off_box(box, *placed(k, x, y, moved)) * price].max }
        end

        # Where the boulder and each of the others stand as the moved boulders have them, in that order.
        def positions(moved)
          [where(moved)] + @others.map { |k, _b, x, y| placed(k, x, y, moved) }
        end

        # The boulder and the others as Pairs takes them, each [key of its tile, event, its Effects.push_pieces entry,
        # x, y, box]; nil when one is not among the pieces.
        def members
          pieces = Effects.push_pieces
          out = [[@rock, @info[0], @info, @x, @y, @box]]
          @others.each { |k, box, x, y| out.push(pieces[k] ? [k, pieces[k][0], pieces[k], x, y, box] : nil) }
          out.include?(nil) ? nil : out
        end

        # The pushes the boulder and the others need (Pairs), walked once with every piece lent through; nil where it
        # cannot tell.
        def pairs
          return (@pairs == false ? nil : @pairs) unless @pairs.nil?
          group = @info && !@others.empty? ? members : nil
          pieces = Effects.push_pieces.values.map { |r| r[0] }
          pl = $game_player
          p = group ? PokeAccess::World::Probe.lend_through(pieces) { Pairs.new(group, pl.x, pl.y) } : nil
          @pairs = p && !p.unknown? ? p : false
          @pairs || nil
        end

        # The boulder's own share of bound: FAR for one spent out of the box or where the field, walked whole, has no
        # way; one push's price where a push may take it any number of tiles past what the field tells (field).
        def own_bound(moved)
          bx, by = where(moved)
          m = manhattan(bx, by)
          return 0 if m == 0 || @info.nil?
          return FAR if spent?(moved)
          n = field(Routes.pkey(bx, by))
          price = 1 + PokeAccess::Pathfinder::GATE_COST
          return price if @far_pushes
          return n * price if n
          @field_cut ? m * price : FAR
        end

        # True when no plan of pushes and pulls gets it there in fewer than n of them (own_bound).
        def fewest?(n); n * (1 + PokeAccess::Pathfinder::GATE_COST) <= own_bound([]); end

        # The tile's Manhattan distance to the box.
        def manhattan(bx, by); off_box(@box, bx, by); end

        # The Manhattan distance from (bx, by) to box.
        def off_box(box, bx, by)
          x0, y0, x1, y1 = box
          (bx < x0 ? x0 - bx : (bx > x1 ? bx - x1 : 0)) + (by < y0 ? y0 - by : (by > y1 ? by - y1 : 0))
        end

        # Where the piece starting on (x, y), key k, stands as the moved boulders have it.
        def placed(k, x, y, moved)
          m = (moved || []).find { |e| e[0] == k }
          m ? [m[1], m[2]] : [x, y]
        end

        # The pushes and pulls into the box from the tile of key k, nil where none are known to: walked back from the box as
        # the game moves the boulder (pushed_off?, pulled_off?), a room's whole floor at times, so only as far as that tile
        # and gone on with at the next question. Walked whole at once where something past the tile counts (whole_field?):
        # meeting ice where boulders slide, a cut with slides or long pushes to count, or pushes its page sends further
        # from some tiles (tile_push), sets @far_pushes and bound counts one push.
        def field(k)
          unless @field
            x0, y0, x1, y1 = @box
            @field = {}
            @frontier = []
            (x0..x1).each { |x| (y0..y1).each { |y| @field[Routes.pkey(x, y)] = 0; @frontier.push([x, y]) } }
            @far_pushes = @info[8] ? true : false
            walk_field(whole_field? ? nil : k)
          end
          walk_field(k) unless @frontier.empty? || @field.key?(k)
          @field[k]
        end

        # True where the field is walked whole at once: a slide, a long push or the bridge level a search has the engine at
        # would make of it something else as it goes on.
        def whole_field?
          c = PokeAccess::Pathfinder.context
          Pushes.sliding? || !(@info[6] || {}).empty? || !(c && !c.levels_live && !c.floor)
        end

        # Walks the field on until it tells tile k, whole with k nil: up to FIELD_CAP tiles, and while there is time.
        def walk_field(k)
          terrain = PokeAccess::World::Terrain
          limits = PokeAccess::Pathfinder.limits
          long = @info[6] || {}
          iced = false
          until @frontier.empty? || (k && @field.key?(k))
            if @field.size > FIELD_CAP || limits.time_spent?
              @field_cut = true
              @frontier = []
              break
            end
            tx, ty = @frontier.shift
            here = @field[Routes.pkey(tx, ty)]
            iced ||= terrain.ice?(tx, ty)
            DIRS.each do |dir|
              sent = long[dir[2]]
              ax = tx - (sent ? sent[0] : dir[0]); ay = ty - (sent ? sent[1] : dir[1])
              iced ||= terrain.ice?(ax, ay)
              at = Routes.pkey(ax, ay)
              next if @field.key?(at) || !(pushed_off?(ax, ay, dir, sent, here) || pulled_off?(ax, ay, dir, sent))
              @field[at] = here + 1
              @frontier.push([ax, ay])
            end
          end
          @far_pushes = true if (Pushes.sliding? && (iced || @field_cut)) || (@field_cut && !long.empty?)
        end

        # True when a push along dir takes the boulder off (ax, ay), here pushes from the box where it lands: from behind it,
        # a way its page has, one tile as the game lets it or all a long push sends it, into the box if that is the last the
        # boulder makes (Pushes.movable?), never if it leaves the boulder gone.
        def pushed_off?(ax, ay, dir, sent, here)
          ways = @info[4]
          return false if ways && !ways.include?(dir[2])
          return false if sent && (sent[2] || (!sent[3] && here > 0))
          probe = PokeAccess::World::Probe
          return false unless probe.landing(ax - dir[0], ay - dir[1])
          sent ? true : probe.event_movable?(@info[0], ax, ay, dir[2], [ax, ay, ax - dir[0], ay - dir[1]], !ways.nil?)
        end

        # True when the player can pull the boulder a tile off (ax, ay) along dir, stepping back as Pushes.pull asks it.
        def pulled_off?(ax, ay, dir, sent)
          return false if sent || !@info[3]
          probe = PokeAccess::World::Probe
          tx = ax + dir[0]; ty = ay + dir[1]
          probe.step?(tx, ty, dir[2]) && probe.event_movable?(@info[0], ax, ay, dir[2], [ax, ay, tx + dir[0], ty + dir[1]])
        end

        # True when the moved boulders have this one spent (Pushes.movable?).
        def spent?(moved)
          (moved || []).any? { |e| e[0] == @rock && e[3] }
        end

        # The boulder's tile: where the search moved it, else where it starts.
        def where(moved)
          m = (moved || []).find { |e| e[0] == @rock }
          m ? [m[1], m[2]] : [@x, @y]
        end
      end

      # The way to goal through pushes and pulls, up to the first of them or of another assisted step, as [steps,
      # gate]; nil when there is none within the limits. A player's goal takes what the assisted regions tell, as far as
      # they do: its estimate, and no search at all when no boulder can open the way. What goes away once used stays a
      # wall to it, or the pushes past it would spend the budget that tells there is no way. A way that pushes a boulder
      # onto what still stands is none the game allows, and gives way to one it does (firmly).
      def self.route(goal)
        rocks = Effects.push_pieces
        return nil if rocks.empty?
        return piece_route(goal, rocks) if goal.is_a?(RockGoal)
        walk = goal.is_a?(Goal) && !(PokeAccess::Config.edge_relax rescue false) ? Regions.assisted : nil
        shut = walk && Uses.opening? ? Uses.index : {}
        left = walk && walk.presses_back(goal.tiles, shut, nil, goal.entry)
        PokeAccess::Pathfinder.searching do |limits|
          lent(rocks) do
            next nil if left && sealed?(walk, goal, rocks, shut)
            way = limits.wider(WIDER, SECONDS) { held(goal, rocks, walk, left) }
            way && way[0, 2]
          end
        end
      rescue StandardError => e
        PokeAccess.swallowed(e)
        nil
      end

      # A boulder's own way into its box: by the pushes it makes along with others (follow), by those it makes alone (Solo),
      # else by the search that moves whatever else is in the way. A plan of Solo's once begun is gone on with
      # (Solo.resumed): two searches taking turns could undo each other's moves.
      def self.piece_route(goal, rocks)
        f = follow(goal) || Solo.resumed(goal)
        return f if f
        return either_way(goal, rocks) if goal.pulled?
        f = alone(goal)
        return f == :none ? nil : f[0, 2] if f
        moved(goal, rocks)
      end

      # The way of a boulder that can be pulled too, which may get there by fewer moves than Solo's pushes: a plan of as few
      # moves as can be (RockGoal#fewest?), the search's when it comes to it soon or else Solo's, so that each move leaves
      # one less to make whichever finds the next; with none, the search's, and Solo's where that stops short.
      def self.either_way(goal, rocks)
        near = soon(goal, rocks)
        return near[0, 2] if near && near[2]
        solo = alone(goal)
        return solo[0, 2] if solo && solo[2]
        way = near || moved(goal, rocks)
        Solo.forget if way
        way ||= solo
        way && way[0, 2]
      end

      # The way the search over tiles finds for a boulder, as [steps, gate, whether by as few moves as can be], or nil.
      def self.moved(goal, rocks)
        PokeAccess::Pathfinder.searching do |limits|
          limits.wider(WIDER, SECONDS) do
            lent(rocks) do
              way = held(goal, rocks, nil, nil)
              way && [way[0], way[1], goal.fewest?(way[2])]
            end
          end
        end
      end

      # The same within SHORT states, under a budget of its own: whether it finds one does not hang on the machine.
      def self.soon(goal, rocks)
        was = @cap
        @cap = SHORT
        Planner.aside { moved(goal, rocks) }
      ensure
        @cap = was
      end

      # What Solo answers (Solo.route), under a budget of its own: what it takes or stops short of is nothing to the other
      # search.
      def self.alone(goal)
        Planner.aside { PokeAccess::Pathfinder.limits.wider(WIDER, SECONDS) { Solo.route(goal) } }
      end

      # Runs the block as a search that moves boulders: assisted steps allowed and every boulder lent through, with what
      # goes away once used left standing (Uses.left_standing).
      def self.lent(rocks, &blk)
        Uses.left_standing do
          PokeAccess::Pathfinder.with_gates_open do
            PokeAccess::World::Probe.lend_through(rocks.values.map { |r| r[0] }, &blk)
          end
        end
      end

      # The way searched for goal, as [steps, gate, how many moves of boulders it makes]; where a push of it lands on
      # something that still stands (landed_on), the one the game allows instead (firmly), for a part of the budget. When
      # that search stops short of telling, the way found stands, unless it is its very first push that the game would refuse:
      # with nothing then to fall back on, it gets the whole of it.
      def self.held(goal, rocks, walk, left)
        way = searched(goal, rocks, walk, left)
        return way && [way[0], way[1], way[3]] unless way && way[2]
        limits = PokeAccess::Pathfinder.limits
        cuts = limits.cuts
        part = way[2][2] ? 1.0 : 1.0 / FIRM_SHARE
        firm = limits.wider(part, SECONDS * part) do
          firmly(way[2], rocks) { searched(goal, rocks, walk, left) }
        end
        firm ||= way if limits.cuts > cuts && !way[2][2]
        firm && [firm[0], firm[1], firm[3]]
      end

      # Runs the block's search with what stands stopping the boulders as it does in the game. What one of rocks may be
      # pushed onto, on tile or within NEAR tiles in line with where one starts, is remembered once the player has cleared
      # it (cleared), and lets them by from then on.
      def self.firmly(tile, rocks)
        was = @firm
        @firm = { Routes.pkey(tile[0], tile[1]) => true }
        rocks.each_key do |k|
          x = k / PKEY_STRIDE
          y = k % PKEY_STRIDE
          DIRS.each { |dx, dy| (1..NEAR).each { |n| @firm[Routes.pkey(x + dx * n, y + dy * n)] = true } }
        end
        yield
      ensure
        @firm = was
      end

      # For pieces that move as one (RockGoal#pairs), the way to the first of the fewest pushes that take them into
      # their boxes, walked to where it is made as a route on foot goes (Planner.walk): [steps, gate]; nil where the
      # pushes cannot be told so or no way on foot leads to any first one.
      def self.follow(goal)
        pairs = goal.pairs
        return nil unless pairs
        pos = goal.positions([])
        px = $game_player.x
        py = $game_player.y
        d = pairs.left(pos, px, py)
        return nil unless d.is_a?(Integer) && d > 0
        pairs.successors(pos, px, py).each do |i, dir, np|
          bx, by = pos[i]
          next unless pairs.left(np, bx - dir[0], by - dir[1]) == d - 1
          info = pairs.member(i)[2]
          way = Planner.walk(bx - dir[0], by - dir[1], true)
          next unless way.status == :found
          return [way.route, gate_of(info, bx, by)]
        end
        nil
      end

      # The gate of a push of boulder info standing on (x,y) (Pathfinder's gates).
      def self.gate_of(info, x, y)
        gate = { :kind => :field, :label => label(info), :ev => info[0], :move => move_for(info), :x => x, :y => y }
        gate[:act] = true if info[2] == :act
        gate
      end

      # The search for goal: a boulder's stays an A* throughout, as its estimate leaves little to hurry past; a player's
      # goes on from the presses left walking to those with the boulders on the way at a push's price.
      def self.searched(goal, rocks, walk, left)
        return search(goal, rocks) unless goal.is_a?(Goal)
        return search(goal, rocks) { goal } unless left
        search(WalkedGoal.new(goal, left), rocks) do
          price = 1 + PokeAccess::Pathfinder::GATE_COST
          WalkedGoal.new(goal, walk.presses_back(goal.tiles, rocks, price, goal.entry) || left)
        end
      end

      # True when the walk tells no route can get to goal: with every boulder that can move gone (or, where a route may
      # move only one, each in turn gone) the player still does not get there. It tells nothing where a boulder may stop
      # a slide (sure_no?), can be pulled, or moves others along. What stands on the tiles of shut stays
      # (Uses.left_standing).
      def self.sealed?(walk, goal, rocks, shut)
        return false unless walk.sure_no? && rocks.values.none? { |r| r[3] || r[7] }
        can = lambda { |rock, x, y, dir| rocks[rock] && pushes?(x, y, dir, rock, [], { rock => rocks[rock] }) }
        walls = shut.dup.merge!(rocks)
        moving = walk.past_boulders(goal.tiles, walls, {}, limit > 1, goal.entry, &can)
        return false unless moving
        limit > 1 || moving.keys.all? { |rock| walk.past_boulders(goal.tiles, walls, { rock => true }, false, goal.entry) }
      end

      # How many boulders a route may move: with the puzzle assist on, which plans a puzzle room for the player, up to
      # LIMIT; without it only the one that cuts the path, moved as often as it takes.
      def self.limit
        PokeAccess::Puzzles.assist? ? LIMIT : 1
      end

      # A best-first search over the packed states, priced in presses (a push, pull or other assisted step GATE_COST
      # more), estimated by goal.bound (a state at FAR left out): an A*, or with a block one for EXACT states that goes on
      # by the goal the block gives at WEIGHT times its estimate. The player moves as a route on foot replays, and a move
      # onto the goal's entry ends a route of its own (state -1) as there. The way, as cut has it, with what a push of it
      # lands on standing (landed_on) or nil.
      def self.search(goal, rocks)
        pf = PokeAccess::Pathfinder
        aim = goal.entry
        px = $game_player.x; py = $game_player.y
        mode = pf.replay_mode
        limits = pf.limits
        start = [px, py, [], pf.bridge_level]
        sk = pack(start)
        states = { sk => start }
        g = { sk => 0 }
        came = {}
        closed = {}
        heap = []
        iter = 0
        @priced = Moves.costed?
        pf.heap_push(heap, [goal.bound(px, py, [], start[3]), 0, sk])
        weight = 1
        until heap.empty?
          iter += 1
          return limits.cut! if iter > (@cap || NODES)
          return nil if limits.spent?(iter)
          if iter == EXACT && block_given?
            goal = yield
            weight = WEIGHT
            heap = reweighed(heap, goal, states, g)
          end
          k = pf.heap_pop(heap)[2]
          next if closed[k]
          closed[k] = true
          return told(came, k, states, rocks) if k < 0
          cx, cy, moved, lvl = states[k]
          return told(came, k, states, rocks) if goal.hit?(cx, cy, moved, lvl)
          pf.use_level(lvl)
          DIRS.each do |dir|
            moves_from(cx, cy, dir, moved, rocks, lvl, mode).each do |nst, step, cost, entry|
              if entry && entry == aim && (g[-1].nil? || g[k] + cost < g[-1])
                g[-1] = g[k] + cost
                came[-1] = [k, [step[0], step[1], step[2], false, step[4]]]
                pf.heap_push(heap, [g[-1], 0, -1])
              end
              nk = pack(nst)
              next if closed[nk]
              ng = g[k] + cost
              next unless g[nk].nil? || ng < g[nk]
              est = goal.bound(nst[0], nst[1], nst[2], nst[3])
              next if est >= FAR
              g[nk] = ng
              states[nk] = nst
              came[nk] = [k, step]
              pf.heap_push(heap, [ng + est * weight, 0, nk])
            end
          end
        end
        nil
      end

      # The way back from state k as search answers it: [steps, gate, landing (landed_on), how many moves of boulders it
      # makes], nil with no assisted step on it.
      def self.told(came, k, states, rocks)
        way = cut(came, k)
        return nil unless way
        landing = landed_on(came, k, states, rocks)
        n = 0
        while (c = came[k])
          was = states[c[0]][2]
          n += 1 if states[k] && states[k][2].any? { |m| rocks[m[0]] && !was.include?(m) }
          k = c[0]
        end
        way.push(landing, n)
      end

      # The first thing the way to state k pushes a boulder onto while it stands (stands?), not cleared before on that way,
      # as [x, y, whether by its first assisted step]; nil for none.
      def self.landed_on(came, k, states, rocks)
        gone = {}
        links = []
        while (c = came[k])
          links.unshift([states[c[0]][2], states[k] ? states[k][2] : [], c[1][2]])
          k = c[0]
        end
        links.select { |l| l[2] }.each_with_index do |(before, after, gate), i|
          fresh = after.reject { |m| before.include?(m) }
          hit = fresh.find { |m| !gone[Routes.pkey(m[1], m[2])] && stands?(m[1], m[2], [], rocks) }
          return [hit[1], hit[2], i == 0] if hit
          gone[Routes.pkey(gate[:x], gate[:y])] = true if fresh.empty? && gate[:x]
        end
        nil
      end

      # True when something solid stands on (x,y) that this search lends through, other than a boulder of its own (rocks):
      # an obstacle to clear first, which stops a boulder as anything solid does (Game_Character#passable?). Not one the
      # state remembers cleared (moved, see cleared).
      def self.stands?(x, y, moved, rocks)
        return false unless PokeAccess::World::Probe.lent_at?(x, y)
        k = Routes.pkey(x, y)
        return false if moved.any? { |m| m[0] == k && !rocks[k] }
        PokeAccess::World::Events.at(x, y).any? { |r| !r.through && rocks.values.none? { |i| i[0].equal?(r.ev) } }
      end

      # The state's moved boulders once the player goes through gate: with what stood there, searching firmly and where a
      # boulder may be pushed onto it, as one that is nowhere (GONE), under its tile's key.
      def self.cleared(moved, gate)
        return moved unless @firm && gate && gate[:x]
        k = Routes.pkey(gate[:x], gate[:y])
        return moved if !@firm[k] || moved.any? { |m| m[0] == k }
        moved_to(moved, k, GONE[0], GONE[1], true)
      end

      # The frontier ordered afresh by goal's estimate at WEIGHT, a route's end (state -1) at its cost; sorted, it is a
      # heap.
      def self.reweighed(heap, goal, states, g)
        fresh = heap.map do |e|
          next [g[-1], 0, -1] if e[2] < 0
          st = states[e[2]]
          [g[e[2]] + goal.bound(st[0], st[1], st[2], st[3]) * WEIGHT, 0, e[2]]
        end
        fresh.sort_by { |e| e[0] }
      end

      # The moves from (cx,cy) at bridge level lvl toward dir with the boulders where moved has them, each as [state,
      # [direction, presses, gate, transfer, menu option taken], cost, entry (Moves::Step#entry)]: a push or a pull of the
      # boulder in front, else a move of Moves.step, one for each option of a menu's tile (Moves::Step#alts), whose slides
      # and hops stop at the boulders where the state has them though they are lent through, paying the tiles it crosses on
      # a map where they cost (Moves.costed?, asked as the search starts).
      def self.moves_from(cx, cy, dir, moved, rocks, lvl, mode)
        rock = rock_at(cx + dir[0], cy + dir[1], moved, rocks)
        return [push(cx, cy, dir, rock, moved, rocks, lvl), pull(cx, cy, dir, rock, moved, rocks, lvl)].compact if rock
        t = Moves.with_rocks(lambda { |x, y| rock_at(x, y, moved, rocks) }) { Moves.step(cx, cy, lvl, dir, mode) }
        return [] if t.nil?
        return [walked_move(t, cx, cy, dir, moved, rocks)].compact unless t.alts
        [t].concat(t.alts).map { |s| walked_move(s, cx, cy, dir, moved, rocks) }.compact
      end

      # The move of Step t from (cx,cy) toward dir as moves_from gives it; nil where a boulder of the state stands on the
      # tile it ends on.
      def self.walked_move(t, cx, cy, dir, moved, rocks)
        return nil if rock_at(t.x, t.y, moved, rocks)
        extra = @priced ? Moves.crossed_extra(cx, cy, t.x, t.y, dir, t.level, Moves.relocated?(t)) : 0
        [[t.x, t.y, cleared(moved, t.gate), t.level], [dir[2], t.presses, t.gate, t.warp, t.choice && t.choice[0]],
         t.presses + extra + (t.gate ? PokeAccess::Pathfinder::GATE_COST : 0), t.entry]
      end

      # Pushing the boulder rock in front of (cx,cy) along dir, to where that leaves it, then each event the push moves
      # along a tile that way (along): the move, or nil where the game moves nothing or the route may move no more
      # boulders.
      def self.push(cx, cy, dir, rock, moved, rocks, lvl)
        info = rocks[rock]
        twins = info[7] && info[7][dir[2]]
        rolls = pushes?(cx, cy, dir, rock, moved, rocks)
        return nil unless rolls || (twins && movable?(rock, moved, rocks))
        nx = cx + dir[0]; ny = cy + dir[1]
        gate = gate_of(info, nx, ny)
        now = moved
        if rolls
          bx, by = pushed_to(info, nx, ny, dir, moved, rocks, cx, cy)
          long = long_push(info, dir)
          now = moved_to(moved, rock, bx, by, long && !long[3])
        end
        now = along(twins, dir, now, rocks, cx, cy) if twins
        return nil if now.equal?(moved)
        [[cx, cy, now, lvl], [dir[2], 1, gate], 1 + PokeAccess::Pathfinder::GATE_COST]
      end

      # The moved boulders once each of twins (events a push moves along) takes a tile along dir with the player on
      # (cx,cy), where the game lets it and no boulder of the state stands; one gone or not tracked stays.
      def self.along(twins, dir, moved, rocks, cx, cy)
        probe = PokeAccess::World::Probe
        twins.each do |tw|
          k = Routes.pkey(tw.x, tw.y)
          next unless rocks[k]
          m = moved.find { |e| e[0] == k }
          next if m && m[1] == GONE[0] && m[2] == GONE[1]
          tx, ty = m ? [m[1], m[2]] : [tw.x, tw.y]
          ax = tx + dir[0]; ay = ty + dir[1]
          next if rock_at(ax, ay, moved, rocks) || (@firm && stands?(ax, ay, moved, rocks))
          next unless probe.event_movable?(tw, tx, ty, dir[2], [tx, ty, cx, cy])
          moved = moved_to(moved, k, ax, ay, m ? m[3] : false)
        end
        moved
      end

      # Where a push along dir from (cx,cy) leaves boulder info, standing on (nx,ny): where its page sends it from that
      # tile (tile_push), where its long push sends it (GONE when that leaves it stopping nobody), else one tile on, to
      # where it comes to rest (rest).
      def self.pushed_to(info, nx, ny, dir, moved, rocks, cx, cy)
        drop = tile_push(info, nx, ny, dir)
        return [nx + drop[0], ny + drop[1]] if drop
        long = long_push(info, dir)
        return rest(info[0], nx + dir[0], ny + dir[1], dir, moved, rocks, cx, cy) unless long
        long[2] ? GONE : [nx + long[0], ny + long[1]]
      end

      # Boulder info's long push along dir (Effects.long_pushes), or nil.
      def self.long_push(info, dir)
        info[6] && info[6][dir[2]]
      end

      # Boulder info's push along dir from (x,y) that its page sends further (Effects.tile_pushes), as [dx, dy], or nil.
      def self.tile_push(info, x, y, dir)
        info[8] && info[8][[x, y, dir[2]]]
      end

      # Declares the game slides a boulder pushed onto ice on as it slides the player (Reborn's engine, whose
      # onStepTakenFieldMovement runs pbSlideOnIce for any character).
      def self.sliding_rocks!; @sliding = true; end

      # True when the game slides pushed boulders on ice (sliding_rocks!).
      def self.sliding?; @sliding ? true : false; end

      # Where boulder ev, pushed onto (x,y) along dir with the player on (cx,cy), comes to rest: there, or in a game
      # whose pushed boulders slide, on along dir while its tile is ice and the game lets it move on (its passable?,
      # as the push asks it), short of a boulder where the state has one.
      def self.rest(ev, x, y, dir, moved, rocks, cx, cy)
        return [x, y] unless @sliding
        probe = PokeAccess::World::Probe
        guard = 0
        while PokeAccess::World::Terrain.ice?(x, y) && guard < Moves::ARRIVAL_CAP
          guard += 1
          ax = x + dir[0]; ay = y + dir[1]
          break if rock_at(ax, ay, moved, rocks) || stands?(ax, ay, moved, rocks)
          break unless probe.event_movable?(ev, x, y, dir[2], [x, y, cx, cy])
          x = ax; y = ay
        end
        [x, y]
      end

      # True when the boulder rock in front of (cx,cy) would move along dir: one the route may move, pushed that way (one
      # that moves itself only takes the ways its page has), with no boulder beyond (nor, searching firmly, anything else
      # that stands), that the game lets move there; a
      # long push, or one its page sends further from that tile, goes through all that, onto a tile of the map.
      def self.pushes?(cx, cy, dir, rock, moved, rocks)
        nx = cx + dir[0]; ny = cy + dir[1]
        return false unless movable?(rock, moved, rocks) && ready?(rocks[rock], nx + dir[0], ny + dir[1])
        ways = rocks[rock][4]
        return false if ways && !ways.include?(dir[2])
        long = tile_push(rocks[rock], nx, ny, dir) || long_push(rocks[rock], dir)
        return ($game_map.valid?(nx + long[0], ny + long[1]) rescue true) if long
        return false if rock_at(nx + dir[0], ny + dir[1], moved, rocks)
        return false if @firm && stands?(nx + dir[0], ny + dir[1], moved, rocks)
        rolls?(rocks[rock], nx, ny, dir)
      end

      # True when the game moves boulder info on (x,y) a tile along dir, pushed from behind it, as the map stands: a way it
      # goes, its condition met, and the check its push asks, the plain passable? for one its own page steps.
      def self.rolls?(info, x, y, dir)
        return false unless (info[4].nil? || info[4].include?(dir[2])) && ready?(info, x + dir[0], y + dir[1])
        stand = [x, y, x - dir[0], y - dir[1]]
        PokeAccess::World::Probe.event_movable?(info[0], x, y, dir[2], stand, !info[4].nil?)
      end

      # Pulling the boulder rock in front of (cx,cy) along dir: the player steps back and it takes their tile, as the
      # game checks it; nil for one that cannot be pulled, or where turning toward it with the way held would push it and
      # the game gives no other way to face it (Effects.tap_pull?).
      def self.pull(cx, cy, dir, rock, moved, rocks, lvl)
        info = rocks[rock]
        return nil unless info[3] && movable?(rock, moved, rocks) && ready?(info, cx, cy)
        back = 10 - dir[2]
        rx = cx + dir[0]; ry = cy + dir[1]
        bx = cx - dir[0]; by = cy - dir[1]
        return nil if rock_at(bx, by, moved, rocks)
        probe = PokeAccess::World::Probe
        return nil unless probe.event_movable?(info[0], cx, cy, back, [rx, ry, cx, cy]) && probe.step?(cx, cy, back)
        return nil unless probe.event_movable?(info[0], rx, ry, back, [rx, ry, bx, by])
        tap = info[2] == :walk && pushes?(cx, cy, dir, rock, moved, rocks)
        return nil if tap && !Effects.tap_pull?(info[0])
        gate = { :kind => :pull, :label => label(info), :ev => info[0], :face => dir[2], :x => rx, :y => ry }
        gate[:tap] = true if tap
        price = 1 + PokeAccess::Pathfinder::GATE_COST + (tap ? TAP_COST : 0)
        [[bx, by, moved_to(moved, rock, cx, cy), lvl], [dir[2], 1, gate], price]
      end

      # True when the game moves boulder info onto (x,y) now: one with no condition of its own, or one whose condition
      # holds for that tile (Effects.push_script).
      def self.ready?(info, x, y)
        info[5].nil? || (info[5].call(x, y) ? true : false)
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # True when the route may move boulder rock: one it moved already and has not spent, or one more within the limit,
      # which the events only moved along (rocks' :along) do not count toward. A long push that sets anything spends it.
      def self.movable?(rock, moved, rocks)
        m = moved.find { |e| e[0] == rock }
        m ? !m[3] : moved.count { |e| rocks[e[0]] && rocks[e[0]][2] != :along } < limit
      end

      # The locator's name for a boulder: the Strength boulder, or a pushable object.
      def self.label(info)
        info[1] ? :loc_strength_boulder : :loc_pushable
      end

      # The field move a push of boulder info takes: none for a Strength boulder once Strength is in use on the map,
      # as the game's pbPushThisBoulder then pushes it with nothing more asked.
      def self.move_for(info)
        info[1] == :STRENGTH && strength_used? ? nil : info[1]
      end

      # True once the player has used Strength on this map (the game's $PokemonMap.strengthUsed).
      def self.strength_used?
        ($PokemonMap.strengthUsed rescue false) ? true : false
      end

      # The moved boulders with rock now at (x,y), spent if the push spent it, in order.
      def self.moved_to(moved, rock, x, y, spent = false)
        (moved.reject { |m| m[0] == rock } + [[rock, x, y, spent ? true : false]]).sort
      end

      # The boulder standing on (x,y) in a state -- one moved there, or one never moved from there -- as the key of
      # the tile it started on, or nil.
      def self.rock_at(x, y, moved, rocks)
        moved.each { |m| return m[0] if m[1] == x && m[2] == y }
        k = Routes.pkey(x, y)
        return nil unless rocks[k]
        moved.any? { |m| m[0] == k } ? nil : k
      end

      # A state [x, y, moved, level] as one Integer: the player's state key plus one, then each moved boulder in
      # order, its starting tile's key over the key of where it is now and whether it is spent.
      def self.pack(st)
        k = PokeAccess::Pathfinder.skey(st[0], st[1], st[3]) + 1
        st[2].each { |rock, x, y, spent| k = (((k << BITS) | rock) << BITS) | (Routes.pkey(x, y) << 1) | (spent ? 1 : 0) }
        k
      end

      # The steps of a route up to its first push, pull or other assisted step, with that step's gate and the
      # transfers and the menu options taken on the way (each at its step's last press, as Search.path_to has them); nil
      # when it has none.
      def self.cut(came, k)
        steps = []
        while (c = came[k])
          steps.unshift(c[1])
          k = c[0]
        end
        path = PokeAccess::Pathfinder::Route.new
        warps = []
        picks = {}
        steps.each do |d, presses, gate, warp, pick|
          if gate
            path.warps = warps
            path.rooms = warps.length
            path.choices = picks unless picks.empty?
            return [path, gate]
          end
          presses.times { path.push(d) }
          warps.push(path.length - 1) if warp
          picks[path.length - 1] = pick if pick
        end
        nil
      end
    end
  end
end
