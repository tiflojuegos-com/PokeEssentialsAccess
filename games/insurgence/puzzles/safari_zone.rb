# Safari Zone, Thundurus's rock (maps 360, the present, and 361, the past). The Tesseract used beside the rift at 25,62
# brings a boulder to the present (switch 378), which rolls one tile when pushed; while it stands on 29,42, a tile with
# no mark (switch 379), the Tesseract used in the past beside the rift at 30,42 brings it there, and a push to the right
# sends it three tiles over the gap (switch 380). In the present it can then be jumped across at 33,42. The two times are
# joined by the Tesseract spot at 21,51, and coming back to the present puts the boulder on the rift's tile again. Switch
# 381 ends it, with Thundurus met.
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  plan = [[2, 25, 62, "2r 9u 1r 5u 1r 6u"]]
  rift = lambda { |_ev| PokeAccess::Puzzles.assist? ? :ins_safari_rift_hint : :ins_o2_rift }
  closed = lambda { |ev| !$game_self_switches[[$game_map.map_id, ev.id, "A"]] && !$game_switches[380] }
  brought = lambda { $game_self_switches[[360, 2, "A"]] }
  placed = lambda { $game_switches[379] }
  mechanic(:state, 360) do
    auto
    name 2, rift, :when => closed
    spot :at => [29, 42], :label => :ins_safari_mark, :assist => true, :onto => true,
         :when => lambda { brought.call && !placed.call && !$game_switches[380] }
    spot steps.push_spot { brought.call && !placed.call && !$game_switches[380] ? plan : [] }
    solved(nil, :quiet => true) { $game_switches[381] }
    phase lambda { $game_switches[380] }, :quiet => true, :hint => :ins_safari_jump
    phase lambda { !brought.call }, :quiet => true, :hint => :ins_safari_hint
    phase placed, :hint => :ins_safari_placed
    phase lambda { true }, :hint => lambda { steps.push_line(plan, :ins_safari_again, :ins_safari_placed) }
  end
  mechanic(:state, 361) do
    auto
    name 5, rift, :when => closed
    name [3, 4], :ins_u1_tesseract_spot
    watch :switch => 380, :say => :ins_safari_across
    solved(nil, :quiet => true) { $game_switches[381] }
    here = lambda { $game_self_switches[[361, 5, "A"]] }
    phase lambda { $game_switches[380] }, :hint => :ins_safari_back
    phase here, :hint => :ins_safari_push
    phase placed, :quiet => true, :hint => :ins_safari_past
    phase lambda { true }, :quiet => true, :hint => :ins_safari_early
  end
end
