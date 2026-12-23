# Pamplona's bull run (map 100): agreeing at (54, 35) or (54, 36) walks the player to (50, 39) or (50, 40) and turns
# switch 137 on, which lets four Tauros loose a few tiles north (events 33 to 36, approaching the player at 1.25 times
# their page's speed, as every event of this engine moves: a tile every 4 frames against 8 walking and 6 running). One
# that touches the player sends them back to (55, 35) and the run starts over; the finish is the tile at (19, 8), event
# 52, beside the man at (20, 8), event 51 ("meta"). While it runs, the nearest Tauros is said as it comes a band closer,
# and the finish is listed. With the puzzle assist each leg of the shortest way is said as it starts, wherever the
# player has got to dodging the other runners, and "run" with the leg when a Tauros comes within two tiles. Simulated
# against the events: walking, always caught; running at once, about half the runs reach the finish; by bike, all.
module PokeAccess
  module IberiaEncierro
    MAP = 100
    RUN = 137
    BULLS = [33, 34, 35, 36]
    FINISH = 52
    # The longest way to the finish told, in tiles: from the start it takes 90.
    REACH = 120
    # Distances in tiles: the nearest Tauros is said each time it comes within a closer one.
    BANDS = [6, 4, 2]
    # Distance at which, with the assist, "run" is said.
    CLOSE = 2
    DIR_WORDS = { 2 => :dir_down, 4 => :dir_left, 6 => :dir_right, 8 => :dir_up }

    # The directions that get nearer the finish from each tile of the street no more than REACH from it, by the map's
    # passability with the Tauros and the runners lent through; walked back from the finish as a run starts.
    def self.ways
      @ways ||= PokeAccess::World::Probe.lend_through(PokeAccess::World::Events.walkers) do
        ev = $game_map.events[FINISH]
        dist = { [ev.x, ev.y] => 0 }
        queue = dist.keys
        out = {}
        until queue.empty?
          x, y = queue.shift
          left = dist[[x, y]]
          next if left >= REACH
          PokeAccess::DIR_DELTA.each do |d, (dx, dy)|
            from = [x - dx, y - dy]
            next if (dist[from] && dist[from] <= left) || !PokeAccess::World::Probe.step?(from[0], from[1], d)
            (out[from] ||= []).push(d)
            next if dist[from]
            dist[from] = left + 1
            queue.push(from)
          end
        end
        out
      end
    end

    # The leg from a tile, as [direction, tiles]: of the ways that get nearer the finish, the one that goes straight the
    # longest; nil from a tile with none.
    def self.leg(pos)
      (ways[pos] || []).map { |d| [d, straight(pos, d)] }.max_by { |_d, n| n }
    end

    # The tiles a way straight along d from pos goes on getting nearer the finish.
    def self.straight(pos, d)
      n = 0
      while (ways[pos] || []).include?(d)
        pos = [pos[0] + PokeAccess::DIR_DELTA[d][0], pos[1] + PokeAccess::DIR_DELTA[d][1]]
        n += 1
      end
      n
    end

    # A leg as said ("7 abajo").
    def self.leg_text(leg)
      PokeAccess::I18n.t(:loc_leg, :n => leg[1], :dir => PokeAccess::I18n.t(DIR_WORDS[leg[0]]))
    end

    # Keeps the leg the player is on as they come onto pos: the same one while they walk along it, else the one from
    # there; true when it is a new one.
    def self.follow(pos)
      if @leg && @leg[1] > 1
        dx, dy = PokeAccess::DIR_DELTA[@leg[0]]
        if pos == [@at[0] + dx, @at[1] + dy]
          @leg = [@leg[0], @leg[1] - 1]
          return false
        end
      end
      @leg = leg(pos)
      !@leg.nil?
    end

    # The nearest Tauros as [distance, dx, dy], or nil.
    def self.nearest
      px = $game_player.x
      py = $game_player.y
      BULLS.map { |id| ($game_map.events || {})[id] }.compact.map do |ev|
        [(ev.x - px).abs + (ev.y - py).abs, ev.x - px, ev.y - py]
      end.min_by { |d, _dx, _dy| d }
    end

    # True while the run is on and the map in the player's hands.
    def self.running?
      $game_map && $game_map.map_id == MAP && $game_switches[RUN] &&
        !($game_system.map_interpreter.running? rescue false)
    end

    # One frame of the run: the nearest Tauros as it comes a band closer and, with the assist, each leg as it starts, the
    # first behind the call that starts the run.
    def self.tick
      return @level = @at = @leg = @ways = nil unless running?
      bull = nearest
      level = bull ? BANDS.select { |b| bull[0] <= b }.length : 0
      starting = @level.nil?
      closer = @level && level > @level
      @level = level
      pos = [$game_player.x, $game_player.y]
      assist = PokeAccess::Puzzles.assist?
      fresh = assist && @at != pos && follow(pos)
      @at = pos
      if closer
        where = PokeAccess::Puzzles.offset_phrase(bull[1], bull[2])
        flee = assist && bull[0] <= CLOSE && @leg
        return PokeAccess.speak(PokeAccess::I18n.t(:ib_encierro_flee, :where => where, :leg => leg_text(@leg)), true) if flee
        PokeAccess.speak(PokeAccess::I18n.t(:ib_encierro_bull, :where => where), true)
      end
      PokeAccess.speak(leg_text(@leg), !closer && !starting) if fresh
    end

    PokeAccess::Frame.each_pulse { PokeAccess::IberiaEncierro.tick } unless @pulsing
    @pulsing = true
  end
end

PokeAccess::Game.define("iberia") do
  run = PokeAccess::IberiaEncierro
  mechanic(:state, run::MAP, :part => :encierro) do
    auto
    name run::FINISH, :ib_encierro_finish, :when => lambda { |_ev| $game_switches[run::RUN] }
    obstacle(/\A128\z/, :moving => true)
    sent_back :ib_encierro_caught, :to => [55, 35], :events => run::BULLS
    watch :switch => run::RUN, :say => :ib_encierro_start
    hint :ib_encierro_hint
    active { PokeAccess::Puzzles.assist? && $game_switches[run::RUN] }
  end
end
