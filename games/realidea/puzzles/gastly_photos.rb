# The Gastly photos of the Abandoned Mansion (map 206), one of the four games its key asks for: while switch 252 runs it,
# a parallel event (7) shows the two Gastly (events 5 and 4) in turn, each fading in and out in half a second every five,
# with no sound, and the camera's key (P) has to go down while one shows; five of ten shots win (variables 96 and 95). A
# tick, or the word with the minigames' sound off, comes with each Gastly; with the puzzle assist three rising ticks lead
# up to it.
module PokeAccess
  module RealideaGastly
    MAP = 206
    RUNNING = 252
    WON = 253
    GHOSTS = [5, 4]
    SHOWER = 7
    SHOTS = 95
    HITS = 96
    # The frames left of the wait before a Gastly at which the assist ticks, with each tick's pitch.
    LEAD = [[45, 0.2], [30, 0.4], [15, 0.6]]

    # True while the game is on.
    def self.running?
      ($game_map.map_id rescue nil) == MAP && $game_switches[RUNNING] ? true : false
    end

    # Each frame of the game: the rule as it starts, the lead-in with the assist, and each Gastly as it shows.
    def self.poll
      return forget unless running?
      unless @told
        @told = true
        PokeAccess.speak(PokeAccess::KeyHints.localize(PokeAccess::I18n.t(:rea_gastly_rule)), false)
      end
      up = GHOSTS.any? { |id| ($game_map.events[id].opacity rescue 0).to_i > 0 }
      cue(1.0) if up && !@up
      @up = up
      lead_in(up)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A tick of the minigames' at a pitch, or the Gastly named where those sounds are off and one shows.
    def self.cue(pitch)
      vol = PokeAccess::Sound::Mixer.volume(:minigame)
      return PokeAccess::Sound.gauge(pitch) if vol && vol > 0
      PokeAccess.speak(PokeAccess::I18n.t(:rea_gastly_up), true) if pitch == 1.0
    end

    # With the puzzle assist, the ticks before a Gastly, by the wait its parallel event is in.
    def self.lead_in(up)
      return @step = 0 if up || !PokeAccess::Puzzles.assist?
      left = PokeAccess.ivar(PokeAccess.ivar($game_map.events[SHOWER], :@interpreter), :@wait_count).to_i
      step = left > 0 ? LEAD.select { |frames, _p| left <= frames }.length : 0
      cue(LEAD[step - 1][1]) if step > @step.to_i
      @step = step
    end

    # The info key's line: the shots taken and the good ones, with the assist, as the game shows neither.
    def self.info
      PokeAccess::I18n.t(:rea_gastly_count, :n => $game_variables[SHOTS].to_i, :hits => $game_variables[HITS].to_i)
    end

    # Forgets the game under way.
    def self.forget
      @told = @up = false
      @step = 0
    end
  end
end

PokeAccess::Caches.register(:realidea_gastly) { PokeAccess::RealideaGastly.forget }

PokeAccess::Game.define("realidea") do
  gastly = PokeAccess::RealideaGastly
  poll_each_frame { gastly.poll }
  mechanic(:state, gastly::MAP) do
    auto
    active { gastly.running? }
    solved(nil, :quiet => true) { $game_switches[gastly::WON] }
    info { PokeAccess::Puzzles.assist? ? gastly.info : PokeAccess::KeyHints.localize(PokeAccess::I18n.t(:rea_gastly_rule)) }
  end
end
