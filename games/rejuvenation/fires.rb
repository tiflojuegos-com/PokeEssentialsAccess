# Rejuvenation's fires: walked into, one goes out for good where a move of the party's is a Water one, whatever its use,
# and burns the party and throws the player back where none is (pbHasMoveOfType). No line of the game's tells it, so the
# routes say what stops them, and what puts it out with the puzzle assist alone.
module PokeAccess
  module RejuvFires
    # Whether the party has a Water-type move, as the fire asks it; nil where it cannot be asked.
    def self.water?
      pbHasMoveOfType(:WATER) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What puts a fire out, with the type as the game names it.
    def self.water_name
      PokeAccess::I18n.t(:rjn_move_of_type, :type => PokeAccess::Data.type_name(:WATER))
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  field_gate(/\bpbHasMoveOfType\(\s*:WATER\s*\)/, :rjn_fire, :rjn_move_of_type)
  clearing_means(:rjn_move_of_type, lambda { PokeAccess::RejuvFires.water_name }, true) { PokeAccess::RejuvFires.water? }
end
