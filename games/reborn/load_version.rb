# The game's version, painted small in the load screen's corner, said after the save's summary.
PokeAccess::Game.define("reborn") do
  override("PokeAccess::LoadPanel", :extras) do |_mod, original, _args|
    next original.call unless defined?(GAMEVERSION) && GAMEVERSION != "dev"
    original.call.dup.push(PokeAccess::I18n.t(:reb_load_version, :v => GAMEVERSION))
  end
end
