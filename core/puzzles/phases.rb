module PokeAccess
  # The phases of a puzzle (its :phases, World::Mechanics::State) as the player hears them: a phase's title as it
  # opens, its hint on coming onto the map with assist, its numbers, counter and tracked event as they change, its
  # readout and its targets. A label is an i18n symbol, a literal string, [symbol, {interpolations}], or a lambda
  # answering one of those.
  module Puzzles
    # Says a change within the phases.
    def self.say_phase(c)
      case c[0]
      when :phase    then announce_phase(c[1])
      when :entered  then announce_entered(c[1])
      when :value    then PokeAccess.speak(value_phrase(c[1], c[2]), false)
      when :progress then PokeAccess.speak(progress_phrase(c[1], c[2]), false) if progress_audible?(c[1], c[2])
      when :reset    then PokeAccess.speak(reset_phrase(c[1], c[2]), false) if !c[1][:assist] || assist?
      when :track    then say_track(track_phrase(c[1], c[2]))
      end
    end

    # Says the tracked event's line after a move: cutting its last one while nothing else was said since, and not at
    # all when the line said last already tells it (the guide's own end at the goal, Guide.arrive).
    def self.say_track(text)
      fresh = @track_seq != PokeAccess.spoken_seq
      return if fresh && PokeAccess.last_spoken == text
      PokeAccess.speak(text, !fresh)
      @track_seq = PokeAccess.spoken_seq
    end

    # True when text is the tracked event's line said last, nothing said since (say_track).
    def self.track_told?(text)
      !@track_seq.nil? && @track_seq == PokeAccess.spoken_seq && PokeAccess.last_spoken == text
    end

    # True while a phase is live, or with none live, until solved, while the puzzle has a hint of its own with the assist or,
    # having a win to wait for, tells how it stands; and once solved when the win is the info key's to say (:solved_quiet).
    def self.phases_active?(spec)
      if PokeAccess::World::Mechanics.truth(spec[:solved])
        return (spec[:solved_msg] && spec[:solved_quiet]) ? true : false
      end
      return true if !PokeAccess::World::Mechanics::State.current_phase(spec).nil? || (spec[:hint] && assist?)
      !idle_phrases(spec).empty?
    end

    # A phase's title as it opens, and its hint with assist.
    def self.announce_phase(s)
      speak_phase(s, true)
    end

    # The phase open as the player comes onto the map: its hint alone, with assist; its title waits for the info key
    # unless the phase asks for it now (:entry_title).
    def self.announce_entered(s)
      speak_phase(s, s[:entry_title])
    end

    # A phase's title if titled, and its hint with assist, queued.
    def self.speak_phase(s, titled)
      t = PokeAccess.sentences(phase_parts(s, titled))
      PokeAccess.speak(t, false) unless t.empty?
    end

    # What speak_phase says, as the texts it is made of.
    def self.phase_parts(s, titled)
      parts = titled ? [label_of(s[:title])] : []
      parts.push(phase_hint(s)) if assist? && s[:hint]
      parts.map { |part| part.to_s }
    end

    # Takes off what is due to be said the phases the info key's line already tells: its answer may end the search a phase
    # waited for, which opens then with the same hint.
    def self.settle_asked(line)
      mech = PokeAccess::World::Mechanics
      mech.update
      mech.unqueue do |_spec, c|
        next false unless [:phase, :entered].include?(c[0])
        parts = phase_parts(c[1], c[0] == :phase || c[1][:entry_title])
        !parts.empty? && parts.all? { |part| line.include?(part) }
      end
    end

    # A phase's hint; where the player stands on the way in or teleport it sends them to, which runs only when stepped on,
    # to step off it and on again.
    def self.phase_hint(s)
      on_right_way?(s[:hidden]) ? PokeAccess::I18n.t(:puzzle_right_way_again) : label_of(s[:hint])
    end

    # Whether the player stands on a touch transfer among the events a phase lists as the right way.
    def self.on_right_way?(hidden)
      return false unless hidden && hidden[:label] == :puzzle_right_way
      (hidden[:events] || []).any? do |id|
        ev = $game_map.events[id]
        ev && ev.x == $game_player.x && ev.y == $game_player.y &&
          [1, 2].include?(PokeAccess.ivar_i(ev, :@trigger)) && PokeAccess::Locator.transfer_event?(ev)
      end
    end

    # Whether a counter is said now: an :assist one needs assist, a :hide_zero one a value above zero.
    def self.progress_audible?(p, value)
      return false if p[:assist] && !assist?
      return false if p[:hide_zero] && value.to_i <= 0
      true
    end

    # "label: n of total".
    def self.progress_phrase(p, value)
      PokeAccess::I18n.t(:puzzle_progress, :label => label_of(p[:label]), :n => value, :of => p[:of])
    end

    # A count that fell: its own line, else that it starts over, and where it stands.
    def self.reset_phrase(p, value)
      said = p[:reset] == true ? PokeAccess::I18n.t(:puzzle_reset) : label_of(p[:reset])
      PokeAccess.sentences([said, progress_phrase(p, value)])
    end

    # What the info key says of a mechanic's counts.
    def self.count_phrases(spec)
      state = PokeAccess::World::Mechanics::State
      (spec[:counts] || []).map do |c|
        n = state.count_of(c)
        progress_audible?(c, n) ? progress_phrase(c, n) : nil
      end.compact
    end

    # "label: value", the value said by its word where the puzzle gives it one (:words).
    def self.value_phrase(v, value)
      word = v[:words] && v[:words][value]
      PokeAccess::I18n.t(:puzzle_value, :label => label_of(v[:label]), :v => word ? label_of(word) : value)
    end

    # The tracked event after a move: with assist how far it still is from its goal, else its offset from the player.
    def self.track_phrase(t, pos)
      name = label_of(t[:label])
      if assist? && t[:goal]
        off = goal_offset(t[:goal], pos)
        return PokeAccess::I18n.t(:puzzle_track_in, :label => name, :goal => label_of(t[:goal_label])) if off.empty?
        return PokeAccess::I18n.t(:puzzle_track_goal, :label => name, :dist => off, :goal => label_of(t[:goal_label]))
      end
      rel = offset_phrase(pos[0] - $game_player.x, pos[1] - $game_player.y)
      rel.empty? ? name : PokeAccess::I18n.t(:puzzle_track_rel, :label => name, :dist => rel)
    end

    # How far a position still is from a goal box, as "N right, M down", or "" inside it.
    def self.goal_offset(goal, pos)
      x0, y0, x1, y1 = goal
      dx = pos[0] < x0 ? x0 - pos[0] : (pos[0] > x1 ? x1 - pos[0] : 0)
      dy = pos[1] < y0 ? y0 - pos[1] : (pos[1] > y1 ? y1 - pos[1] : 0)
      offset_phrase(dx, dy)
    end

    # An offset spoken the way the step guide speaks a leg: "3 right, 1 down".
    def self.offset_phrase(dx, dy)
      parts = []
      parts.push("#{dx.abs} #{PokeAccess::I18n.t(dx > 0 ? :dir_right : :dir_left)}") if dx != 0
      parts.push("#{dy.abs} #{PokeAccess::I18n.t(dy > 0 ? :dir_down : :dir_up)}") if dy != 0
      parts.join(", ")
    end

    # The readout: the phase's title, how the puzzle stands (standing_phrases), the phase's counter, the mechanic's counts, the
    # phase's numbers and their sum, the tracked event and, with assist, the phase's hint or else the puzzle's, said alone while
    # no phase is live; the win once solved.
    def self.phases_line(spec)
      state = PokeAccess::World::Mechanics::State
      if PokeAccess::World::Mechanics.truth(spec[:solved])
        return spec[:solved_msg] ? label_of(spec[:solved_msg]) : nil
      end
      s = state.current_phase(spec)
      hint = due_hint(spec)
      return hint unless s
      parts = [label_of(s[:title])]
      parts.concat(standing_phrases(spec))
      pv = state.progress(s)
      parts.push(progress_phrase(s[:progress], pv)) if pv && progress_audible?(s[:progress], pv)
      parts.concat(count_phrases(spec))
      vals = state.values(s)
      unless vals.empty?
        parts.push((0...vals.length).map { |k| value_phrase(s[:values][k], vals[k]) }.join(", "))
        parts.push(PokeAccess::I18n.t(:puzzle_sum, :n => vals.inject(0) { |a, b| a + b })) if s[:sum]
      end
      pos = state.track(s)
      parts.push(track_phrase(s[:track], pos)) if pos
      PokeAccess.sentences(parts.push(hint))
    end

    # How a puzzle with phases stands and its counts while none is live, until its win; nothing without a win to wait for,
    # nor with counts alone and none begun.
    def self.idle_phrases(spec)
      mech = PokeAccess::World::Mechanics
      return [] if spec[:solved].nil? || mech.truth(spec[:solved]) || mech::State.current_phase(spec)
      stands = standing_phrases(spec)
      begun = (spec[:counts] || []).any? { |c| mech::State.count_of(c).to_i > 0 }
      stands.empty? && !begun ? stands : stands.concat(count_phrases(spec))
    end

    # The locator targets for the current phase: its spots, each number's tile, the hidden spots still to find, the
    # tracked event and, with assist, its goal.
    def self.phase_targets(spec)
      state = PokeAccess::World::Mechanics::State
      s = state.current_phase(spec)
      return [] unless s
      out = spot_targets(s[:spots])
      vals = state.values(s)
      (s[:values] || []).each_with_index do |v, k|
        ev = ($game_map.events[v[:event]] rescue nil)
        next unless ev
        out.push(PokeAccess::Locator::SurfaceTarget.new(ev.x, ev.y, value_phrase(v, vals[k]), :puzzle_value, ev.id))
      end
      h = s[:hidden]
      out.concat(hidden_targets(h)) if h && (!h[:assist] || assist?)
      t = s[:track]
      tev = t && ($game_map.events[t[:event]] rescue nil)
      out.push(tev) if tev
      if assist? && t && t[:goal]
        g = t[:goal]
        mid = (g[1] + g[3]) / 2
        out.push(PokeAccess::Locator::SurfaceTarget.new(g[0], mid, label_of(t[:goal_label]), :puzzle_goal, t[:event]))
      end
      out
    end

    # With the assist, the way to push the current phase's tracked piece into its goal, for that goal's target
    # (Routes::Planner.carry), the list saying how far the piece still is from it (its gate's :listing) in place of
    # what stands in the way; nil for any other target.
    def self.carry_plan(t)
      tr, ev = carried_piece(t)
      return nil unless ev
      plan = PokeAccess::Routes::Planner.carry(ev, tr[:goal], tr[:with])
      return plan unless plan.kind == :assisted
      plan.gate = plan.gate.dup
      plan.gate[:listing] = track_phrase(tr, [ev.x, ev.y])
      plan
    end

    # With the assist, what to say for the route to the current phase's goal (target t) once its piece is inside the
    # box, and each event it moves along (:with) inside its own, the phase still open: the piece's own line
    # (puzzle_track_in), not the empty way there; nil otherwise.
    def self.carried_line(t)
      tr, ev = carried_piece(t)
      return nil unless ev && goal_offset(tr[:goal], [ev.x, ev.y]).empty? && along_in?(tr)
      track_phrase(tr, [ev.x, ev.y])
    end

    # True when each event a track's piece moves along (:with) stands inside its goal.
    def self.along_in?(tr)
      (tr[:with] || {}).all? { |id, box| (tw = ($game_map.events[id] rescue nil)) && goal_offset(box, [tw.x, tw.y]).empty? }
    end

    # The tracked piece of the current phase whose goal is target t, as [track, event], with the assist on; nil otherwise.
    def self.carried_piece(t)
      return nil unless assist? && t.is_a?(PokeAccess::Locator::SurfaceTarget) && t.key == :puzzle_goal
      PokeAccess::World::Mechanics.instances.each do |inst|
        s = PokeAccess::World::Mechanics::State.current_phase(inst.spec)
        tr = s && s[:track]
        ev = tr && tr[:goal] && ($game_map.events[tr[:event]] rescue nil)
        return [tr, ev] if ev
      end
      nil
    end

    # Named points as targets, while they are listed: a fixed tile or one a lambda answers as things stand (none: not
    # listed), or where an event stands.
    def self.spot_targets(spots)
      (spots || []).map do |sp|
        next nil if (sp[:assist] && !assist?) || (sp[:when] && !PokeAccess::World::Mechanics.truth(sp[:when]))
        xy = sp[:at]
        ref = nil
        xy = xy.call if xy.respond_to?(:call)
        unless xy
          ev = ($game_map.events[sp[:event]] rescue nil)
          xy = ev && [ev.x, ev.y]
          ref = ev.id if ev && !sp[:at]
        end
        xy ? PokeAccess::Locator::SurfaceTarget.new(xy[0], xy[1], label_of(sp[:label]), sp[:onto] ? :puzzle_cell : :puzzle_spot, ref) : nil
      end.compact
    end

    # The hidden spots still to find: those whose event's live page still runs something.
    def self.hidden_targets(h)
      h[:events].map do |id|
        ev = ($game_map.events[id] rescue nil)
        next nil unless ev
        list = PokeAccess.ivar(ev, :@list)
        live = list.is_a?(Array) && list.any? { |c| (c.code rescue 0) != 0 }
        live ? PokeAccess::Locator::SurfaceTarget.new(ev.x, ev.y, label_of(h[:label]), :puzzle_hidden, ev.id) : nil
      end.compact
    end
  end
end
