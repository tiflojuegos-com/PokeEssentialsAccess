# Dark Horizon's pbStrength asks for nothing, neither the move nor a badge, and its pbPushThisBoulder pushes a boulder
# at once, Strength used or not (18_DH_Moves.rb): a boulder needs no field move. On map 115 it keeps a boulder at row 8
# or above from going up, against a softlock, so no push there may leave one above it (those that start above it are out of
# the player's reach).
module PokeAccess
  module DarkHorizonBoulders
    BOX_ROOM = 115
    TOP_ROW = 8

    # Whether the game lets a push leave a boulder on row y of the current map.
    def self.pushable_to?(y)
      $game_map.map_id != BOX_ROOM || y >= TOP_ROW
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  push_script(/pbPushThisBoulder/) { |_x, y| PokeAccess::DarkHorizonBoulders.pushable_to?(y) }

  override("PokeAccess::FieldMoves", :can?) do |_mod, original, args|
    args[0] == :STRENGTH ? true : original.call
  end
end
