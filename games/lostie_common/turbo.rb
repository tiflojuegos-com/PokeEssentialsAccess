# The speed key of Eric Lostie's games (pbTurbo, called from Input.update when Alt is pressed, in any scene: Iberia
# turns the frame rate from 40 to 130 and back, Opalo to 100 unless switch 226 holds it). Nothing else moves the rate
# inside Input.update, so a change there is the player's press, said as fast or normal wherever it happens, the title
# and battles included, as a sighted player sees the game speed up; the core's poller is re-synced so the map does not
# say it twice. Pokemon Z replaces that Input.update with TurboNuevo's ($GameSpeed, said by its profile): the rate never
# moves there and this stays silent.
module PokeAccess
  module LostieTurbo
    # Runs one Input.update (the block) and, when the frame rate moved inside it, re-syncs the core's poller and says
    # fast or normal against the rate before; the block's value is kept.
    def self.around_update
      before = (Graphics.frame_rate rescue nil)
      r = yield
      now = (Graphics.frame_rate rescue nil)
      if now != before
        PokeAccess::Turbo.quietly {}
        PokeAccess::Turbo.say_rate(now.to_i > before.to_i)
      end
      r
    end
  end
end

PokeAccess::Hooks.wrap_singleton("Input", :update, "lostie_turbo_key", :around) do |_args, call_next|
  PokeAccess::LostieTurbo.around_update { call_next.call }
end
