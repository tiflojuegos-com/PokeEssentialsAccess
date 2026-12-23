# Opalo's runaway Machamp of Route 25 (map 345), whose capture gives the dynamite of the casino heist: from the miner's
# request (switch 613) until it is caught (615), event 24 turns right and left at (4, 29), jumps up the rock (614) when it
# sees someone within five tiles, comes back down as they step back to (10, 29), and is caught by whoever reaches (5, 29)
# while it faces left. Where it looks is said as it turns while the player is in its corridor, in few words, as it turns
# every three seconds: how to catch it is for the info key.
module PokeAccess
  module OpaloMachamp
    EVENT = 24
    CORRIDOR = [5, 16, 27, 31]
    ASKED = 613
    UP = 614
    CAUGHT = 615

    # What the Machamp does now, for a player in its corridor while it is wanted: :up, :back (facing away) or :front.
    def self.state
      return nil if !$game_switches[ASKED] || $game_switches[CAUGHT] || !here?
      return :up if $game_switches[UP]
      ev = $game_map.events[EVENT]
      ev.nil? ? nil : (ev.direction == 4 ? :back : :front)
    end

    # True while the player is in the corridor.
    def self.here?
      x0, x1, y0, y1 = CORRIDOR
      $game_player.x >= x0 && $game_player.x <= x1 && $game_player.y >= y0 && $game_player.y <= y1
    end
  end
end

PokeAccess::Game.define("opalo") do
  machamp = PokeAccess::OpaloMachamp
  mechanic(:state, 345) do
    auto
    phase lambda { machamp.state == :back }, :title => :op_machamp_back
    phase lambda { machamp.state == :front }, :title => :op_machamp_front
    phase lambda { machamp.state == :up }, :title => :op_machamp_up, :hint => :op_machamp_up_hint
    hint lambda { [:back, :front].include?(machamp.state) ? :op_machamp_hint : nil }
  end
end
