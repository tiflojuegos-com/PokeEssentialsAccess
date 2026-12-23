# Route 1 (maps 290, 286, 285, 287 and 291, joined west to east): Tauros and Bouffalant stand in pairs, and a pair goes
# once it has served. Beating the Tauros sends the Bouffalant ramming the pair's log aside for good; beating the
# Bouffalant lets the player ride the Tauros. LOGS gives each Tauros its log's switch and map, FREE_PAIRS have no log,
# SPARES open nothing the woods ask for. The flowers of the woods put the player to sleep and bring every pair back
# (FLOWERS).
# A rider gets out to the woods from every pair but those of 290, shut in until the log of 286's EV55 (WEST) is aside.
module PokeAccess
  module RebornRouteBulls
    LOG_PAIRS = { 285 => [[12, 11], [62, 61], [63, 60]], 286 => [[49, 48], [52, 50], [53, 51], [55, 54]],
                  287 => [[26, 25], [28, 27]], 290 => [[82, 83]] }
    LOGS = { [285, 12] => [294, 285], [285, 62] => [300, 282], [285, 63] => [302, 289], [286, 49] => [309, 288],
             [286, 52] => [310, 283], [286, 53] => [312, 283], [286, 55] => [314, 286], [287, 26] => [305, 284],
             [287, 28] => [307, 289], [290, 82] => [316, 290] }
    FREE_PAIRS = { 285 => [[65, 66, 322]], 286 => [[65, 64, 321]], 287 => [[24, 23, 303]],
                   290 => [[93, 92, 318], [95, 94, 319], [97, 96, 320]], 291 => [[23, 24, 323]] }
    # The flowers a single log keeps from the player on foot: [wood, x, y, the log's switch, stretch counted from the
    # west, that wood's exit on it].
    FLOWERS = [[288, 33, 41, 309, 2, [76, 10]], [283, 15, 25, 312, 2, [12, 39]], [282, 58, 23, 300, 3, [59, 41]],
               [284, 26, 31, 305, 4, [59, 43]]]
    WEST = [314, 315, 2, 15]
    # The free pairs by which half of 286 their rider gets to, as [stretch counted from the west, x, y, its switch]: the
    # half with the exits up to WEST_EDGE, or the one that runs on through the stretches to the east.
    WEST_EDGE = 40
    WEST_RIDERS = [[2, 21, 26, 321], [1, 16, 84, 318], [1, 30, 78, 319], [1, 32, 31, 320]]
    EAST_RIDERS = [[3, 32, 26, 322], [4, 9, 27, 303], [5, 15, 24, 323]]
    # The pairs whose log opens nothing the woods ask for, by the same halves: a rider of theirs loses nothing either.
    SPARES = { true => [[1, 36, 52, 317], [2, 12, 26, 313]], false => [[3, 10, 17, 295], [2, 76, 26, 308]] }

    # A pair's Tauros with what beating it moves: a log here or in the wood it names; nil once that log is aside.
    def self.tauros_label(ev)
      sw, map = LOGS[[$game_map.map_id, ev.id]]
      return nil if sw.nil? || $game_switches[sw]
      return :rba_r1_log_tauros if map == $game_map.map_id
      [:rbre_r1_log_tauros_far, { :place => PokeAccess::Locator.map_name(map) }]
    end

    # True while a rider from map's pairs gets out to the woods: 290's only once WEST's log is aside.
    def self.out?(map)
      map != 290 || $game_switches[WEST[0]] ? true : false
    end

    # The pairs without a log still standing whose rider gets out to the woods.
    def self.free_left
      FREE_PAIRS.inject(0) do |sum, (map, pairs)|
        next sum unless out?(map)
        sum + pairs.count { |_t, _b, sw| !$game_switches[sw] }
      end
    end

    # The free pairs of 290 that ramming WEST's log lets out; none once it is aside or its pair was ridden.
    def self.free_behind_west
      return 0 if $game_switches[WEST[0]] || $game_switches[WEST[1]]
      FREE_PAIRS[290].count { |_t, _b, sw| !$game_switches[sw] }
    end

    # The free pairs still standing whose rider reaches a half of 286: the west one, or the east one.
    def self.riders(west)
      standing(west ? WEST_RIDERS : EAST_RIDERS)
    end

    # Those of a list of riders whose pair stands and, from 290, gets out.
    def self.standing(list)
      list.reject { |n, _x, _y, sw| $game_switches[sw] || (n == 1 && !out?(290)) }
    end

    # Riders told by their Tauros and stretch.
    def self.told(list)
      list.map { |n, x, y, _sw| PokeAccess::I18n.t(:rbn_r1_rider, :n => n, :x => x, :y => y) }.join("; ")
    end

    # The pairs with a log to ride for a half once its free ones are spent, or nil.
    def self.spare_line(west)
      list = standing(SPARES[west])
      return nil if list.empty?
      PokeAccess::I18n.t(west ? :rbn_r1_spare_west : :rbn_r1_spare_east, :list => told(list))
    end

    # The ram that lets 290's pairs out, or nil with none behind it.
    def self.west_log_line
      more = free_behind_west
      more > 0 ? PokeAccess::I18n.t(:rbrj4_r1_west_log, :x => WEST[2], :y => WEST[3], :more => more) : nil
    end

    # With the assist, which pairs have a rider for 286's exit at column x: the free ones, past them the ram that lets
    # 290's out, then the spare ones, then the flower that brings all back. Nil with Blindstep, which opens the tall
    # grass between the halves.
    def self.riders_line(x)
      return nil if PokeAccess::RebornAventurineBugs.blindstep?
      west = x <= WEST_EDGE
      left = riders(west)
      return PokeAccess::I18n.t(:rbn_r1_riders, :list => told(left)) unless left.empty?
      (west && west_log_line) || spare_line(west) || flower_line
    end

    # Whether a stretch asks for nothing more: no ride left to give, and its own logs aside.
    def self.over?(map)
      PokeAccess::RebornAventurineBugs.rides_left == 0 && LOGS.all? { |(at, _ev), (sw, _to)| at != map || $game_switches[sw] }
    end

    # How to bring the pairs back: the flower already in reach, or the Tauros to beat for its log to go; nil with the
    # pairs of all four ridden.
    def self.flower_line
      hit = FLOWERS.find { |f| $game_switches[f[3]] }
      if hit
        return PokeAccess::I18n.t(:rbn_r1_flower, :x => hit[1], :y => hit[2], :n => hit[4], :rx => hit[5][0], :ry => hit[5][1])
      end
      bugs = PokeAccess::RebornAventurineBugs
      hit = FLOWERS.find { |f| !bugs.lost?(f[3]) }
      hit && PokeAccess::I18n.t(:rbn_r1_flower_ram, :x => bugs::BULLS[hit[3]][0], :y => bugs::BULLS[hit[3]][1], :n => hit[4])
    end

    # The rides the woods still ask for against the free pairs left, and whether not even the spare ones are enough.
    def self.rides_lines
      need = PokeAccess::RebornAventurineBugs.rides_left
      left = free_left
      more = free_behind_west
      lines = [PokeAccess::I18n.t(:rbrj4_r1_rides, :need => need, :left => left)]
      lines << west_log_line if need > left
      [lines, need > left + more]
    end

    # As rides_lines, for each half of 286 apart: a rider does not cross from one to the other.
    def self.half_lines
      exits = PokeAccess::RebornAventurineBugs.ride_exits
      west = exits.count { |x| x <= WEST_EDGE }
      east = exits.length - west
      left = [riders(true).length, riders(false).length]
      more = free_behind_west
      lines = [PokeAccess::I18n.t(:rbn_r1_rides, :west => west, :lw => left[0], :east => east, :le => left[1])]
      lines << west_log_line if west > left[0]
      lines << spare_line(true) if west > left[0] + more
      lines << spare_line(false) if east > left[1]
      short = west > left[0] + more + standing(SPARES[true]).length || east > left[1] + standing(SPARES[false]).length
      [lines, short]
    end

    # With the assist, the rides against the pairs left, the flower that brings them all back when those are not enough
    # or a log waits for its pair, and the rule.
    def self.hint
      bugs = PokeAccess::RebornAventurineBugs
      lines, short = bugs.blindstep? ? rides_lines : half_lines
      lines << flower_line if short || bugs::BULLS.keys.any? { |sw| bugs.lost?(sw) }
      lines << PokeAccess::I18n.t(:rba_r1_hint)
      PokeAccess.sentences(lines.compact)
    end
  end
end

PokeAccess::Game.define("reborn") do
  bulls = PokeAccess::RebornRouteBulls
  (bulls::LOG_PAIRS.keys | bulls::FREE_PAIRS.keys).each do |map|
    pairs = bulls::LOG_PAIRS[map] || []
    free = bulls::FREE_PAIRS[map] || []
    mechanic(:state, map) do
      auto
      unless pairs.empty?
        name pairs.map { |tauros, _b| tauros }, lambda { |ev| bulls.tauros_label(ev) }, :assist => true
        name pairs.map { |_t, bouffalant| bouffalant }, :rba_r1_log_bouffalant, :assist => true
      end
      unless free.empty?
        name free.map { |tauros, _b, _sw| tauros }, :rbrj4_r1_free_tauros, :assist => true
        name free.map { |_t, bouffalant, _sw| bouffalant }, :rbrj4_r1_free_bouffalant, :assist => true
      end
      hint lambda { bulls.hint }
      solved(nil, :quiet => true) { bulls.over?(map) }
    end
  end
end
