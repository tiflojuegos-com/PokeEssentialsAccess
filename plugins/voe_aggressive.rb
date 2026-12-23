# The Aggressive Encounters add-on of the visible wild Pokemon: one that starts after the player as they come near only
# shows an animation over it (AGG_ANIMATIONS), again on every step; said once for each, queued, with where it is.
module PokeAccess
  module AggressiveEncounters
    # An animation the map shows on a tile: says the aggressive Pokemon standing there if it is the one of the chase.
    def self.animated(id, x, y)
      return unless id && id == chase_animation
      ev = $game_map.events.values.find { |e| e.x == x && e.y == y && chaser?(e) }
      return if ev.nil? || PokeAccess.ivar(ev, :@pa_chase_said)
      name = PokeAccess::Locator.wild_pokemon_name(ev)
      return if name.nil?
      ev.instance_variable_set(:@pa_chase_said, true)
      dir = PokeAccess::Locator.dir_phrase(x - $game_player.x, y - $game_player.y)
      PokeAccess.speak(PokeAccess::I18n.t(:voe_chase, :name => name, :dir => dir), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The animation of a Pokemon that starts after the player, or nil where the game sets none.
    def self.chase_animation
      (PokeAccess.const_at("VisibleEncounterSettings::AGG_ANIMATIONS") || [])[0]
    end

    # Whether an event is a visible wild Pokemon of the aggressive kind.
    def self.chaser?(ev)
      (ev.pokemon.aggressive rescue false) ? true : false
    end
  end
end

PokeAccess::Hooks.after_hook("Spriteset_Map", :addUserAnimation, :optional => true) do |_map, _r, args|
  PokeAccess::AggressiveEncounters.animated(args[0], args[1], args[2])
end
