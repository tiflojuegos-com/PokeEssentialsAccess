# Fire Ash's "EVs and IVs in Summary" plugin: each stat's IVs and EVs after the stats, ahead of other extras.
# Its labels follow the own nature, not a mint's.
PokeAccess::Game.define("fireash") do
  override("PokeAccess::SummaryGameData", :stats_extras) do |mod, original, args|
    [mod.iv_ev_text(args[0])].compact + original.call
  end

  override("PokeAccess::Summary", :stats_nature) { |_mod, _original, args| (args[0].nature rescue nil) }
end
