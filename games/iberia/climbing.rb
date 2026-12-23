# Iberia's rock walls (the common's): a first page says the wall could be climbed, one on switch 176 (set as Torrente hands
# over the Equipo de Escalada) asks for Barcelona's badge, and one on 176 and 155 (the fourth badge, the Medalla Seny)
# offers the gear.
PokeAccess::Game.define("iberia") do
  PokeAccess::LostieClimbing.declare(self, [4, 9, 32, 37, 39, 97, 111, 135, 160, 212, 237, 239, 241, 255, 260, 262],
                                     [[176, PokeAccess::LostieClimbing::GEAR], [155, "Medalla Seny"]])
end
