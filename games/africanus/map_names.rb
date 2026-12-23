# Africanvs' map names in the locator's exits: as its own banner paints them, less what only its mappers meant: the copy
# number stuck to a name ("Barracones1") and the notes and cut names of a few, among them the caves named for the
# legendary Pokemon that waits inside.
module PokeAccess
  module AfricanusMapNames
    HOUSE = ["Casa", "House"]
    CAVE = ["Cueva", "Cave"]
    # Names given by the map's id, as [the Spanish game's, the English game's].
    GIVEN = {
      133 => ["Gran Coliseo", "Grand Coliseum"], 139 => ["Gran Coliseo", "Grand Coliseum"],
      186 => ["Camarote de Publio", "Publius's cabin"], 229 => ["Molino", "Mill"],
      265 => ["Tu casa y la de Cepressus", "Your home and Cepressus's"], 269 => ["Guarida", "Lair"],
      288 => CAVE, 305 => CAVE, 308 => CAVE
    }
    # The houses all called after one player of the game's makers.
    HOUSES = [14, 93, 94, 95, 96, 138, 155, 158, 184, 227, 228, 301, 302, 303, 304]
    COPY_NUMBER = /([^\d\s])\d\z/

    # A map's name as the exits say it; painted is the one its banner paints, or nil.
    def self.said(id, painted)
      given = HOUSES.include?(id) ? HOUSE : GIVEN[id]
      return PokeAccess::GameLang.pick({ :es => given[0], :en => given[1] }, :es) if given
      painted && painted.sub(COPY_NUMBER, '\1')
    end
  end
end

PokeAccess::Game.define("africanus") do
  override("PokeAccess::Locator", :game_map_name) do |_mod, original, args|
    PokeAccess::AfricanusMapNames.said(args[0], original.call)
  end
end
