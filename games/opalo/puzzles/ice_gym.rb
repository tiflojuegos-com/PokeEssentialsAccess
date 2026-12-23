# Opalo's gym of ice (map 67): a snowball pushed by walking into it, six pushes in turn (var 119, the ball ending on (26, 57)),
# and a room of 27 tiles each stepped on once (events 3 to 29, var 120), walked into from the south at (5, 43) and left from
# (5, 40) or (6, 40) to the north. Leaving the map and coming back starts the ball over, and the way into the room the count
# of tiles, though not the tiles; the leader's medal (switch 382) ends the ball's rule on arriving and its line on the info
# key. With the assist, once the ball is done, the info key says the next tile of a walk that steps on every one left.
module PokeAccess
  # The six pushes of the snowball in order, as the direction it is pushed, how far it rolls and where it has to be.
  module OpaloIceBall
    PUSHES = [[:dir_up, 15, [39, 63]], [:dir_left, 7, [39, 48]], [:dir_down, 3, [32, 48]], [:dir_left, 9, [32, 51]],
              [:dir_down, 6, [23, 51]], [:dir_right, 3, [23, 57]]]
    VARIABLE = 119

    # The hint for the push to make now, or that all are made; with the ball elsewhere, pushed the wrong way, that the gym
    # has to be left, as the side to push it from is out of reach.
    def self.hint
      push = PUSHES[$game_variables[VARIABLE].to_i]
      return :op_g8_done unless push
      ball = $game_map.events[1]
      return :op_g8_ball_restart if ball && [ball.x, ball.y] != push[2]
      [:op_g8_next, { :dir => PokeAccess::I18n.t(push[0]), :n => push[1] }]
    end
  end

  # The walk over the tiles, each once, worked out from where the player stands.
  module OpaloIceTiles
    IDS = 3..29
    COUNT = 120
    ENTRY = [5, 43]
    LAST = [[5, 40], [6, 40]]
    SIDES = [[0, -1], [1, 0], [0, 1], [-1, 0]]

    # Whether every tile has been stepped on or the gym is won.
    def self.done?
      $game_variables[COUNT].to_i >= IDS.to_a.length || $game_switches[382] ? true : false
    end

    # The assist's line: where the next tile lies, or that the tiles have to be started over.
    def self.hint
      tile = next_tile
      return :op_g8_tile_restart unless tile
      [:op_g8_tile_next, { :place => PokeAccess::Puzzles.offset_phrase(tile[0] - $game_player.x, tile[1] - $game_player.y) }]
    end

    # The tile to step on next, the first one with none down (a mistake lifts them all, its count kept until the way in),
    # or nil when no walk from the player's tile steps on all those left, or when the count was started over with tiles
    # still down.
    def self.next_tile
      left = []
      down = 0
      IDS.each do |id|
        ev = $game_map.events[id]
        next unless ev
        $game_self_switches[[$game_map.map_id, id, "A"]] ? down += 1 : left.push([ev.x, ev.y])
      end
      return ENTRY if down == 0
      return nil unless down == $game_variables[COUNT].to_i
      key = [$game_player.x, $game_player.y, left]
      @memo = [key, walk(key[0, 2], left.inject({}) { |set, t| set[t] = true; set })] unless @memo && @memo[0] == key
      @memo[1]
    end

    # The first tile of a walk from at that steps on every tile of left ({tile => true}) once and ends beside the way out,
    # or nil. The tiles with fewest ways on are tried first, and a walk that cuts the floor in two is dropped.
    def self.walk(at, left)
      steps = beside(at, left)
      return steps.find { |t| LAST.include?(t) } if left.length == 1
      return nil unless joined?(left, steps)
      steps.sort_by { |t| [beside(t, left).length, t] }.find do |t|
        rest = left.dup
        rest.delete(t)
        LAST.any? { |o| rest.include?(o) } && walk(t, rest)
      end
    end

    # The tiles of left one step from at.
    def self.beside(at, left)
      SIDES.map { |dx, dy| [at[0] + dx, at[1] + dy] }.select { |t| left.include?(t) }
    end

    # Whether every tile of left can be walked to from the first of steps, over tiles of left alone.
    def self.joined?(left, steps)
      return false if steps.empty?
      seen = { steps[0] => true }
      queue = [steps[0]]
      until queue.empty?
        beside(queue.shift, left).each do |t|
          next if seen[t]
          seen[t] = true
          queue.push(t)
        end
      end
      seen.length == left.length
    end
  end
end

PokeAccess::Game.define("opalo") do
  mechanic(:state, 67, :part => :ball) do
    auto
    name 1, :op_g8_ball
    phase lambda { !$game_switches[354] }, :title => :op_g8_ball_title, :hint => lambda { PokeAccess::OpaloIceBall.hint },
          :progress => { :var => 119, :of => 6, :label => :op_g8_push, :announce => true },
          :track => { :event => 1, :label => :op_g8_ball, :goal => [26, 57, 26, 57], :goal_label => :op_g8_goal }
    arrival_hint :op_g8_rule, :once => true
    solved { $game_switches[382] }
  end

  mechanic(:grid, 67, :part => :tiles) do
    auto
    tiles 3..29, :self => "A", :label => :op_g8_tile, :count => :op_g8_tiles,
                 :words => { true => :op_g8_stepped, false => :op_g8_free }
    sent_back :op_g8_repeat, :to => [5, 50], :events => 3..29
    solved(:op_g8_tiles_solved) { PokeAccess::OpaloIceTiles.done? }
  end

  mechanic(:state, 67, :part => :walk) do
    auto
    walk = PokeAccess::OpaloIceTiles
    phase lambda { PokeAccess::Puzzles.assist? && $game_switches[354] && !walk.done? }, :quiet => true,
          :hint => lambda { walk.hint }
  end
end
