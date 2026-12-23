# The circuit board's answer, with the puzzle assist: whether the component under the cursor is to be pressed now, is
# in place or waits, where the next one to press is, and the board ready once it stands in a goal. The game keeps
# no kind on a component (CircuitComponent never sets @componentID), so the board is told by its components' cells
# among the boxes of the map it is opened on (BOARDS), and each component's positions come from its definition. A press
# turns one component on by one position, and a board in any solution takes no more presses. A board's goals are its
# solutions in CircuitPuzzleDefinitions.rb, and the presses lead to the nearest: its output in CircuitOutputHelpers.rb
# takes every solution alike (WL_PRISON's two drop the same fences, and so do TC_EXIT's two). TARGETS holds the boards
# whose output leaves every solution worse than a legal state, or that have no solution, with the state the chamber's
# route needs; their presses go round every solution. IC_AVATAR_CAGE aims at its legal state 7, [0, 0, 2, 1]: it
# powers the 3x3 tile puzzle (EV50's B, states 6 and 7) and keeps the fence of the Drifblim avatar up
# (circuitIntegrationChamberCage drops it in states 4 to 6 and in every solution, which also lock the box). IC_WAVE has
# no solution: it aims at the position that lets the wave device turn just the currents that are the wrong way
# (TecOasis.ic_wave_goal), and at none once they lead on.
module PokeAccess
  module TecCircuit
    TARGETS = {
      :IC_AVATAR_CAGE => [0, 0, 2, 1],
      :IC_ELECTRIC_MAZE => [0, 0, 1]
    }

    BOARDS = {
      406 => [:TUTORIAL_BASIC, :TUTORIAL_RESISTORS],
      407 => [:WL_PRISON, :WL_EXIT],
      409 => [:RO_PRISON, :RO_EXIT],
      410 => [:TC_PRISON, :TC_EXIT],
      382 => [:IC_WAVE, :IC_AVATAR_CAGE, :IC_ELECTRIC_MAZE, :IC_EXIT]
    }

    # The board on screen, [id, definition]: the one of this map's boxes whose components lie on these cells.
    def self.board(list)
      all = PokeAccess.const_at("CIRCUIT_PUZZLES")
      return nil unless all.is_a?(Hash)
      shape = list.map { |c| [c.x, c.y] }
      (BOARDS[$game_map.map_id] || all.keys).each do |id|
        defs = all[id]
        next unless defs.is_a?(Hash)
        return [id, defs] if (defs[:interactables] || []).map { |i| i[1, 2] } == shape
      end
      nil
    end

    # A component's kind (a key of CIRCUIT_COMPONENTS), read off its board's definition by its place, or nil.
    def self.kind(list, c)
      found = list.is_a?(Array) ? board(list) : nil
      i = found ? list.index(c) : nil
      i ? (found[1][:interactables][i] || [])[0] : nil
    end

    # The states a board is to end in: its target, else its solutions; none when it has neither.
    def self.goals(id, defs)
      if id == :IC_WAVE
        pos = PokeAccess::TecOasis.ic_wave_goal
        return pos ? [[pos]] : []
      end
      TARGETS[id] ? [TARGETS[id]] : solutions(defs)
    end

    # A board's solution states.
    def self.solutions(defs)
      sols = defs[:solution_states]
      sols.is_a?(Array) ? sols : []
    end

    # How many positions each component of a board turns through.
    def self.positions(defs)
      kinds = PokeAccess.const_at("CIRCUIT_COMPONENTS") || {}
      defs[:interactables].map do |i|
        n = (kinds[i[0]][:states] rescue nil).to_i
        n > 0 ? n : 4
      end
    end

    # The next press on the shortest way from the board's state to a goal, never through a solution that is no goal,
    # as [index of the component, the goal it leads to]; nil when no way leads to one.
    def self.next_press(start, goals, sols, sizes)
      first = { start => nil }
      queue = [start]
      until queue.empty?
        now = queue.shift
        sizes.each_with_index do |n, k|
          step = now.dup
          step[k] = (step[k] + 1) % n
          next if first.key?(step)
          goal = goals.include?(step)
          next if !goal && sols.include?(step)
          first[step] = first[now] || k
          return [first[step], step] if goal
          queue.push(step)
        end
      end
      nil
    end

    # With the puzzle assist, what follows the cell's line: for the component under the cursor, to press now, in
    # place or later; then where the next to press is, the board ready, or locked in a solution that is no goal; nil
    # without the assist, a goal or a way to one.
    def self.assist(screen, c)
      return nil unless PokeAccess::Puzzles.assist?
      list = PokeAccess.ivar(screen, :@components)
      found = list.is_a?(Array) ? board(list) : nil
      want = found ? goals(*found) : []
      return nil if want.empty? || want.any? { |w| w.length != list.length }
      now = list.map { |p| p.state.to_i }
      return PokeAccess::I18n.t(:tec_circ_ready) if want.include?(now)
      sols = solutions(found[1])
      return PokeAccess::I18n.t(:tec_circ_locked) if sols.include?(now)
      k, goal = next_press(now, want, sols, positions(found[1]))
      return nil if k.nil?
      i = c ? list.index(c) : nil
      return PokeAccess::I18n.t(:tec_circ_press) if i == k
      parts = []
      parts.push(PokeAccess::I18n.t(c.state.to_i == goal[i] ? :tec_circ_in_place : :tec_circ_later)) if i
      parts.push(PokeAccess::I18n.t(:tec_circ_next, :x => list[k].x + 1, :y => list[k].y + 1))
      parts.join(", ")
    end
  end
end
