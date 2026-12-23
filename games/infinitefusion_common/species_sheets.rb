# Overworld sheets named by a Pokemon's number ("292_0", "546"): both Infinite Fusion games number their species their own
# way past Johto's (NAT_DEX_MAPPING), while the sheets keep the national number, save a few drawn under another.
module PokeAccess
  module IFSpeciesSheets
    LAST_SHARED = 251
    # The sheets that show another species than their national number's.
    ODD = { 270 => :PYUKUMUKU, 314 => :WAILORD, 402 => :DRIFLOON }

    # The game's id for the species a sheet's number shows, nil for one the game does not have.
    def self.species(n)
      return n if n <= LAST_SHARED
      return ODD[n] if ODD.key?(n)
      own = ::GameData::NAT_DEX_MAPPING.find { |_own, national| national == n }
      own ? own[0] : nil
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  override("PokeAccess::DataV21", :national_species) do |_mod, original, args|
    defined?(::GameData::NAT_DEX_MAPPING) ? PokeAccess::IFSpeciesSheets.species(args[0]) : original.call
  end
end
