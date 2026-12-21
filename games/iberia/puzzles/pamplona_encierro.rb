# Pamplona's bull run (map 100): agreeing at (54, 35) or (54, 36) walks the player to (50, 39) or (50, 40) and turns
# switch 137 on, which lets four Tauros loose a few tiles north (events 33 to 36, approaching the player at 1.25 times
# their page's speed, as every event of this engine moves: a tile every 4 frames against 8 walking and 6 running). One
# that touches the player sends them back to (55, 35) and the run starts over; the finish is the tile at (19, 8), event
# 52, beside the man at (20, 8), event 51 ("meta"). While it runs, the nearest Tauros is said as it comes a band closer,
# and the finish is listed. With the puzzle assist each leg of the shortest way is said at the tile it starts on, the
# rest of the leg the run starts on from either start, and "run" with the leg when a Tauros comes within two tiles.
# Simulated against the events: walking, always caught; running at once, about half the runs reach the finish; by bike,
# all of them.
module PokeAccess
  module IberiaEncierro
    MAP = 100
    RUN = 137
    BULLS = [33, 34, 35, 36]
    FINISH = 52
    START = [50, 39]
    # The shortest way from START to the finish, as [direction, tiles] legs.
    LEGS = [[2, 7], [4, 28], [8, 1], [4, 9], [8, 2], [4, 1], [8, 15], [6, 1], [8, 17], [6, 1], [8, 1], [6, 4], [8, 2],
            [6, 1]]
    # Distances in tiles: the nearest Tauros is said each time it comes within a closer one.
    BANDS = [6, 4, 2]
    # Distance at which, with the assist, "run" is said.
    CLOSE = 2
    DIR_WORDS = { 2 => :dir_down, 4 => :dir_left, 6 => :dir_right, 8 => :dir_up }

    # The way's tiles, each with the direction of the step on from it.
    def self.way
      @way ||= begin
        out = {}
        x, y = START
        LEGS.each do |d, n|
          n.times do
            out[[x, y]] = d
            x += PokeAccess::DIR_DELTA[d][0]
            y += PokeAccess::DIR_DELTA[d][1]
          end
        end
        out
      end
    end

    # The leg from a tile of the way, as said ("7 abajo"), or nil off it.
    def self.leg(pos)
      d = way[pos]
      return nil unless d
      n = 0
      x, y = pos
      while way[[x, y]] == d
        n += 1
        x += PokeAccess::DIR_DELTA[d][0]
        y += PokeAccess::DIR_DELTA[d][1]
      end
      PokeAccess::I18n.t(:loc_leg, :n => n, :dir => PokeAccess::I18n.t(DIR_WORDS[d]))
    end

    # True on a tile where a leg of the way starts.
    def self.turn?(pos)
      d = way[pos]
      return false unless d
      back = [pos[0] - PokeAccess::DIR_DELTA[d][0], pos[1] - PokeAccess::DIR_DELTA[d][1]]
      way[back] != d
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

    # One frame of the run: the nearest Tauros as it comes a band closer and, with the assist, the leg at each turn.
    def self.tick
      return @level = @at = nil unless running?
      bull = nearest
      level = bull ? BANDS.select { |b| bull[0] <= b }.length : 0
      closer = @level && level > @level
      @level = level
      pos = [$game_player.x, $game_player.y]
      assist = PokeAccess::Puzzles.assist?
      if closer
        where = PokeAccess::Puzzles.offset_phrase(bull[1], bull[2])
        if assist && bull[0] <= CLOSE && leg(pos)
          PokeAccess.speak(PokeAccess::I18n.t(:ib_encierro_flee, :where => where, :leg => leg(pos)), true)
        else
          PokeAccess.speak(PokeAccess::I18n.t(:ib_encierro_bull, :where => where), true)
        end
      end
      fresh = @at.nil?
      return @at = pos unless assist && @at != pos && (fresh || turn?(pos)) && leg(pos)
      @at = pos
      PokeAccess.speak(leg(pos), !closer)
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
