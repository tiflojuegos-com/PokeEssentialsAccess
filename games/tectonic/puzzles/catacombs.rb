# The Catacombs B1 to B4 (maps 282, 361, 362, 27): dragon candles and shadow blocks (DragonCandles.rb). The player
# carries one flame at a time ($PokemonGlobal.dragonFlamesCount): taken from a lit candle, given to an unlit one; each
# use flips the candle's self switch A, so a candle looks lit while its A differs from its kind. A shadow block melts
# while all the candles of its group are lit; the floor is solved once its last blocks are gone (their A), and the game
# then locks every block open. Entering a floor not yet solved lights its candles back as they were. B1 to B3 lead to
# the Chamber of Regidrago, where the story goes on; B4 holds relics.
#
# The next move is searched from the candles and the flame as they stand and the area the player is in: the fewest
# takes and gives that melt the floor's last blocks, candles tried in order of their ids. FLOORS holds each floor as
# its map data gives it: the candles lit at first, the areas each candle is used from, each block's group, the blocks
# that solve it, the ways between areas and the tiles of the areas the player may stand in (every other tile is the
# first area's). A way opens with its block melted, or with no flame held (:hands: the water, which cannot be crossed
# carrying one). B3's candle at the crossing (RELAY) is used from either side of the water, so a flame is left there
# and taken from the other side, the only one the routes then lead to. B4's sewage grates turn with its block 3: a flame
# walks to EV52's side only while it is melted. The search takes B4's fake walls as opened, so the assist leads to them first (WALLS): EV15 stands behind
# one, and the other joins the corridor below the water to the south, the only way out of it with a flame while block 3
# stands. No other floor's plan needs a fake wall. A flame cannot be taken from inside the block it melts, so the routes
# to a candle keep off that side.
module PokeAccess
  module TecCatacombs
    FLOORS = {
      282 => {
        :lit => [9, 10],
        :from => [[:hall, [9, 10, 11]], [:nook, [13]]],
        :blocks => { 12 => [11], 14 => [13] },
        :solves => [12, 14],
        :ways => [[:hall, :nook, 12], [:nook, :stairs, 14]],
        :tiles => [[:stairs, [[23, 28, 7, 10]]], [:nook, [[25, 26, 11, 19]]]]
      },
      361 => {
        :lit => [1, 5, 8, 12],
        :from => [[:start, [1, 2, 3, 5]], [:hall, [6, 8]], [:upper, [7, 9, 10, 12]]],
        :blocks => { 16 => [6], 17 => [7], 25 => [9, 10], 26 => [2, 3] },
        :solves => [25],
        :ways => [[:start, :hall, 26], [:hall, :upper, 16], [:hall, :upper, 17], [:upper, :stairs, 25]],
        :tiles => [[:stairs, [[13, 19, 13, 16]]], [:upper, [[12, 41, 6, 32]]],
                   [:hall, [[23, 31, 33, 44], [32, 38, 38, 38]]]]
      },
      362 => {
        :lit => [5, 6, 9, 62],
        :from => [[:north, [6, 7, 9, 11, 12, 13, 14]], [:south, [7, 10, 62]], [:west, [5]]],
        :blocks => { 42 => [11, 12, 13, 14], 43 => [10] },
        :solves => [42],
        :ways => [[:north, :south, :hands], [:south, :west, 43], [:north, :stairs, 42]],
        :tiles => [[:stairs, [[22, 33, 14, 17]]], [:west, [[15, 17, 35, 37]]],
                   [:south, [[18, 49, 38, 49], [25, 49, 32, 37], [18, 24, 36, 37], [29, 36, 30, 31]]]]
      },
      27 => {
        :lit => [12, 15, 52, 56],
        :from => [[:west, [2, 12, 13, 14, 15, 53, 56, 57]], [:east, [52]]],
        :blocks => { 3 => [56, 57], 4 => [2, 12, 13, 14] },
        :solves => [4],
        :ways => [[:west, :east, 3], [:west, :east, :hands]],
        :tiles => [[:east, [[21, 28, 37, 38]]]]
      }
    }
    RELAY = { 362 => 7 }
    WALLS = { 27 => [[54, 55], [17, 16]] }
    # B4's corridor below the water with the candle at its foot, the block that turns the grates, and where the south
    # begins.
    CORRIDOR = [16, 17, 26, 31]
    FOOT = 56
    GRATES = 3
    SOUTH = [14, 37]
    @plans = {}
    @candles = {}

    # True once the floor's last blocks are gone.
    def self.solved?(map)
      FLOORS[map][:solves].all? { |b| $game_self_switches[[map, b, "A"]] }
    end

    # True while the player carries a flame.
    def self.held?
      $PokemonGlobal.dragonFlamesCount.to_i > 0
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # True while a candle shows a flame: its self switch A differs from its kind.
    def self.lit?(ev)
      ($game_self_switches[[$game_map.map_id, ev.id, "A"]] ? true : false) != (ev.name.to_s =~ /UNLIT/).nil?
    end

    # A floor's candles, by id.
    def self.candles(map)
      @candles[map] ||= FLOORS[map][:from].map { |_area, ids| ids }.flatten.uniq.sort
    end

    # The floor's candles that show a flame now, one bit each in the order of candles.
    def self.lit_mask(map)
      f = FLOORS[map]
      mask = 0
      candles(map).each_with_index do |id, i|
        on = ($game_self_switches[[map, id, "A"]] ? true : false) != f[:lit].include?(id)
        mask |= 1 << i if on
      end
      mask
    end

    # The area of a tile, the player's own by default: the first whose tiles hold it, else the floor's first.
    def self.area_at(map, x = $game_player.x, y = $game_player.y)
      f = FLOORS[map]
      hit = f[:tiles].find { |_a, rects| rects.any? { |x0, x1, y0, y1| x >= x0 && x <= x1 && y >= y0 && y <= y1 } }
      hit ? hit[0] : f[:from][0][0]
    end

    # True while B4's corridor is shut on a player with a flame in hand: it has to go back to the candle there.
    def self.shut_in?(map)
      return false unless WALLS[map] && held? && !$game_self_switches[[map, GRATES, "A"]]
      return false if $game_self_switches[[map, WALLS[map][0][1], "A"]]
      x0, x1, y0, y1 = CORRIDOR
      $game_player.x >= x0 && $game_player.x <= x1 && $game_player.y >= y0 && $game_player.y <= y1
    end

    # The unseen trigger of the floor's next fake wall to open, or nil: none left, or out of reach with a flame in hand,
    # from the east while the grates are down and from anywhere but the south while they are up.
    def self.wall_next(map)
      wall = (WALLS[map] || []).find { |_trigger, w| !$game_self_switches[[map, w, "A"]] }
      return nil unless wall
      south = $game_player.x >= SOUTH[0] && $game_player.y >= SOUTH[1]
      barred = $game_self_switches[[map, GRATES, "A"]] ? !south : area_at(map) == :east
      held? && barred ? nil : wall[0]
    end

    # The facings the candle at the crossing is worked from for the plan's next move, or nil for any other candle or move.
    def self.relay_sides(ev)
      map = $game_map.map_id
      return nil unless RELAY[map] == ev.id && !solved?(map)
      _act, id, side = next_move(map)
      return nil unless id == ev.id
      [2, 4, 6, 8].select do |d|
        dd = PokeAccess::DIR_DELTA[d]
        area_at(map, ev.x - dd[0], ev.y - dd[1]) == side
      end
    end

    # The facings a lit candle is worked from, or nil for all: at the crossing, from the side the plan needs; not from
    # inside the block taking its flame would shut.
    def self.sides_of(ev)
      return nil unless ev.name.to_s =~ /DRAGONCANDLE/
      relay = PokeAccess::Puzzles.assist? ? relay_sides(ev) : nil
      return relay if relay
      list = PokeAccess.ivar(ev, :@list) || []
      id = list.map { |c| c.parameters.join(" ")[/takeDragonFlame\((\d+)/, 1] }.compact[0]
      block = id && $game_map.events[id.to_i]
      return nil unless block && block.through
      [2, 4, 6, 8].reject do |d|
        dd = PokeAccess::DIR_DELTA[d]
        block.at_coordinate?(ev.x - dd[0], ev.y - dd[1])
      end
    end

    # The moves that solve the floor from things as they stand, each [:take or :give, candle id, the area it is done
    # from]; [] once its last blocks melt, nil when no moves can melt them.
    def self.plan(map)
      key = [map, lit_mask(map), held?, area_at(map)]
      @plans[key] = search(*key) unless @plans.key?(key)
      @plans[key]
    end

    # The next move of the plan, or nil.
    def self.next_move(map)
      moves = plan(map)
      moves ? moves[0] : nil
    end

    # A breadth-first search over the lit candles, the flame held and the player's area, by takes and gives of
    # candles the player can reach.
    def self.search(map, mask, held, area)
      ids = candles(map)
      start = [mask, held, area]
      came = { start => nil }
      queue = [start]
      until queue.empty?
        now = queue.shift
        return moves_to(came, now) if done?(map, now[0])
        near = reach(map, now[0], now[1], now[2])
        ids.each_with_index do |id, i|
          lit = now[0][i] == 1
          next unless lit ? !now[1] : now[1]
          sides(map, id).select { |a| near.include?(a) }.each do |side|
            step = [now[0] ^ (1 << i), !now[1], side]
            next if came.key?(step)
            came[step] = [now, [lit ? :take : :give, id, side]]
            queue.push(step)
          end
        end
      end
      nil
    end

    # The moves that led the search to a state, first to last.
    def self.moves_to(came, state)
      out = []
      while came[state]
        state, move = came[state]
        out.unshift(move)
      end
      out
    end

    # True when the lit candles melt every block that solves the floor.
    def self.done?(map, mask)
      FLOORS[map][:solves].all? { |b| melted?(map, mask, b) }
    end

    # True when every candle of a block's group is lit.
    def self.melted?(map, mask, block)
      ids = candles(map)
      FLOORS[map][:blocks][block].all? { |id| mask[ids.index(id)] == 1 }
    end

    # The areas a candle is used from.
    def self.sides(map, id)
      FLOORS[map][:from].select { |_a, ids| ids.include?(id) }.map { |a, _ids| a }
    end

    # The areas the player walks or swims to from one, as the blocks and the flame held stand.
    def self.reach(map, mask, held, area)
      got = [area]
      grown = true
      while grown
        grown = false
        FLOORS[map][:ways].each do |a, b, need|
          next unless way_open?(map, mask, held, need)
          [[a, b], [b, a]].each do |from, to|
            next unless got.include?(from) && !got.include?(to)
            got.push(to)
            grown = true
          end
        end
      end
      got
    end

    # Whether a way between areas can be taken: with its block melted, or with no flame held.
    def self.way_open?(map, mask, held, need)
      need == :hands ? !held : melted?(map, mask, need)
    end

    # True when the plan's next move is an act on a candle.
    def self.next?(map, act, id)
      move = next_move(map)
      !move.nil? && move[0, 2] == [act, id]
    end

    # The hint for the plan's next move: a take, a give, or at the crossing the flame left there and then fetched from
    # the other side of the water.
    def self.hint_for(map, act, id)
      return act == :take ? :tec_cat_take : :tec_cat_give unless RELAY[map] == id
      return :tec_cat_relay if act == :give
      next_move(map)[2] == area_at(map) ? :tec_cat_take : :tec_cat_relay_take
    end
  end
end

PokeAccess::Game.define("tectonic") do
  cat = PokeAccess::TecCatacombs
  act_sides { |ev| cat.sides_of(ev) }
  cat::FLOORS.each_key do |map|
    mechanic(:state, map, :part => :flame) do
      auto
      name(/DRAGONCANDLE/, lambda { |ev| cat.lit?(ev) ? :tec_cat_candle_lit : :tec_cat_candle_out })
      name(/DARKBLOCK/, :tec_cat_block, :when => lambda { |ev| !$game_self_switches[[map, ev.id, "A"]] })
      name(/Fake wall trigger/, :tec_cat_fake_wall, :assist => true)
      phase lambda { !cat.solved?(map) && cat.held? }, :title => :tec_cat_flame_taken
      phase lambda { !cat.solved?(map) }, :title => :tec_cat_flame_left
      arrival_hint :tec_cat_rule, :once => true
      solved { cat.solved?(map) }
    end
    mechanic(:state, map, :part => :plan) do
      auto
      (cat::WALLS[map] || []).each do |trigger, _wall|
        phase lambda { PokeAccess::Puzzles.assist? && !cat.solved?(map) && cat.shut_in?(map) }, :quiet => true,
              :hint => :tec_cat_give, :hidden => right_way(cat::FOOT)
        phase lambda { PokeAccess::Puzzles.assist? && !cat.solved?(map) && cat.wall_next(map) == trigger },
              :quiet => true, :hint => :tec_cat_wall_hint, :hidden => right_way(trigger)
      end
      cat.candles(map).each do |id|
        [:take, :give].each do |act|
          phase lambda { PokeAccess::Puzzles.assist? && !cat.solved?(map) && cat.next?(map, act, id) },
                :quiet => true, :hint => lambda { cat.hint_for(map, act, id) }, :hidden => right_way(id)
        end
      end
      phase lambda { PokeAccess::Puzzles.assist? && !cat.solved?(map) && cat.plan(map).nil? }, :quiet => true,
            :hint => :tec_cat_reset
      solved { cat.solved?(map) }
    end
  end
end
