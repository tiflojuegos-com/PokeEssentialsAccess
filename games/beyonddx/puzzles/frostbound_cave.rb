# Frostbound Cave (maps 467 and 469): cracked ice (events 7 to 11 and 13 to 15 of map 467) cracks further when first
# stepped on (its self switch A) and gives way the second time, dropping the player to the floor below, map 469. FALLS
# holds where each lands: the ladders between the two floors come out elsewhere.
module PokeAccess
  module BdxFrostboundCave
    MAP = 467
    BELOW = 469
    ICE = [7, 8, 9, 10, 11, 13, 14, 15]
    FALLS = [[11, 19], [14, 14], [15, 14], [15, 13], [14, 13], [14, 6], [20, 3], [21, 10]]

    # A cracked ice tile's name, by how far it is cracked.
    def self.label(ev)
      $game_self_switches[[MAP, ev.id, "A"]] ? :bdx_ice_breaking : :bdx_ice_cracked
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  cave = PokeAccess::BdxFrostboundCave
  mechanic(:state, cave::MAP) do
    auto
    name cave::ICE, lambda { |ev| cave.label(ev) }
    avoid cave::ICE, :assist => true
  end
  mechanic(:state, cave::BELOW) do
    auto
    cave::FALLS.each { |xy| sent_back :bdx_ice_fell, :to => xy, :maps => [cave::MAP] }
  end
end
