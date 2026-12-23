# Relict shows a tip card over the summary the first time it opens, which cuts its first page short: the page is drawn,
# and so said, again as the card closes.
PokeAccess::Game.define("relict") do
  around("PokemonSummary_Scene", :pbStartScene) do |scene, nxt, _args|
    covered = !pbSeenTipCard?(:POKEMONTIP0)
    result = nxt.call
    if covered
      PokeAccess::Summary.forget_page(scene)
      scene.drawPage(PokeAccess.ivar(scene, :@page))
    end
    result
  end
end
