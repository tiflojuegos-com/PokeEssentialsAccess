# Boulder puzzles whose pushes are worked out ahead over the map's tiles, as the core's push search runs out of states on
# them. A plan is a list of [boulder, x, y, facing], the boulder on (x, y) pushed that way. Where the plan's boulders
# stand now, matched to its states, tells the next push; boulders moved otherwise leave the plan.
module PokeAccess
  module BdxPushPlan
    # A plan's boulders after each push, from where they start: [{boulder => [x, y]}, ...].
    def self.states(plan)
      pos = {}
      plan.each { |id, x, y, _d| pos[id] = [x, y] unless pos.key?(id) }
      out = [pos]
      plan.each do |id, x, y, d|
        dx, dy = PokeAccess::DIR_DELTA[d]
        pos = pos.dup
        pos[id] = [x + dx, y + dy]
        out.push(pos)
      end
      out
    end

    # The index of a plan's next push by where its boulders stand: nil once all are made, :off when they match none of
    # its states.
    def self.step(plan, states)
      now = {}
      states[0].each_key do |id|
        ev = ($game_map.events[id] rescue nil)
        return :off unless ev
        now[id] = [ev.x, ev.y]
      end
      k = states.rindex(now)
      return :off unless k
      k == plan.length ? nil : k
    end

    # Where the player stands for a push, as [x, y].
    def self.stand(push)
      _id, x, y, d = push
      dx, dy = PokeAccess::DIR_DELTA[d]
      [x - dx, y - dy]
    end

    # The assist's hint as things stand: the next push and its way, or that the boulders left the plan; nil once done.
    def self.hint(plan, states)
      k = step(plan, states)
      return nil if k.nil?
      return :bdx_push_off_plan if k == :off
      [:bdx_push_next, { :n => k + 1, :of => plan.length, :dir => PokeAccess::Puzzles.face_name(plan[k][3]) }]
    end

    # Where to stand for the next push, or nil.
    def self.spot(plan, states)
      k = step(plan, states)
      k.is_a?(Integer) ? stand(plan[k]) : nil
    end

    # The name of that spot: the way to push from it.
    def self.spot_label(plan, states)
      k = step(plan, states)
      k.is_a?(Integer) ? [:bdx_push_spot, { :dir => PokeAccess::Puzzles.face_name(plan[k][3]) }] : nil
    end
  end
end
