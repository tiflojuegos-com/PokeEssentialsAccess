# Deep Mantle (map 505 in the present, 508 in the past; the Tesseract carries the player from one to the other on the
# same tile, from two tiles or less of its point, Tesseract_Spot_1). The exit to the Outer Core (event 43, at 73,6)
# cannot be reached from the entrance in either, and their 39 boulders are decoration, so in both they stay out of the
# lists. In the past, Heart Swap brings the Manaphy statue (event 1, at 43,31) to x 33, y 16 to 22, and the next
# Tesseract goes to one of the maps 510 to 516 instead of 505: the present with the ruined statue (DERELICT) where it
# was left. Only 510 (y 17) and 515 (y 16) have the way east open, and there the boulders are pushed, the hint giving
# the next push from where they stand. Going back to the past puts the statue on its first tile. The exit leads to the
# Outer Core, whose Magma Stone (switch 479) ends the errand.
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  chain = [[43, 31], [36, 24], [33, 17]]
  east = { :box => [47, 77, 5, 31], :entry => [47, 27], :goal => [[73, 6]], :out => [[47, 27], [47, 28], [47, 29]] }
  rocks = PokeAccess::RockRoom.new(east, :ins_u1_mantle_rocks_open, :ins_u1_mantle_rocks_again)
  swaps = lambda { steps.swap_line(1, chain, :ins_u1_mantle_statue_again, :ins_u1_mantle_past_hint) }
  [[505, :ins_u1_mantle_present_hint, nil, true], [508, swaps, steps.swap_spot(1, chain) { true }, true],
   [[510, 515], rocks.hint, rocks.spot, false, rocks.phase],
   [[511, 512, 513, 514, 516], :ins_u1_mantle_rocks_cut, nil, false]].each do |maps, line, place, quiet_rocks, live|
    mechanic(:state, maps) do
      auto
      name(/\ATesseract_Spot_1\z/, :ins_u1_tesseract_spot)
      name(/\ADERELICT\z/, :ins_u1_mantle_derelict)
      hide(/\Aboulder\z/) if quiet_rocks
      spot place if place
      active { !$game_switches[479] }
      solved(nil, :quiet => true) { $game_switches[479] }
      hint line
      phase(*live) if live
    end
  end
end
