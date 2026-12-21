module PokeAccess
  # Zeta's autorun key: with the Running Shoes, the map's Autorun key says "Toggled autorun!" and then flips switch 86,
  # which makes running the default (0021_Scene_Map.rb, 0026_Walk_Run.rb); no event writes it. The game shows the state
  # it is left in only by how the player moves, so the mod says it once the switch has flipped.
  module ZetaAutorun
    SWITCH = 86

    # One pulse: the switch's new state, said when it flipped since the last pulse on the same switches.
    def self.tick
      store = $game_switches
      return @store = nil unless store
      on = store[SWITCH] ? true : false
      flipped = @store.equal?(store) && on != @on
      @store = store
      @on = on
      PokeAccess.speak(PokeAccess::I18n.t(on ? :zo_autorun_on : :zo_autorun_off), false) if flipped
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  poll_each_frame { PokeAccess::ZetaAutorun.tick }
end
