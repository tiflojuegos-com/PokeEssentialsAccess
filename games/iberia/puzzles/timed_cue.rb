# What the timed steps of Murcia and Bilbao share with the puzzle assist: "now", said on the frame a step should be
# started, once the reader is quiet enough for it to be heard at once.
module PokeAccess
  module IberiaCue
    # Frames from a direction key pressed standing still to its step: the game turns the player first.
    PRESS = 3
    # Sub-pixel units a tile takes, as Game_Map.realResX gives them.
    TILE = 128.0
    # What a line takes to be read where the reader cannot tell whether it is speaking: the characters read in a second,
    # and those the pause after a line is worth.
    READ_CPS = 12.0
    READ_GAP = 6

    # The game's frame rate now: 40, or 130 with its turbo.
    def self.rate
      (Graphics.frame_rate rescue 40).to_i
    end

    # Frames a tile takes at a move speed.
    def self.tile_frames(speed)
      (TILE / (2**speed)).ceil
    end

    # True while the map is in the player's hands and the player stands still.
    def self.standing?
      !($game_system.map_interpreter.running? rescue false) && !($game_player.moving? rescue false)
    end

    # Says "now" over whatever is left of a line.
    def self.go
      PokeAccess.speak(PokeAccess::I18n.t(:ib_go), true)
    end

    # True when the reader is quiet, or, when it cannot tell, once what the mod sent it has had time to be read.
    def self.quiet?
      talking = PokeAccess.speaking?
      return !talking unless talking.nil?
      @read_by.nil? || Time.now.to_f >= @read_by
    end

    # Notes by when a line the mod sends the reader will have been read, "now" itself left out.
    def self.heard(msg)
      return if msg.text == PokeAccess::I18n.t(:ib_go)
      now = Time.now.to_f
      from = msg.interrupt || @read_by.nil? || @read_by < now ? now : @read_by
      @read_by = from + (msg.text.to_s.length + READ_GAP) / READ_CPS
    end

    # Forgets what was being read (a test).
    def self.reset; @read_by = nil; end

    PokeAccess::Speech.observe(:ib_cue_reading) { |msg| PokeAccess::IberiaCue.heard(msg) }
  end
end
