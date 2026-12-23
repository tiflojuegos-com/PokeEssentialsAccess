# The volcano of the unknown island (maps 270 and 271), which the story crosses. Jets of lava (events on the LAVITA sheet)
# stand across its passages, solid while their flames leap (variable 128 at 0) and walked through while they lie low (2);
# a parallel event lowers them at random and raises them again after 96 frames. The routes go through them, as through
# someone who steps aside by themselves, each jet is named by how it stands, and those near the player are told as they
# change.
module PokeAccess
  module RealideaLava
    MAPS = [270, 271]
    SHEET = "LAVITA"
    LEVEL = 128
    LOW = 2
    # How near a jet stands, in tiles, for its change to be told.
    NEAR = 3

    # True on the volcano's maps.
    def self.here?
      MAPS.include?(($game_map.map_id rescue nil))
    end

    # The map's jets.
    def self.jets
      $game_map.events.values.select { |ev| ev.character_name.to_s == SHEET }
    end

    # True while the jets can be walked through.
    def self.low?
      $game_variables[LEVEL].to_i >= LOW
    end

    # The word for the jets as they stand.
    def self.state
      low? ? :rea_lava_low : :rea_lava_high
    end

    # True with a jet within NEAR tiles of the player.
    def self.near?
      jets.any? { |ev| (ev.x - $game_player.x).abs + (ev.y - $game_player.y).abs <= NEAR }
    end

    # Each frame on the volcano: tells the jets near the player as they fall, cutting in for the two seconds they lie low,
    # and as they rise, queued.
    def self.poll
      return @was = nil unless here?
      now = low?
      return if now == @was
      first = @was.nil?
      @was = now
      PokeAccess.speak(PokeAccess::I18n.t(now ? :rea_lava_falls : :rea_lava_rises), now) if !first && near?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Forgets how the jets stood.
    def self.forget
      @was = nil
    end
  end
end

PokeAccess::Caches.register(:realidea_lava) { PokeAccess::RealideaLava.forget }

PokeAccess::Game.define("realidea") do
  lava = PokeAccess::RealideaLava
  override("PokeAccess::World::Events", :walkers) do |_mod, original, _args|
    list = original.call
    next list unless lava.here?
    list.dup.concat(lava.jets.reject { |ev| ev.through || list.include?(ev) })
  end
  poll_each_frame { lava.poll }
  mechanic(:state, lava::MAPS) do
    auto
    name(/\ALAVITA\z/, lambda { |_ev| lava.state }, :grouped => true)
    arrival_hint :rea_lava_rule, :once => true
  end
end
