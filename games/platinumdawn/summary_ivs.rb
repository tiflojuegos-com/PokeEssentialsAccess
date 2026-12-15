# Platinum Dawn's "EVs and IVs in Summary" plugin: each stat's IVs and EVs after the stats, ahead of other extras.
# Its labels follow the nature the stats use (a mint's where used), uncoloured for a Shadow Pokemon at heart stage 3 or
# below.
PokeAccess::Game.define("platinumdawn") do
  override("PokeAccess::SummaryGameData", :stats_extras) do |mod, original, args|
    [mod.iv_ev_text(args[0])].compact.concat(original.call)
  end

  override("PokeAccess::Summary", :stats_nature) do |_mod, _original, args|
    pk = args[0]
    next nil if (pk.shadowPokemon? rescue false) && (pk.heartStage rescue 0).to_i <= 3
    (pk.nature_for_stats rescue nil) || (pk.nature rescue nil)
  end
end
