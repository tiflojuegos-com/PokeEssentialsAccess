module PokeAccess
  # What is left to do in the rooms of Insurgence whose answer is a chain, worked out ahead over their tiles: boulders
  # that roll a tile each time they are walked into, and Manaphy statues that trade places with whoever uses Heart Swap.
  # Where the pieces stand now tells the step; pieces moved otherwise leave the plan. A plan of pushes is a list of
  # [event, x, y, way], in order: the boulder, the tile it is pushed from and its way there as "6r 2d" (tiles, then u,
  # d, l or r). A chain of swaps is a list of tiles: where the statue starts, then each tile to use Heart Swap from.
  module InsurgenceSteps
    WAYS = { "u" => [0, -1], "d" => [0, 1], "l" => [-1, 0], "r" => [1, 0] }

    # An event of the map, or nil.
    def self.event(id)
      ($game_map.events[id] rescue nil)
    end

    # The tile an event stands on, or nil.
    def self.tile(id)
      ev = event(id)
      ev && [ev.x, ev.y]
    end

    # A plan's pushes one by one, as [step, boulder, x, y, dx, dy].
    def self.pushes(plan)
      out = []
      plan.each_with_index do |row, step|
        id, x, y, way = row
        way.split(" ").each do |leg|
          dx, dy = WAYS[leg[-1, 1]]
          leg.to_i.times do
            out.push([step, id, x, y, dx, dy])
            x += dx
            y += dy
          end
        end
      end
      out
    end

    # How many of a list of pushes are made, by where its boulders stand; nil when they stand as after none of them.
    def self.made(list)
      at = {}
      list.each { |push| at[push[1]] ||= [push[2], push[3]] }
      now = {}
      at.each_key { |id| now[id] = tile(id) }
      n = at == now ? 0 : nil
      list.each_with_index do |push, i|
        at[push[1]] = [push[2] + push[4], push[3] + push[5]]
        n = i + 1 if at == now
      end
      n
    end

    # What is left of a plan, a list of pushes for each boulder; nil off it.
    def self.left(plan)
      list = pushes(plan)
      n = made(list)
      return nil unless n
      (0...plan.length).map { |step| list[n..-1].select { |push| push[0] == step } }.reject { |rest| rest.empty? }
    end

    # The assist's line for a plan: the pushes left and what comes after them, or that the boulders left it and how to
    # start again.
    def self.push_line(plan, again, after = nil)
      steps = left(plan)
      say = PokeAccess::Puzzles
      return PokeAccess.sentences([PokeAccess::I18n.t(:ins_push_lost), say.label_of(again)]) unless steps
      return say.label_of(after) if steps.empty?
      list = steps.map { |s| step_words(s) }.join("; ")
      PokeAccess.sentences([PokeAccess::I18n.t(:ins_push_plan, :list => list), say.label_of(after)])
    end

    # A step in words: the boulder where it stands and its way from there.
    def self.step_words(step)
      legs = []
      step.each { |push| same_way?(legs.last, push) ? legs.last[2] += 1 : legs.push([push[4], push[5], 1]) }
      way = legs.map { |dx, dy, n| PokeAccess::Puzzles.offset_phrase(dx * n, dy * n) }.join(", ")
      PokeAccess::I18n.t(:ins_push_rock, :x => step[0][2], :y => step[0][3], :way => way)
    end

    # Whether a push goes on the way of the leg before it.
    def self.same_way?(leg, push)
      leg && leg[0] == push[4] && leg[1] == push[5]
    end

    # The next push of a plan, or nil once done or off it.
    def self.next_push(plan)
      ((left(plan) || [])[0] || [])[0]
    end

    # The listed point for a plan (a lambda answering it) with the assist: where to stand for its next push.
    def self.push_spot(&plan)
      { :assist => true, :onto => true, :label => :ins_push_spot,
        :at => lambda { (push = next_push(plan.call)) && [push[2] - push[4], push[3] - push[5]] },
        :when => lambda { !next_push(plan.call).nil? } }
    end

    # The tiles of a chain left to swap from, by where the statue stands; nil when it stands on none of them.
    def self.swaps(statue, chain)
      k = chain.index(tile(statue))
      k && chain[k + 1..-1]
    end

    # The assist's line for a chain of swaps: the tiles left and what comes after, or that the statue left it and how to
    # start again.
    def self.swap_line(statue, chain, again, after = nil)
      tiles = swaps(statue, chain)
      say = PokeAccess::Puzzles
      return PokeAccess.sentences([PokeAccess::I18n.t(:ins_swap_lost), say.label_of(again)]) unless tiles
      return say.label_of(after) if tiles.empty?
      list = tiles.map { |x, y| PokeAccess::I18n.t(:ins_swap_tile, :x => x, :y => y) }.join("; ")
      PokeAccess.sentences([PokeAccess::I18n.t(:ins_swap_plan, :list => list), say.label_of(after)])
    end

    # The listed point for a chain of swaps with the assist, while test holds: the next tile to use Heart Swap from.
    def self.swap_spot(statue, chain, &test)
      { :assist => true, :onto => true, :label => :ins_swap_spot,
        :at => lambda { (swaps(statue, chain) || [])[0] },
        :when => lambda { test.call && !(swaps(statue, chain) || []).empty? } }
    end
  end
end
