# The Water Grid's garbage where the story needs it as stepping stones: pushed with the water low and hopped across with
# it high, where a pile lies a tile higher than in the low room. Shared by North Obsidia, Lapis and Beryl.
module PokeAccess
  module RebornGarbage
    DIRS = { :down => 2, :left => 4, :right => 6, :up => 8 }
    STEPS = { :down => [0, 1], :left => [-1, 0], :right => [1, 0], :up => [0, -1] }

    # A pile's way from where it starts: { tile => [direction, times left that way, pushes left in all] }.
    def self.way(tile, legs)
      left = legs.inject(0) { |sum, leg| sum + leg[1] }
      table = {}
      legs.each do |dir, times|
        times.downto(1) do |n|
          table[tile] = [dir, n, left]
          tile = [tile[0] + STEPS[dir][0], tile[1] + STEPS[dir][1]]
          left -= 1
        end
      end
      table[tile] = [nil, 0, 0]
      table
    end

    # The piles' tiles as the low room counts them; nil when one is missing.
    def self.tiles(ids, raised)
      at = ids.map { |id| $game_map.events[id] }
      return nil if at.include?(nil)
      at.map { |ev| [ev.x, ev.y + (raised ? 1 : 0)] }
    end

    # Two piles as [the first way's, the second's], whichever event is which; nil when one is off its way.
    def self.pair(two, ways)
      fits = [two, two.reverse].select { |a, b| ways[0].key?(a) && ways[1].key?(b) }
      fits.min_by { |a| ways[0][a[0]][2] }
    end

    # The next push of [two tiles, two ways] pairs taken in order, as [x, y, direction, times]; a pile that another one
    # keeps the player from pushing waits. Nil once all are in place, :lost when one is off its way.
    def self.next_push(pairs)
      left = []
      taken = []
      pairs.each do |two, ways|
        at = pair(two, ways)
        return :lost unless at
        taken.concat(at)
        at.each_with_index do |tile, i|
          dir, times = ways[i][tile]
          left << [tile[0], tile[1], dir, times] if dir
        end
      end
      left.find { |x, y, dir, _n| !taken.include?([x - STEPS[dir][0], y - STEPS[dir][1]]) } || left.first
    end

    # A push told by where its pile stands, with the way to its channel.
    def self.told(push, way)
      x, y, dir, n = push
      line = PokeAccess::I18n.t(:rbn_be_push, :x => x, :y => y, :dir => PokeAccess::Routes::Text.toward(DIRS[dir]), :n => n)
      PokeAccess.sentences([line, PokeAccess::I18n.t(way)])
    end
  end

  # From Opal to Jasper at variable 276's stages 19 and 21: Peridot's side towards Jasper is entered from North Obsidia's
  # west door, over two piles of garbage, and crossed with Peridot's water low, which its computer changes from the side
  # towards Opal.
  module RebornJasperWay
    PILES = [16, 17]
    WAYS = [PokeAccess::RebornGarbage.way([19, 11], [[:down, 3], [:left, 7], [:up, 3]]),
            PokeAccess::RebornGarbage.way([20, 11], [[:down, 4], [:left, 9], [:up, 4]])]
    STAIR = [20, 12]

    # The next step from the room at hand, or nil in a room with nothing of this way; to_jasper false for the way to
    # Lapis, which does not mind Peridot's water.
    def self.hint(to_jasper)
      low = !to_jasper || PokeAccess::RebornWTC.level(:peridot) < 2
      case PokeAccess::RebornWTC.district
      when :peridot then peridot(low, to_jasper)
      when :nobs then north_obsidia(low)
      when :lapis then :rbn_jw_lapis
      when :jasper, :beryl, nil then nil
      else low ? :rbn_jw_north : :rbn_jw_peridot
      end
    end

    # True on Peridot's middle platform, the one Opal's west door leads to.
    def self.middle?
      return false if $game_switches[410]
      x = $game_player.x
      y = $game_player.y
      x >= 17 && (y >= 22 || (x <= 26 && y >= 18) || (x.between?(35, 37) && y >= 16))
    end

    def self.peridot(low, to_jasper)
      return low ? :rbn_jw_opal : :rbn_jw_lower if middle?
      return nil unless to_jasper
      return :rbn_jw_door if $game_player.x <= 12 && !$game_switches[410]
      low ? :rbn_jw_west : :rbn_jw_around
    end

    # The two piles to the west side with the water low, then the computer and the hops to the west door.
    def self.north_obsidia(low)
      x = $game_player.x
      y = $game_player.y
      return :rbn_jw_ledge if x <= 9 && y >= 10 && !$game_switches[410]
      return :rbn_jw_back unless low
      raised = PokeAccess::RebornWTC.level(:nobs) >= 2
      two = PokeAccess::RebornGarbage.tiles(PILES, raised)
      return nil unless two
      push = PokeAccess::RebornGarbage.next_push([[two, WAYS]])
      return push ? :rbn_jw_high : :rbn_jw_cross if raised
      return :rbn_jw_raise unless push
      return PokeAccess::RebornGarbage.told(push, :rbn_jw_channel) unless push == :lost
      return :rbn_jw_lost unless x <= 20 && y < 18 && two.include?(STAIR)
      return :rbn_jw_shut if two.include?([STAIR[0], STAIR[1] - 1])
      PokeAccess::RebornGarbage.told([STAIR[0], STAIR[1], :down, 1], :rbn_wg_free)
    end
  end

  # Beryl's key at stage 21, in Lapis behind a shutter whose switch is only reached with the water high: four piles pushed
  # low make the hops to it, and the key is walked to with the water low again.
  module RebornLapisKey
    UPPER = [16, 17]
    LOWER = [18, 19]
    UPPER_WAYS = [PokeAccess::RebornGarbage.way([18, 11], [[:left, 2], [:down, 3]]),
                  PokeAccess::RebornGarbage.way([20, 11], [[:down, 1], [:left, 4], [:down, 1]])]
    LOWER_WAYS = [PokeAccess::RebornGarbage.way([17, 17], [[:up, 1], [:left, 1]]),
                  PokeAccess::RebornGarbage.way([20, 19], [[:up, 1], [:left, 4]])]
    OPEN = 556
    KEY = 565
    AFTER = { :lapis => :rbn_la_back, :jasper => :rbn_la_beryl, :beryl => :rbn_la_control }

    # The next step of the stage from the room at hand, or nil where the stage's own line says it.
    def self.hint
      d = PokeAccess::RebornWTC.district
      return AFTER[d] || PokeAccess::RebornJasperWay.hint(true) if $game_switches[KEY]
      return room if d == :lapis
      PokeAccess::RebornJasperWay.hint(false)
    end

    # True on the west and south walkway, where Peridot's door leads.
    def self.walkway?
      x = $game_player.x
      y = $game_player.y
      y >= 22 || x <= 6 || (x == 7 && y <= 7)
    end

    def self.room
      raised = PokeAccess::RebornWTC.level(:lapis) >= 2
      if $game_switches[OPEN]
        return :rbn_la_key unless raised
        return walkway? ? :rbn_la_high : :rbn_la_lower
      end
      upper = PokeAccess::RebornGarbage.tiles(UPPER, raised)
      lower = PokeAccess::RebornGarbage.tiles(LOWER, raised)
      return nil unless upper && lower
      push = PokeAccess::RebornGarbage.next_push([[upper, UPPER_WAYS], [lower, LOWER_WAYS]])
      return push ? :rbn_la_high : crossing if raised
      return :rbn_la_raise unless push
      push == :lost ? :rbn_la_lost : PokeAccess::RebornGarbage.told(push, :rbn_la_channel)
    end

    # The hops to the switch, told a platform at a time.
    def self.crossing
      x = $game_player.x
      y = $game_player.y
      return :rbn_la_switch if x >= 17 && y >= 13
      x >= 14 && y <= 13 ? :rbn_la_cross : :rbn_la_cross_west
    end
  end
end
