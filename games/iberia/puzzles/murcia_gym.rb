# Murcia Gym (map 21): six Diglett in holes beside the narrow ways, each a parallel event that holds its switch on while
# it peeks out and off while it hides, 21 frames each way (a Wait of 10 counts double, and the self switch and the
# event's end add one). A touch tile beside each hole sends the player back to (12, 27) when stepped on while its
# Diglett peeks out; every way to Reverte (badge switch 33) crosses some. Near a hole, the nearest Diglett ticks high as
# it peeks out and low as it hides, as a sighted player sees it. With the puzzle assist, coming beside a trap tile says
# which side it is on, and "now" is said once each round, timed at the game's frame rate so that a step taken on it
# lands while the Diglett hides; where the hidden half is too short for that (the turbo), that is said instead.
module PokeAccess
  module IberiaMurciaGym
    MAP = 21
    BADGE = 33
    TRAP_EVENTS = [13, 15, 17, 18, 20, 22, 24]
    # Diglett event => the switch it holds on while it peeks out.
    DIGLETTS = { 12 => 311, 14 => 312, 16 => 313, 19 => 314, 21 => 315, 23 => 316 }
    # Trap tile => the switch of its Diglett.
    TRAPS = { [2, 21] => 311, [10, 22] => 312, [20, 20] => 313, [20, 19] => 313, [20, 16] => 314, [10, 14] => 315,
              [17, 10] => 316 }
    # Tiles from a hole within which its Diglett is heard.
    NEAR = 2
    # Frames of a round, and of the half the Diglett peeks out, from the frame its switch turns on.
    ROUND = 42
    OUT = 21
    # Frames into the round a step should land on: the middle of the hidden half.
    LANDING = OUT * 3 / 2
    # Seconds from "now" being said to the step starting: the reader's delay and the player's reaction.
    REACTION = 0.4
    # Seconds a landing keeps clear of each end of the hidden half.
    MARGIN = 0.15
    # Frames past its moment "now" may still be said.
    SLACK = 2

    # One frame: the nearest Diglett's tick, then, with the assist, "now" on the frame a step should start.
    def self.tick
      now = @frame = (@frame || 0) + 1
      return @peek = @round = nil unless gym?
      peek
      trap = PokeAccess::Puzzles.assist? && PokeAccess::IberiaCue.standing? ? beside : nil
      return @round = nil unless trap
      on = $game_switches[trap[1]] ? true : false
      unless @round && @round[:trap] == trap
        @round = { :trap => trap, :on => on }
        say_side(trap[0])
      end
      return too_fast unless timeable?
      @round[:out_at] = now if on && !@round[:on]
      @round[:on] = on
      out_at = @round[:out_at]
      due = out_at && now - out_at - lead
      return unless due && due >= 0 && due <= SLACK && @round[:told] != out_at && PokeAccess::IberiaCue.quiet?
      @round[:told] = out_at
      PokeAccess::IberiaCue.go
    end

    # True on the gym with the badge not won and no event running.
    def self.gym?
      return false unless $game_map && $game_map.map_id == MAP && !$game_switches[BADGE]
      !($game_system.map_interpreter.running? rescue false)
    end

    # Ticks the nearest Diglett within NEAR tiles as it peeks out (high) or hides (low).
    def self.peek
      sw = nearest_diglett
      return @peek = nil unless sw
      on = $game_switches[sw] ? true : false
      PokeAccess::Sound.gauge(on ? 1.0 : 0.0) if @peek && @peek[0] == sw && @peek[1] != on
      @peek = [sw, on]
    end

    # The switch of the Diglett nearest the player within NEAR tiles, or nil.
    def self.nearest_diglett
      px = $game_player.x
      py = $game_player.y
      best = nil
      DIGLETTS.each do |id, sw|
        ev = ($game_map.events || {})[id]
        next unless ev
        d = (ev.x - px).abs + (ev.y - py).abs
        best = [d, sw] if d <= NEAR && (best.nil? || d < best[0])
      end
      best ? best[1] : nil
    end

    # The trap tile beside the player, as [[x, y], switch], or nil.
    def self.beside
      px = $game_player.x
      py = $game_player.y
      TRAPS.find { |(x, y), _sw| (x - px).abs + (y - py).abs == 1 }
    end

    # Says which side the trap tile come beside is on, once what is being said ends.
    def self.say_side(tile)
      side = PokeAccess::Puzzles.offset_phrase(tile[0] - $game_player.x, tile[1] - $game_player.y)
      PokeAccess.speak(PokeAccess::I18n.t(:puzzle_track_rel, :label => PokeAccess::I18n.t(:ib_murcia_trap), :dist => side), false)
    end

    # True when the hidden half, at the frame rate, leaves MARGIN seconds each side of a landing in its middle.
    def self.timeable?
      OUT / 2.0 / PokeAccess::IberiaCue.rate >= MARGIN
    end

    # Says once per trap tile come beside that the hidden half is too short to time a step at this speed.
    def self.too_fast
      return if @round[:told] == :fast
      @round[:told] = :fast
      PokeAccess.speak(PokeAccess::I18n.t(:ib_murcia_turbo), false)
    end

    # Frames after the Diglett is seen to peek out to say "now": the step it starts is checked at LANDING, a frame after it
    # lands, a round later if need be.
    def self.lead
      cue = PokeAccess::IberiaCue
      walk = cue.tile_frames((PokeAccess.ivar($game_player, :@move_speed) || 4).to_f)
      delay = walk + cue::PRESS + 1 + (REACTION * cue.rate).round
      (-delay + LANDING) % ROUND
    end

    # Forgets the round and the Diglett followed (a test or a new map).
    def self.reset
      @round = nil
      @peek = nil
    end

    PokeAccess::Frame.each_pulse { PokeAccess::IberiaMurciaGym.tick } unless @pulsing
    @pulsing = true
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaMurciaGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::DIGLETTS.keys, :ib_murcia_diglett
    name gym::TRAP_EVENTS, :ib_murcia_trap, :assist => true
    hide gym::TRAP_EVENTS, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
    sent_back :ib_murcia_caught, :to => [12, 27], :events => gym::TRAP_EVENTS
    arrival_hint :ib_murcia_rule
    hint :ib_murcia_hint
    active { PokeAccess::Puzzles.assist? && !$game_switches[gym::BADGE] }
    solved { $game_switches[gym::BADGE] }
  end
end
