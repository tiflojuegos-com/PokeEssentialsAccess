# The push plans of the first three of Sakyu Valley's ruins (KeishouPushPlan; sakyu_valley.rb asks for them): Kuukan (map 136), Jikan
# (139) and Hankoshi (140), whose twin world starts at column 30.
module PokeAccess
  module KeishouRuinPlans
    # True while the player stands within the box [x0, x1, y0, y1].
    def self.within?(box); PokeAccess::KeishouRuins.player_within?(box); end

    def self.home?(map, sensor); $game_self_switches[[map, sensor, "A"]] ? true : false; end

    # Kuukan's first two boulders each go over a pad the game carries them off from.
    KUUKAN_FIRST = KeishouPushPlan.new(
      :ks_o_kuukan_first_hint, [[1, 23, 6]],
      [[:push, 23, 5, 2, 1], [:push, 24, 7, 4, 4], [:warp, [19, 7], [9, 13], :ks_o_kuukan_plate], [:push, 8, 13, 6, 2]],
      :ks_o_kuukan_off
    )
    KUUKAN_SECOND = KeishouPushPlan.new(
      :ks_o_kuukan_second_hint, [[2, 9, 19]],
      [[:push, 9, 18, 2, 2], [:push, 10, 21, 4, 4], [:warp, [5, 21], [14, 20], :ks_o_kuukan_pad], [:push, 14, 21, 8, 4]],
      :ks_o_kuukan_off
    )

    # True while the way to the tile of 23, 21 has to be taken: Kuukan's third boulder is pushed from the south, a room
    # only that tile leads into.
    def self.kuukan_north?
      rock = $game_map.events[3]
      rock && rock.x == 18 && rock.y >= 16 && !within?([17, 19, 17, 22]) ? true : false
    end

    KUUKAN_THIRD = KeishouPushPlan.new(
      :ks_o_kuukan_third_hint,
      [[3, 18, 17], [5, 21, 12], [6, 21, 14], [7, 23, 15], [9, 22, 11], [10, 22, 12], [13, 23, 16]],
      [[:break, 8, 21, 11], [:push, 20, 14, 6, 1], [:break, 4, 21, 13], [:push, 21, 11, 2, 1], [:push, 21, 12, 6, 2],
       [:break, 12, 23, 14], [:push, 23, 14, 4, 1], [:push, 22, 15, 6, 1], [:push, 23, 15, 2, 1],
       [:say, :ks_o_kuukan_tile, lambda { kuukan_north? }], [:push, 18, 18, 8, 2], [:push, 19, 15, 4, 1], [:push, 17, 16, 8, 2]],
      :ks_o_kuukan_off
    )

    # True while Kuukan's second boulder shuts the player in the room of its socket, on its only way out.
    def self.kuukan_shut?
      rock = $game_map.events[2]
      rock && rock.y == 16 && [12, 13].include?(rock.x) && within?([rock.x + 1, 16, 14, 22]) ? true : false
    end

    # The pushes that open that way again.
    def self.kuukan_shut
      x = $game_map.events[2].x
      PokeAccess.sentences([PokeAccess::I18n.t(:ks_o_kuukan_shut), KeishouPushPlan.leg(x + 1, 16, 4, x - 11)])
    end

    # Jikan's first boulder, in the corner the temporal tile leads to, crosses (6, 21) twice: going back right only once
    # the player is past it.
    JIKAN_POCKET = KeishouPushPlan.new(
      :ks_o_jikan_first_hint, [[1, 7, 21], [3, 8, 21]],
      [[:say, :ks_o_jikan_pocket, lambda { PokeAccess::KeishouRuins.within?(1, [4, 8, 14, 22]) && !within?([4, 9, 17, 22]) }],
       [:push, 8, 20, 2, 1], [:push, 8, 21, 4, 2], [:push, 4, 21, 6, 1],
       [:push, 6, 22, 8, 4, lambda { |k| k > 0 || within?([4, 6, 20, 22]) }], [:push, 7, 17, 4, 1], [:push, 5, 18, 8, 3],
       [:warp, [5, 14], [7, 14], :ks_o_jikan_jump], [:push, 7, 15, 8, 4], [:push, 6, 10, 6, 7]],
      :ks_o_jikan_off
    )

    # Its second one first goes up, for the player to leave a timestamp in the chamber it shuts, and back on its tile comes
    # down from inside.
    JIKAN_IN = KeishouPushPlan.new(
      :ks_o_jikan_second_hint, [[7, 21, 19]],
      [[:push, 21, 20, 8, 3, lambda { |k| k != 2 || !within?([18, 24, 13, 17]) }], [:say, :ks_o_jikan_save],
       [:say, :ks_o_jikan_saved_hint], [:say, :ks_o_jikan_revert_hint]],
      :ks_o_jikan_off
    )
    JIKAN_OUT = KeishouPushPlan.new(
      :ks_o_jikan_out_hint, [[7, 21, 18]],
      [[:push, 21, 17, 2, 3, lambda { |k| within?([18, 24, 13, 17 + k]) }], [:push, 22, 21, 4, 7], [:push, 14, 22, 8, 5]],
      :ks_o_jikan_off
    )

    # Whether the player is shut in the room of Jikan's cyan gem, north-east of the hall, by its three boulders.
    def self.jikan_gem_room?
      (within?([18, 24, 5, 12]) || within?([15, 17, 5, 7])) && !walks_to?(14, 6)
    end

    # Whether the player can walk to a tile as the boulders lie, asked again only once they or the player have moved.
    def self.walks_to?(x, y)
      rocks = $game_map.events.values.map { |ev| ev.name =~ /oulder/ ? [ev.x, ev.y] : nil }.compact
      key = [$game_map.map_id, $game_player.x, $game_player.y, rocks]
      @walked = [key, walk] unless @walked && @walked[0] == key
      @walked[1][[x, y]] ? true : false
    end

    # Every tile the player can walk to, as {[x, y] => true}, a ledge hopped.
    def self.walk
      seen = { [$game_player.x, $game_player.y] => true }
      todo = seen.keys
      until todo.empty?
        x, y = todo.pop
        PokeAccess::DIR_DELTA.each do |d, (dx, dy)|
          next unless PokeAccess::World::Probe.step?(x, y, d)
          far = PokeAccess::World::Terrain.ledge?(x + dx, y + dy) ? 2 : 1
          to = [x + dx * far, y + dy * far]
          next if seen[to]
          seen[to] = true
          todo.push(to)
        end
      end
      seen
    end

    # The way out of that room: past its boulders from their tiles, else by the gem, which puts them back on them.
    def self.jikan_gem_out
      x6, y6, x10, y10, x11, y11 = [6, 10, 11].map { |id| ev = $game_map.events[id]; [ev.x, ev.y] }.flatten
      below = $game_player.y >= 9 || ($game_player.x == 21 && $game_player.y > y6)
      top = [x10, y10, x11, y11] == [15, 5, 20, 6] && x6 == 21
      steps = if top && y6 == 9 && !below then []
              elsif top && y6.between?(7, 9) && below then y6 > 7 ? [KeishouPushPlan.leg(21, y6 + 1, 8, y6 - 7)] : []
              end
      first = KeishouPushPlan.item_first([$game_map.events[6]])
      if steps
        steps.unshift(first)
        steps.push(KeishouPushPlan.leg(21, 6, 4, 1), PokeAccess::I18n.t(:ks_o_jikan_gem_ledge))
      else
        shut = x6 == 21 && y6.between?(7, 10) && !below && !walks_to?(24, 9)
        steps = shut ? [first, KeishouPushPlan.leg(21, y6 - 1, 2, 11 - y6)] : []
        steps.push(PokeAccess::I18n.t(:ks_o_jikan_gem_touch))
      end
      PokeAccess.sentences([PokeAccess::I18n.t(:ks_o_jikan_gem_room)].concat(steps))
    end

    twin = lambda { PokeAccess::KeishouRuins.twin?(30) }
    normal = lambda { !twin.call }
    back = [:say, :ks_o_hankoshi_back, twin]

    # Hankoshi's two boulders, each pushed in both worlds: the first shuts the corridor of column 23 to who stands below
    # it, the second a corner to who stands in it.
    HANKOSHI_FIRST = KeishouPushPlan.new(
      :ks_o_hankoshi_first_hint, [[[1, 7], 22, 7]],
      [back, [:push, 22, 6, 2, 3], [:push, 21, 10, 6, 1],
       [:say, [:ks_o_hankoshi_cross, { :x => 22, :y => 20 }], normal],
       [:push, 53, 9, 2, 11, lambda { |k| k < 3 || (twin.call && within?([51, 58, 0, 9 + k])) }],
       [:push, 54, 21, 4, 8], [:push, 45, 22, 8, 4], back, [:push, 14, 17, 6, 3], [:say, :ks_o_hankoshi_cross2, normal],
       [:push, 48, 18, 8, 4], [:say, :ks_o_hankoshi_count, twin]],
      :ks_o_hankoshi_off, :split => 30, :clear => lambda { HANKOSHI_SECOND.clear?(home?(140, 20)) }
    )
    HANKOSHI_SECOND = KeishouPushPlan.new(
      :ks_o_hankoshi_second_hint, [[[2, 6], 9, 19]],
      [back, [:push, 10, 19, 4, 1], [:say, [:ks_o_hankoshi_cross, { :x => 12, :y => 7 }], normal],
       [:push, 39, 19, 4, 2],
       [:push, 36, 20, 8, 6, lambda { |k| k != 4 || !(within?([7, 12, 14, 16]) || within?([37, 42, 14, 16])) }], back,
       [:push, 5, 13, 6, 4]],
      :ks_o_hankoshi_off, :split => 30, :clear => lambda { HANKOSHI_FIRST.clear?(home?(140, 9)) }
    )

    # The boulder each leg of a plan moves and where to: Kuukan's as [the boulder's box or nil for the rest, tile, its label],
    # Hankoshi's as [pushing steps, in the twin world, event, tile, its label].
    KUUKAN = [
      [20, KUUKAN_FIRST, 1, [[[9, 11, 13, 13], [11, 13], :ks_ruin_socket], [nil, [19, 7], :ks_o_dark_pad]]],
      [24, KUUKAN_SECOND, 2, [[[14, 14, 16, 20], [14, 16], :ks_ruin_socket], [nil, [5, 21], :ks_o_dark_pad]]],
      [21, KUUKAN_THIRD, 3, [[nil, [17, 13], :ks_ruin_socket]]]
    ]
    HANKOSHI_LEGS = [
      [9, HANKOSHI_FIRST, [[(2..4), true, 7, [45, 17], :ks_o_boulder_goal], [(5..5), false, 1, [18, 17], :ks_o_boulder_goal],
                           [(6..6), true, 7, [48, 13], :ks_ruin_socket]]],
      [20, HANKOSHI_SECOND, [[(1..2), true, 6, [36, 13], :ks_o_boulder_goal], [(3..3), false, 2, [10, 13], :ks_ruin_socket]]]
    ]
  end
end
