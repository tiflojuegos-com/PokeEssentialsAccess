module PokeAccess
  # The Exp bar of the player's battle box in the engine Reborn, Rejuvenation and Desolation share, whose level starts
  # come from PBExp.startExperience in place of the gen-6 PBExperience.
  module BattleExpRV
    # The share of its level's Exp a Pokemon has, as the box's refreshExpLevel works it out: 0 at the top level.
    def self.fraction(pk)
      first = PBExp.startExperience(pk.level, pk.growthrate)
      last = PBExp.startExperience(pk.level + 1, pk.growthrate)
      last == first ? 0.0 : (pk.exp - first).to_f / (last - first)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    def self.bind
      PokeAccess::Hooks.override("PokeAccess::Battle", :exp_fraction, :tag => "rv_common") do |_mod, _original, args|
        args[0] ? PokeAccess::BattleExpRV.fraction(args[0]) : nil
      end
    end
  end
end

PokeAccess::BattleExpRV.bind if PokeAccess::DataRV.engine?
