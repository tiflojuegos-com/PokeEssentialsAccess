# The push plans of Sakyu Temple (map 143; sakyu_valley.rb asks for them), a corner's boulder each. Its twin world starts at
# column 40. Out of the middle the player has twelve seconds: time then sends them back and takes the twin world's boulders
# from the normal one, but for the north-east one, which stays where the twin world left it. Leaving by the ladder puts
# every boulder back, not the count nor the timestamp of the blue gems.
module PokeAccess
  module KeishouTemplePlans
    def self.within?(box); PokeAccess::KeishouRuins.player_within?(box); end

    def self.twin?; PokeAccess::KeishouRuins.twin?(40); end

    # True while the timestamp of the blue gems is by the one of 30, 19.
    def self.saved?; PokeAccess::KeishouRuins.saved_within?([29, 31, 18, 20]); end

    # What leads to the normal world's west part from where the player is in it, or nil there: the temporal tile of 15, 12
    # from the room in the middle, the ledge into that room from the east, and time from the north-east rooms.
    # param open whether the boulder of 21, 30 lets the west part into the east
    def self.to_west(open = false)
      return :ks_o_temple_west if within?([16, 21, 9, 20])
      return open ? nil : :ks_o_temple_ledge if within?([22, 33, 17, 32])
      within?([22, 33, 4, 15]) ? :ks_o_temple_wait : nil
    end

    # What leads to the twin world's north-east, past a boulder left in the way there.
    def self.to_north_east
      rock = $game_map.events[9]
      way = if [rock.x, rock.y] == [20, 12] then KeishouPushPlan.leg(20, 11, 2, 1)
            elsif rock.y == 12 && [21, 22].include?(rock.x) then KeishouPushPlan.leg(rock.x - 1, 12, 6, 23 - rock.x)
            end
      PokeAccess.sentences([way, PokeAccess::I18n.t(:ks_o_temple_ne_in)].compact)
    end

    # The parts of the twin world no way joins: north-east, north-west, the corner of 44, 22, and south-west.
    def self.twin_part
      return nil unless twin?
      return :north_east if within?([56, 79, 4, 20])
      return :south_west if within?([43, 61, 26, 32])
      within?([43, 48, 19, 24]) ? :corner : :north_west
    end

    # What takes the player into parts of the twin world: out of the part they are in, then key's way.
    def self.into(key, *parts)
      [[:say, :ks_o_temple_back, lambda { twin? && !parts.include?(twin_part) }, :now], [:say, key, lambda { !parts.include?(twin_part) }]]
    end

    back = [:say, :ks_o_temple_back, lambda { twin? }, :now]
    west = [:say, lambda { to_west }, lambda { !twin? && !to_west.nil? }, :now]
    door = lambda { !PokeAccess::KeishouRuins.within?(34, [21, 21, 30, 30]) }
    west_open = [:say, lambda { to_west(door.call) }, lambda { !twin? && !to_west(door.call).nil? }, :now]
    carry = [:say, :ks_o_temple_carry, lambda { twin_part == :north_west }]
    away = [:say, :ks_o_temple_back, lambda { twin? && twin_part != :north_west }, :now]

    NORTH_EAST = KeishouPushPlan.new(
      :ks_o_temple_ne_hint, [[[9, 13], 20, 16]],
      [back, [:push, 20, 17, 8, 3]].concat(into(lambda { to_north_east }, :north_east)).concat(
        [[:push, 60, 14, 8, 1], [:push, 59, 12, 6, 12], [:push, 72, 13, 8, 5], back,
         [:say, :ks_o_temple_ne_out, lambda { !within?([29, 33, 4, 9]) }], [:push, 33, 7, 4, 2]]
      ), :ks_o_temple_off, :split => 40
    )

    NORTH_WEST = KeishouPushPlan.new(
      :ks_o_temple_nw_hint, [[[17, 18], 5, 14]],
      into(:ks_o_temple_nw_in, :north_west).concat(
        [[:push, 44, 14, 6, 6], [:push, 51, 15, 8, 2], carry, away, west, [:push, 11, 13, 8, 3],
         [:warp, [11, 9], [11, 7], :ks_o_temple_nw_jump]]
      ).concat(into(:ks_o_temple_nw_in, :north_west)).concat([[:push, 52, 7, 4, 5]]), :ks_o_temple_off, :split => 40
    )

    SOUTH_WEST = KeishouPushPlan.new(
      :ks_o_temple_sw_hint, [[[24, 25], 8, 21]],
      into(:ks_o_temple_sw_in, :corner, :south_west).concat(
        [[:say, :ks_o_temple_sw_corner, lambda { twin_part == :south_west }, :now], [:push, 48, 22, 8, 1], carry, away, west,
         [:push, 7, 20, 6, 5]]
      ).concat(into(:ks_o_temple_sw_in2, :south_west)).concat(
        [[:warp, [13, 20], [8, 29], :ks_o_temple_sw_plate], [:push, 49, 29, 4, 2]]
      ), :ks_o_temple_off, :split => 40
    )

    # The south-east one in two halves: the boulder of 21, 30 opens the way to the gem of 30, 19, whose timestamp then leads
    # there with every boulder back on its tile.
    SOUTH_EAST_DOOR = KeishouPushPlan.new(
      :ks_o_temple_se_hint, [[[34, 1], 21, 30], [[33, 2], 26, 22]],
      [back, west_open, [:push, 20, 30, 6, 2], [:push, 23, 31, 8, 8], [:push, 22, 22, 6, 2], back, west_open,
       [:say, :ks_o_temple_se_save], [:say, :ks_o_temple_se_leave], [:say, :ks_o_temple_se_revert]],
      :ks_o_temple_off, :split => 40
    )
    SOUTH_EAST = KeishouPushPlan.new(
      :ks_o_temple_se_hint, [[[33, 2], 26, 22]],
      [back, [:say, :ks_o_temple_se_revert, lambda { !twin? && !within?([22, 33, 17, 32]) }, :now], [:push, 25, 22, 6, 4],
       [:warp, [30, 22], [30, 31], :ks_o_temple_se_pad], [:push, 30, 32, 8, 2]],
      :ks_o_temple_se_leave, :split => 40,
      :clear => lambda { $game_map.events[33].x == 30 || PokeAccess::KeishouRuins.within?(34, [21, 21, 30, 30]) }
    )

    # Each corner's sensor, whose self switch A marks it done, its socket and its plans.
    CORNERS = [[:ne, 35, [30, 7], [NORTH_EAST]], [:nw, 14, [6, 7], [NORTH_WEST]], [:sw, 30, [6, 29], [SOUTH_WEST]],
               [:se, 10, [30, 29], [SOUTH_EAST_DOOR, SOUTH_EAST]]]

    # The corner the assist speaks of: of those not done, the nearest to the player among the ones under way, else the
    # nearest of all, measured on normal world tiles; nil once all four are done. Worked out once a map frame.
    def self.corner
      frame = PokeAccess::Frame
      return corner_now unless frame.running?
      key = [frame.serial, frame.pulses]
      @corner = [key, corner_now] unless @corner && @corner[0] == key
      @corner[1]
    end

    def self.corner_now
      left = CORNERS.reject { |c| $game_self_switches[[143, c[1], "A"]] }
      return nil if left.empty?
      busy = left.reject { |c| c[3].all? { |plan| plan.home? } && !(c[0] == :se && saved?) }
      x = $game_player.x % 40
      y = $game_player.y
      (busy.empty? ? left : busy).min_by { |c| (c[2][0] - x).abs + (c[2][1] - y).abs }[0]
    end

    # The plan of that corner.
    def self.plan
      found = CORNERS.find { |c| c[0] == corner }
      return nil unless found
      found[0] == :se && saved? ? SOUTH_EAST : found[3][0]
    end

    # The boulder each leg of a corner's plan moves and where to, as [pushing steps, in the twin world, event, tile, its label].
    LEGS = [
      [:ne, NORTH_EAST, [[(1..3), true, 13, [72, 7], :ks_o_boulder_goal], [(4..4), false, 9, [30, 7], :ks_ruin_socket]]],
      [:nw, NORTH_WEST, [[(0..1), true, 18, [51, 12], :ks_o_boulder_goal], [(2..2), false, 17, [11, 9], :ks_o_brown_pad],
                         [(3..3), true, 18, [46, 7], :ks_ruin_socket]]],
      [:sw, SOUTH_WEST, [[(0..0), true, 25, [48, 20], :ks_o_boulder_goal], [(1..1), false, 24, [13, 20], :ks_o_dark_pad],
                         [(2..2), true, 25, [46, 29], :ks_ruin_socket]]],
      [:se, SOUTH_EAST_DOOR, [[(0..2), false, 34, [25, 22], :ks_o_boulder_goal]]],
      [:se, SOUTH_EAST, [[(0..0), false, 33, [30, 22], :ks_o_dark_pad], [(1..1), false, 33, [30, 29], :ks_ruin_socket]]]
    ]
  end
end
