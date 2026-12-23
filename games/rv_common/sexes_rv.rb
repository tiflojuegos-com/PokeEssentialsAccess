module PokeAccess
  # The sexes of the engine Reborn, Rejuvenation and Desolation share: Rejuvenation's Pokemon#gender answers a symbol
  # (:M, :F, :N) where its kin answer the engines' numbers, so the sign takes either.
  module SexesRV
    NUMBERS = { :M => 0, :F => 1 }

    # The engine's number for a sex, a symbol turned into it.
    def self.number(sex)
      NUMBERS.key?(sex) ? NUMBERS[sex] : sex
    end

    # Hands the shared sign the number.
    def self.bind
      PokeAccess::Hooks.override("PokeAccess::Party", :sign, :tag => "rv_common") do |_mod, original, args|
        args[0] = PokeAccess::SexesRV.number(args[0])
        original.call
      end
    end
  end
end

PokeAccess::SexesRV.bind if PokeAccess::DataRV.engine?
