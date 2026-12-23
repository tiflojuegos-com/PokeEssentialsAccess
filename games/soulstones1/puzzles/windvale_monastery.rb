# Windvale Monastery (maps 138 to 140): the illusions of two spirits in every row of pillars close its two ways through,
# a wall of flame and a void, each a pillar's tile under particles; beating or catching either spirit of a pair sends the
# other away (both their self switches A on) and lifts the illusion of the one beaten. Either way leads up.
module PokeAccess
  module SoulstonesWindvale
    # Map => a spirit of each pair.
    PAIRS = { 138 => [1, 9], 139 => [1, 5], 140 => [4, 8, 12] }

    # Whether every row of a map is open.
    def self.open?(map)
      PAIRS[map].all? { |id| $game_self_switches[[map, id, "A"]] }
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  windvale = PokeAccess::SoulstonesWindvale

  windvale::PAIRS.each_key do |map|
    mechanic(:state, map) do
      auto
      name(/\ALight\z/, :ss1_windvale_flames)
      name(/\AParticle effect - soot\z/, :ss1_windvale_void)
      hint :ss1_windvale_hint
      solved(nil, :quiet => true) { windvale.open?(map) }
    end
  end
end
