# The Aquatic Bonding Dream's escort (map 106): the orb of event 30 goes toward the player in a straight line while they are
# near, never round a wall, over three pools the player cannot enter; a tile at the end of the first two takes it to the next.
module PokeAccess
  module KeishouWaterEscort
    # Each pool as its first tile, the places to wait at and its tiles, each with the place, from 1, the orb goes on from
    # there; * the tile it has to reach and . none of the pool's.
    POOLS = [
      [[14, 40], [[25, 48], [25, 40], [13, 48]], %w[
        .21.......
        312222221.
        31122222*3
        .12..22222
        .12..1122.
        .1111112..
        .111122...
        ..11222...
        ..1222233.
        ..3331111.
        ..3331111.
        ...3331113
        .......313
      ]],
      [[23, 25], [[27, 39], [35, 24], [39, 32]], %w[
        ..........3..
        .........2*..
        .........22..
        ........2222.
        ........2222.
        ........22222
        ........22221
        ........22221
        ........13333
        .........333.
        .........333.
        ........333..
        ........333..
        ......333331.
        .......3..31.
        .......1..13.
        .......11111.
        .......1111..
        .....111111..
        .1111111111..
        11111111111..
        11....1111...
      ]],
      [[8, 26], [[8, 23], [26, 28], [14, 24]], %w[
        ..*1..................
        331111................
        11133313..............
        1113331333133333......
        ....3333111333333.....
        ......33111333333.....
        ..............32222...
        ................22222.
        ................222222
        .................22222
        ...................22.
      ]]
    ]
    # The pool the orb is led along from the other side of the exit on (26, 40).
    LAST = 2

    # Where to wait now as [pool, x, y], or nil with the orb off the pools.
    def self.place
      orb = $game_map.events[30]
      return nil unless orb
      POOLS.each_with_index do |((x0, y0), places, rows), pool|
        x = orb.x - x0
        y = orb.y - y0
        next if x < 0 || y < 0 || rows[y].nil?
        n = rows[y][x, 1].to_i
        return [pool, places[n - 1][0], places[n - 1][1]] if n > 0
      end
      nil
    end

    # The hint as things stand: what the escort does and where to wait for the orb.
    def self.hint
      lines = [PokeAccess::I18n.t(:ks_o_water_hint)]
      pool, x, y = place
      lines.push(PokeAccess::I18n.t(:ks_o_water_wait, :x => x, :y => y)) if pool
      lines.push(PokeAccess::I18n.t(:ks_o_water_over)) if pool == LAST
      PokeAccess.sentences(lines.push(PokeAccess::I18n.t(:ks_o_water_touch)))
    end
  end
end
