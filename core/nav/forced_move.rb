module PokeAccess
  # Where a forced move left the player (Control.motion :forced or :sliding: a move route, an ice slide, or a run the
  # engine walks in one update, like a waterfall or a climb): said from where it began once control is back, and kept
  # leg by leg for the info key while the player stands where it ended. A teleport restarts those legs; one nobody told
  # as it happened (warped) is told with the move's end, from where it took the player. A map change drops it all.
  module ForcedMove
    @from = nil
    @origin = nil
    @last = nil
    @moves = []
    @slid = false
    @line = nil
    @at = nil

    # One map frame, whether or not the player has control: drops the last move's line once the player is off where it
    # ended, follows a forced move's tiles until the player has control back, then says where it left them.
    def self.tick
      return unless $game_player && $game_map
      here = [$game_player.x, $game_player.y, $game_map.map_id]
      drawn = PokeAccess::Locator.drawn_at
      @line = nil unless @at == here
      m = PokeAccess::Control.motion
      run = run?(here, drawn, m)
      @carried = run || (@carried && m == :moving)
      forced = m == :forced || m == :sliding || @carried
      if forced
        @from ||= @last || here
        @slid ||= slide(m)
      end
      if @from
        forced || !PokeAccess::Control.free? ? follow(here, run) : finish(here)
      end
      @last = here
      @drawn = drawn
      @serial = PokeAccess::Frame.serial
    end

    # A teleport within the map while the game moves the player, left untold until the move ends.
    # param from where it took the player from, [x, y, map]
    def self.warped(from)
      @origin ||= from
    end

    # What carries the player this frame, for the line the move leaves (Routes::Text.moved_path): :current on a water
    # current, true on ice, nil when nothing slides them.
    def self.slide(motion)
      return nil unless motion == :sliding
      PokeAccess::Control.riding_current? ? :current : true
    end

    # True when, since the map frame just before, the player went two tiles or more one way, stepping (motion), while
    # the drawn player moved a tile at most (Locator.drawn_walk?): a run the engine walks in one update, the sprite yet
    # to make it. A transfer moves the drawn player with the tile.
    def self.run?(here, drawn, motion)
      prev = @last
      return false unless motion == :moving && prev && prev[2] == here[2] && @serial == PokeAccess::Frame.serial - 1
      dx = here[0] - prev[0]
      dy = here[1] - prev[1]
      return false unless (dx == 0 || dy == 0) && dx.abs + dy.abs >= 2
      PokeAccess::Locator.drawn_walk?(@drawn, drawn)
    end

    # Adds the tiles the player moved since the last frame, a direction code each; a teleport (far?; no run: see run?) or
    # a new map starts the move afresh from here.
    def self.follow(here, run = false)
      prev = @trail || @from
      @trail = here
      return if here == prev
      dx = here[0] - prev[0]
      dy = here[1] - prev[1]
      if here[2] != prev[2] || (!run && far?(dx, dy))
        @origin = nil if here[2] != prev[2]
        @from = here
        @moves = []
        return
      end
      add_tiles(dx, dy)
    end

    # True for what only a teleport moves in a frame: more than a hop and no jump, which lands in the frame it takes off.
    def self.far?(dx, dy)
      dx.abs + dy.abs > 2 && !PokeAccess::Control.flag($game_player, :jumping?)
    end

    # Adds the tiles of a hop of (dx, dy) to the way, a direction code each.
    def self.add_tiles(dx, dy)
      dx.abs.times { @moves.push(dx < 0 ? 4 : 6) }
      dy.abs.times { @moves.push(dy < 0 ? 8 : 2) }
    end

    # Adds to the way the hop made as the move ended, as a climb's last jump; a teleport or a new map stays out of it.
    def self.last_hop(here)
      dx = here[0] - @trail[0]
      dy = here[1] - @trail[1]
      add_tiles(dx, dy) unless @trail[2] != here[2] || far?(dx, dy)
    end

    # The move has ended at here: says why (Locator.cause_line) or how far from where it began (Routes::Text.moved, or the
    # teleport's line with one untold on the way), unless back on that tile, and keeps its way for the info key.
    def self.finish(here)
      last_hop(here)
      warp = @origin
      from = warp || @from
      moves = @moves
      slid = @slid
      forget
      return if from[2] != here[2]
      dx = here[0] - from[0]
      dy = here[1] - from[1]
      return if dx == 0 && dy == 0
      told = PokeAccess::Locator.cause_line(from, here, :forced)
      told ||= warp ? PokeAccess::Locator.teleport_line(dx, dy, here[0], here[1]) : PokeAccess::Routes::Text.moved(dx, dy)
      PokeAccess.speak(told, false)
      return if moves.empty?
      @line = PokeAccess::Routes::Text.moved_path(moves, slid)
      @at = here
    end

    # The info key's line while the player stands where the last forced move ended, else nil.
    def self.line
      return nil unless @line && $game_player && $game_map
      return @line if @at == [$game_player.x, $game_player.y, $game_map.map_id]
      @line = nil
    end

    # Forgets the move under way.
    def self.forget
      @from = nil
      @origin = nil
      @trail = nil
      @moves = []
      @slid = false
      @carried = false
    end

    # Forgets the move under way and the last one's line; run on a map change.
    def self.reset
      forget
      @last = nil
      @drawn = nil
      @line = nil
      @at = nil
    end
  end
end

PokeAccess::Caches.register(:forced_move) { PokeAccess::ForcedMove.reset }
