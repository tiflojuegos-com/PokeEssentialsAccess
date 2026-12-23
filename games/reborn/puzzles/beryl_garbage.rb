# Beryl's Water Grid once Titania is shut in its control room (maps 476 low and 496 high, variable 276 at 22): the only
# door to the south of Opal is the one at the end of the west corridor, and four piles of garbage are the stepping stones
# to it with the water high. Pushed low, two go to the south channel and two to the north one; searched over the game's
# own passability, from every state a wrong push can leave.
module PokeAccess
  module RebornBeryl
    LOW = 476
    HIGH = 496

    # The piles' events of each channel: which of the two is which goes by where they stand, as the two rooms number the
    # south ones the other way round.
    SOUTH = [18, 19]
    NORTH = [16, 17]

    # The foot of the south channel's only ramp: a pile there shuts the player in.
    RAMP = [12, 21]

    # The four piles' tiles by what each is for: the south channel's lower and upper one, the north one's east and west
    # one; nil where one is missing.
    def self.piles
      raised = $game_map.map_id == HIGH
      south = PokeAccess::RebornGarbage.tiles(SOUTH, raised)
      north = PokeAccess::RebornGarbage.tiles(NORTH, raised)
      return nil unless south && north
      low, high = south.sort_by { |_x, y| -y }
      west, east = north.sort_by { |x, _y| x }
      { :low => low, :high => high, :east => east, :west => west }
    end

    # True while the player walks a channel's floor, the low room's lower one.
    def self.down?
      $game_map.map_id == LOW && $game_switches[410]
    end

    # True while the player walks the east side of the south channel, which its two piles in place shut off.
    def self.east?(low, high)
      x = $game_player.x
      y = $game_player.y
      return false unless down? && y.between?(19, 24) && x <= 18
      return x > high[0] if y == 20 && high[1] == 20
      return x >= 16 unless y == 24
      low[1] == 24 ? x > low[0] : x >= (low[0] == 14 ? 14 : 16)
    end

    # The south channel's next push as [x, y, way, times]; nil once both piles are in place, :lost when one is off its way
    # or the two of them keep the player from the side to push. The upper pile is pushed two tiles past its place, for the
    # player to walk round it, and back.
    def self.south_push(low, high)
      return [RAMP[0], RAMP[1], :down, 1] if down? && [low, high].include?(RAMP)
      x, y = high
      east = east?(low, high)
      row = y == 20 && x.between?(13, 17)
      step = low_push(low)
      return [x, y, :left, x - 13] if east && row && x > 13 && (step.nil? || (step == :lost && low[1] >= 22))
      return :lost if step == :lost || !(row || high == [17, 21])
      shut = low[1] == 24 && y == 20 && x >= 14 && !east
      return shut ? :lost : step if step
      return [x, y, :up, 1] if y == 21
      return shut ? :lost : [x, y, :left, x - 13] if x > 15
      x == 15 ? nil : [x, y, :right, 15 - x]
    end

    # The lower south pile's own next push.
    def self.low_push(low)
      x, y = low
      return [x, y, :down, 1] if low == [17, 23]
      return :lost unless y == 24 && x.between?(15, 17)
      x == 15 ? nil : [x, y, :left, x - 15]
    end

    # The north channel's next push, its east pile up three tiles and its west one down four.
    def self.north_push(east, west)
      return :lost unless east[0] == 13 && east[1].between?(12, 15) && west[0] == 8 && west[1].between?(11, 15)
      return [east[0], east[1], :up, east[1] - 12] unless east[1] == 12
      west[1] == 15 ? nil : [west[0], west[1], :down, 15 - west[1]]
    end

    # The push that opens the west of the north channel again when piles off their way shut the player in it, or nil.
    def self.north_escape(east, west)
      return nil unless down? && $game_player.y.between?(10, 16)
      x = $game_player.x
      top, bottom = [east, west].sort_by { |_x, y| y }
      if top[1] == 10 && bottom[1] == 16 && top[0].between?(9, 12) && bottom[0].between?(9, 12)
        limit = { 10 => top[0], 16 => bottom[0] }[$game_player.y] || 10
        return [bottom[0], 16, :right, 13 - bottom[0]] if x < limit
      end
      pile = [east, west].find { |px, py| py == 10 && px.between?(14, 19) && x < px }
      pile && [pile[0], 10, :right, 20 - pile[0]]
    end

    # True on the west corridor, which only leads to the door out.
    def self.corridor?
      !$game_switches[410] && $game_player.x <= 6 && $game_player.y >= 11
    end

    # The next thing to do in the room, or nil in another one.
    def self.hint
      map = $game_map.map_id
      return nil unless [LOW, HIGH].include?(map)
      return :rbn_be_out if corridor?
      at = piles
      return nil unless at
      south = south_push(at[:low], at[:high])
      north = north_push(at[:east], at[:west])
      ramp = south.is_a?(Array) && south[0, 2] == RAMP
      free = ramp ? south : north_escape(at[:east], at[:west])
      return PokeAccess::RebornGarbage.told(free, :rbn_wg_free) if free
      return north? ? :rbn_be_lost_north : :rbn_be_lost if south == :lost || north == :lost
      return map == LOW ? PokeAccess::RebornGarbage.told(south, :rbn_be_south) : :rbn_be_lower if south
      return north_told(north) if north
      map == LOW ? :rbn_be_raise : :rbn_be_west
    end

    # True on the north channel's side, which is come to by the south piles with the water high.
    def self.north?
      $game_player.y < 19 && (down? || $game_player.x < 19)
    end

    # The north channel's push from its own side; from anywhere else, the way over to it.
    def self.north_told(push)
      return :rbn_be_cross unless $game_map.map_id == LOW && north?
      PokeAccess::RebornGarbage.told(push, :rbn_be_north)
    end
  end
end
