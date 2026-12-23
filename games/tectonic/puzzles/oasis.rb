# The Oasis System's circuit complex: Oasis System (map 406) and its chambers Wave Lengths (407), Read Only (409),
# Terminal Confusion (410) and Integration Chamber (382). Each circuit box (a switchbox tile) opens the board of
# circuit_board.rb; its result turns off electric fences, which stay off while their self switch A is on (EV82 and
# EV84 of the Integration Chamber the other way round), here or on another map (CircuitOutputHelpers.rb). The tile
# puzzles turn their self switch A on once solved; those the chamber powers wait for B. None of it bears on the
# story: Regieleki behind the three fences of the Oasis (78, 84 and 80, put out by the chambers' exit boxes), the
# genies behind the chambers' prison boxes, and objects.
#
# Wave Lengths' levers turn currents that join its lands one way or the other (WL_WAYS, read off the game's own water):
# the next lever is searched from the levers as they stand and the land the player is on, first to the exit box, which
# frees Regieleki, then to the prison box. The Integration Chamber opens with its wave device: from the lower rooms the
# north current (EV4) has to run north, and from the device's own room the south one (EV3) south too; its box says which
# of them the device turns.
module PokeAccess
  module TecOasis
    OASIS = 406
    REGIELEKI = [78, 84, 80]
    BOXES = { 406 => [44, 49], 407 => [15, 21], 409 => [18, 42], 410 => [18, 20], 382 => [1, 69, 70, 77] }
    FENCE = /Electric_Fence/
    # Each land's levers, and the tiles it holds as [x0, x1, y0, y1]; a tile in none is water, on the way between two.
    WL_LEVERS = { :step => [35], :low => [13, 22], :core => [12], :pool => [14], :east => [16, 18, 19], :north => [34] }
    WL_LANDS = [[:west, [[12, 15, 18, 27]]], [:step, [[22, 25, 18, 24]]], [:low, [[11, 20, 29, 38]]],
                [:north, [[16, 29, 8, 16], [16, 36, 8, 13]]], [:pool, [[29, 36, 28, 33]]], [:nook, [[29, 31, 36, 37]]],
                [:box, [[37, 49, 23, 32], [34, 36, 23, 26], [32, 33, 23, 23]]], [:east, [[47, 55, 10, 17]]],
                [:core, [[24, 39, 11, 28]]]]
    # The ways between lands: from, to, and each set of levers that opens it, [pulled, not pulled]; none for always.
    WL_WAYS = [[:west, :step], [:west, :low, [[35], []], [[22], []]], [:step, :core, [[12], []]],
               [:step, :low, [[35], []]], [:low, :west], [:low, :core, [[14], []]], [:low, :pool, [[13], []]],
               [:low, :nook, [[], [13]]], [:nook, :pool, [[13], []]], [:nook, :low, [[], [13]]], [:pool, :low],
               [:core, :step], [:core, :low], [:core, :north, [[19], []]], [:core, :box, [[16], []]],
               [:core, :east, [[], [16, 19]], [[18], [19]], [[], [16, 18]]], [:box, :core], [:box, :east],
               [:east, :core, [[], [19]], [[18], []]]]
    WL_RESET = 34
    WL_RESETS = [16, 18, 19]
    WL_FENCE = 25
    # The exit and the prison box: the fence each drops, and the land it is worked from.
    WL_BOXES = [[21, 25, :north], [15, 26, :box]]
    RO_TILES = [1, 5, 24]
    IC_TILES = [50, 51, 68]
    IC_POWERED = [50, 68]
    IC_ROOMS = [[:device, [[26, 33, 58, 63]]], [:lower, [[12, 19, 53, 63], [28, 36, 17, 20]]],
                [:far, [[17, 30, 8, 15], [44, 53, 47, 53], [44, 48, 46, 46]]]]
    # What the wave device turns, by the self switch its box leaves on it (circuitIntegrationChamberWave), and the
    # box's position for each.
    IC_WAVES = [[nil, [3, 4], 0], ["A", [4], 1], ["B", [], 2], ["C", [3], 3]]
    @wl_steps = {}
    @wl_land = nil

    # A self switch of an event of a map.
    def self.on?(map, ev, letter = "A")
      $game_self_switches[[map, ev, letter]] ? true : false
    end

    # True while the puzzle assist is on and the chamber's last fence still stands.
    def self.going?(map, ev)
      PokeAccess::Puzzles.assist? && !on?(map, ev)
    end

    # The name of the first of places whose tiles hold the player, or nil.
    def self.place_of(places)
      x = $game_player.x
      y = $game_player.y
      hit = places.find { |_n, rects| rects.any? { |x0, x1, y0, y1| x >= x0 && x <= x1 && y >= y0 && y <= y1 } }
      hit ? hit[0] : nil
    end

    # The land of Wave Lengths the player is on, the last one while a current carries them.
    def self.wl_land
      @wl_land = place_of(WL_LANDS) || @wl_land || :west
    end

    # Forgets the land the player was on, as another map loads.
    def self.forget; @wl_land = nil; end

    # What to use next in Wave Lengths: a lever, or the box once it can be got to; nil once both fences are down.
    def self.wl_step
      box, _fence, goal = WL_BOXES.find { |_b, fence, _g| !on?(407, fence) }
      return nil unless box
      pulled = WL_LEVERS.values.flatten.select { |id| id != WL_RESET && on?(407, id) }.sort
      key = [goal, pulled, wl_land, on?(407, WL_FENCE)]
      @wl_steps[key] = wl_search(*key) || box unless @wl_steps.key?(key)
      @wl_steps[key]
    end

    # The first lever of the fewest that let the player reach the goal's land from land, or nil when the way is open.
    def self.wl_search(goal, pulled, land, fence_down)
      came = { [pulled, land] => nil }
      queue = [[pulled, land]]
      until queue.empty?
        now = queue.shift
        near = wl_reach(now[0], now[1], fence_down)
        return came[now] if near.include?(goal)
        near.each do |place|
          (WL_LEVERS[place] || []).each do |lever|
            step = [wl_pull(now[0], lever), place]
            next if came.key?(step)
            came[step] = came[now] || lever
            queue.push(step)
          end
        end
      end
      nil
    end

    # The levers pulled after using one: that one the other way, or the east's put back by the reset.
    def self.wl_pull(pulled, lever)
      return pulled.reject { |id| WL_RESETS.include?(id) } if lever == WL_RESET
      pulled.include?(lever) ? pulled.reject { |id| id == lever } : pulled.dup.push(lever).sort
    end

    # The lands the currents, as the levers leave them, take the player to from one.
    def self.wl_reach(pulled, land, fence_down)
      got = [land]
      got.each do |from|
        WL_WAYS.each do |a, b, *sets|
          next unless a == from && !got.include?(b)
          got.push(b) if sets.empty? || sets.any? { |on, off| (on & pulled).length == on.length && (off & pulled).empty? }
        end
        next unless fence_down
        got.push(:core) if from == :north && !got.include?(:core)
        got.push(:north) if from == :core && !got.include?(:north)
      end
      got
    end

    # The currents of the Integration Chamber's waves still to turn from where the player stands, none when they lead on.
    def self.ic_wrong_waves
      place = place_of(IC_ROOMS)
      return [] unless place == :device || place == :lower
      wrong = []
      wrong.push(3) if on?(382, 3)
      wrong.push(4) unless on?(382, 4)
      place == :lower && !wrong.include?(4) ? [] : wrong
    end

    # What the wave device turns now.
    def self.ic_wired
      letter = %w[A B C].find { |l| on?(382, 2, l) }
      IC_WAVES.find { |l, _turns, _pos| l == letter }[1]
    end

    # The position the wave box is wanted in for the device to turn just what is wrong, or nil when nothing is.
    def self.ic_wave_goal
      wrong = ic_wrong_waves
      hit = wrong.empty? ? nil : IC_WAVES.find { |_l, turns, _pos| turns == wrong }
      hit ? hit[2] : nil
    end

    # True while the electric maze's second fence bars the player from the exit box.
    def self.ic_barred?
      place_of(IC_ROOMS) != :far && !on?(382, 104)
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
      name oa::WL_LEVERS.values.flatten.reject { |id| id == oa::WL_RESET }, :tec_wl_lever if map == 407
      name oa::WL_RESET, :tec_wl_reset if map == 407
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
    oa::WL_LEVERS.values.flatten.each do |lever|
      phase lambda { PokeAccess::Puzzles.assist? && oa.wl_step == lever }, :quiet => true, :hint => :tec_wl_lever_hint,
            :hidden => right_way(lever)
    end
    oa::WL_BOXES.each do |box, _fence, _land|
      phase lambda { PokeAccess::Puzzles.assist? && oa.wl_step == box }, :quiet => true, :hint => :tec_oasis_box_hint,
            :hidden => right_way(box)
    end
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
    phase lambda { oa.going?(382, 68) && !oa.ic_wrong_waves.empty? && oa.ic_wrong_waves == oa.ic_wired }, :quiet => true,
          :hint => :tec_ic_waves_hint, :hidden => right_way(2)
    phase lambda { oa.going?(382, 68) && !oa.ic_wrong_waves.empty? }, :quiet => true, :hint => :tec_oasis_box_hint,
          :hidden => right_way(1)
    phase lambda { oa.going?(382, 51) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(51)
    phase lambda { oa.going?(382, 68) && oa.ic_barred? }, :quiet => true, :hint => :tec_oasis_box_hint,
          :hidden => right_way(70)
    phase lambda { oa.going?(382, 68) && !oa.on?(382, 68, "B") }, :quiet => true, :hint => :tec_oasis_box_hint,
          :hidden => right_way(69)
    phase lambda { oa.going?(382, 68) }, :quiet => true, :hint => :tec_tiles_hint, :hidden => right_way(68)
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => :tec_ic_prisons_hint
    solved { [68, 41, 42, 43].all? { |id| oa.on?(382, id) } }
  end
end

PokeAccess::World::Epoch.on(:map) { PokeAccess::TecOasis.forget }
