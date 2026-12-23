# Rooms whose boulders move one tile per push, their pushes worked out over the map's own tiles with every state a mistake
# leaves. Where the plan's boulders stand now tells what is left of it, said leg by leg, the item boulders move by asked for
# first; on tiles the plan never leaves them on, the hint is the room's way to put them back.
module PokeAccess
  class KeishouPushPlan
    # param head the label that opens the hint: which boulder goes where
    # param rocks [event, x, y] for each boulder the plan counts on, from its first tile; an event of a room with a twin
    #   world is [its id, its twin's]
    # param steps in order: [:push, x, y, direction, pushes, test] from where the player stands, the test given the pushes
    #   made and false while the player cannot go on from there; [:break, event, x, y] a rock a move breaks; [:warp, from, to,
    #   label] a boulder the game carries; [:say, label, test, :now] anything else, the test false while it is not needed, with
    #   :now left out until its turn comes
    # param off the label said once the boulders are off the plan
    # param opts :split, the column a twin world starts at; :clear, false while another boulder may be in the way; :given,
    #   true where the game lets boulders be pushed by itself
    def initialize(head, rocks, steps, off, opts = {})
      @head = head
      @ids = rocks.map { |id, _x, _y| id }
      @steps = steps
      @off = off
      @split = opts[:split]
      @clear = opts[:clear]
      @given = opts[:given]
      @states = states_from(rocks.map { |_id, x, y| [x, y] })
    end

    # Some pushes one way in words: where the player stands for the first, how many and which way.
    def self.leg(x, y, dir, n)
      PokeAccess::I18n.t(:ks_push_leg, :n => n, :dir => PokeAccess::Routes::Text.dir(dir), :x => x, :y => y)
    end

    # That the item boulders move by is used first, where one of these events waits for it, as entering a map turns it off;
    # nil for none.
    def self.item_first(rocks)
      index = PokeAccess::Routes::Effects.boulder_index
      waits = rocks.compact.any? do |ev|
        info = index[PokeAccess::Routes.pkey(ev.x, ev.y)]
        info && PokeAccess::Routes::Pushes.move_for(info) == :STRENGTH
      end
      waits ? PokeAccess::I18n.t(:ks_push_item, :item => PokeAccess::FieldMoves.clearer(:move => :STRENGTH)) : nil
    end

    # Where the plan stands: [index of its next step, pushes of it made], or nil off the plan.
    def stage
      now = tiles
      hit = now && @states.reverse.find { |at, i, k| at == now && goes_on?(i, k) }
      hit && [hit[1], hit[2]]
    end

    # Whether the plan goes on with one of these pushing steps, counted from 0.
    def at?(legs)
      at = stage
      at ? legs.include?(@steps[0...at[0]].select { |step| step[0] == :push }.length) : false
    end

    # The steps from the player to the nearest of the plan's boulders that are drawn, or nil without one.
    def far
      drawn = @ids.map { |id| $game_map.events[id] }.compact.reject { |ev| ev.character_name.to_s.empty? }
      drawn.map { |ev| (ev.x - $game_player.x).abs + (ev.y - $game_player.y).abs }.min
    end

    # True while the plan's boulders are on their first tiles.
    def home?; tiles == @states.first[0]; end

    # True while the plan's boulders are where it leaves them: on their first or last tiles once done, else on any.
    def clear?(done)
      done ? [@states.first[0], @states.last[0]].include?(tiles) : !stage.nil?
    end

    # True while nothing but the steps left is in the way.
    def on?; (@clear.nil? || @clear.call) && !stage.nil?; end

    # The hint as things stand: the head and each step left, the item first, or how to start over.
    def hint
      at = on? ? stage : nil
      lines = at ? [item_first(at[0])].concat(left(at[0], at[1])) : [PokeAccess::Puzzles.label_of(@off)]
      PokeAccess.sentences([PokeAccess::Puzzles.label_of(@head)].concat(lines))
    end

    private

    def twin?; @split && $game_player.x >= @split; end

    # The plan's boulders in the world the player is in, nil for one the map lacks.
    def rocks
      @ids.map { |id| $game_map.events[id.is_a?(Array) ? id[twin? ? 1 : 0] : id] }
    end

    # The tiles the plan's boulders are on, in order and in the first world's columns; nil without one of them.
    def tiles
      now = rocks.map { |ev| ev ? [twin? ? ev.x - @split : ev.x, ev.y] : nil }
      now.include?(nil) ? nil : now.sort
    end

    # That the item goes first, while pushes are left from step i on; nil where the game gives them.
    def item_first(i)
      pushes = !@given && @steps[i..-1].any? { |step| step[0] == :push }
      pushes ? KeishouPushPlan.item_first(rocks) : nil
    end

    def goes_on?(i, k)
      step = @steps[i]
      return true unless step && step[0] == :push && step[5]
      step[5].call(k)
    end

    # The lines from step i on, k of its pushes made: of what is behind, a rock left whole and what has to be done again to
    # go on with it.
    def left(i, k)
      near = says_at(i)
      lines = (0...@steps.length).map do |n|
        step = @steps[n]
        next nil if step[0] == :say && (near.include?(n) ? step[2] && !step[2].call : n < i || step[3])
        next nil if n < i && step[0] != :say && step[0] != :break
        line(step, n == i ? k : 0)
      end
      lines.compact
    end

    # The indexes of what comes before the pushes step i is among: the :say steps from it on, or the last ones behind it.
    def says_at(i)
      last = i
      last += 1 while @steps[last] && @steps[last][0] == :say
      last -= 1 while last > 0 && last <= i && @steps[last - 1][0] != :say
      first = last
      first -= 1 while first > 0 && @steps[first - 1][0] == :say
      (first...last).to_a
    end

    # A step in words, less the pushes of it made; nil for a rock broken already.
    def line(step, made)
      case step[0]
      when :push
        _kind, x, y, dir, n = step
        dx, dy = PokeAccess::DIR_DELTA[dir]
        KeishouPushPlan.leg(x + dx * made, y + dy * made, dir, n - made)
      when :break
        return nil if $game_self_switches[[$game_map.map_id, step[1], "A"]]
        PokeAccess::I18n.t(:ks_push_break, :x => step[2], :y => step[3])
      when :warp then PokeAccess::Puzzles.label_of(step[3])
      else PokeAccess::Puzzles.label_of(step[1])
      end
    end

    # Every state of the plan: the boulders' tiles in order, the step it goes on with and the pushes of it made.
    def states_from(tiles)
      out = [[tiles.sort, 0, 0]]
      @steps.each_with_index do |step, i|
        case step[0]
        when :push
          _kind, x, y, dir, n = step
          x -= @split if @split && x >= @split
          dx, dy = PokeAccess::DIR_DELTA[dir]
          (1..n).each do |k|
            tiles = moved(tiles, [x + dx * k, y + dy * k], [x + dx * (k + 1), y + dy * (k + 1)])
            out.push(k == n ? [tiles.sort, i + 1, 0] : [tiles.sort, i, k])
          end
        when :warp
          tiles = moved(tiles, step[1], step[2])
          out.push([tiles.sort, i + 1, 0])
        end
      end
      out
    end

    def moved(tiles, from, to); tiles.map { |t| t == from ? to : t }; end
  end
end
