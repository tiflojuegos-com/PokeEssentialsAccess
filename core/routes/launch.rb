module PokeAccess
  module Routes
    # Where a way across water leaves the ground walked on foot: one search from the player with surfing allowed
    # (Moves::SURF_PLAN), priced in the route style, toward the tiles a surf ends on, and on its way the last tile
    # walked before the water. A way that needs an assisted step too, before the water or past it, is searched with both
    # (over).
    module Launch
      # The states one question's search may take in effort mode.
      NODES = 20000

      # [x, y, facing] of the last tile walked on the cheapest way to goal, where it takes to water (the block tells a
      # walked tile); nil when it crosses no water or none is found within NODES (effort mode) or the deadline.
      def self.toward(goal, cost, include_field = false, &walked)
        mode = Moves::LEDGE | Moves::SURF_PLAN
        PokeAccess::Pathfinder.searching do |op|
          lim = op.mode == :effort ? Limits.new(:effort, NODES, 0) : op
          t = Tables.new({}, {}, {}, {}, {}, lim)
          r = Search.run(goal, cost, mode, :astar, Search.bound_for(goal, mode), nil, t)
          op.cut! if r.status == :cut && !lim.equal?(op)
          s = r.status == :found ? reached(t, goal) : nil
          s ? push_off(t, s, include_field, &walked) : nil
        end
      end

      # Where the way to goal that both surfs and takes an assisted step first does either, as [x, y, the way to push
      # off or nil, the step's gate or nil]; nil when the regions with both (Regions.over) get there by none, or are not
      # walked far enough yet to tell, which is a search cut short. Searched with the obstacles set aside and the walkers
      # the regions lend through lent too.
      def self.over(goal)
        pf = PokeAccess::Pathfinder
        told = Regions.over.status(goal.tiles, goal.entry)[0]
        return pf.limits.cut! if told == :unknown
        return nil unless told == :yes
        mode = Regions::VARIANTS[:over][0]
        style = (PokeAccess::Config.route_style rescue :shortest)
        pf.searching do |op|
          pf.with_gates_open do
            PokeAccess::World::Probe.lend_through(Regions.lendable_walkers) do
              r = Regions.searched(goal, CostModel.new(style), mode, nil)
              r.nil? ? op.cut! : (r.status == :found ? first_stop(r.route, mode) : nil)
            end
          end
        end
      end

      # Where route, taken with mode from the player, first leaves the ground walked to for water (walked_ground?) or
      # takes an assisted step, as over answers it; nil where it does neither. Each tile is read at the level it was stepped
      # from (push_off).
      def self.first_stop(route, mode)
        pf = PokeAccess::Pathfinder
        x = $game_player.x
        y = $game_player.y
        lvl = pf.bridge_level
        ground = pf.walked_ground?(x, y)
        Moves.trace(x, y, lvl, route, mode).each_with_index do |s, i|
          return [x, y, nil, s.gate.dup] if s.gate
          pf.use_level(lvl)
          on = pf.walked_ground?(s.x, s.y)
          return [x, y, route[i], nil] if ground && !on && Moves.surf_water?(s.x, s.y)
          x = s.x
          y = s.y
          lvl = s.level
          ground = on
        end
        nil
      end

      # The first state of the one goal tile the search settled (on either bridge level), else the state that ends on a
      # move onto its entry (Search.entered), or nil.
      def self.reached(t, goal)
        pf = PokeAccess::Pathfinder
        goal.tiles.each do |x, y|
          pf::LEVELS.each do |l|
            next unless goal.floor_ok?(l)
            k = pf.skey(x, y, l)
            return t.first[k] if t.settled[k]
          end
        end
        es = goal.entry && Search.entry_state(goal.entry)
        es && t.came[es] ? es : nil
      end

      # First push-off from reachable shore, or a waterfall climb earlier in the route when returning field actions.
      # A push-off stays [x, y, facing]; a climb adds :waterfall. Each tile is read at the level it was stepped from, not
      # the search's last, from where water under a bridge reads as the bridge.
      def self.push_off(t, s, include_field)
        pf = PokeAccess::Pathfinder
        links = []
        while (link = t.came[s])
          links.push([link[0], s, link[1]])
          s = link[0]
        end
        links.reverse_each do |p, c, d|
          px, py = tile_of(p)
          cx, cy = tile_of(c)
          pf.use_level(pf::LEVELS[p / 5 % 4])
          return [px, py, d] if yield(px, py) && !yield(cx, cy) && Moves.surf_water?(cx, cy)
          if include_field && d == 8 && px == cx && cy < py - 1 && Moves.surf_water?(px, py) &&
             Moves.waterfall_ascent(px, py - 1) == [cx, cy]
            return [px, py, d, :waterfall]
          end
        end
        nil
      end

      # The [x, y] of a search state (Search.run: the tile's state key times 5 and the way it was arrived from), or of the
      # tile a route's last move steps onto (Search.entry_state).
      def self.tile_of(s)
        k = s < 0 ? -1 - s : s / 5 / 4
        [k / PKEY_STRIDE, k % PKEY_STRIDE]
      end
    end
  end
end
