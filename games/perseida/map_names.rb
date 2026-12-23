# Perseida's map names in the locator's exits: as its banner paints them, less the note its mappers put after a few
# ("Ciudad Perseo[Ataque]").
module PokeAccess
  module PerseidaMapNames
    NOTE = /\s*\[[^\]]*\]\s*\z/
  end
end

PokeAccess::Game.define("perseida") do
  override("PokeAccess::Locator", :game_map_name) do |_mod, original, _args|
    painted = original.call
    painted && painted.sub(PokeAccess::PerseidaMapNames::NOTE, "")
  end
end
