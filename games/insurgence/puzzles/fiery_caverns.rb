# Fiery Caverns (maps 280 and 281). On the floor above (280) a boulder (event 1) pushed up into the hole at 14,13 turns
# switch 149 on: below, where the same hole drops the player (281, at 12,13), it stands at 14,13 and is jumped over into the
# north cave. There the other boulder (281, event 1, at 42,10, which the first push from any side sends down to 42,13),
# pushed right from 40,24, jumps over 41,24 onto 42,24 and turns switch 148 on. That draws the lava cascade events as
# floor (25 of the 35 are a floor tile) and joins the entrance side to the east side through the diagonal stairs at 33 to
# 34, 28 to 30 (events 43, 60 and 61); until then the exit at 68,26 cannot be reached from the entrance. Both boulders go
# back to their first tile as their map loads.
PokeAccess::Game.define("insurgence") do
  steps = PokeAccess::InsurgenceSteps
  bridge = lambda { $game_switches[149] }
  open_way = lambda { $game_switches[148] }
  above = [[1, 27, 16, "2u 2l 2u 8l 2d 3l 1u"]]
  below = [[1, 42, 10, "3d 10r 3d 10l 3d 7l 1u 6d 6r"]]
  first = lambda { steps.tile(1) == [42, 10] ? PokeAccess::I18n.t(:ins_u2_fiery_first) : "" }
  outcome = lambda { PokeAccess.sentences([first.call, PokeAccess::I18n.t(:ins_u2_fiery_hint)]) }
  mechanic(:state, 280) do
    auto
    spot steps.push_spot { bridge.call ? [] : above }
    active { !bridge.call }
    solved(nil, :quiet => true) { bridge.call }
    hint lambda { steps.push_line(above, :ins_push_reload, :ins_u2_fiery_hole) }
  end
  mechanic(:state, 281) do
    auto
    spot :at => [40, 24], :label => :ins_u2_fiery_plate, :assist => true, :when => lambda { !open_way.call }
    spot steps.push_spot { bridge.call && !open_way.call ? below : [] }
    active { !open_way.call }
    solved(nil, :quiet => true) { open_way.call }
    phase lambda { !bridge.call }, :quiet => true, :hint => :ins_u2_fiery_above
    phase lambda { !open_way.call }, :quiet => true,
          :hint => lambda { steps.push_line(below, :ins_push_reload, outcome) }
  end
end
