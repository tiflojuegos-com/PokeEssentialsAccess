module PokeAccess
  # Locator part 3 of 3 (core): holds all locator state, builds/cycles the target list by category,
  # numbers targets, speaks the focused target/route/coords, and drives everything once per map frame.
  # Naming lives in locator_naming, surface targets in locator_surfaces; the guides toward the target are Guide's.
  module Locator
    @targets = []; @ti = 0; @cat_id = :all; @target = nil
    @last_map_id = nil; @last_map_ref = nil
    @surface_cache = nil; @surface_cache_pos = nil
    @interp_running = false
    @teleport_causes = []
    @move_causes = []

    # The categories whose targets are made by the locator itself, not events: never hidden by reach, nor grouped by
    # room.
    SYNTHETIC = [:surfaces, :puzzles, :marks]

    # Category symbol => spoken-name localization key.
    TCAT_KEYS = { :all => :tcat_all, :people => :tcat_people, :objects => :tcat_objects,
                  :exits => :tcat_exits, :signs => :tcat_signs, :extras => :tcat_extras,
                  :surfaces => :tcat_surfaces, :puzzles => :tcat_puzzles, :lens => :tcat_lens,
                  :marks => :tcat_marks, :scenes => :tcat_scenes }

    # The spoken name of a target category.
    def self.cat_name(cat)
      PokeAccess::I18n.t(TCAT_KEYS[cat] || :tcat_all)
    end

    # A relative direction phrase from a delta (e.g. "3 left, 2 up").
    def self.dir_phrase(dx, dy)
      parts = []
      parts.push("#{dx.abs} #{PokeAccess::I18n.t(dx < 0 ? :dir_left : :dir_right)}") if dx != 0
      parts.push("#{dy.abs} #{PokeAccess::I18n.t(dy < 0 ? :dir_up : :dir_down)}") if dy != 0
      parts.empty? ? PokeAccess::I18n.t(:loc_here) : parts.join(", ")
    end

    # The player's category override for an event (:people/:objects/:exits/:signs), or nil for auto.
    def self.tag_override(ev)
      eid = event_id_of(ev)
      return nil unless $game_map && eid
      PokeAccess::Tags.category($game_map.map_id, eid)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # True if the player hid this event (Ctrl+K), so it is left out of the locator entirely.
    def self.tag_hidden?(ev)
      eid = event_id_of(ev)
      return false unless $game_map && eid
      PokeAccess::Tags.hidden?($game_map.map_id, eid)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True if an event belongs in the given target category: the player's override (Ctrl+K) wins over detection while
    # there is something of it (still_there?), and an exit, a locked door's included (locked_door?), never counts as a
    # person or an object, sprite or not. A sheet counts where a sighted player sees it (visible?), not one left
    # transparent or drawn at no opacity.
    def self.in_category?(ev, cat)
      ov = tag_override(ev)
      return (cat == :all || cat == ov) && still_there?(ev) if ov
      named = (!ev.character_name.to_s.empty? && visible?(ev)) || pc_terminal?(ev) || PokeAccess::HealingFloors.event?(ev)
      case cat
      when :exits  then transfer_event?(ev) || locked_door?(ev)
      when :signs  then sign_event?(ev)
      when :extras then !named && examinable?(ev) && !sign_event?(ev) && !transfer_event?(ev)
      when :lens   then lens_told?(ev)
      when :scenes then PokeAccess::SceneTriggers.event?(ev)
      when :all    then named || transfer_event?(ev) || examinable?(ev) || lens_told?(ev)
      else              named && !transfer_event?(ev) && !locked_door?(ev) && event_category(ev) == cat
      end
    end

    # True while an event the player gave a category has something to locate: drawn, or doing something an unseen one is
    # listed for. A ball picked up or a person gone has nothing, and its category waits for it to come back.
    def self.still_there?(ev)
      visible?(ev) || pc_terminal?(ev) || PokeAccess::HealingFloors.event?(ev) || transfer_event?(ev) || locked_door?(ev) ||
        examinable?(ev) || (lens_tile?(ev) && lens_left?(ev)) || PokeAccess::SceneTriggers.event?(ev)
    end

    # The categories to cycle now: the configured ones, with puzzles, lens (#EOT tiles told, lens_told?) and marks only
    # while there is something to locate in them.
    def self.active_categories
      base = PokeAccess::Config.categories.reject { |c| [:puzzles, :lens, :marks, :scenes].include?(c) }
      base += [:puzzles] if (PokeAccess::Puzzles.has_locator_targets? rescue false)
      base += [:lens] if any_lens_tile?
      base += [:marks] if marks_here?
      base += [:scenes] if PokeAccess::SceneTriggers.any?
      base
    end

    # True if the current map carries at least one of the player's marks or a target of the free camera's, gating the
    # :marks category.
    def self.marks_here?
      !!($game_map && (PokeAccess::Marks.any_on?($game_map.map_id) || !PokeAccess::Camera.targets.empty?))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True if the current map holds a lens (#EOT) tile to tell of, a reachable one while hiding; gates :lens.
    def self.any_lens_tile?
      return false unless $game_map
      tiles = $game_map.events.values.select { |ev| lens_told?(ev) }
      return false if tiles.empty?
      return true unless hiding_unreachable?
      tiles.any? { |ev| reachable?(ev) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The category the list shows: the one chosen while it can be cycled to, else all.
    def self.category
      cats = active_categories
      cats.include?(@cat_id) ? @cat_id : cats[0]
    end

    # Rebuilds the target list of the category shown, in the order chosen (target_order), numbers its targets
    # (number_of) and keeps the selection by identity.
    def self.rebuild_targets
      @targets_stale = false
      @targets = []
      @door_ids = {}
      return unless $game_map && $game_player
      cat = category
      all = candidates(cat)
      @rank = {}
      all.each_with_index { |t, i| @rank[identity(t)] = rank_key(t, i) }
      ranks = static_ranks(cat, all)
      @static = {}
      ranks.keys.sort_by { |id| ranks[id] }.each_with_index { |id, i| @static[id] = i + 1 }
      @static_total = ranks.length
      @targets = ordered(filtered(all, cat), cat)
      @dynamic = numbered(@targets)
      reselect
    end

    # Every target of category cat on the map before any is hidden: its events (a wide doorway as one, see
    # cluster_exits, from the focus), the connections the player can step off the map into and the places a page sends
    # them off from (place_targets), or its synthetic targets.
    def self.candidates(cat)
      case cat
      when :surfaces then (surface_targets.dup rescue [])
      when :puzzles then (once(PokeAccess::Puzzles.category_targets) rescue [])
      when :marks then mark_targets
      else
        at = PokeAccess::Camera.focus
        list = $game_map.events.values.select { |ev| in_category?(ev, cat) && !hidden?(ev) }
        list = cluster_exits(list, at[0], at[1])
        list = cluster_rows(list, cat == :scenes ? :scene : :heal, at[0], at[1])
        if cat == :exits || cat == :all
          list.concat(connection_targets.map { |t| aim_connection(t) }.compact)
          list.concat(place_targets)
        end
        cat == :all && (PokeAccess::Config.everything_extras rescue false) ? with_extras(list) : list
      end
    end

    # The all category's targets with the puzzles', the surfaces' and the marks' (everything_extras), each once: a puzzle
    # spot on an event stands for that event.
    def self.with_extras(events)
      puzzles = candidates(:puzzles).reject { |t| (ev = puzzle_event_of(t)) && tag_hidden?(ev) }
      replaced = {}
      puzzles.each { |t| ev = puzzle_event_of(t); replaced[ev.id] = true if ev }
      list = events.reject { |t| !t.is_a?(SurfaceTarget) && replaced[t.id] }
      once(list + puzzles + candidates(:surfaces) + candidates(:marks))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      events
    end

    # A list with each target once, the first of those that share an identity: past the second of two, J and L would
    # find the first again and never go on.
    def self.once(list)
      seen = {}
      list.select do |t|
        id = identity(t)
        fresh = !seen[id]
        seen[id] = true
        fresh
      end
    end

    # The event a puzzle spot stands on, or nil for a spot of its own tile.
    def self.puzzle_event_of(t)
      return nil unless t.is_a?(SurfaceTarget) && t.ref.is_a?(Integer)
      ev = $game_map.events[t.ref]
      ev && ev.x == t.x && ev.y == t.y ? ev : nil
    end

    # The targets of all to list in category cat: with hide_noninteractive only interactable ones (but in lens); while
    # hiding unreachable ones, only those the player can get to, map edges included (all when none can, but in lens).
    # Both room modes leave out the rooms the map draws apart (room_apart?), and those its transfers join while something
    # of the player's own is left; a room not known yet counts as it.
    def self.filtered(all, cat)
      return all if SYNTHETIC.include?(cat)
      list = all
      if cat != :lens && (PokeAccess::Config.hide_noninteractive rescue false)
        list = list.select { |t| t.is_a?(SurfaceTarget) || interactable?(t) }
      end
      return list unless hiding?
      if hiding_unreachable?
        reachable_only = list.select { |t| reachable?(t) }
        list = reachable_only if cat == :lens || !reachable_only.empty?
      end
      if [:room, :other_rooms].include?((PokeAccess::Config.hide_unreachable rescue nil))
        list = list.reject { |t| room_apart?(t) }
        own = list.select { |t| (room_depth(t) || 0) == 0 }
        list = own unless own.empty?
      end
      list
    end

    # The regions on foot whose presses rank targets under the walk order (target_order), nil under any other: they count
    # from the player, so none while the free camera is open, and the nearest to it comes first.
    def self.walk_regions
      return nil if (PokeAccess::Config.target_order rescue :near) != :walk || PokeAccess::Camera.active?
      PokeAccess::Routes::Regions.foot
    end

    # The targets in the order chosen (target_order), each one's key kept for J and L: :near by distance from the focus
    # (Camera.focus) counting no walls, :walk by fewest presses (Routes::Regions#presses_to; no way, or none known yet,
    # last by distance; as :near while the free camera is open, walk_regions), :fixed alone; while rooms are told apart the player's own room comes first, except in :fixed. Ties go by rank_key.
    def self.ordered(list, cat)
      order = (PokeAccess::Config.target_order rescue :near)
      reg = walk_regions
      order = :near if order == :walk && reg.nil?
      px, py = PokeAccess::Camera.focus
      rooms = order != :fixed && !SYNTHETIC.include?(cat) && rooms_apart?
      @keys = {}
      list.each do |t|
        id = identity(t)
        d = (t.x - px).abs + (t.y - py).abs
        g = reg && goal_of(t)
        w = g && reg.presses_to(g.tiles, g.way_in)
        key = case order
              when :fixed then [0, 0]
              when :walk then w ? [0, w] : [1, d]
              else [0, d]
              end
        @keys[id] = [rooms ? (room_depth(t) || 1000) : 0] + key + @rank[id]
      end
      list.sort_by { |t| @keys[identity(t)] }
    end

    # A target's identity, the same across rebuilds: an event's id (a wide doorway's, the least of its tiles' ids), a
    # connection's destination map, any other synthetic target's key with what it was made for (its ref; :surface for
    # a surface, whichever of its tiles is nearest) or else its tile.
    def self.identity(t)
      return [:event, (@door_ids && @door_ids[t.id]) || t.id] unless t.is_a?(SurfaceTarget)
      return [:edge, t.ref] if t.key.nil?
      t.ref.nil? ? [t.key, t.x, t.y] : [t.key, t.ref]
    end

    # A target's place in the fixed order: events by id (a wide doorway by its least), then connections by destination
    # map, then the synthetic targets in the order their source lists them (i).
    def self.rank_key(t, i)
      id = identity(t)
      case id[0]
      when :event then [0, id[1].to_i]
      when :edge then [1, id[1].to_i]
      else [2, i]
      end
    end

    # The fixed-order ranks the static numbers count (number_of), as { identity => rank_key }: of an event category,
    # every target of it seen since the map was entered, so a number keeps its gap when its target goes or is hidden;
    # of a synthetic one, and of all while it takes in the synthetic ones (everything_extras), whose ranks change with
    # each list, those it has now.
    def self.static_ranks(cat, all)
      now = {}
      all.each { |t| now[identity(t)] = @rank[identity(t)] }
      return now if SYNTHETIC.include?(cat) || (cat == :all && (PokeAccess::Config.everything_extras rescue false))
      seen = ((@seen ||= {})[cat] ||= {})
      seen.merge!(now)
    end

    # Numbers targets in the fixed order from 1, as { identity => number }.
    def self.numbered(list)
      out = {}
      list.map { |t| identity(t) }.sort_by { |id| @rank[id] }.each_with_index { |id, i| out[id] = i + 1 }
      out
    end

    # Points the selection at its target in the fresh list, found by identity; a target gone from it keeps the index,
    # or goes to the first one when that index is past the list's end.
    def self.reselect
      sel = @target && identity(@target)
      i = sel && @targets.index { |t| identity(t) == sel }
      if i
        @ti = i
        @target = @targets[i]
      elsif @ti >= @targets.length
        @ti = 0
      end
    end

    # Collapses a wide doorway (8-connected transfer tiles with one exit, see same_exit?) into the tile that stands for
    # it (door_rank), chained by union-find, noting for each of its tiles the least id among them, its identity; other
    # events pass through, and order is not kept.
    def self.cluster_exits(events, px, py)
      return events if events.length <= 1
      doors = []
      descs = []
      events.each_with_index do |ev, i|
        d = (transfer_event?(ev) rescue false) ? exit_descriptor(ev) : nil
        next if d.nil?
        doors.push(i)
        descs.push(d)
      end
      return events if doors.length <= 1
      groups = PokeAccess::Util.union_groups(doors.length) do |a, b|
        same_exit?(descs[a], descs[b]) &&
          (events[doors[a]].x - events[doors[b]].x).abs <= 1 &&
          (events[doors[a]].y - events[doors[b]].y).abs <= 1
      end
      is_door = {}
      doors.each { |i| is_door[i] = true }
      kept = {}
      reg = walk_regions
      groups.each do |idxs|
        best = idxs.min_by { |k| door_rank(events[doors[k]], px, py, reg) }
        kept[doors[best]] = true
        least = idxs.map { |k| events[doors[k]].id }.min
        idxs.each { |k| @door_ids[events[doors[k]].id] = least } if @door_ids
      end
      out = []
      events.each_with_index { |ev, i| out.push(ev) if kept[i] || !is_door[i] }
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      events
    end

    # Collapses each row of events of a kind (EventRows: :scene, :heal) into the tile that stands for it, ranked as a
    # wide doorway's (door_rank), noting for each of its tiles the least id among them, its identity; the other events
    # pass through.
    def self.cluster_rows(events, kind, px, py)
      by_group = {}
      events.each { |ev| (by_group[PokeAccess::EventRows.group_of(kind, ev).min] ||= []).push(ev) }
      return events if by_group.length == events.length
      reg = walk_regions
      by_group.map do |least, evs|
        next evs[0] if evs.length == 1
        evs.each { |ev| @door_ids[ev.id] = least } if @door_ids
        evs.min_by { |ev| door_rank(ev, px, py, reg) }
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      events
    end

    # How a wide doorway's tile ranks to stand for it: one the player can get to first (walked for while hiding), then
    # the fewest presses on foot with reg (the walk order's regions), else the nearest counting no walls.
    def self.door_rank(ev, px, py, reg)
      g = reg && goal_of(ev)
      w = g && reg.presses_to(g.tiles, g.way_in)
      [reach_status(ev, hiding?)[0] == :no ? 1 : 0, w ? 0 : 1, w || (ev.x - px).abs + (ev.y - py).abs]
    end

    # An exit's destination for clustering: the transfer command's [map, x, y], else the known map, else
    # the sprite name (doorway tiles are distinct events that share a sprite).
    def self.exit_descriptor(ev)
      xy = (transfer_command_dest_xy(ev) rescue nil)
      return [:xy, xy[0], xy[1], xy[2]] unless xy.nil?
      map = (transfer_command_dest(ev) || transfer_script_dest(ev) rescue nil)
      return [:map, map] unless map.nil?
      [:char, (ev.character_name.to_s rescue "")]
    end

    # True if two exit descriptors belong to one doorway: the same map with landing spots within a tile of each other,
    # or, with no known landing spot, the same script map or sprite.
    def self.same_exit?(a, b)
      return false if a.nil? || b.nil?
      if a[0] == :xy
        b[0] == :xy && a[1] == b[1] && (a[2] - b[2]).abs <= 1 && (a[3] - b[3]).abs <= 1
      else
        a == b
      end
    end

    # True unless the player cannot get to the target (reach_status); true while that cannot be told yet.
    def self.reachable?(t)
      reach_status(t)[0] != :no
    rescue StandardError => e
      PokeAccess.swallowed(e)
      true
    end

    # How many rooms away the target lies, by the fewest transfers to other spots of the map on the way: 0 in the
    # player's own. Nil unless rooms_apart?, for a synthetic target but a map edge, and until the regions are all
    # walked and reach it.
    def self.room_depth(t)
      return nil if t.nil? || (t.is_a?(SurfaceTarget) && !edge?(t)) || !rooms_apart?
      s = reach_status(t)
      s[0] == :yes && PokeAccess::Routes::Regions.foot.done? ? s[1] : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the target is in a room the map draws apart from the player's (Rooms), with no way known between them.
    def self.room_apart?(t)
      return false if t.nil? || PokeAccess::Camera.target?(t)
      PokeAccess::Rooms.other?(t.x, t.y) && reach_status(t)[0] != :yes
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Whether the player can get to the target, the answer the routes give up by too (Routes::Planner.reach of
    # goal_of), walked on within the question's allowance with walk.
    def self.reach_status(t, walk = true)
      PokeAccess::Routes::Planner.reach(goal_of(t), walk)
    end

    # What getting to a target means, the same for hiding it, ordering it and routing to it (Routes::Planner.goal_for).
    def self.goal_of(t)
      PokeAccess::Routes::Planner.goal_for(t.x, t.y, onto?(t))
    end

    # True for a target stood on rather than acted on: a spot to dive at or come up, a map edge, a puzzle's floor
    # (Puzzles.onto?), or the free camera's trail and a destination the player can stand on (Camera.onto?).
    def self.onto?(t)
      return PokeAccess::Camera.onto?(t) if PokeAccess::Camera.target?(t)
      return true if dive_key(t) || edge?(t) || PokeAccess::Puzzles.onto?(t)
      PokeAccess::SceneTriggers.onto?(t) || PokeAccess::HealingFloors.onto?(t)
    end

    # True for a map edge's exit, the synthetic target with no surface kind.
    def self.edge?(t)
      t.is_a?(SurfaceTarget) && t.key.nil?
    end

    # True while either reachability or room filtering asks the regions about targets.
    def self.hiding?
      hiding_unreachable? || (PokeAccess::Config.hide_unreachable rescue :off) == :other_rooms
    end

    # The original modes also leave unreachable targets out; room-only keeps them.
    def self.hiding_unreachable?
      m = (PokeAccess::Config.hide_unreachable rescue :off)
      m == :unreachable || m == :room
    end

    # True when the regions tell rooms apart: while hiding, whose filter already asks them, on a map with a transfer
    # to another spot of itself.
    def self.rooms_apart?
      return false unless hiding?
      (PokeAccess::Routes::Effects.warp_map? rescue false) ? true : false
    end

    # The selected target, nil with none.
    def self.target; @target; end

    # True when the current target still applies: a mark still set, a free camera's target still fixed, a surface tile,
    # or an event still on the map with something to locate (in_category? of all, or a scene trigger still waiting):
    # not one erased, nor an item ball picked up, nor a scene already played.
    def self.target_valid?
      return false unless @target && $game_map
      return !PokeAccess::Marks.get($game_map.map_id, @target.x, @target.y).nil? if mark_target?(@target)
      return PokeAccess::Camera.holds?(@target) if PokeAccess::Camera.target?(@target)
      return true if @target.is_a?(SurfaceTarget)
      id = (@target.id rescue nil)
      return false unless !id.nil? && $game_map.events[id] == @target
      in_category?(@target, :all) || PokeAccess::SceneTriggers.event?(@target)
    end

    # The puzzle targets made on an event's tile, their ref its id; a goal box carries its piece's, and lies elsewhere.
    ON_EVENT = [:puzzle_control, :puzzle_spot, :puzzle_cell, :puzzle_value, :puzzle_hidden, :statue]

    # Puts a selected puzzle target on the tile its event stands on now, for K and the guides: the list, made anew by J
    # and L, is not made for an event that walks.
    def self.follow_event
      t = @target
      return unless $game_map && t.is_a?(SurfaceTarget) && t.ref && ON_EVENT.include?(t.key)
      ev = $game_map.events[t.ref]
      t.x, t.y = ev.x, ev.y if ev
    end

    # Ensures a valid target: a stale list is rebuilt keeping the selection, and a vanished target is replaced by the
    # one now at its index.
    def self.ensure_target
      follow_event
      if @targets_stale && target_valid?
        rebuild_targets
        return
      end
      return if target_valid?
      rebuild_targets
      @ti = @targets.length - 1 if @ti >= @targets.length
      @ti = 0 if @ti < 0
      @target = @targets[@ti]
    end

    # Selects the target at the current index and announces it, after said (a line to say first) if any.
    def self.select_current(said = nil)
      @target = @targets[@ti]
      announce_selected(true, said)
      PokeAccess::Guide.arm(:cane)
      PokeAccess::Guide.arm(:steps)
    end

    # Selects a target the list may not hold (the free camera's destination or trail), the guides armed as for one J
    # and L select; the list is rebuilt on its next use, so the target shows in its category.
    def self.pick(t)
      @target = t
      invalidate_targets
      PokeAccess::Guide.arm(:cane)
      PokeAccess::Guide.arm(:steps)
    end

    # Moves the selection by delta (+1/-1) along the freshly rebuilt list: from the selected target, or, when it is no
    # longer listed, to the next (or previous) one in the order it held. A category gone, or left empty, gives way to
    # all, said before the target.
    def self.step(delta)
      sel = @target && identity(@target)
      prev = sel && (@keys || {})[sel]
      rebuild_targets
      said = back_to_all
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_no_targets), true) if @targets.empty?
      i = sel && @targets.index { |t| identity(t) == sel }
      @ti = if i then (i + delta) % @targets.length
            elsif prev then past(prev, delta)
            else @ti % @targets.length
            end
      select_current(said)
    end

    # When the chosen category is out of the cycle, or its list came out empty, shows all instead: the category line
    # to say before the target, or nil.
    def self.back_to_all
      cat = category
      return nil if cat == @cat_id && (!@targets.empty? || cat == :all)
      @cat_id = active_categories[0]
      rebuild_targets if cat != @cat_id
      PokeAccess::I18n.t(:loc_category, :cat => cat_name(@cat_id), :n => @targets.length)
    end

    # Where L (delta 1) or J (-1) goes when the selection is gone: the first target ordered after the key it held
    # (prev), or the last before it, round the list.
    def self.past(prev, delta)
      keys = @targets.map { |t| @keys[identity(t)] }
      if delta > 0
        keys.index { |k| (k <=> prev) > 0 } || 0
      else
        keys.rindex { |k| (k <=> prev) < 0 } || keys.length - 1
      end
    end

    # The shared rename flow: announce "label for X", prompt with the current value, save the name typed (via the
    # block) in dict and say so, or that it could not be saved; a blank answer, which is also what Escape gives, changes
    # nothing and says it was cancelled. The game's input is the text field's while it runs, the free camera open or not
    # (Camera.lend).
    # keys: [announce_key, prompt_key, saved_key].
    def self.prompt_rename(current_name, current_value, keys, dict)
      PokeAccess.speak(PokeAccess::I18n.t(keys[0], :name => current_name), true)
      txt = (PokeAccess::Camera.lend { pbEnterText(PokeAccess::I18n.t(keys[1]), 0, 40, current_value) } rescue nil).to_s.strip
      return PokeAccess.speak(PokeAccess::I18n.t(:cancelled), true) if txt.empty?
      yield(txt)
      PokeAccess.speak(dict.outcome(PokeAccess::I18n.t(keys[2], :label => txt)), true)
    end

    # The player's marks on this map as synthetic targets (SurfaceTarget with the key :mark), then the free camera's
    # destination and trail (Camera.targets).
    def self.mark_targets
      mid = $game_map.map_id
      PokeAccess::Marks.on_map(mid).map { |x, y, name| SurfaceTarget.new(x, y, name, :mark) } + PokeAccess::Camera.targets
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # True if a target is one of the player's marks (a synthetic target carrying the :mark key).
    def self.mark_target?(t)
      t.is_a?(SurfaceTarget) && t.key == :mark
    end

    # The map-event id of a target, or nil for a synthetic one (a surface, a mark, a map edge). Checked by class, not
    # respond_to?(:id): on 1.8.7 every object has Object#id.
    def self.event_id_of(t)
      return nil if t.nil? || t.is_a?(SurfaceTarget)
      (t.id rescue nil)
    end

    # Gives the focused object a custom spoken label (Shift+K), stored in the shareable tag dictionary under each of
    # its tiles (tag_ids); a blank answer keeps the one it has, which the Ctrl+K menu takes off. Surfaces (no event
    # id) cannot be tagged.
    def self.rename_target
      ensure_target
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_nothing_selected), true) if @target.nil?
      return edit_mark(@target.x, @target.y) if mark_target?(@target)
      eid = event_id_of(@target)
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_cant_label), true) unless $game_map && eid
      mid = $game_map.map_id
      ids = tag_ids(@target)
      cur = (PokeAccess::Tags.get(mid, eid) rescue nil).to_s
      keys = [:loc_label_for, :loc_label_prompt, :loc_label_saved]
      prompt_rename(target_name(@target), cur, keys, PokeAccess::Tags) do |label|
        PokeAccess::Tags.set(mid, ids, label)
      end
    end

    # The map-event ids a tag on target t goes under: every tile of a wide doorway (as cluster_exits noted them at the
    # last rebuild), else its own id.
    def self.tag_ids(t)
      eid = event_id_of(t)
      least = (@door_ids || {})[eid]
      return [eid] if least.nil?
      @door_ids.keys.select { |k| @door_ids[k] == least }.sort
    end

    # Renames the current map (Shift+M), stored in the shareable map-name dictionary; on a map the player has named, a
    # menu first offers to rename it or to restore the game's own name. The override also drives how exits to this
    # map are announced.
    def self.rename_map
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_cant_label), true) unless $game_map
      mid = $game_map.map_id
      cur = (PokeAccess::MapNames.get(mid) rescue nil).to_s
      unless cur.empty?
        sel = (show_menu(PokeAccess::I18n.t(:map_menu, :name => map_name(mid).to_s),
                         [PokeAccess::I18n.t(:tag_rename), PokeAccess::I18n.t(:map_restore), PokeAccess::I18n.t(:back)], 3) rescue 2)
        if sel == 1
          PokeAccess::MapNames.delete(mid)
          return PokeAccess.speak(PokeAccess::MapNames.outcome(PokeAccess::I18n.t(:map_label_removed)), true)
        end
        return unless sel == 0
      end
      keys = [:map_label_for, :map_label_prompt, :map_label_saved]
      prompt_rename(map_name(mid).to_s, cur, keys, PokeAccess::MapNames) do |label|
        PokeAccess::MapNames.set(mid, label)
      end
    end

    # Category options the player can force via Ctrl+K: nil = automatic detection, then the categories.
    TAG_OVERRIDES = [nil, :people, :objects, :exits, :signs]

    # The Ctrl+K menu's entries => their label keys.
    TAG_MENU_KEYS = { :rename => :tag_rename, :unname => :tag_unname, :recat => :tag_recat, :hide => :tag_hide,
                      :back => :back }

    # Shows a choice message and returns the chosen (or cancel) index, through Kernel.pbMessage on gen-6 and the
    # global pbMessage elsewhere, with the game's input the window's, the free camera open or not (Camera.lend).
    def self.show_menu(msg, choices, cancel)
      PokeAccess::Camera.lend do
        Kernel.respond_to?(:pbMessage) ? Kernel.pbMessage(msg, choices, cancel) : pbMessage(msg, choices, cancel)
      end
    end

    # The Ctrl+K menu for the focused object, in the game's choice window: rename it, take off the name the player gave
    # it (offered only while it has one), recategorise or hide it (Tags), each of its tiles (tag_ids). Once hidden
    # nothing is selected, so a guide on says the target was lost.
    def self.tag_menu
      ensure_target
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_nothing_selected), true) if @target.nil?
      return mark_menu(@target) if mark_target?(@target)
      eid = event_id_of(@target)
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_cant_label), true) unless $game_map && eid
      mid = $game_map.map_id
      ids = tag_ids(@target)
      loop do
        named = !(PokeAccess::Tags.get(mid, eid) rescue nil).to_s.empty?
        acts = named ? [:rename, :unname, :recat, :hide, :back] : [:rename, :recat, :hide, :back]
        sel = (show_menu(PokeAccess::I18n.t(:tag_menu, :name => target_name(@target)),
                         acts.map { |a| PokeAccess::I18n.t(TAG_MENU_KEYS[a]) }, acts.length) rescue acts.length - 1)
        case acts[sel]
        when :rename
          rename_target
        when :unname
          PokeAccess::Tags.set(mid, ids, "")
          PokeAccess.speak(PokeAccess::Tags.outcome(PokeAccess::I18n.t(:loc_label_removed)), true)
        when :recat
          labels = TAG_OVERRIDES.map { |c| PokeAccess::I18n.t(c.nil? ? :tag_auto : TCAT_KEYS[c]) }
          ci = (show_menu(PokeAccess::I18n.t(:tag_cat_prompt), labels, labels.length + 1) rescue -1)
          if ci >= 0 && ci < TAG_OVERRIDES.length
            PokeAccess::Tags.set_category(mid, ids, TAG_OVERRIDES[ci])
            rebuild_targets
            PokeAccess.speak(PokeAccess::Tags.outcome(PokeAccess::I18n.t(:tag_recat_done, :cat => labels[ci])), true)
          end
        when :hide
          nm = target_name(@target)
          PokeAccess::Tags.set_hidden(mid, ids, true)
          rebuild_targets
          @ti = 0; @target = nil
          return PokeAccess.speak(PokeAccess::Tags.outcome(PokeAccess::I18n.t(:tag_hidden_done, :name => nm)), true)
        else
          return
        end
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The number a target is said with and its total, by target_numbering: its place in the list (:off), in the fixed
    # order among those listed (:dynamic), or among every target of the category seen on the map, gaps kept for those
    # hidden or gone (:static, static_ranks). Nil for a target the list does not hold.
    def self.number_of(t)
      id = identity(t)
      case (PokeAccess::Config.target_numbering rescue :dynamic)
      when :off
        i = @targets.index { |x| identity(x) == id }
        i ? [i + 1, @targets.length] : nil
      when :static then (n = (@static || {})[id]) ? [n, @static_total] : nil
      else (n = (@dynamic || {})[id]) ? [n, @targets.length] : nil
      end
    end

    # The walking route to a target and the suffix it is said with: [route or nil, the list's suffix (Routes::Text)].
    def self.route_phrase(target)
      plan = route_plan(target)
      [plan.kind == :walk ? plan.route : nil, PokeAccess::Routes::Text.listing(plan)]
    rescue StandardError => e
      PokeAccess.log_once("route_phrase", e)
      [nil, ""]
    end

    # The note on a target in another room of the map: "in another room", or how many rooms away; nil in the
    # player's own room, where it cannot be told, or when the room_note reading leaves it out. The regions tell it
    # while rooms_apart?, else the route about to be said, by the transfers it goes through; with neither, the map does
    # where it draws its rooms apart (room_apart?), but for the free camera, which looks from elsewhere.
    def self.room_note(t, path)
      return nil unless PokeAccess::Verbosity.keep?(:room_note, :medium)
      n = rooms_apart? ? room_depth(t) : (path.respond_to?(:rooms) ? path.rooms : nil)
      n = 1 if n.nil? && !PokeAccess::Camera.active? && room_apart?(t)
      return nil if n.nil? || n <= 0
      n == 1 ? PokeAccess::I18n.t(:loc_other_room) : PokeAccess::I18n.t(:loc_rooms_away, :n => n)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The way to a target (Routes::Planner), to stand on it or to act on it as goal_of takes it; along the free camera's
    # trail, its own (Camera.plan); for a puzzle's goal with the assist, the way to push its piece into it
    # (Puzzles.carry_plan); with the assist, the way a puzzle of the map plans itself (Puzzles.way_plan).
    def self.route_plan(t)
      onto = onto?(t)
      PokeAccess::Camera.plan(t) || PokeAccess::Puzzles.carry_plan(t) || PokeAccess::Puzzles.way_plan(t, onto) ||
        PokeAccess::Routes::Planner.plan(t.x, t.y, onto)
    rescue StandardError => e
      PokeAccess.log_once("route_plan", e)
      PokeAccess::Routes::Plan.new(:none)
    end

    # Speaks the direction to the selected target from the focus (Camera.focus; on a map edge's exit, the way off the
    # map: edge_out), and with withname its name, the marks shown over it, its number and walking distance too (not
    # while the free camera is open), after said (a line to say first) if any.
    def self.announce_selected(withname, said = nil)
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_nothing_selected), true) if @target.nil? || $game_player.nil?
      at = PokeAccess::Camera.focus
      out = edge_out(@target)
      phrase = out ? PokeAccess::Routes::Text.out(out) : dir_phrase(@target.x - at[0], @target.y - at[1])
      unless withname
        return PokeAccess.speak(phrase, true)
      end
      ord = number_of(@target)
      ordtxt = ord ? (PokeAccess::I18n.t(:loc_count, :n => ord[0], :total => ord[1]) + ", ") : ""
      path, steps = PokeAccess::Camera.active? ? [nil, ""] : route_phrase(@target)
      parts = [target_name(@target)].concat((name_marks(@target) rescue []) || [])
      note = room_note(@target, path)
      parts.push(note) if note
      line = "#{parts.join(", ")}, #{ordtxt}#{phrase}#{steps}"
      PokeAccess.speak(said ? "#{said}. #{line}" : line, true)
    end

    # Ctrl+G: sets or renames the mark on the focus's tile (Camera.focus: the player's, or the free camera's). Map only,
    # with the locator's keys free (Control.keys?: no battle, no screen looping over the map): the key is polled from
    # Input.update, which also runs in menus and battles.
    def self.mark_here
      unless PokeAccess::Control.on_map? && PokeAccess::Control.keys?
        return PokeAccess.speak(PokeAccess::I18n.t(:mark_map_only), true)
      end
      at = PokeAccess::Camera.focus
      edit_mark(at[0], at[1])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Prompts for the name of the mark on a tile (new or existing) and persists the answer; a blank answer changes
    # nothing (the Ctrl+K menu deletes a mark). Shared by Ctrl+G, Shift+K on a mark and the Ctrl+K menu.
    def self.edit_mark(x, y)
      mid = $game_map.map_id
      cur = (PokeAccess::Marks.get(mid, x, y) rescue nil).to_s
      shown = cur.empty? ? coords_text(x, y) : cur
      keys = [cur.empty? ? :mark_for : :mark_edit_for, :mark_prompt, :mark_saved]
      prompt_rename(shown, cur, keys, PokeAccess::Marks) { |label| PokeAccess::Marks.set(mid, x, y, label) }
      PokeAccess::Events.emit(:tags_changed)
      ensure_target
    end

    # The Ctrl+K menu of a mark: rename or delete, which leaves nothing selected (see tag_menu).
    def self.mark_menu(t)
      sel = (show_menu(PokeAccess::I18n.t(:mark_menu, :name => t.name),
                       [PokeAccess::I18n.t(:tag_rename), PokeAccess::I18n.t(:mark_delete), PokeAccess::I18n.t(:back)], 3) rescue 2)
      if sel == 0
        edit_mark(t.x, t.y)
      elsif sel == 1
        PokeAccess::Marks.delete($game_map.map_id, t.x, t.y)
        PokeAccess::Events.emit(:tags_changed)
        @ti = 0; @target = nil
        PokeAccess.speak(PokeAccess::Marks.outcome(PokeAccess::I18n.t(:mark_deleted, :name => t.name)), true)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end


    # A tile as it is spoken: "x 15, y 17".
    def self.coords_text(x, y)
      "x #{x}, y #{y}"
    end

    # Steps the hide setting on the fly (Ctrl+M) to its next value, announces it, with whether it could not be saved, and
    # rebuilds.
    def self.toggle_hide_unreachable
      s = PokeAccess::Config.setting(:hide_unreachable)
      v = PokeAccess::Config.set(s.key, PokeAccess::Config.next_value(s, 1))
      lost = PokeAccess::Settings.write ? nil : PokeAccess::I18n.t(:cfg_not_saved)
      rebuild_targets
      said = "#{PokeAccess::I18n.t(s.label)}, #{PokeAccess::Config.value_name(s, v)}"
      PokeAccess.speak(PokeAccess.sentences([said, lost]), true)
    end

    # Cycles the target category (+1/-1) and says it, its first target after it, selected as J and L select one, the
    # guides following it; an empty one is said alone and turns the guides off without a word, leaving nothing to follow.
    def self.cycle_category(dir)
      cats = active_categories
      @cat_id = cats[((cats.index(category) || 0) + dir) % cats.length]
      @target = nil
      @ti = 0
      rebuild_targets
      said = PokeAccess::I18n.t(:loc_category, :cat => cat_name(@cat_id), :n => @targets.length)
      return select_current(said) unless @targets.empty?
      PokeAccess::Guide.stop if PokeAccess::Guide.on?
      PokeAccess.speak(said, true)
    end

    # The triggers of the pages the action button runs.
    PRESSED = [0, 2]

    # What to do where a walk ends across a counter from someone, two tiles away: the side to face, which "next to it"
    # leaves out, and the action button. nil anywhere else, for the free camera, and where an event in between takes the
    # press first, as the engine asks the tile ahead before the one past the counter.
    def self.counter_action(target)
      return nil if PokeAccess::Camera.active? || target.is_a?(SurfaceTarget)
      return nil unless PRESSED.include?(PokeAccess.ivar(target, :@trigger)) && has_commands?(target)
      x = $game_player.x
      y = $game_player.y
      spot = PokeAccess::Routes::Planner.across_counters(target.x, target.y).find { |ax, ay, _face| ax == x && ay == y }
      return nil if spot.nil? || press_taken?(x, y, spot[2])
      PokeAccess::I18n.t(:loc_act_here, :dir => PokeAccess::Routes::Text.side(spot[2]))
    end

    # Whether an event on the tile ahead of (x,y) toward d answers the action button, whatever its page does.
    def self.press_taken?(x, y, d)
      dx, dy = PokeAccess::DIR_DELTA[d]
      PokeAccess::World::Events.at(x + dx, y + dy).any? do |r|
        PRESSED.include?(r.trigger) && !PokeAccess::Routes::Effects.stood_over?(r.ev)
      end
    end

    # Speaks the route to the current target (Routes::Text.line, or why there is none), the piece's line on a puzzle
    # goal holding it (Puzzles.carried_line), arrived_line on a target the player stands on (onto?), or the press across a
    # counter (counter_action); with route_stats on, how its search went too. While the free camera is open, the way on foot from it (Planner.plan_from).
    def self.announce_route
      ensure_target
      return PokeAccess.speak(PokeAccess::I18n.t(:loc_nothing_selected), true) if @target.nil?
      at = PokeAccess::Camera.focus
      lvl = PokeAccess::Camera.level
      plan = if PokeAccess::Camera.active?
               PokeAccess::Routes::Planner.plan_from(at[0], at[1], lvl, @target.x, @target.y, onto?(@target))
             else
               route_plan(@target)
             end
      kinds = plan.route && PokeAccess::Routes::Moves.one_way(at[0], at[1], lvl, plan.route)
      here = plan.kind == :walk && plan.route && plan.route.empty?
      line = PokeAccess::Puzzles.carried_line(@target)
      line ||= onto?(@target) ? arrived_line(@target, true) : counter_action(@target) if here
      line ||= PokeAccess::Routes::Text.line(plan, at, kinds)
      stats = (PokeAccess::Config.route_stats rescue false) ? PokeAccess::Routes::Text.stats(plan) : nil
      PokeAccess.speak(stats ? "#{line}. #{stats}" : line, true)
    end

    # Announces the map name on entering a new map, emitting :map_changed before it (which runs Caches.reset_all) and
    # :map_named after it, for what is said following the name. The map object is compared too: a load rebuilds
    # $game_map, even onto the same map id.
    def self.announce_map_change
      mid = ($game_map.map_id rescue nil)
      ref = ($game_map.__id__ rescue nil)
      return if mid.nil? || (mid == @last_map_id && ref == @last_map_ref)
      @last_map_id = mid
      @last_map_ref = ref
      PokeAccess::Events.emit(:map_changed, mid)
      clear_targets
      nm = (map_name(mid) rescue nil)
      PokeAccess.speak(nm, false)
      PokeAccess::Events.emit(:map_named, mid)
    end

    # True while the player is mid-jump (a ledge hop moves them two tiles in one frame).
    def self.player_jumping?
      !!($game_player.jumping? rescue false)
    end

    # Registers a profile's cause for a teleport within the map under a name (registering a name again replaces it):
    # the block gets the place left and the place reached, each [x, y, map id], and gives the line said in place of
    # the teleport line, or nil for a teleport not its own.
    def self.teleport_cause(name, &blk)
      @teleport_causes.reject! { |n, _b| n == name }
      @teleport_causes.push([name, blk])
    end

    # Registers a cause for a move of the game's other than a teleport within the map, under a name: the block gets the place
    # left, the place reached and the kind of move, :map for a transfer from another map or :forced for the end of a move
    # route, and gives the line said, or nil for a move not its own.
    def self.move_cause(name, &blk)
      @move_causes.reject! { |n, _b| n == name }
      @move_causes.push([name, blk])
    end

    # The line the newest cause that knows a move gives, of a teleport (teleport_cause) or of a kind (move_cause), or nil; a
    # failing cause gives none.
    def self.cause_line(from, to, kind = nil)
      (kind ? @move_causes : @teleport_causes).reverse_each do |_name, blk|
        line = kind ? blk.call(from, to, kind) : blk.call(from, to)
        return line if line
      end
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Announces a teleport within the map (over one tile in a frame) by its cause's profile line (cause_line), else that
    # it landed where the player came onto the map, else teleport_line, and has the list rebuilt when next used; a ledge
    # hop or a walk the drawn player has yet to make (drawn_walk?) does not count, and one no cause knows while a forced
    # move route is still on is left for its end (ForcedMove.warped).
    def self.announce_internal_teleport
      x = ($game_player.x rescue nil); y = ($game_player.y rescue nil); mid = ($game_map.map_id rescue nil)
      return if x.nil? || y.nil? || mid.nil?
      prev = @last_pos
      drawn = @last_drawn
      @last_pos = [x, y, mid]
      @last_drawn = drawn_at
      if prev.nil? || prev[2] != mid
        @came_in = prev && [x, y]
        line = prev && cause_line(prev, @last_pos, :map)
        PokeAccess.speak(line, false) if line
        return
      end
      jump = (prev[0] - x).abs + (prev[1] - y).abs
      return if jump <= 1
      return if player_jumping? || drawn_walk?(drawn, @last_drawn)
      cause = cause_line(prev, @last_pos)
      @targets_stale = true
      return PokeAccess::ForcedMove.warped(prev) if cause.nil? && ($game_player.move_route_forcing rescue false)
      PokeAccess.speak(cause || back_line(x, y) || teleport_line(x - prev[0], y - prev[1], x, y), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The line for a teleport onto the tile the player came onto the map by, past the brief level; nil for any other.
    def self.back_line(x, y)
      return nil unless @came_in == [x, y] && PokeAccess::Verbosity.keep?(:teleport, :medium)
      PokeAccess::I18n.t(:loc_teleport_back)
    end

    # A teleport of (dx, dy) tiles onto (x, y) at the teleport reading's level: that the player moved (brief), how far
    # each way (medium), then the part of the map it lands in, left out near the centre (full).
    def self.teleport_line(dx, dy, x, y)
      return PokeAccess::I18n.t(:loc_teleported_plain) unless PokeAccess::Verbosity.keep?(:teleport, :medium)
      moved = PokeAccess::Routes::Text.moved(dx, dy)
      zone = PokeAccess::Verbosity.keep?(:teleport, :full) ? cardinal_of(x, y) : nil
      zone ? moved + "; " + PokeAccess::I18n.t(:loc_teleport_zone, :zone => PokeAccess::I18n.t(zone)) : moved
    end

    # Where the player is drawn, [real_x, real_y], or nil where the engine does not tell.
    def self.drawn_at
      rx = ($game_player.real_x rescue nil); ry = ($game_player.real_y rescue nil)
      rx.is_a?(Numeric) && ry.is_a?(Numeric) ? [rx, ry] : nil
    end

    # True when the drawn player moved at most a tile since the last frame while the tile moved further: a walk of
    # several tiles in one update (up a waterfall, a climb) or a diagonal step, which the sprite has yet to make. A
    # transfer moves the drawn player with the tile.
    def self.drawn_walk?(before, now)
      return false if before.nil? || now.nil?
      tile = defined?(::Game_Map::REAL_RES_X) ? ::Game_Map::REAL_RES_X : 128
      (now[0] - before[0]).abs + (now[1] - before[1]).abs <= tile
    end

    # Drops the targets and their stale mark, the selection, the targets seen for static numbers, the surface cache,
    # the map names the game gave and a MapInfos that failed to load; run on :map_changed. Keeps @last_map_id, or the
    # map change would be announced again every frame.
    def self.clear_targets
      @targets = []; @targets_stale = false; @target = nil; @ti = 0
      @keys = nil; @static = nil; @dynamic = nil; @door_ids = {}; @seen = nil
      @surface_cache = nil; @surface_cache_pos = nil
      @game_names = nil
      @mapinfos = nil if @mapinfos && @mapinfos.empty?
    end

    # Forgets the current map so the next announce_map_change fires even on the same map id (a load screen calls it).
    def self.forget_map
      @last_map_id = nil
      @last_map_ref = nil
      @last_pos = nil
      clear_targets
    end

    # Speaks the current map name and coordinates; while the free camera is open, where it is (CameraText.where_line).
    def self.announce_coords
      return unless $game_player && $game_map
      at = PokeAccess::Camera.active? ? PokeAccess::Camera.focus : nil
      return PokeAccess.speak(PokeAccess::CameraText.where_line(at[0], at[1]), true) if at
      nm = (map_name($game_map.map_id) rescue nil)
      PokeAccess.speak("#{nm ? nm + '. ' : ''}#{coords_text($game_player.x, $game_player.y)}", true)
    end

    # Rebuilds an existing list on its next use, keeping the selected target by identity.
    def self.invalidate_targets
      @targets_stale = true unless @targets.empty?
    end

    # An event the player fired starts on the map's interpreter (Puzzles::Auto.fired): one with nothing to wait for runs
    # whole before the next map frame, which never sees it running (turned_since_fired?).
    def self.event_fired; @fired_turns ||= PokeAccess::World::Events.turns; end

    # On the edge where an event finishes, seen running or run whole since the last frame: drops the route caches and the
    # surfaces listed, and marks a non-empty target list stale, for ensure_target to rebuild when it is next used (so a
    # collected object drops out); rebuilding there and then would walk the map's regions afresh as a conversation closes.
    def self.refresh_on_event_end
      run = ($game_system && $game_system.map_interpreter && $game_system.map_interpreter.running?) rescue false
      if !run && (@interp_running || turned_since_fired?)
        (PokeAccess::Pathfinder.invalidate_cache rescue nil)
        (PokeAccess::Guide.event_ended rescue nil)
        (PokeAccess::Locator.clear_verdicts rescue nil)
        @surface_cache = nil
        invalidate_targets
      end
      @fired_turns = nil
      @interp_running = run
    rescue StandardError => e
      PokeAccess.swallowed(e)
      @fired_turns = nil
      @interp_running = false
    end

    # True when a page the routes read has turned since the player fired an event: what one that ran whole did shows
    # already, as every engine refreshes the pages before its interpreter comes to rest. One that turned nothing, as a
    # boulder pushed against or a bridge's ramp each step, renews nothing.
    def self.turned_since_fired?
      return false unless @fired_turns
      PokeAccess::World::Events.sync
      PokeAccess::World::Events.turns != @fired_turns
    end

    # Whether Frame runs the map frame's world, control and nav stages: a map, a player, the mod on and its menu shut;
    # the game-bump filter asks too. While the mod is off the player's last place is forgotten, so that turning it back
    # on after a walk is no teleport.
    def self.polling?
      return false unless $game_map && $game_player
      unless (PokeAccess::Keys.enabled rescue true)
        @last_pos = nil
        return false
      end
      !PokeAccess::ConfigMenu.active?
    end

    # Hands the info key to the map every map frame (Info.map_text), so a menu drawn over the map answers with it too;
    # not while a message, a menu with help or a digit selector or a button prompt holds the key.
    def self.refresh_info
      return if PokeAccess.message_depth > 0 || PokeAccess::CommandHelp.current
      return if defined?(PokeAccess::NumberEntry) &&
        (PokeAccess::NumberEntry.digit_prompt? || PokeAccess::NumberEntry.button_prompt?)
      PokeAccess::Info.set_info(:map, nil)
    end

    # The locator's keys, Frame's last :nav step: only with the game focused and the keys free.
    def self.poll_keys
      return unless PokeAccess::Keys.focused?
      return unless PokeAccess::Control.keys?
      if PokeAccess::Keys.key(:next)
        PokeAccess::Keys.shift_down? ? cycle_category(1) : step(1)
      elsif PokeAccess::Keys.key(:prev)
        PokeAccess::Keys.shift_down? ? cycle_category(-1) : step(-1)
      elsif PokeAccess::Keys.key(:where)
        if PokeAccess::Keys.ctrl_down?
          tag_menu
        elsif PokeAccess::Keys.shift_down?
          rename_target
        else
          ensure_target; announce_selected(true)
        end
      elsif PokeAccess::Keys.key(:route)
        if PokeAccess::Keys.ctrl_down?
          PokeAccess::Guide.toggle(:steps)
        else
          PokeAccess::Keys.shift_down? ? PokeAccess::Guide.toggle(:cane) : announce_route
        end
      end
    end
  end
end

# Rebuild the target list when something elsewhere changes tags (e.g. an object un-hidden from the menu).
PokeAccess::Events.on(:tags_changed) { (PokeAccess::Locator.rebuild_targets rescue nil) }

# Clears the targets on a map change; clear_targets, not forget_map, whose clearing of @last_map_id would loop.
PokeAccess::Caches.register(:locator) { PokeAccess::Locator.clear_targets }
