# What Armonía asks for at its obstacles, for the routes: the PokeAyuda Teletrum in the bag for a cracked rock and a
# Fire-type Pokémon in the party for an old trunk, each cleared for good by its own event.
module PokeAccess
  module ArmoniaObstacles
    # Whether a Pokémon of the party, eggs aside, can burn a trunk, as the event asks it; nil where it cannot be asked.
    def self.fire?
      pbHasType?(:FIRE) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What burns a trunk, with the type as the game names it.
    def self.fire_name
      PokeAccess::I18n.t(:arm_fire_type, :type => PokeAccess::Data.type_name(:FIRE))
    end
  end
end

PokeAccess::Game.define("armonia") do
  field_gate(/pbHasItem\?\(:TELETRUM\)/, :arm_n_cracked_rock, :TELETRUM)
  field_gate(/pbHasType\?\(:FIRE\)/, :arm_n_trunk, :arm_fire_type)
  clearing_means(:arm_fire_type, lambda { PokeAccess::ArmoniaObstacles.fire_name }) { PokeAccess::ArmoniaObstacles.fire? }
end
