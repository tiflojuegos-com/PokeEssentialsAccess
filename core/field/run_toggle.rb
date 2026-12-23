module PokeAccess
  # Automatic running in the v17 games whose Options row for the running key is on Toggle: the map's key flips
  # $PokemonGlobal.runtoggle and nothing on screen says so; the new state is said as it changes on the map.
  module RunToggle
    # One pulse: says a change made by the key, and takes in silence the state of a save just loaded.
    def self.tick
      return unless $PokemonGlobal.respond_to?(:runtoggle)
      now = [$PokemonGlobal.__id__, $PokemonGlobal.runtoggle]
      was, @was = @was, now
      return if was.nil? || was == now || was[0] != now[0] || now[1].nil? || !on_map?
      PokeAccess.speak(PokeAccess::I18n.t(now[1] ? :run_toggle_on : :run_toggle_off), true)
    end

    # Whether the player walks the map with the running key set to toggle, or to Vitro's mix of tap and hold.
    def self.on_map?
      [1, 2].include?(($PokemonSystem.runstyle rescue 0)) && PokeAccess::Turbo.free_map? && !($game_temp.in_menu rescue false)
    end
  end
end

PokeAccess::Frame.each_pulse { PokeAccess::RunToggle.tick }
