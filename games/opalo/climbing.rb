# Opalo's rock walls (the common's): half of them, the ways up, wait for switch 351, set as the professor hands over the
# Equipo de Escalada for the way to Ciudad Cencellada; until then they have no page and say nothing. The ways down offer
# the gear from the start. The game asks for no badge.
PokeAccess::Game.define("opalo") do
  PokeAccess::LostieClimbing.declare(self, [19, 21, 32, 59, 101, 140, 166, 176, 177, 178, 179, 202, 255, 271, 311, 373, 378,
                                            379, 385, 424, 431, 465, 466, 468, 469],
                                     [[351, PokeAccess::LostieClimbing::GEAR]])
end
