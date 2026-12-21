# Sephirot, the rooms past Route 320. Yesod (map 427): four boulders go each into its own hole, as event 6 checks them,
# and with the four in, the three doors open: event 5 into 13,17 (its self switch A), 8 into 21,14 (B), 9 into 21,18 (C)
# and 7 into 21,25 (D); the holes are events 10 to 13. Binah (map 434): of the five stones of the row at y 12, only the
# leftmost (event 7) opens the door (event 8, its self switch A); events 4 and 5 send the player off to Zarivar Town.
# Keter (map 435): the guardian at 19,57 (event 1) lets through with Regice leading the party (variable 53 at 1), the
# one at 19,11 (event 2) with Registeel (at 3). Hod (map 428): two barriers drawn with a tile (events 1 and 3) shut the
# way up to Gevurah until the stone of Netzach (map 430, event 3) is touched (switch 184). Gevurah (map 431): touching
# its stone (event 4) turns on switch 185 for 80 frames (its parallel page), and while it lasts, stepping west into the
# gap's east edge (events 5 to 7, at 22,15 to 22,17) jumps the player four tiles over it, toward Binah.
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
    BURST = 185
    WEST_OF_GAP = [[12, 19, 15, 17], [12, 13, 9, 14], [12, 19, 9, 10]]
    YESOD = 427
    CHECK = 6
    HOLES = [10, 11, 12, 13]
    PUSHES = [[5, "A", [13, 17]], [8, "B", [21, 14]], [9, "C", [21, 18]], [7, "D", [21, 25]]]
    BINAH = 434
    STONES = [3, 4, 5, 6, 7]
    RIGHT_STONE = 7
    DOOR = 8
    KETER = 435
    REGI = 53

    # Whether self switch letter of event id on map is on.
    def self.self?(map, id, letter)
      $game_self_switches[[map, id, letter]] ? true : false
    end

    # The boulders already in their holes.
    def self.filled
      PUSHES.count { |_ev, letter, _at| self?(YESOD, CHECK, letter) }
    end

    # True while a hole waits for its boulder.
    def self.open_hole?(ev)
      !self?(YESOD, ev.id, "A")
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
      v = $game_variables[REGI].to_i
      return (v >= 1 ? nil : :zo_keter_regice) if id == 1
      v >= 3 ? nil : :zo_keter_registeel
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  sp = PokeAccess::ZOSephirot
  mechanic(:state, sp::YESOD) do
    auto
    name sp::HOLES, :zo_yesod_hole, :when => lambda { |ev| sp.open_hole?(ev) }
    count :zo_yesod_filled, :value => lambda { sp.filled }, :of => sp::PUSHES.length, :announce => true
    filled = { :value => lambda { sp.filled }, :of => sp::PUSHES.length, :label => :zo_yesod_filled }
    sp::PUSHES.each do |ev, letter, at|
      phase lambda { PokeAccess::Puzzles.assist? && !sp.self?(sp::YESOD, sp::CHECK, letter) }, :quiet => true,
            :progress => filled,
            :track => { :event => ev, :label => :zo_yesod_boulder, :goal => [at[0], at[1], at[0], at[1]],
                        :goal_label => :zo_yesod_hole }
    end
    phase lambda { sp.filled < sp::PUSHES.length }, :quiet => true, :progress => filled
    solved(nil, :quiet => true) { sp.filled == sp::PUSHES.length }
  end
  mechanic(:state, sp::BINAH) do
    auto
    name sp::STONES, :zo_binah_stone, :numbered => true
    phase lambda { PokeAccess::Puzzles.assist? && !sp.self?(sp::BINAH, sp::DOOR, "A") }, :quiet => true,
          :hint => :puzzle_right_way_hint, :hidden => right_way(sp::RIGHT_STONE)
    solved(nil, :quiet => true) { sp.self?(sp::BINAH, sp::DOOR, "A") }
  end
  mechanic(:state, sp::KETER) do
    auto
    on_use [1, 2], lambda { |ev| sp.regi_line(ev.id) }, :assist => true
  end
  mechanic(:state, sp::HOD) do
    auto
    name sp::BARRIERS, :zo_hod_barrier, :when => lambda { |_ev| !sp.crystal? }
    phase lambda { PokeAccess::Puzzles.assist? && !sp.crystal? }, :quiet => true, :hint => :zo_hod_hint
    solved(nil, :quiet => true) { sp.crystal? }
  end
  mechanic(:state, sp::NETZACH) do
    auto
    name sp::GREEN_STONE, :zo_sephirot_stone
    phase lambda { PokeAccess::Puzzles.assist? && !sp.crystal? }, :quiet => true, :hint => :puzzle_right_way_hint,
          :hidden => right_way(sp::GREEN_STONE)
    solved(nil, :quiet => true) { sp.crystal? }
  end
  mechanic(:state, sp::GEVURAH) do
    auto
    name sp::ENERGY_STONE, :zo_sephirot_stone
    name sp::GAP, :zo_gevurah_gap, :grouped => true
    phase lambda { PokeAccess::Puzzles.assist? && sp.burst? && !sp.past_gap? }, :quiet => true,
          :hidden => right_way(*sp::GAP)
    phase lambda { PokeAccess::Puzzles.assist? && !sp.past_gap? }, :quiet => true, :hint => :zo_gevurah_hint,
          :hidden => right_way(sp::ENERGY_STONE)
    solved(nil, :quiet => true) { sp.past_gap? }
  end
end
