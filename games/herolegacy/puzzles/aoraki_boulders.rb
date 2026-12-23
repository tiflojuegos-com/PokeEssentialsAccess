# The Strength boulders of Mt. Aoraki's rooms (maps 358, 361 and 362), pushed onto their tiles one after another. A step is
# [event, tile, switch, ways], and a way the tile a boulder starts it from with its pushes in turn ("R4 D1": four to the
# right, one down), found against the map, and the box the player stands in where it holds from there alone. With the
# assist, the hint says the pushes left from where the boulder stands, and the list holds the tile to make the next ones
# from. Off its ways, the route to its tile still tells the pushes, and where none is found the hint sends the player out
# and in again, which puts back every boulder that has not fallen.
module PokeAccess
  module HeroLegacyBoulders
    TURNS = { "D" => 2, "L" => 4, "R" => 6, "U" => 8 }
    WORDS = { 2 => :dir_down, 4 => :dir_left, 6 => :dir_right, 8 => :dir_up }

    # A way's pushes as [direction, how many].
    def self.runs(turns)
      turns.split(" ").map { |t| [TURNS[t[0, 1]], t[1..-1].to_i] }
    end

    # The pushes left of the first way that passes over tile (x, y), or nil.
    def self.left(ways, x, y)
      ways.each do |from, turns, box|
        next unless box.nil? || inside?(box)
        bx, by = from
        all = runs(turns)
        all.each_with_index do |(dir, n), i|
          dx, dy = PokeAccess::DIR_DELTA[dir]
          n.times do |k|
            return [[dir, n - k]].concat(all[(i + 1)..-1]) if bx == x && by == y
            bx += dx
            by += dy
          end
        end
      end
      nil
    end

    # Whether the player stands in a box, [x0, y0, x1, y1].
    def self.inside?(box)
      px, py = $game_player.x, $game_player.y
      px >= box[0] && py >= box[1] && px <= box[2] && py <= box[3]
    end

    # The tiles a step's boulder may wait on while another is moved: where its ways start and end.
    def self.rests(steps, ev)
      steps.select { |s| s[0] == ev }.map { |s| s[3].map { |way| way[0] } << s[1] }.inject([]) { |all, t| all.concat(t) }
    end

    # The pushes left for a step, or nil with its boulder off its ways or another one out of place.
    def self.pushes(steps, step)
      rock = $game_map.events[step[0]]
      return nil unless rock
      others = steps.map { |s| s[0] }.uniq.reject { |id| id == step[0] }
      return nil unless others.all? { |id| (o = $game_map.events[id]).nil? || rests(steps, id).include?([o.x, o.y]) }
      left(step[3], rock.x, rock.y)
    end

    # The tile the next pushes of a step are made from, or nil.
    def self.stand(steps, step)
      run = pushes(steps, step)
      return nil unless run
      rock = $game_map.events[step[0]]
      dx, dy = PokeAccess::DIR_DELTA[run[0][0]]
      [rock.x - dx, rock.y - dy]
    end

    # How many pushes that is and which way.
    def self.run_words(run)
      PokeAccess::I18n.t(:hl_boulder_run, :n => run[1], :dir => PokeAccess::I18n.t(WORDS[run[0]]))
    end

    # The name of that tile.
    def self.stand_label(steps, step)
      run = pushes(steps, step)
      run ? [:hl_boulder_stand, { :run => run_words(run[0]) }] : nil
    end

    # The hint of a step: its line (key) from where the boulder stands now with the pushes left, the line alone where
    # the route tells them, or how to start over.
    def self.hint(key, steps, step)
      rock = $game_map.events[step[0]]
      return nil unless rock
      goal = step[1]
      at = { :x => rock.x, :y => rock.y, :gx => goal[0], :gy => goal[1] }
      run = pushes(steps, step)
      line = PokeAccess::I18n.t(key, at)
      if run
        words = run.map { |r| run_words(r) }.join(", ")
        return PokeAccess.sentences([line, PokeAccess::I18n.t(:hl_boulder_pushes, :runs => words)])
      end
      plan = PokeAccess::Routes::Planner.carry(rock, [goal[0], goal[1], goal[0], goal[1]])
      plan.kind == :assisted ? line : [:hl_boulder_lost, at]
    end

    # What a step's phase says and lists: its hint, the tile of its next pushes, and its boulder with the tile it goes to.
    def self.phase(steps, step, key, goal_label)
      goal = step[1]
      { :quiet => true, :hint => lambda { hint(key, steps, step) },
        :spots => [{ :at => lambda { stand(steps, step) }, :label => lambda { stand_label(steps, step) }, :assist => true,
                     :onto => true }],
        :track => { :event => step[0], :label => :hl_boulder, :goal => [goal[0], goal[1], goal[0], goal[1]],
                    :goal_label => goal_label } }
    end
  end
end
