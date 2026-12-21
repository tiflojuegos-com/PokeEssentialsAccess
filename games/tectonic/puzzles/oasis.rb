# The Oasis System's circuit complex: Oasis System (map 406) and its chambers Wave Lengths (407), Read Only (409),
# Terminal Confusion (410) and Integration Chamber (382). Each circuit box (a switchbox tile) opens the board of
# circuit_board.rb; its result turns off electric fences, which stay off while their self switch A is on (EV82 and
# EV84 of the Integration Chamber the other way round), here or on another map (CircuitOutputHelpers.rb). The tile
# puzzles turn their self switch A on once solved; those the chamber powers wait for B. None of it bears on the
# story: Regieleki behind the three fences of the Oasis (78, 84 and 80, put out by the chambers' exit boxes), the
# genies behind the chambers' prison boxes, and objects.
#
# The plans were simulated against the events and measured on the maps: in Wave Lengths the exit box first, then the
# current levers 35, 13, 14 and 16 in that order (the rest strand the player), then the prison box.
module PokeAccess
  module TecOasis
    OASIS = 406
    REGIELEKI = [78, 84, 80]
    BOXES = { 406 => [44, 49], 407 => [15, 21], 409 => [18, 42], 410 => [18, 20], 382 => [1, 69, 70, 77] }
    FENCE = /Electric_Fence/
    WL_LEVERS = [35, 13, 14, 16]
    WL_OTHERS = [12, 18, 19, 22]
    RO_TILES = [1, 5, 24]
    IC_TILES = [50, 51, 68]
    IC_POWERED = [50, 68]

    # A self switch of an event of a map.
    def self.on?(map, ev, letter = "A")
      $game_self_switches[[map, ev, letter]] ? true : false
    end

    # True while the puzzle assist is on and the chamber's last fence still stands.
    def self.going?(map, ev)
      PokeAccess::Puzzles.assist? && !on?(map, ev)
    end

    # The next Wave Lengths lever of the plan still to be pulled, or nil.
    def self.wl_lever
      WL_LEVERS.find { |id| !on?(407, id) }
    end

    # The Wave Lengths levers off the plan that stand pulled.
    def self.wl_strays
      WL_OTHERS.select { |id| on?(407, id) }
    end

    # A tile puzzle's name: done, waiting for power, or ready.
    def self.tiles_label(ev)
      map = $game_map.map_id
      return :tec_tiles_done if on?(map, ev.id)
      return :tec_tiles_off if map == 382 && IC_POWERED.include?(ev.id) && !on?(map, ev.id, "B")
      :tec_tiles
    end
  end
end

PokeAccess::Game.define("tectonic") do
  oa = PokeAccess::TecOasis
  oa::BOXES.each do |map, boxes|
    mechanic(:state, map, :part => :names) do
      auto
      name boxes, :tec_circuit_box
      name oa::FENCE, :tec_fence
      name oa::RO_TILES, lambda { |ev| oa.tiles_label(ev) } if map == 409
      name oa::IC_TILES, lambda { |ev| oa.tiles_label(ev) } if map == 382
      name 2, :tec_ic_waves if map == 382
      name oa::WL_LEVERS.dup.concat(oa::WL_OTHERS), :tec_wl_lever if map == 407
      name 34, :tec_wl_reset if map == 407
      next unless map == oa::OASIS
      count :tec_oasis_regieleki, :selfs => [oa::REGIELEKI, "A", map], :of => oa::REGIELEKI.length
      solved { oa::REGIELEKI.all? { |id| oa.on?(map, id) } }
    end
  end

  mechanic(:state, oa::OASIS) do
    auto
    phase lambda { oa.going?(oa::OASIS, 43) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(44)
    phase lambda { oa.going?(oa::OASIS, 57) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(49)
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :tec_oasis_chambers_hint
    solved { oa::REGIELEKI.all? { |id| oa.on?(oa::OASIS, id) } }
  end

  mechanic(:state, 407) do
    auto
    phase lambda { oa.going?(407, 25) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(21)
    oa::WL_OTHERS.each do |lever|
      phase lambda { oa.going?(407, 26) && oa.wl_strays[0] == lever }, :quiet => true, :hint => :tec_wl_stray_hint,
            :hidden => right_way(lever)
    end
    oa::WL_LEVERS.each do |lever|
      phase lambda { oa.going?(407, 26) && oa.wl_lever == lever }, :quiet => true, :hint => :tec_wl_lever_hint,
            :hidden => right_way(lever)
    end
    phase lambda { oa.going?(407, 26) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(15)
    solved { oa.on?(407, 25) && oa.on?(407, 26) }
  end

  mechanic(:state, 409) do
    auto
    phase lambda { oa.going?(409, 1) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(1)
    phase lambda { oa.going?(409, 5) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(5)
    phase lambda { oa.going?(409, 45) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(18)
    phase lambda { oa.going?(409, 43) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(42)
    solved { oa.on?(409, 43) && oa.on?(409, 45) }
  end

  mechanic(:state, 410) do
    auto
    phase lambda { oa.going?(410, 5) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(20)
    phase lambda { oa.going?(oa::OASIS, 80) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(18)
    solved { oa.on?(410, 5) && oa.on?(oa::OASIS, 80) }
  end

  mechanic(:state, 382) do
    auto
    phase lambda { oa.going?(382, 50) && !oa.on?(382, 50, "B") }, :quiet => true, :hint => :tec_ic_cage_hint,
          :hidden => right_way(77)
    phase lambda { oa.going?(382, 50) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(50)
    phase lambda { oa.going?(382, 51) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(51)
    phase lambda { oa.going?(382, 104) }, :quiet => true, :hint => :tec_oasis_box_hint, :hidden => right_way(70)
    phase lambda { oa.going?(382, 68) && !oa.on?(382, 68, "B") }, :quiet => true, :hint => :tec_oasis_box_hint,
          :hidden => right_way(69)
    phase lambda { oa.going?(382, 68) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(68)
    solved { oa.on?(382, 68) }
  end
end
