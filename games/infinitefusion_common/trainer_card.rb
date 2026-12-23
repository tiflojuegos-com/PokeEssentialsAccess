# The trainer card paints the trainer's ID under its label, at the height of the name: read beside its label.
module PokeAccess
  module IFTrainerCard
    # Where pbDrawTrainerCardFront paints the label, and the value.
    LABEL = [352, 28]
    VALUE = [462, 58]

    # The card's texts with the ID's value on its label's line.
    def self.placed(pairs)
      pairs.map { |r| r[2, 2] == VALUE ? PokeAccess::TrainerCard.at_height(r, LABEL[1]) : r }
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  override("PokeAccess::TrainerCard", :placed) { |_mod, original, _args| PokeAccess::IFTrainerCard.placed(original.call) }
end
