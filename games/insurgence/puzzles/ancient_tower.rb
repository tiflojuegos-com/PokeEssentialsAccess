# Ancient Tower. In the present (maps 365 to 368) the floor has invisible pitfalls that drop to the floor below, and
# Tesseract rifts (events named Tesseract_Spot_2: map 365 events 1 and 3, map 366 event 1, map 368 event 30) that bring
# a platform from the past once the Tesseract is used within three tiles of them. The past floors (maps 646 to 649) are
# full of rocks that roll one tile when pushed; the hint gives the next push toward the next floor from where they
# stand, and leaving a floor puts its rocks back.
PokeAccess::Game.define("insurgence") do
  rifts = { 365 => [1, 3], 366 => [1], 368 => [30] }
  rifts.each do |map, ids|
    mechanic(:state, map, :part => :rifts) do
      auto
      name ids, lambda { |_ev| PokeAccess::Puzzles.assist? ? :ins_o2_rift_hint : :ins_o2_rift },
           :when => lambda { |ev| !$game_self_switches[[$game_map.map_id, ev.id, "A"]] }
    end
  end
  mechanic(:state, [366, 367, 368], :part => :pits) do
    auto
    arrival_hint :ins_o2_tower_pits, :once => true
  end
  floors = { 646 => [[[12, 22]], [[12, 16], [21, 16]]], 647 => [[[20, 15]], [[11, 22]]],
             648 => [[[11, 21]], [[21, 14]]], 649 => [[[16, 12], [17, 12]], [[13, 21]]] }
  floors.each do |map, (up, down)|
    open = [:ins_o2_tower_open, { :x => up[0][0], :y => up[0][1] }]
    again = [:ins_o2_tower_again, { :x => down[0][0], :y => down[0][1] }]
    rocks = PokeAccess::RockRoom.new({ :goal => up, :out => down }, open, again)
    mechanic(:state, map, :part => :rocks) do
      auto
      arrival_hint :ins_o2_tower_rocks, :once => true
      spot rocks.spot
      phase(*rocks.phase)
      hint rocks.hint
    end
  end
end
