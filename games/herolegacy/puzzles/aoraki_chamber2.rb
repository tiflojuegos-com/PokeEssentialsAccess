# Mt. Aoraki, chamber 2 (map 361, the floor below is 364): five Strength boulders each go down their own hole, and a
# parallel event per hole turns its switch on (162 to 166) and shows the boulder below, where the floor is ice and a
# fallen boulder stops a slide. A sixth boulder on (24, 12) turns switch 167 on and breaks three ice blocks. The engine
# keeps a pushed event off ice, so boulders only move over rock. Frigometri (map 364, 21, 8) ends the chamber
# (switch 145); the boulders of switches 162, 163, 164 and 166 have to be below to reach him.
module PokeAccess
  module HeroLegacyHoleChamber
    # Each boulder's step (HeroLegacyBoulders) with its hint, in an order that gets there from the entrance whatever fell
    # on an earlier visit. The last one goes up first, for the player to get round it and push it down.
    STEPS = [[4, [14, 7], 162, [[[13, 7], "R1"]], :hl_q2_hole], [8, [25, 6], 163, [[[26, 6], "L1"]], :hl_q2_hole],
             [32, [29, 17], 165, [[[29, 16], "D1"]], :hl_q2_hole], [25, [24, 12], 167, [[[27, 12], "L3"]], :hl_q2_crack],
             [28, [15, 17], 164, [[[22, 23], "L4 U6 L3"]], :hl_q2_hole],
             [18, [23, 16], 166, [[[22, 10], "D9 R2 U3 L1", [22, 8, 23, 10]], [[21, 10], "R1 U1 D10 R2 U3 L1"]], :hl_q2_hole]]
    BELOW = [162, 163, 164, 166]
    FALLEN = [5, 8, 10, 11, 13]

    # True once the boulders that reach Frigometri are down.
    def self.below_ready?
      BELOW.all? { |sw| $game_switches[sw] }
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  chamber = PokeAccess::HeroLegacyHoleChamber
  frigometri = lambda { PokeAccess::Data.species_name(:CRYOGONAL).to_s }
  mechanic(:state, 361) do
    auto
    name(/\AHole\z/, :hl_hole)
    name(/\AEisblock/, :hl_ice_block)
    chamber::STEPS.each do |step|
      sw = step[2]
      phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[sw] && !$game_switches[145] },
            PokeAccess::HeroLegacyBoulders.phase(chamber::STEPS, step, step[4], sw == 167 ? :hl_switch_tile : :hl_hole)
    end
    arrival_hint :hl_q2_rule
    solved { $game_switches[145] }
  end

  mechanic(:state, 364) do
    auto
    name chamber::FALLEN, :hl_fallen_boulder
    arrival_hint :hl_q2_below_rule
    phase lambda { !$game_switches[145] }, :quiet => true,
          :hint => lambda {
            [chamber.below_ready? ? :hl_q2_below_ready : :hl_q2_below_missing, { :name => frigometri.call }]
          }
    solved { $game_switches[145] }
  end
end
