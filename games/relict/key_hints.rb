# The buttons Relict's tip cards ask for: Q, which changes the size of the tower's map, and the confirm button by its
# name, USE ("USAR" in its Spanish text). The battle prompt's D and the plates' X are named by plates.rb. And the bag of its
# battle commands, a picture: "Items" ("Objetos" in Spanish), the word its pause ring writes too.
PokeAccess::Game.define("relict") do
  key_hints("Q" => :l, "USE" => :c, "USAR" => :c)
  names(:command_names, :bt_cmd_bag => :rel_radial_bag)
end
