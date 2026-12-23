# Keisatsu Castle (map 195): the empty trophy board (event 38, on (16, 37)) asks for a Pokemon by a riddle and, with a Luxray
# in the party, puts out the fireplace beside it, behind which event 40 leads to a closed room. What the riddle asks for is
# said with the assist alone.
module PokeAccess
  module KeishouTrophyBoard
    # Whether the fireplace still burns.
    def self.burning?
      !$game_self_switches[[195, 38, "A"]]
    end
  end
end

PokeAccess::Game.define("keishou") do
  mechanic(:state, 195) do
    auto
    name 38, :ks_trophy_board
    hint lambda { PokeAccess::I18n.t(:ks_trophy_hint, :name => PokeAccess::Data.species_name(:LUXRAY)) }
    active { PokeAccess::Puzzles.assist? && PokeAccess::KeishouTrophyBoard.burning? }
  end
  event_hidden { |ev| $game_map.map_id == 195 && ev.id == 40 && PokeAccess::KeishouTrophyBoard.burning? }
end
