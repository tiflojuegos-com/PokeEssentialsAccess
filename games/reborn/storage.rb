# Reborn's PC does not paint the slot's panel again as the box takes the keys back (Storage.rb, pbSelectBoxInternal), where
# core reads the slot: it is said here, with core's own rule for a line still heard.
PokeAccess::Game.define("reborn") do
  before("PokemonStorageScene", :pbSelectBoxInternal) do |scene, _args|
    PokeAccess::Party.announce_pc(scene, PokeAccess.ivar(scene, :@selection), nil)
  end
end
