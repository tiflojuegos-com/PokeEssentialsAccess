# Zeta's shops built by a function, not a scene: the secret base upgrade shop (pbBuyUpgradesPre,
# 0165_PokemonBaseBuy.rb, which the map opens on its switch 168) and the Sim Depot's ID shops (pbBuyIDs and
# pbBattleIDs, 0166_PokemonSimDepot.rb, from Map392 and Map391). Each builds and repaints its own "Money:" window,
# watched while it runs; their lists are command windows core reads.
PokeAccess::Game.define("zetaomicron") do
  %w[pbBuyUpgradesPre pbBuyIDs pbBattleIDs].each do |fn|
    kernel(fn, :around) { |_args, nxt| PokeAccess::MoneyWindow.watch { nxt.call } }
  end
end
