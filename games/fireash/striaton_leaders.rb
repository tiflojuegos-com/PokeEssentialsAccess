# Striaton's gym (map 663): its three leaders all carry the editor name Cilan; events 10 and 11 are Chili and Cress, as
# their own lines call them, and Cress sends the player to Chili first.
PokeAccess::Game.define("fireash") do
  name_event(:fa_chili, :map => 663, :event => 10)
  name_event(:fa_cress, :map => 663, :event => 11)
end
