module PokeAccess
  module World
    # The map's events as the game is shown them while asked about one step (Probe.engine): the same Hash, but the two ways
    # every game goes over them to decide a step give only those around it, the rest being ones it would rule out by where
    # they stand. Any other read sees them all: slower, never wrong.
    class NearEvents < Hash
      attr_accessor :near
      attr_reader :source

      def initialize(source)
        super()
        @source = source
        replace(source)
      end

      def values; @near; end

      def each_value
        return super unless block_given?
        @near.each { |e| yield e }
        self
      end
    end

    # The map's events as the world keeps them: one record per event, synced at most once a frame and when a search
    # starts, the tiles each covers in the engine's order (which runs where two share a tile), and facets kept while
    # the record and the flags they read stand. on_change tells the tiles, the record and the kind of each change.
    module Events
      # One event as last seen: the engine's object and id, its place in the engine's order, its generation, the
      # fields compared to tell it changed, the tiles it covers, and its facets ([value, flags read]) by name.
      Record = Struct.new(:ev, :id, :order, :gen, :x, :y, :w, :h, :page, :trigger, :char, :tile, :through, :name,
                          :tiles, :facets, :seen, :shown)

      # The packing of a tile into one index key, the routes' own (Routes.pkey).
      STRIDE = 100000
      NONE = [].freeze
      # The move route commands that take a step: the four ways and the diagonals, at random, toward or away from the
      # player, forward, backward and a jump (JUMP), which may land where it started.
      STEP_CODES = (1..14)
      JUMP = 14
      # Those that may let the player through who stays on one tile: going through, and a script.
      OPENING_CODES = [37, 45]

      @providers = {}
      @changes = []

      # Registers a meaning of an event, computed from its record on first use; a failing block gives nil.
      def self.facet_provider(name, &blk)
        @providers[name] = blk
        (@records || {}).each_value { |r| r.facets.delete(name) }
      end

      # Registers what to do when events change: the block gets the tiles each change left or reached, the record and
      # how it changed (:come, :go, :move when only its place did, or :change).
      def self.on_change(&blk); @changes.push(blk); end

      # True when the event walks about by itself: its page moves it at random, toward the player, or along a route
      # that takes a step, or that hops on the spot and may let the player through it (OPENING_CODES).
      def self.mover?(r)
        pg = r.page
        return false if pg.nil?
        t = (pg.move_type rescue 0)
        return true if t == 1 || t == 2
        return false unless t == 3
        list = (pg.move_route.list rescue nil)
        return false unless list.is_a?(Array)
        codes = list.map { |c| (c.code rescue 0) }
        list.any? { |c| step?(c) } || (codes.include?(JUMP) && codes.any? { |c| OPENING_CODES.include?(c) })
      end

      # True when the move route command c takes a step: a jump on the spot takes none.
      def self.step?(c)
        code = (c.code rescue 0)
        return STEP_CODES.include?(code) unless code == JUMP
        ((c.parameters rescue nil) || []).any? { |n| n.to_i != 0 }
      end

      # The engine's events that walk about by themselves (mover?) and block the way.
      def self.walkers
        records.select { |r| !r.through && mover?(r) }.map { |r| r.ev }
      end

      # The index key of a tile, Routes.pkey's packing.
      def self.key(x, y); x * STRIDE + y; end

      # Forgets every record (a new map), to be read afresh at the next sync.
      def self.forget
        @records = {}
        @list = []
        @cover = {}
        @with_deps = {}
        @summaries = {}
        @shown = @shown_other = nil
        @far = false
        @synced = nil
        @gen = (@gen || 0) + 1
        @turns = (@turns || 0) + 1
      end

      # The generation of the events as a whole, bumped by any change.
      def self.gen; @gen; end

      # Bumped when a page that may change a route turns (an action or touch event's), such an event comes or goes,
      # or a facet goes because what it read changed.
      def self.turns; @turns; end

      # Brings the records level with the engine's events: forced as a search starts, else at most once a frame; never
      # while events are lent through, a borrowed state of the engine and no change of the world.
      def self.sync(force = false)
        return if Probe.lending? || Floors.active?
        Epoch.settle
        f = Epoch.frame
        return if !force && @synced == f
        @synced = f
        diff
        check_flags
      end

      # The records whose area covers (x,y), in the engine's order.
      def self.at(x, y)
        sync
        k = key(x, y)
        list = @cover[k] || NONE
        Floors.active? ? Floors.cover(k, list) : list
      end

      # The map's events as the game is to see them while asked about the step from (x,y) to (nx,ny): those within a tile of
      # it (NearEvents), the tile because an event may stop a step beside where it stands (sizeC); nil to leave it them all,
      # where they are no plain Hash, are not read yet or one of them reaches past that tile (reaches_past?).
      def self.near_step(events, x, y, nx, ny)
        return nil unless near_only?
        shown = @shown
        unless shown && shown.source.equal?(events)
          other = @shown_other
          if other && other.source.equal?(events)
            @shown_other = shown
            shown = @shown = other
          else
            return nil unless events.instance_of?(Hash)
            @shown_other = shown
            shown = @shown = NearEvents.new(events)
          end
        end
        shown.near = around(x, y, nx, ny)
        shown
      end

      # True when near_step may show a step only the events around it: they are read, and none reaches past its tile.
      def self.near_only?; !@far && !@synced.nil?; end

      # The engine's events covering the tiles within one of the step from (x,y) to (nx,ny), as last read and in the
      # engine's order, which runs where two share a tile.
      def self.around(x, y, nx, ny)
        cover = @cover
        sub = Floors.active? ? Floors.stand_ins : nil
        col = (x < nx ? x : nx) - 1
        last = (x > nx ? x : nx) + 1
        y0 = (y < ny ? y : ny) - 1
        y1 = (y > ny ? y : ny) + 1
        out = nil
        while col <= last
          k = key(col, y0)
          stop = key(col, y1)
          while k <= stop
            list = cover[k]
            if list
              out ||= {}
              list.each { |r| out[r.order] = sub && (s = sub[r.id]) ? s.ev : r.ev }
            end
            k += 1
          end
          col += 1
        end
        out ? out.keys.sort.map { |o| out[o] } : NONE
      end

      # The records standing on (x,y) itself, in the engine's order.
      def self.anchored(x, y)
        at(x, y).select { |r| r.x == x && r.y == y }
      end

      # The tiles the records covered or stopped a step on (stopped) as last read, as [x, y], without reading the events
      # again (a map being left).
      def self.covered
        tiles = (@cover || {}).keys.map { |k| [k / STRIDE, k % STRIDE] }
        (@list || []).inject(tiles) { |out, r| shifted?(r.name) ? out | stopped(r.tiles, r.name) : out }
      end

      # Every record, in the engine's order.
      def self.records
        sync
        Floors.active? ? Floors.records : @list
      end

      # Every record of the floor that stands (Floors), in the engine's order, without a sync.
      def self.live_records; @list; end

      # A stand-in's record for record r: the copy ev of its event, set up on page, on r's tiles, with facets of its
      # own.
      def self.stand_in_record(r, ev, page)
        Record.new(ev, r.id, r.order, r.gen, r.x, r.y, r.w, r.h, page, page && page.trigger, ev.character_name,
                   (ev.tile_id rescue nil), (ev.through rescue false) ? true : false, r.name, r.tiles, {}, r.seen, r.shown)
      end

      # The record of an engine event, or nil for one not among them; on another floor (Floors), a stand-in's for its
      # copy.
      def self.record_of(ev)
        sync
        id = (ev.id rescue nil)
        s = Floors.stand_in(id)
        return s if s && s.ev.equal?(ev)
        r = @records[id]
        r && r.ev.equal?(ev) ? r : nil
      end

      # True where a sighted player sees record r's event on its page: a tile drawn, or a sheet whose frame shows
      # (Locator.sprite_seen?).
      def self.visible?(r)
        return false if r.page.nil?
        return true if r.tile.to_i > 0
        !r.char.to_s.empty? && PokeAccess::Locator.sprite_seen?(r.ev)
      end

      # The tiles event ev covers: its record's, else read now.
      def self.tiles_of(ev)
        r = @records[(ev.id rescue nil)]
        return r.tiles if r && r.ev.equal?(ev) && r.x == ev.x && r.y == ev.y
        area(ev.x, ev.y, PokeAccess.ivar(ev, :@width), PokeAccess.ivar(ev, :@height), (ev.name rescue nil))
      end

      # A facet of a record, computed on first use and kept while the record and the flags it read stand. On another
      # floor (Floors), a stand-in's, and a record's whose facet reads the floor's switch, are that floor's own.
      def self.facet(r, name)
        return floor_facet(r, name) if Floors.active?
        f = r.facets[name]
        return f[0] if f
        prov = @providers[name]
        return nil unless prov
        v, deps = Flags.reading { (prov.call(r) rescue nil) }
        return v if Probe.lending?
        r.facets[name] = [v, deps]
        @with_deps[r.id] = r unless deps.empty?
        v
      end

      # A facet of record r on the floor looked at (see facet): the standing one's unless it is a stand-in or the
      # standing facet reads the floor's switch.
      def self.floor_facet(r, name)
        unless Floors.stand_in?(r)
          v = Floors.live { facet(r, name) }
          f = r.facets[name]
          return v if f && !Floors.reads?(f[1])
        end
        prov = @providers[name]
        return nil unless prov
        Floors.facet(r, name) { Flags.reading { (prov.call(r) rescue nil) } }
      end

      # A value derived from every record's facets, kept until any event changes; the block computes it. On another
      # floor (Floors), that floor's own.
      def self.summary(key, &blk)
        return Floors.summary(key, &blk) if Floors.active?
        sync
        hit = @summaries[key]
        g = @gen
        return hit[1] if hit && hit[0] == g
        v = yield
        @summaries[key] = [g, v] unless Probe.lending? || g != @gen
        v
      end

      # Compares the engine's events with the records: new ones are added, changed ones refreshed, gone ones dropped;
      # the index follows the engine's order.
      def self.diff
        evs = ($game_map.events rescue nil)
        return unless evs.respond_to?(:each_value)
        @stamp = (@stamp || 0) + 1
        order = 0
        reorder = false
        evs.each_value do |ev|
          id = (ev.id rescue nil)
          next if id.nil?
          r = @records[id]
          if r && !r.ev.equal?(ev)
            drop(r)
            r = nil
          end
          if r.nil?
            r = add(ev, id, order)
            reorder = true
          else
            reorder = true if r.order != order
            r.order = order
            refresh(r)
          end
          r.seen = @stamp
          order += 1
        end
        gone = @records.values.select { |r| r.seen != @stamp }
        gone.each { |r| drop(r) }
        rebuild_order if reorder || !gone.empty?
      end

      # A record for a newly seen event, indexed.
      def self.add(ev, id, order)
        r = Record.new(ev, id, order, 0)
        r.facets = {}
        read(r)
        @records[id] = r
        r.tiles.each { |x, y| (@cover[key(x, y)] ||= []).push(r) }
        @shown = @shown_other = nil
        changed(r.tiles, routed?(r.trigger), r, :come)
        r
      end

      # Drops a record and its place in the index.
      def self.drop(r)
        @records.delete(r.id)
        @with_deps.delete(r.id)
        uncover(r)
        @shown = @shown_other = nil
        changed(r.tiles, routed?(r.trigger), r, :go)
      end

      # Reads the event again and, when any compared field differs, takes the new state, moves it in the index and
      # bumps its generation.
      def self.refresh(r)
        ev = r.ev
        page = PokeAccess.ivar(ev, :@page)
        trig = PokeAccess.ivar(ev, :@trigger)
        name = (ev.name rescue nil)
        kept = page.equal?(r.page) && trig == r.trigger && ev.character_name == r.char &&
               (ev.tile_id rescue nil) == r.tile && ((ev.through rescue false) ? true : false) == r.through &&
               name == r.name && PokeAccess.ivar(ev, :@width) == r.w && PokeAccess.ivar(ev, :@height) == r.h &&
               PokeAccess::Locator.shown?(ev) == r.shown
        return if kept && ev.x == r.x && ev.y == r.y
        old = r.tiles
        turned = !page.equal?(r.page)
        was = r.trigger
        uncover(r)
        read(r)
        r.tiles.each { |x, y| insert(r, key(x, y)) }
        r.gen += 1
        r.facets = {}
        @with_deps.delete(r.id)
        changed(old | r.tiles, turned && (routed?(was) || routed?(r.trigger)), r, kept ? :move : :change)
      end

      # Takes the event's fields into its record.
      def self.read(r)
        ev = r.ev
        r.x = ev.x
        r.y = ev.y
        r.page = PokeAccess.ivar(ev, :@page)
        r.trigger = PokeAccess.ivar(ev, :@trigger)
        r.char = ev.character_name
        r.tile = (ev.tile_id rescue nil)
        r.through = (ev.through rescue false) ? true : false
        r.name = (ev.name rescue nil)
        r.shown = PokeAccess::Locator.shown?(ev)
        r.w = PokeAccess.ivar(ev, :@width)
        r.h = PokeAccess.ivar(ev, :@height)
        r.tiles = area(r.x, r.y, r.w, r.h, r.name)
        @far ||= reaches_past?(r)
      end

      # True when the game may have the event past what near_step shows: on a stair, where a game that looks for events by
      # the stair (is_event_at_target?) places it by that and not by its tile, or on a tile two away from those its record
      # covers (a plugin's hitbox). One with no such question is as its record says, and one that fails it counts.
      def self.reaches_past?(r)
        ev = r.ev
        return true if ev.respond_to?(:is_event_at_target?) && ev.on_stair?
        return false unless ev.respond_to?(:at_coordinate?)
        xs = r.tiles.map { |t| t[0] }
        ys = r.tiles.map { |t| t[1] }
        x0 = xs.min - 2
        x1 = xs.max + 2
        y0 = ys.min - 2
        y1 = ys.max + 2
        (x0..x1).any? { |x| ev.at_coordinate?(x, y0) || ev.at_coordinate?(x, y1) } ||
          (y0..y1).any? { |y| ev.at_coordinate?(x0, y) || ev.at_coordinate?(x1, y) }
      rescue StandardError => e
        PokeAccess.swallowed(e)
        true
      end

      # True for the triggers whose pages a route reads: the action button and the two touches.
      def self.routed?(trigger); trigger == 0 || trigger == 1 || trigger == 2; end

      # Counts a change, a turn too when asked, and tells the listeners the tiles it may open or shut (stopped), the
      # record and how (see on_change).
      def self.changed(tiles, turn, r, how)
        @gen += 1
        @turns += 1 if turn
        return if tiles.empty?
        may_stop = stopped(tiles, r.name)
        @changes.each { |blk| blk.call(may_stop, r, how) }
      end

      # Reads again the facets whose flags changed; a record whose facets now give another value is a turn.
      def self.check_flags
        return if @with_deps.empty?
        @with_deps.values.each do |r|
          stale = r.facets.select { |_n, f| !f[1].empty? && !Flags.current?(f[1]) }
          next if stale.empty?
          differs = false
          stale.each do |n, f|
            r.facets.delete(n)
            differs = true unless facet(r, n) == f[0]
          end
          @with_deps.delete(r.id) unless r.facets.values.any? { |f| !f[1].empty? }
          changed(r.tiles, true, r, :change) if differs
        end
      end

      # The tiles an event covers: w x h right and up from (x, y), the size the engine keeps (v19+) or the size(w,h) or
      # sizeC(w,h) in the name (gen 6), else one tile. This is where the event is acted on; the script's sizeC stops a
      # step a tile further left (stopped).
      def self.area(x, y, w, h, name)
        w, h = size_in(name) unless w.is_a?(Integer) && h.is_a?(Integer)
        out = []
        [w, 1].max.times { |i| [h, 1].max.times { |j| out.push([x + i, y - j]) } }
        out
      end

      # The size(w,h) or sizeC(w,h) a name gives, [1, 1] without one; kept per name.
      def self.size_in(name)
        @sizes ||= {}
        hit = @sizes[name]
        return hit if hit
        m = name.to_s.match(/sizec?\(\s*(\d+)\s*,\s*(\d+)\s*\)/i)
        @sizes[name] = m ? [m[1].to_i, m[2].to_i] : [1, 1]
      end

      # Whether an event of this name stops a step a tile to the left of where it is acted on (sizeC, gen 6).
      def self.shifted?(name); name.to_s =~ /sizec\(\s*\d+\s*,\s*\d+\s*\)/i ? true : false; end

      # The tiles an event of this name on tiles may stop a step on: its own, and for a sizeC those a tile further left.
      def self.stopped(tiles, name)
        shifted?(name) ? tiles | tiles.map { |x, y| [x - 1, y] } : tiles
      end

      # Puts a record on a tile's list at its place in the engine's order.
      def self.insert(r, k)
        list = (@cover[k] ||= [])
        i = list.index { |o| o.order > r.order } || list.length
        list.insert(i, r)
      end

      # Takes a record off its tiles' lists.
      def self.uncover(r)
        r.tiles.each do |x, y|
          k = key(x, y)
          list = @cover[k]
          next unless list
          list.delete(r)
          @cover.delete(k) if list.empty?
        end
      end

      # Rebuilds the order list and every tile's list after events came, went or were reordered, and bumps the
      # generation: what a change's listener read from the records before the lists were whole is read again.
      def self.rebuild_order
        @list = @records.values.sort_by { |r| r.order }
        @cover.each_value { |list| list.sort! { |a, b| a.order <=> b.order } }
        @gen += 1
      end

      forget
    end
  end
end

PokeAccess::World::Epoch.on(:map) { PokeAccess::World::Events.forget }
PokeAccess::World::Epoch.on(:reset) { PokeAccess::World::Events.forget }
