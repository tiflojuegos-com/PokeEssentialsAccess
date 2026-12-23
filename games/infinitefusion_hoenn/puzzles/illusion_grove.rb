# Illusion Grove (map 97): events with no graphic that call transfer_subtle(x, y), a silent jump inside the map that does
# nothing while the Zoroark hat is worn (some only when the player faces a given way, two on the action button); seven
# Zorua, disguised as other Pokémon, that count up variable 1031 as the player nears them in order, back to zero on
# entering the grove; at six the Zoroark hat (event 39) comes out, which ends it; and the weather picking which legendary
# the passages at (10, 29) and (11, 29) lead to. The grove is in parts that only the jumps join, so the way to the fourth
# to sixth Zorua and to the hat takes one, named with the assist while it is needed. Nothing shows the jumps, so the free
# camera names them with the assist alone.
module PokeAccess
  module HoennGrove
    PORTALS = [1, 2, 3, 4, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 30, 33, 52, 53, 54, 59]

    # The Zorua to follow, in order: where each stands and, where another part of the grove, the event and tile of the jump
    # that leads to it from where the one before was; then the same for the hat.
    TRAIL = [[[45, 11]], [[50, 22]], [[41, 16]], [[27, 8], 9, [37, 15]], [[45, 16], 11, [20, 7]], [[26, 7], 9, [37, 15]]]
    HAT_JUMP = 19

    # How many Zorua have been followed since entering the grove, up to the six the hat asks for.
    def self.followed
      [[$game_variables[1031].to_i, 0].max, TRAIL.length].min
    end

    # True once the hat has been taken.
    def self.taken?
      $game_self_switches[[97, 39, "A"]] ? true : false
    end

    # True for the jump that leads to the next Zorua or, after the last, to the hat.
    def self.jump_needed?(id)
      return false if taken?
      n = followed
      id == (n < TRAIL.length ? TRAIL[n][1] : HAT_JUMP)
    end

    # The next step of the series: the Zorua to approach, past its jump if it takes one, or the hat.
    def self.hint
      n = followed
      return :if_ho_grove_hat if n >= TRAIL.length
      at, _id, jump = TRAIL[n]
      vars = { :n => n + 1, :x => at[0], :y => at[1] }
      vars.update(:jx => jump[0], :jy => jump[1]) if jump
      line = PokeAccess::I18n.t(jump ? :if_ho_grove_next_jump : :if_ho_grove_next, vars)
      n == 0 ? PokeAccess.sentences([line, PokeAccess::I18n.t(:if_ho_grove_first)]) : line
    end

    # True while the Zoroark hat is worn, which stops the jumps (transfer_subtle).
    def self.hat?
      (isWearingHat(HAT_ZOROARK) ? true : false) rescue false
    end

    # The free camera's line on a jump of the grove that works now, or nil.
    def self.camera_line(x, y)
      return nil if hat?
      PokeAccess::World::Events.at(x, y).any? { |rec| PORTALS.include?(rec.ev.id) } ? PokeAccess::I18n.t(:cam_warp) : nil
    end
  end
end

PokeAccess::Game.define("infinitefusion_hoenn") do
  grove = PokeAccess::HoennGrove
  zorua = [32, 36, 38, 34, 37, 61, 41]

  mechanic(:state, 97) do
    auto
    avoid grove::PORTALS - [21, 22], :assist => true
    sent_back :if_ho_grove_moved, :events => grove::PORTALS
    name zorua, :if_ho_zorua, :assist => true
    name([9, 11, 19], :if_ho_grove_jump, :assist => true, :when => lambda { |ev| grove.jump_needed?(ev.id) })
    count :if_ho_zorua_count, :value => lambda { grove.followed }, :of => 6, :assist => true
    on_use 56, :if_ho_legend_west, :assist => true
    on_use 57, :if_ho_legend_east, :assist => true
    hint lambda { grove.hint }
    active { PokeAccess::Puzzles.assist? && !grove.taken? }
  end
  camera_tile(:maps => [97], :assist => true) { |x, y| grove.camera_line(x, y) }
end
