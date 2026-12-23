# Shattered Seas (map 218), after Krakanao (switch 159): two groups of tide currents, events 31, 74, 78, 90 to 92 in the
# west (x 69 to 72, y 42 to 45) and 93 to 100 in the east (x 90 to 95, y 78 to 80). Each pushes the player back one tile;
# with the Tidal Bell in the bag, stepping on one turns the currents of its group, and from then on each carries the player
# across the sea. The hint tells the currents the player is by, says nothing in the rest of the sea and is over once both
# groups have turned, which they do once and for good.
module PokeAccess
  module UraniumSeas
    # The hint for the currents around the player, or none.
    def self.hint
      return "" unless $game_switches[159]
      key = by_west? ? :ura_pp_tide_west : (by_east? ? :ura_pp_tide_east : nil)
      key ? [key, { :item => PokeAccess::Data.item_name(:TIDALBELL) }] : ""
    end

    # Whether both groups carry the player across already.
    def self.turned?
      [74, 93].all? { |event| $game_self_switches[[218, event, "A"]] }
    end

    def self.by_west?; $game_player.x.between?(60, 85) && $game_player.y.between?(30, 56); end
    def self.by_east?; $game_player.x.between?(76, 108) && $game_player.y.between?(66, 92); end
  end
end

PokeAccess::Game.define("uranium") do
  mechanic(:state, 218) do
    auto
    name [31, 74, 78, 90, 91, 92], :ura_pp_tide, :grouped => true
    name((93..100).to_a, :ura_pp_tide, :grouped => true)
    sent_back :ura_pp_tide_carried, :events => [31, 74] + (93..100).to_a
    solved(nil, :quiet => true) { PokeAccess::UraniumSeas.turned? }
    hint lambda { PokeAccess::UraniumSeas.hint }
  end
end
