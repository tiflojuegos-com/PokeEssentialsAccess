module PokeAccess
  module Routes
    # Moves over the terrain: a registered departure or arrival (games and plugins register theirs, since tag numbers
    # differ between games), a ledge hop, an ice run, falling water, the map's border, and the moves of a planned surf.
    module Moves
      # How far a forced movement is followed before it is taken for a loop the game would never leave.
      ARRIVAL_CAP = 200

      # The move a registered rule makes leaving (x,y) toward dir: [x, y], false when it fails, nil when no rule owns
      # the tile.
      def self.departure(x, y, dir)
        @leave_rules.each do |rule|
          next unless owns?(rule.owner, x, y)
          r = ruled(rule, x, y, dir)
          return r unless r.nil?
        end
        nil
      end

      # What a registered rule answers for (x,y) and way d; one that fails says nothing of the tile (nil), as one that has
      # nothing to say.
      def self.ruled(rule, x, y, d)
        rule.body.call(x, y, d)
      rescue StandardError => e
        PokeAccess.swallowed(e)
        nil
      end

      # Where a step that arrives on (x,y) moving in direction d ends, as [x, y] ([x, y, presses] across ground ridden
      # straight on), or nil when it goes nowhere: the first rule that owns the tile decides, else the tile itself.
      def self.arrive(x, y, d)
        r = waterfall_descent(x, y, d)
        r = current_ride(x, y, d) if r.nil?
        return (r ? r : nil) unless r.nil?
        @arrival_rules.each do |rule|
          next unless owns?(rule.owner, x, y)
          r = ruled(rule, x, y, d)
          next if r.nil?
          return r ? r : nil
        end
        [x, y]
      end

      # True where the engine moves a player who slides or falls as forced steps of its own, checking nothing till they
      # end ($PokemonGlobal.forced_movement?, from Essentials 21.1); before it a loop walks them there, and an ice
      # slide's looks for trainers on every tile.
      def self.forced_steps?
        PokeAccess::Engine.has?("PokemonGlobalMetadata#forced_movement?")
      end

      # Falling water: a surfer who moves down onto it where it carries (carries_down?) goes down to the first tile below
      # that is neither the crest nor the fall. nil anywhere else.
      def self.waterfall_descent(x, y, d)
        return nil unless d == 2 && ($PokemonGlobal.surfing rescue false) && carries_down?(x, y)
        fall_end(x, y, 1) || false
      end

      # True where a surfer who moves down onto (x,y) is carried on down: on any tile of a waterfall where the engine
      # forces the steps; before it (pbDescendWaterfall) with more of the fall below, on its crest, or on any of its
      # tiles in a game that says so (crestless_falls!).
      def self.carries_down?(x, y)
        return false unless falling_water?(x, y)
        return true if forced_steps?
        falling_water?(x, y + 1) && (@crestless || PokeAccess::World::Terrain.kind(x, y) == :waterfall_crest)
      end

      # Climbing a waterfall with Waterfall, from the water below it facing up: to the first tile above that is
      # neither the fall nor its crest. [x, y], or nil when (x,y) is no waterfall.
      def self.waterfall_ascent(x, y)
        falling_water?(x, y) ? fall_end(x, y, -1) : nil
      end

      # The first tile from (x,y), going dy rows at a time (down 1, up -1), that is neither a waterfall nor its crest,
      # or nil past the map's edge or a fall too long to be one.
      def self.fall_end(x, y, dy)
        guard = 0
        while falling_water?(x, y)
          guard += 1
          return nil if guard > ARRIVAL_CAP
          y += dy
        end
        ($game_map.valid?(x, y) rescue false) ? [x, y] : nil
      end

      # True if (x,y) is a waterfall or its crest.
      def self.falling_water?(x, y)
        PokeAccess::World::Terrain.falling?(x, y)
      end

      # Where a water current carries a step that arrives on (x,y) facing d (Essentials 22's pbRideWaterCurrent): on
      # along each tile's own way while the step that way is open, to the first tile off the current or the one whose way
      # is shut, so no step goes against it; a touch event it meets (met_sliding) decides it (slid_over). nil off a
      # current, false for a ride the game would never end.
      def self.current_ride(x, y, d)
        terrain = PokeAccess::World::Terrain
        k = terrain.current(x, y)
        return nil unless k
        face = d
        guard = 0
        while k
          dd = PokeAccess::DIR_DELTA[k]
          break unless PokeAccess::World::Probe.step?(x, y, k) && !obstacle_at?(x + dd[0], y + dd[1])
          e = met_sliding(x, y, face)
          return slid_over(x, y, e) if e
          guard += 1
          return false if guard > ARRIVAL_CAP
          x += dd[0]; y += dd[1]
          face = k
          k = terrain.current(x, y)
        end
        [x, y]
      end

      # True where La Base de Sky 1.3's eventless bridges decide the bridge height step by step (Probe.bridge_route) and
      # this map has a bridge: its searches move between the heights (Pathfinder.with_level_kept).
      def self.auto_bridges?
        $game_player.respond_to?(:bridge_route_for_move) && map_scan[2] ? true : false
      end

      # How an eventless bridge (auto_bridges?) takes a step from (cx,cy) onto (nx,ny) toward d at level lvl, as
      # Game_Player#move_generic plays it: nil where it has no say (no such bridges, no bridge tile at either end), false
      # where it bars the step, else [the level the step is asked at, the level it ends on: on the bridge only when it
      # was taken over it onto a bridge tile].
      def self.auto_bridge(cx, cy, nx, ny, d, lvl)
        t = PokeAccess::World::Terrain
        return nil unless auto_bridges? && (t.bridge_at?(cx, cy) || t.bridge_at?(nx, ny))
        r = PokeAccess::World::Probe.bridge_route(cx, cy, d)
        return nil if r.nil? || r[0].nil?
        return false if r[0] == :blocked
        over = r[0] == :bridge
        [ramp_level(over ? 2 : 0, lvl), ramp_level(over && r[1] ? 2 : 0, lvl)]
      end

      # A ledge hop from (cx,cy) toward d as the engine plays it: [x, y] two tiles on, false when the jump cannot land
      # there (an obstacle included); nil when it is no hop (no ledge that way, a closed step), which makes it a bump.
      def self.ledge_jump(cx, cy, dx, dy, d)
        nx = cx + dx; ny = cy + dy
        probe = PokeAccess::World::Probe
        return nil unless PokeAccess::World::Terrain.ledge?(nx, ny) && probe.step?(cx, cy, d)
        lx = cx + 2 * dx; ly = cy + 2 * dy
        return false if obstacle_at?(lx, ly)
        probe.lands?(cx, cy, d, lx, ly) ? [lx, ly] : false
      rescue StandardError => e
        PokeAccess.swallowed(e)
        nil
      end

      # Where an ice slide from (x,y) stops, whatever set it off (a step, a hop, a landing ashore, a push): off the ice,
      # before a blocked step or after ARRIVAL_CAP moves; a touch event it meets (met_sliding) decides it (slid_over), and
      # a ledge ahead is hopped, or stops it when the hop cannot land.
      def self.ice_slide(x, y, dx, dy, d)
        guard = 0
        while PokeAccess::World::Terrain.ice?(x, y) && guard < ARRIVAL_CAP
          guard += 1
          break unless PokeAccess::World::Probe.step?(x, y, d) && !obstacle_at?(x + dx, y + dy)
          e = met_sliding(x, y, d)
          return slid_over(x, y, e) if e
          hop = ledge_jump(x, y, dx, dy, d)
          return [x, y] if hop == false
          if hop
            x, y = hop
          else
            x += dx; y += dy
          end
        end
        [x, y]
      end

      # The touch event that takes a slide facing d over at (x,y), or nil: any it passes, its first tile's included, but none
      # where the engine forces the steps, which looks for events once they end.
      def self.met_sliding(x, y, d)
        return nil if forced_steps?
        e = Effects.touch_at(x, y, d, true)
        takes_over?(e) ? e : nil
      end

      # Where a slide that passes over a touch event at (x,y) ends up, as [x, y, nil, entry, kind, warp] for the Step it
      # ends as (landed): (x,y)'s key, the event's kind and whether a transfer takes the player there; nil or false when it
      # cannot be taken.
      def self.slid_over(x, y, e)
        via = []
        l = case e[0]
            when :warp then PokeAccess::World::Probe.landing(e[1], e[2])
            when :carry then carry_landing(x, y, e, 0, via)
            end
        l ? [l[0], l[1], nil, Routes.pkey(x, y), e[0], e[0] == :warp || !via.empty?] : l
      end

      # True if a tile is on the outer border of the map (where connection/exit tiles live).
      def self.border_tile?(x, y)
        return false unless $game_map
        x <= 0 || y <= 0 || x >= $game_map.width - 1 || y >= $game_map.height - 1
      rescue StandardError => e
        PokeAccess.swallowed(e)
        false
      end

      # Surfable water a planned surf may cross: the engine's surfable tags, less falling water, which only Waterfall
      # climbs and no route can ask for.
      def self.surf_water?(x, y)
        c = PokeAccess::World::Terrain.cell(x, y)
        (c & PokeAccess::World::Terrain::SURF) != 0 && (c & PokeAccess::World::Terrain::FALLING) == 0
      end

      # A surfing move walking cannot make, as a Step or nil: pushing off a shore onto water or water to water (then its
      # current and touch event; falls too), or coming ashore onto an open tile with nothing solid on it where the engine
      # lets the surfer step that way, sliding on over ice, as the step afloat that a route by water lands with is.
      def self.water_step(cx, cy, dir, lvl, wet)
        nx = cx + dir[0]; ny = cy + dir[1]; d = dir[2]
        return nil unless ($game_map.valid?(nx, ny) rescue false)
        return falls_step(nx, ny, d, lvl) if wet && falling_water?(nx, ny)
        probe = PokeAccess::World::Probe
        if surf_water?(nx, ny)
          open = if wet then probe.afloat { probe.step?(cx, cy, d) }
                 else probe.surfs_from?(cx, cy, d) && probe.afloat { probe.lands?(cx, cy, d, nx, ny) }
                 end
          return nil unless open
          return probe.afloat { (a = arrive(nx, ny, d)) && landed(a, lvl, d, :walk, 0) }
        end
        return nil unless wet && probe.open?(nx, ny, 10 - d)
        return nil if solid_event_at?(nx, ny) || Effects.exit_step?(nx, ny, d)
        return nil unless probe.afloat { probe.step?(cx, cy, d) }
        return Step.new(nx, ny, lvl) unless PokeAccess::World::Terrain.ice?(nx, ny)
        (l = ice_slide(nx, ny, dir[0], dir[1], d)) && landed(l, lvl, d, :walk, 0)
      end

      # Falling water met afloat: gone down where the surfer can move onto it, in one press where it carries
      # (carries_down?), in two over a tile of it alone, which holds nobody; and climbed with Waterfall when the party may
      # be able to, each to the water past it.
      def self.falls_step(x, y, d, lvl)
        n = 1
        l = if d == 2
              n = 2 unless carries_down?(x, y)
              dropped?(x, y, n) ? fall_end(x, y, 1) : nil
            elsif d == 8 && PokeAccess::FieldMoves.can?(:WATERFALL) != false then waterfall_ascent(x, y)
            end
        (l && surf_water?(l[0], l[1])) ? Step.new(l[0], l[1], lvl, n) : nil
      end

      # True when a surfer moves down onto the falling water of (x,y), and with n 2, where it does not carry, on off it: a
      # tile with none above nor below.
      def self.dropped?(x, y, n)
        probe = PokeAccess::World::Probe
        return false if n == 2 && (falling_water?(x, y + 1) || falling_water?(x, y - 1))
        probe.afloat { probe.step?(x, y - 1, 2) && (n == 1 || probe.step?(x, y, 2)) }
      end

      # Declares that the game's own step check carries a surfer down from any tile of a fall, not its crest alone, on an
      # engine before the forced steps (carries_down?).
      def self.crestless_falls!; @crestless = true; end

      # Declares that in this game a step on foot onto water starts the surf by itself, so that none is waded (wades?).
      def self.steps_surf!; @steps_surf = true; end

      # True if an event the player cannot walk through stands on (x,y).
      def self.solid_event_at?(x, y)
        PokeAccess::World::Events.anchored(x, y).any? { |r| !r.through && !r.char.to_s.empty? }
      end

      # True if a field-move obstacle stands on (x,y) as it is, even while the assisted search sets it aside, or a
      # boulder where a push search has it (with_rocks): no jump lands on it and no slide crosses it (the engine stops
      # them), only a step up to it can carry its gate.
      def self.obstacle_at?(x, y)
        return true if @rocks && @rocks.call(x, y)
        !Effects.gate_at(x, y).nil? && solid_event_at?(x, y)
      end

      # Runs the block with rocks, a call of (x, y) true where a push search's state has a boulder, standing for
      # obstacle_at? while the boulders are lent through to the engine.
      def self.with_rocks(rocks)
        was = @rocks
        @rocks = rocks
        yield
      ensure
        @rocks = was
      end
    end
  end
end
