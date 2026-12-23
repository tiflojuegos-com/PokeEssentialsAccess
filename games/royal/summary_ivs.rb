# Royal's EV and IV page (Stats Hexagon EV IV) also totals the individual values: that total is said as it paints it,
# after the page's other lines.
PokeAccess::Game.define("royal") do
  override("PokeAccess::SummaryGameData", :allstats_text) do |_mod, original, args|
    total = Array(args[1]).find { |t| t.to_s =~ /\AIVs\D*\d+\z/ }
    PokeAccess.sentences([original.call, total])
  end
end
