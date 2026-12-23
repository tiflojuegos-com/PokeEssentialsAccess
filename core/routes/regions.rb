module PokeAccess
  module Routes
    # Where the player can get to on the map: the states the moves reach are walked breadth first, those a plain step
    # joins both ways united into regions (union-find) and every other move an edge between them. A question walks on
    # only within its allowance (a slice a frame with tick); a self-walking character is no wall (Events.mover?).
    class Regions
      # Each variant's moves and its share: the states its questions may walk at once in effort mode, then a tenth of it
      # a frame.
      VARIANTS = { :foot => [Moves::LEDGE, 10000], :assist => [Moves::LEDGE | Moves::ASSIST, 10000],
                   :water => [Moves::LEDGE | Moves::SURF_PLAN, 20000],
                   :over => [Moves::LEDGE | Moves::SURF_PLAN | Moves::ASSIST, 20000] }
      # The variants with the assisted steps, whose walk what goes away once used changes (Uses.opening?).
      ASSISTED = [:assist, :over]
      # The variants with surfing.
      WET = [:water, :over]
      # The variants the map frames walk on, in turn.
      TICKED = [:foot, :water, :assist, :over]
      # What a map frame may spend walking while the player moves, in ms, the map frames the player must stand before it
      # may spend more (between two steps there is one with the player still), and those it waits once the regions were
      # dropped.
      SLICE_MS = 2
      STILL_FRAMES = 8
      SETTLE_FRAMES = 10
      # For how many map frames running the walk on foot may stand still, and how many times on one map it may be
      # dropped halfway, and still be told as going on (working?).
      IDLE_FRAMES = 60
      DROPS = 2
      # For how many map frames in a row reading whether the map has water is no stand of that walk (tick).
      READ_FRAMES = 240
      # How often, in states, a walk under a deadline reads the clock (a power of two: it is used as a mask).
      CLOCK = 8
      # The index in DIRS of each step's opposite.
      OPPOSITE = [1, 0, 3, 2]
      UNKNOWN = [:unknown].freeze
      NO = [:no].freeze
      EMPTY = {}.freeze
      EMPTY_LIST = [].freeze
      # How many states past a whole walk are looked at before the walk with both kinds of step is made anyway (leads_to?).
      PAST = 100
      # How many states are looked at to tell that someone's round lets the player by nowhere (passes_round?).
      PROOF = 4000

      @sets = {}
      @made = 0
      @calm = 0
      @still = 0
      @still_at = 0
      @idle = 0
      @reading = 0
      @drops = 0
      @here = nil

      # Drops every variant, each told it is gone; the map frames wait SETTLE_FRAMES before walking again. A walk on foot
      # dropped whole starts over as on arrival (working?), and one dropped halfway is counted.
      def self.forget
        here = ($game_map.map_id rescue nil)
        foot = @sets.values.select { |r| r.variant == :foot && r.begun? }
        if here != @here
          @here = here
          @drops = @idle = @reading = 0
        elsif foot.any? { |r| !r.done? }
          @drops += 1
        elsif !foot.empty?
          @idle = 0
        end
        @sets.each_value { |r| r.drop }
        @sets = {}
        @calm = PokeAccess::Frame.serial + SETTLE_FRAMES
      end

      # One map frame's walk with regions_background on: slice_ms for telling whether the map has water, bit by bit, and
      # then for the first variant with states left, the assisted one only where anything could assist, the one by water
      # only where the map has it, the one with both only once a question has asked for it; no walk for SETTLE_FRAMES once
      # the regions were dropped, by this very frame's reading of the world too.
      def self.tick
        @idle += 1
        return unless (PokeAccess::Config.regions_background rescue false)
        return if PokeAccess::Frame.serial < @calm || $game_player.nil?
        ms = slice_ms
        wet = PokeAccess::World::Terrain.water_on_map?(PokeAccess.clock + ms / 1000.0)
        @reading = wet.nil? ? @reading + 1 : 0
        if wet.nil?
          @idle = 0 if @reading <= READ_FRAMES
          return
        end
        TICKED.each do |v|
          next if v == :assist && !PokeAccess::Pathfinder.assist_possible?
          next if v == :water && !wet
          next if v == :over && !(wet && halfway?)
          r = self.for(v, false)
          return if PokeAccess::Frame.serial < @calm
          n = r.slice(ms)
          if v == :foot
            @idle = 0 if n > 0
            @drops = 0 if r.done?
          end
          return if n > 0
        end
      end

      # True while the map frames walk the regions on foot and will come to an end of it, so what they tell may still
      # change: not walked whole, and neither at a stand (IDLE_FRAMES) nor dropped halfway over and over (DROPS), as on
      # a map that never keeps still.
      def self.working?
        return false unless (PokeAccess::Config.regions_background rescue false)
        !self.for(:foot, false).done? && @idle < IDLE_FRAMES && @drops <= DROPS
      end

      # What this map frame may spend walking, in ms: regions_slice_ms with the player standing still for a while, no more
      # than SLICE_MS till then: a step or a jump starts the count over, and so do frames gone by unseen.
      def self.slice_ms
        ms = (PokeAccess::Config.regions_slice_ms rescue SLICE_MS).to_i
        now = PokeAccess::Frame.serial
        going = ($game_player.moving? rescue true) || ($game_player.jumping? rescue false)
        @still = going || now - @still_at > 1 ? 0 : @still + 1
        @still_at = now
        @still < STILL_FRAMES && ms > SLICE_MS ? SLICE_MS : ms
      end

      # The regions of a variant for the vehicle the player is on, the world brought level first (the events synced,
      # and the tiles compared with tiles; a map frame leaves them to the walk that reads them, as comparing dumps the
      # whole map).
      def self.for(variant, tiles = true)
        PokeAccess::World::Epoch.settle(tiles)
        PokeAccess::World::Events.sync
        key = [variant, PokeAccess::Pathfinder.vehicle_state, ASSISTED.include?(variant) && Uses.opening?]
        @sets[key] ||= new(variant)
      end

      # True when one of the walks with surfing has been asked and is not whole, so that what it does not tell yet may still
      # change.
      def self.halfway?; @sets.values.any? { |r| WET.include?(r.variant) && r.asked? && !r.done? }; end

      # The regions on foot.
      def self.foot; self.for(:foot); end

      # The regions with the assisted steps.
      def self.assisted; self.for(:assist); end

      # The characters that walk about by themselves (World::Events.walkers) taken as no wall, lent through: those whose
      # absence is all their presence changes. Kept as walls: one whose touch does something (it carries, warps or
      # leaves on a bump), and one on or beside a tile that moves the player by itself, where it stops a slide. With them,
      # what no one sees and goes at a touch (Uses.unseen).
      def self.lendable_walkers
        (PokeAccess::World::Events.walkers | Uses.unseen).select { |ev| lent_over?(PokeAccess::World::Events.tiles_of(ev)) }
      end

      # True when a walker on tiles is lent through: none of them does something on a touch or moves the player.
      def self.lent_over?(tiles)
        tiles.none? { |x, y| Effects.touch_index[Routes.pkey(x, y)] || Moves.forcing?(x, y) }
      end

      # True when the walker of record r, over tiles, is lent through: its own touch does nothing either, read from the
      # record, as a change is told before the record joins the list touch_index reads.
      def self.lent?(r, tiles)
        own = PokeAccess::World::Events.facet(r, :touch)
        (own.nil? || own.empty?) && lent_over?(tiles)
      end

      # The regions by water.
      def self.water; self.for(:water); end

      # Which regions these are (VARIANTS).
      attr_reader :variant

      # Bumped as the walk goes on.
      attr_reader :version

      # Its own number among all the regions made, never given again.
      attr_reader :serial

      # The next such number.
      def self.next_serial; @made += 1; end

      # The regions with both surfing and the assisted steps, boulders left as walls.
      def self.over; self.for(:over); end

      # The regions of variant, none walked yet.
      def initialize(variant)
        @variant = variant
        @serial = Regions.next_serial
        @mode, @share = VARIANTS[variant]
        @id = {}
        @keys = []
        @levels = []
        @parent = []
        @size = []
        @mask = []
        @step = []
        @from = []
        @to = []
        @warp = []
        @moves = []
        @picks = {}
        @entered = {}
        @head = 0
        @version = 0
        @graph = nil
        @graph_version = -1
        @rooms = {}
        @tiles = nil
        @tiles_key = nil
        @left = @share
        @top_up = 0
        @frame = nil
        @deadline = nil
        @dropped = false
      end

      # Marks these regions as gone: whoever is asking them starts afresh.
      def drop; @dropped = true; end

      # True once a state has been walked.
      def begun?; @head > 0; end

      # True once a question has put the player on it, walked on or not.
      def asked?; !@keys.empty?; end

      # True once the walk has begun and every state reached has been walked.
      def done?; !@keys.empty? && @head >= @keys.length; end

      # Whether the player can get to any of tiles (on either bridge level), or step onto entry's tile and be taken on
      # elsewhere (Goal#entry): [:yes, rooms away], [:no] once every state reached is walked and none of theirs is,
      # else [:unknown]; what the walk does not tell yet it walks on for, within the question's allowance.
      def status(tiles, entry = nil)
        return Regions.for(@variant).status(tiles, entry) if @dropped
        src = root
        return UNKNOWN unless src
        a = answer(src, tiles, entry)
        return a unless a.equal?(UNKNOWN) && ask > 0
        answer(src, tiles, entry)
      end

      # status as the walk tells it now, without walking on.
      def known(tiles, entry = nil)
        return Regions.for(@variant).known(tiles, entry) if @dropped
        src = root
        src ? answer(src, tiles, entry) : UNKNOWN
      end

      # Every tile the player can get to as [x, y], the walk gone on within the question's allowance first; kept until
      # the walk moves on or the player's region changes.
      def tiles
        return Regions.for(@variant).tiles if @dropped
        src = root
        return [] unless src
        ask
        top = find(src)
        rooms = rooms_from(top)
        key = [@graph_version, top]
        return @tiles if @tiles_key == key
        seen = {}
        out = []
        @keys.each_index do |i|
          next unless rooms[find(i)]
          t = @keys[i] >> 2
          next if seen[t]
          seen[t] = true
          out.push([t / PKEY_STRIDE, t % PKEY_STRIDE])
        end
        @tiles_key = key
        @tiles = out
      end

      # Walks on for a search cut short that the walk may yet answer (the regions router): by effort a whole share more
      # than the allowance gives, else as a question walks. The states walked.
      def renew
        return Regions.for(@variant).renew if @dropped
        return 0 unless root
        @left = @share if (PokeAccess::Config.route_limit rescue :effort) == :effort
        ask
      end

      # Walks on for ms of this map frame (tick); the states walked.
      def slice(ms)
        return 0 if @dropped || root.nil?
        advance(nil, PokeAccess.clock + ms / 1000.0)
      end

      # The region the player's state lies in, nil without a player; it changes as the walk unites regions.
      def zone
        src = root
        src ? find(src) : nil
      end

      # The player's state, added to the walk when new; nil without a player.
      def root
        return nil unless $game_player
        pf = PokeAccess::Pathfinder
        lvl = pf.bridge_level
        k = pf.skey($game_player.x, $game_player.y, lvl)
        @id[k] || add(k, lvl)
      end

      # [:yes, rooms away] when one of tiles, or a state that steps onto entry's tile (entering), lies in a region
      # reached from src's, NO once all is walked, else UNKNOWN.
      def answer(src, tiles, entry = nil)
        rooms = rooms_from(find(src))
        pf = PokeAccess::Pathfinder
        best = nil
        tiles.each do |x, y|
          pf::LEVELS.each do |l|
            i = @id[pf.skey(x, y, l)]
            r = i && rooms[find(i)]
            best = r if r && (best.nil? || r < best)
          end
        end
        entering(entry).each_key do |i|
          r = rooms[find(i)]
          best = r if r && (best.nil? || r < best)
        end
        return [:yes, best] if best
        done? && sure_no? ? NO : UNKNOWN
      end

      # The states whose move steps onto entry's tile and is taken on elsewhere (Moves::Step#entry), each with those
      # moves as [index in DIRS, presses, landing state, ...]; empty without entry or such moves.
      def entering(entry)
        (entry && @entered[entry]) || EMPTY
      end

      # The fewest presses of a move onto entry's tile from each state that makes one (entering): index => presses.
      def entry_presses(entry)
        ways = entering(entry)
        return EMPTY if ways.empty?
        out = {}
        ways.each do |i, ins|
          k = 1
          while k < ins.length
            out[i] = ins[k] if out[i].nil? || ins[k] < out[i]
            k += 3
          end
        end
        out
      end

      # True when a whole walk that reaches none of the tiles tells they cannot be got to: not in the assisted variant
      # with boulders about and a tile that moves the player by itself on the walk (Moves.forcing?), as it lends them
      # through and so never takes the slides that stop at one, wherever a push may leave it.
      def sure_no?
        return true if @variant != :assist || Effects.boulder_index.empty?
        return @sure if @sure_version == @version
        @sure_version = @version
        @sure = @keys.none? { |k| Moves.forcing?((k >> 2) / PKEY_STRIDE, (k >> 2) % PKEY_STRIDE) }
      end

      # Walks on within what a question may still spend (allowance); the states walked.
      def ask
        a = allowance
        return 0 unless a
        n = advance(a[0], a[1])
        if @left > 0
          @left -= n
        else
          @top_up -= n
        end
        n
      end

      # What a question may still walk, as [states, deadline], nil for no bound in either: in effort mode the variant's
      # share at first, then a tenth of it a frame; under a time limit until the frame's deadline (route_budget_ms from
      # its first question); with none all of it. nil once spent.
      def allowance
        c = PokeAccess::Config
        mode = (c.route_limit rescue :effort)
        return [nil, nil] if mode == :none
        f = PokeAccess::World::Epoch.frame
        unless @frame == f
          @frame = f
          @deadline = PokeAccess.clock + (c.route_budget_ms rescue 12).to_i / 1000.0
          @top_up = @share / 10
        end
        return [nil, @deadline] if mode == :time
        n = @left > 0 ? @left : @top_up
        n > 0 ? [n, nil] : nil
      end

      # Walks on from where the walk stopped, up to max states and the deadline (nil: no bound); never while the probe's
      # answers are unstable. The states walked.
      def advance(max, deadline)
        return 0 if done? || !PokeAccess::World::Probe.stable?
        pf = PokeAccess::Pathfinder
        probe = PokeAccess::World::Probe
        fx = Effects
        walkers = Regions.lendable_walkers
        pf.with_level_kept do
          if @variant == :assist
            rocks = fx.push_pieces.values.map { |b| b[0] }
            pf.with_gates_open { probe.lend_through(walkers + rocks) { walk(max, deadline) } }
          elsif @variant == :over
            pf.with_gates_open { probe.lend_through(walkers) { walk(max, deadline) } }
          else
            probe.lend_through(walkers) { walk(max, deadline) }
          end
        end
      end

      # Walks the states in the order reached until all are, max are or the deadline passes; the states walked. A plain
      # step sets its bit in the state's mask and its target in @step (four slots a state), uniting both if it steps
      # back plainly too; any other move is an edge in @moves (from, to, direction, presses, and as bits a transfer (1),
      # a move that puts the player down without a walk (2), see Moves.relocated?, and an assisted step (4)) for the
      # router, and one that steps
      # onto a tile and is taken on elsewhere is kept by that tile too (entering). Each option of a menu stepped onto is
      # a move of its own (Moves::Step#alts), its choice kept by the move's place in @moves (@picks).
      def walk(max, deadline)
        pf = PokeAccess::Pathfinder
        mv = Moves
        mode = @mode
        keys = @keys
        mask = @mask
        id = @id
        n = 0
        while @head < keys.length
          break if max && n >= max
          break if deadline && n > 0 && (n & (CLOCK - 1)) == 0 && PokeAccess.clock > deadline
          n += 1
          i = @head
          @head += 1
          t = keys[i] >> 2
          x = t / PKEY_STRIDE
          y = t % PKEY_STRIDE
          l = @levels[i]
          pf.use_level(l)
          b = 0
          alts = nil
          while b < 4 || alts
            if alts
              s = alts.shift
              alts = nil if alts.empty?
            else
              dir = DIRS[b]
              b += 1
              f = mv.fast(x, y, dir, mode)
              next if f.nil?
              s = f == true ? nil : mv.step(x, y, l, dir, mode)
              next if f != true && s.nil?
              alts = s.alts.dup if s && s.alts
            end
            if s.nil?
              nx = x + dir[0]; ny = y + dir[1]; nl = l; plain = true; warp = 0; entry = nil
            else
              nx = s.x; ny = s.y; nl = s.level; warp = s.warp ? 1 : 0; entry = s.entry
              plain = s.choice.nil? && (s.kind == :walk || s.kind == :surf) && s.presses == 1 && s.gate.nil? &&
                      warp == 0 && nl == l && nx == x + dir[0] && ny == y + dir[1]
            end
            nk = pf.skey(nx, ny, nl)
            j = id[nk] || add(nk, nl)
            ((@entered[entry] ||= {})[i] ||= []).push(b - 1, s.presses, j) if entry
            @picks[@moves.length] = s.choice[0] if s && s.choice
            @moves.push(i, j, dir[2], s.presses, warp | (mv.relocated?(s) ? 2 : 0) | (s.gate ? 4 : 0)) unless plain
            if plain
              mask[i] |= 1 << (b - 1)
              @step[i * 4 + b - 1] = j
              if j < i && (mask[j] & (1 << OPPOSITE[b - 1])) != 0
                union(i, j)
                next
              end
            end
            @from.push(i)
            @to.push(j)
            @warp.push(warp)
          end
        end
        @version += 1 if n > 0
        n
      end

      # Whether the player gets from where they stand to one of tiles, or onto entry's, with someone on the walk who
      # keeps to a round whatever they do (Sight.lap: places, the tiles it covers at each, and back, the one it takes
      # after the last): each stands still while the other is in its way, and off the round the player may wait for any
      # place. True in doubt: a walk not whole, or more than PROOF states looked at.
      # param at the state [x, y, level] they stand in, the player's own when nil
      def passes_round?(places, back, tiles, entry = nil, at = nil)
        src = at ? @id[PokeAccess::Pathfinder.skey(*at)] : root
        return true unless src && done?
        n = places.length
        ever = places.inject({}) { |h, pl| h.merge!(pl) }
        out = moves_out
        ends = entering(entry)
        first = (0...n).find { |k| !places[k][@keys[src] >> 2] } || 0
        seen = { src * n + first => true }
        queue = seen.keys
        while (s = queue.shift)
          return true if seen.length > PROOF
          i = s / n
          k = s % n
          t = @keys[i] >> 2
          return true if ends[i] || tiles.include?([t / PKEY_STRIDE, t % PKEY_STRIDE])
          held = ever[t]
          after = k + 1 < n ? k + 1 : back
          to = held && !places[after][t] ? [i * n + after] : []
          goes_to(i, out).each do |j|
            u = @keys[j] >> 2
            if !ever[u] then to.push(j * n)
            elsif held then to.push(j * n + k) unless places[k][u]
            else (0...n).each { |q| to.push(j * n + q) unless places[q][u] }
            end
          end
          to.each do |c|
            next if seen[c]
            seen[c] = true
            queue.push(c)
          end
        end
        false
      end

      # The states a step of any kind from state i leads to, given the moves other than plain steps by state
      # (moves_out).
      def goes_to(i, out)
        to = (0..3).select { |b| (@mask[i] & (1 << b)) != 0 }.map { |b| @step[i * 4 + b] }
        (out[i] || EMPTY_LIST).each { |m| to.push(m[0]) }
        to
      end

      # True when an assisted step from where the player gets on this walk, once whole, may take them on to one of tiles or
      # onto entry's: what lies past it (past) holds one, or goes on for further than was looked.
      def leads_to?(tiles, entry = nil)
        return false unless begun? && root && done?
        lands, entries = past
        return true if lands.length >= PAST || (entry && entries[entry])
        lands.values.any? { |x, y, _l| tiles.include?([x, y]) }
      end

      # What lies past this walk, as [states, entries]: the states an assisted step from where the player gets on it lands
      # on that they do not get to, and those gone to from them with both kinds of step (key => [x, y, level]), up to PAST;
      # and the tiles stepped onto on the way there and taken on elsewhere (Step#entry). Where the walk got from other
      # places the player stood at, and not from here, lies past it too. Kept while the walk and the player's zone stand.
      def past
        key = [@version, zone, Uses.opening?]
        return @past[1] if @past && @past[0] == key
        out = [{}, {}]
        @got = rooms_from(zone)
        pf = PokeAccess::Pathfinder
        pf.searching do
          pf.with_gates_open do
            PokeAccess::World::Probe.lend_through(Regions.lendable_walkers) do
              acted_past(out)
              stepped_past(out)
              walked_past(out)
            end
          end
        end
        @past = [key, out]
        out
      end

      # Adds to out (past) where the action button, pressed on or beside one of the map's action-button events
      # (Effects.act_index), takes the player from where the walk reached.
      def acted_past(out)
        Effects.act_index.keys.each do |k|
          x = k / PKEY_STRIDE
          y = k % PKEY_STRIDE
          DIRS.each do |dir|
            [[x, y], [x - dir[0], y - dir[1]]].each { |at| states_on([at]).each { |i| assisted_past(i, dir, out) if got?(i) } }
          end
        end
      end

      # Adds to out (past) where an assisted step lands from a state whose plain step that way is shut, asked only toward
      # the tiles something could assist onto (Moves.assisted_tile?).
      def stepped_past(out)
        @keys.each_index do |i|
          open = @mask[i]
          next if open == 15 || !got?(i)
          return if out[0].length >= PAST
          t = @keys[i] >> 2
          x = t / PKEY_STRIDE
          y = t % PKEY_STRIDE
          DIRS.each_index do |b|
            next unless (open & (1 << b)) == 0
            dir = DIRS[b]
            assisted_past(i, dir, out) if Moves.assisted_tile?(x + dir[0], y + dir[1])
          end
        end
      end

      # Adds to out (past) where an assisted step from state i toward dir lands.
      def assisted_past(i, dir, out)
        t = @keys[i] >> 2
        land_past(t / PKEY_STRIDE, t % PKEY_STRIDE, @levels[i], dir, out, true)
      end

      # Adds to out (past) every state gone to from those in it, each in turn, until none is new or they are PAST.
      def walked_past(out)
        queue = out[0].values
        while (at = queue.shift) && out[0].length < PAST
          DIRS.each { |dir| queue.concat(land_past(at[0], at[1], at[2], dir, out, false)) }
        end
      end

      # True when the player gets to state i on this walk, as past last asked.
      def got?(i); @got[find(i)] ? true : false; end

      # The states new to the player and to out (past) that a step from (x, y) on level l toward dir lands on, added to it;
      # with gated, an assisted step alone.
      def land_past(x, y, l, dir, out, gated)
        pf = PokeAccess::Pathfinder
        pf.use_level(l)
        s = Moves.step(x, y, l, dir, @mode | Moves::ASSIST)
        return EMPTY_LIST if s.nil? || (gated && s.gate.nil?)
        fresh = []
        [s].concat(s.alts || EMPTY_LIST).each do |to|
          out[1][to.entry] = true if to.entry
          k = pf.skey(to.x, to.y, to.level)
          next if (@id[k] && got?(@id[k])) || out[0][k]
          fresh.push(out[0][k] = [to.x, to.y, to.level])
        end
        fresh
      end

      # A state newly reached, as its index, to be walked in turn.
      def add(k, lvl)
        i = @keys.length
        @id[k] = i
        @keys.push(k)
        @levels.push(lvl)
        @parent.push(i)
        @size.push(1)
        @mask.push(0)
        @version += 1
        i
      end

      # The region of state i: the root of its tree, the path to it shortened on the way.
      def find(i)
        p = @parent
        r = i
        r = p[r] until p[r] == r
        while p[i] != r
          n = p[i]
          p[i] = r
          i = n
        end
        r
      end

      # Unites the regions of states a and b, the smaller under the larger.
      def union(a, b)
        ra = find(a)
        rb = find(b)
        return if ra == rb
        ra, rb = rb, ra if @size[ra] < @size[rb]
        @parent[rb] = ra
        @size[ra] += @size[rb]
      end

      # The edges between regions, root => [root, transfer (1) or not (0), ...], worked out again once the walk moved
      # on; an edge left inside a region is dropped for good, as regions only ever merge.
      def graph
        return @graph if @graph_version == @version
        out = {}
        from = []
        to = []
        warp = []
        @from.each_index do |e|
          a = find(@from[e])
          b = find(@to[e])
          next if a == b
          (out[a] ||= []).push(b, @warp[e])
          from.push(@from[e])
          to.push(@to[e])
          warp.push(@warp[e])
        end
        @from = from
        @to = to
        @warp = warp
        @rooms = {}
        @graph_version = @version
        @graph = out
      end

      # The fewest transfers from region src to each region it reaches (0 for its own and those reached without one),
      # kept until the walk moves on.
      def rooms_from(src)
        g = graph
        hit = @rooms[src]
        return hit if hit
        rooms = { src => 0 }
        cur = [src]
        d = 0
        until cur.empty?
          nxt = []
          k = 0
          while k < cur.length
            r = cur[k]
            k += 1
            next unless rooms[r] == d
            adj = g[r]
            next unless adj
            j = 0
            while j < adj.length
              b = adj[j]
              nd = d + adj[j + 1]
              j += 2
              old = rooms[b]
              next if old && old <= nd
              rooms[b] = nd
              (nd == d ? cur : nxt).push(b)
            end
          end
          cur = nxt
          d += 1
        end
        @rooms[src] = rooms
      end
    end
  end
end

PokeAccess::World::Epoch.on(:tiles) { PokeAccess::Routes::Regions.forget }
PokeAccess::World::Epoch.on(:reset) { PokeAccess::Routes::Regions.forget }
# A walker the regions lend through keeps them as it comes, goes or steps; one they walk as a wall, or any other
# change, drops them.
PokeAccess::World::Events.on_change do |tiles, r, how|
  lent = how != :change && PokeAccess::World::Events.mover?(r) && PokeAccess::Routes::Regions.lent?(r, tiles)
  PokeAccess::Routes::Regions.forget unless lent
end
