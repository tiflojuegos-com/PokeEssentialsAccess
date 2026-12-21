# The Speed Up plugin's key (SPEEDUP_STAGES: Alt or AUX1 steps $GameSpeed inside Input.update, in any scene; with its
# battles-only option the battle sets the speed itself as it starts and ends). Core says a change on the free map and
# stays silent elsewhere, where the game moves the speed by itself; a change the key makes off the map is said here.
module PokeAccess
  module SpeedUpKey
    # True where the plugin is in: its battles-only setting is on the game's options.
    def self.installed?
      defined?(::PokemonSystem) && ::PokemonSystem.method_defined?(:only_speedup_battles) ? true : false
    end

    # Runs one Input.update (the block) and says the new multiplier when the speed index moved inside it off the free
    # map; the block's value is kept.
    def self.around_update
      return yield unless installed?
      before = PokeAccess::Turbo.current_speed
      r = yield
      now = PokeAccess::Turbo.current_speed
      PokeAccess::Turbo.say_speed(now) if !now.nil? && now != before && !PokeAccess::Turbo.free_map?
      r
    end
  end
end

PokeAccess::Hooks.wrap_singleton("Input", :update, "speed_up_key", :around) do |_args, call_next|
  PokeAccess::SpeedUpKey.around_update { call_next.call }
end
