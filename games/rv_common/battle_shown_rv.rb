module PokeAccess
  # What the battle shows of a disguised battler in the engine Reborn, Rejuvenation and Desolation share, whose effects
  # go by symbols: the sex and the types of the one it passes for, under Illusion or under the disguise Rejuvenation
  # gives a trainer's Pokemon (:clearDisguise).
  module BattleShownRV
    # The battler this one passes for, or nil.
    def self.disguise(b)
      effects = (b.effects rescue nil)
      return nil unless effects.is_a?(Hash)
      shown = effects[:Illusion] || effects[:clearDisguise]
      shown.respond_to?(:type1) ? shown : nil
    end

    # The battler whose sex a box paints; a game whose box paints the real one overrides it.
    def self.sexed(b); disguise(b) || b; end

    # Hands core's sex sign and types the battler shown.
    def self.bind
      PokeAccess::Hooks.override("PokeAccess::Battle", :shown_sex, :tag => "rv_common") do |_mod, original, args|
        args[0] = PokeAccess::BattleShownRV.sexed(args[0])
        original.call
      end
      PokeAccess::Hooks.override("PokeAccess::Battle", :shown_types, :tag => "rv_common") do |_mod, original, args|
        args[0] = PokeAccess::BattleShownRV.disguise(args[0]) || args[0]
        original.call
      end
    end
  end
end

PokeAccess::BattleShownRV.bind if PokeAccess::DataRV.engine?
