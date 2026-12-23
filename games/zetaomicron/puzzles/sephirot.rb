# Sephirot, the rooms past Route 320. Yesod (map 427): four boulders go each into its own hole, as event 6 checks them,
# and with the four in, the three doors open: event 5 into 13,17 (its self switch A), 8 into 21,14 (B), 9 into 21,18 (C)
# and 7 into 21,25 (D). The holes are drawn by the map, not by their events (10 to 13), and leaving the room puts the
# loose boulders back. Binah (map 434): five stones in a row at y 12, told apart by their colour in its sign's riddle;
# only the blue one (event 7) opens the door (event 8, its self switch A), and events 4 and 5 send the player off to
# Zarivar Town. Keter (map 435): its guardians let through with a Pokemon each leading the party, Regice at 19,57 (event
# 1, variable 53 at 1), Regirock at 19,33 (event 31, at 2) and Registeel at 19,11 (event 2, at 3). Hod (map 428): two
# green stones (events 1 and 3) shut the way up to Gevurah until the one of Netzach (map 430, event 3) is touched (switch
# 184). Gevurah (map 431): touching its stone (event 4) turns on switch 185 for 160 frames (its parallel page's wait of
# 80, two frames each), and while it lasts, stepping west into the gap from its east edge (events 5 to 7, at 22,15 to
# 22,17) jumps the player four tiles over it, toward Binah. The shortest run there from the stone's right side,
# EDGE at its end, takes 136.
module PokeAccess
  module ZOSephirot
    HOD = 428
    BARRIERS = [1, 3]
    NETZACH = 430
    GREEN_STONE = 3
    CRYSTAL = 184
    GEVURAH = 431
    ENERGY_STONE = 4
    GAP = [5, 6, 7]
    EDGE = [23, 17]
    BURST = 185
    WEST_OF_GAP = [[12, 19, 15, 17], [12, 13, 9, 14], [12, 19, 9, 10]]
    YESOD = 427
    CHECK = 6
    PUSHES = [[5, "A", [13, 17]], [8, "B", [21, 14]], [9, "C", [21, 18]], [7, "D", [21, 25]]]
    BINAH = 434
    STONES = [[7, :zo_stone_blue], [3, :zo_stone_purple], [4, :zo_stone_red], [6, :zo_stone_gold], [5, :zo_stone_green]]
    RIGHT_STONE = 7
    DOOR = 8
    KETER = 435
    REGI = 53
    GUARDIANS = { 1 => [1, :zo_keter_regice], 31 => [2, :zo_keter_regirock], 2 => [3, :zo_keter_registeel] }

    # Whether self switch letter of event id on map is on.
    def self.self?(map, id, letter)
      $game_self_switches[[map, id, letter]] ? true : false
    end

    # The boulders already in their holes.
    def self.filled
      PUSHES.count { |_ev, letter, _at| self?(YESOD, CHECK, letter) }
    end

    # The boulder to push now, as PUSHES has it, nil with the four in.
    def self.pushing
      PUSHES.find { |_ev, letter, _at| !self?(YESOD, CHECK, letter) }
    end

    # Whether the hole of the boulder letter is listed by itself: open, and not the goal the assist lists already.
    def self.hole_listed?(letter)
      return false if self?(YESOD, CHECK, letter)
      !(PokeAccess::Puzzles.assist? && pushing[1] == letter)
    end

    # The hint for boulder ev and its hole at: how to start over, once no push gets it there; nil while one does, or while
    # the search ran out of time before telling.
    def self.stuck_hint(ev, at)
      piece = ($game_map.events[ev] rescue nil)
      return nil unless piece
      plan = PokeAccess::Routes::Planner.carry(piece, [at[0], at[1], at[0], at[1]])
      plan.kind == :none ? :zo_yesod_restart : nil
    end

    # Whether the stone of Netzach has been touched, which takes Hod's barriers away.
    def self.crystal?
      $game_switches[CRYSTAL] ? true : false
    end

    # Whether the stone of Gevurah's burst still lasts.
    def self.burst?
      $game_switches[BURST] ? true : false
    end

    # Whether the player stands west of Gevurah's gap, on the side of the way to Binah.
    def self.past_gap?
      me = $game_player
      WEST_OF_GAP.any? { |x0, x1, y0, y1| me.x.between?(x0, x1) && me.y.between?(y0, y1) }
    end

    # The guardian line the assist says on using event id, while its gate is shut; nil after.
    def self.regi_line(id)
      gate, line = GUARDIANS[id]
      $game_variables[REGI].to_i >= gate ? nil : line
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  sp = PokeAccess::ZOSephirot
  mechanic(:state, sp::YESOD) do
    auto
    count :zo_yesod_filled, :value => lambda { sp.filled }, :of => sp::PUSHES.length, :announce => true
    sp::PUSHES.each do |ev, letter, at|
      spot :at => at, :label => :zo_yesod_hole, :onto => true, :when => lambda { sp.hole_listed?(letter) }
      phase lambda { PokeAccess::Puzzles.assist? && !sp.self?(sp::YESOD, sp::CHECK, letter) }, :quiet => true,
            :hint => lambda { sp.stuck_hint(ev, at) },
            :track => { :event => ev, :label => :zo_yesod_boulder, :goal => [at[0], at[1], at[0], at[1]],
                        :goal_label => :zo_yesod_hole }
    end
    phase lambda { sp.filled < sp::PUSHES.length }, :quiet => true
    solved(nil, :quiet => true) { sp.filled == sp::PUSHES.length }
  end
  mechanic(:state, sp::BINAH) do
    auto
    sp::STONES.each { |stone, colour| name stone, colour }
    phase lambda { PokeAccess::Puzzles.assist? && !sp.self?(sp::BINAH, sp::DOOR, "A") }, :quiet => true,
          :hint => :puzzle_right_way_hint, :hidden => right_way(sp::RIGHT_STONE)
    solved(nil, :quiet => true) { sp.self?(sp::BINAH, sp::DOOR, "A") }
  end
  mechanic(:state, sp::KETER) do
    auto
    on_use sp::GUARDIANS.keys, lambda { |ev| sp.regi_line(ev.id) }, :assist => true
  end
  mechanic(:state, sp::HOD) do
    auto
    name sp::BARRIERS, :zo_hod_barrier, :when => lambda { |_ev| !sp.crystal? }
    phase lambda { PokeAccess::Puzzles.assist? && !sp.crystal? }, :quiet => true, :hint => :zo_hod_hint
    solved(nil, :quiet => true) { sp.crystal? }
  end
  mechanic(:state, sp::NETZACH) do
    auto
    name sp::GREEN_STONE, :zo_stone_green
    phase lambda { PokeAccess::Puzzles.assist? && !sp.crystal? }, :quiet => true, :hint => :puzzle_right_way_hint,
          :hidden => right_way(sp::GREEN_STONE)
    solved(nil, :quiet => true) { sp.crystal? }
  end
  mechanic(:state, sp::GEVURAH) do
    auto
    name sp::ENERGY_STONE, :zo_stone_red
    name sp::GAP, :zo_gevurah_gap, :grouped => true
    phase lambda { PokeAccess::Puzzles.assist? && sp.burst? && !sp.past_gap? }, :quiet => true, :hint => :zo_gevurah_hint,
          :spots => [{ :at => sp::EDGE, :label => :puzzle_right_way, :onto => true, :assist => true }]
    phase lambda { PokeAccess::Puzzles.assist? && !sp.past_gap? }, :quiet => true, :hint => :zo_gevurah_hint,
          :hidden => right_way(sp::ENERGY_STONE)
    solved(nil, :quiet => true) { sp.past_gap? }
  end
end
