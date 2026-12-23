# Vitro's trainer card (0167_PScreen_TrainerCard) writes the trainer's name under their picture, at the height of the date
# the adventure began: it is said first, on a line of its own.
module PokeAccess
  module VitroTrainerCard
    # Where pbDrawTrainerCardFront writes the name, and a height above every other text's.
    NAME_X = 32
    ABOVE = -1

    # The card's texts with the name's above the rest.
    def self.placed(pairs)
      pairs.map { |r| r[2] == NAME_X ? PokeAccess::TrainerCard.at_height(r, ABOVE) : r }
    end
  end
end

PokeAccess::Game.define("vitro") do
  override("PokeAccess::TrainerCard", :placed) { |_mod, original, _args| PokeAccess::VitroTrainerCard.placed(original.call) }
end
