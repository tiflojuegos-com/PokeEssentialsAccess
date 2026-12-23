# Realidea's summary draws the key of its evolution check on the info page's own picture ("Info Evolución: F",
# summary1), out of reach of the text captures: noted as painted, so the page's key hints say it; an egg's page has none.
PokeAccess::Game.define("realidea") do
  before("PokemonSummaryScene", :drawPageOne, :optional => true) do |scene, _args|
    next if PokeAccess::Summary.egg?(PokeAccess.ivar(scene, :@pokemon))
    PokeAccess::PaintCapture.note(PokeAccess::I18n.t(:rea_summary_evo), :positions)
  end
end
