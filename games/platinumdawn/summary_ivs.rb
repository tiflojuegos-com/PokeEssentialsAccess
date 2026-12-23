# Platinum Dawn's "EVs and IVs in Summary" plugin: each stat's IVs and EVs after the stats, ahead of other extras.
PokeAccess::Game.define("platinumdawn") do
  override("PokeAccess::SummaryGameData", :stats_extras) do |mod, original, args|
    [mod.iv_ev_text(args[0])].compact.concat(original.call)
  end
end
