# Nightmare's ferry between Merco City Harbour and the Route 6 Harbour: two edited copies of Sea Gallop, one a way
# (Seagallop_Scene from Merco, SeagallopSnd_Scene back), pictures with no text whose pbEndScene makes the transfer. Each
# is said briefly, queued, as it starts: pbStartScene runs the whole crossing before it returns.
PokeAccess::Game.define("nightmare") do
  read_on_open("Seagallop_Scene", :pbStartScene, :timing => :before) { |_scene| PokeAccess::I18n.t(:gallop_sea) }
  read_on_open("SeagallopSnd_Scene", :pbStartScene, :timing => :before) { |_scene| PokeAccess::I18n.t(:gallop_sea) }
end
