# The Glass Workstation's main floor (map 732) as its psychic glass blocks shut and open it, and the fewest steps from
# any state to a goal: which partner to take along or leave waiting, which block to move and which channel to freeze.
# Read off the blocks' own pages and the floor's passability over every arrangement the story leads to.
module PokeAccess
  module RebornGlassPlan
    # Each floor tile's spot, a letter each, from column LEFT and row TOP: a spot's tiles are joined while no block lies
    # on them.
    LEFT = 6
    TOP = 9
    ROWS = %w[
      ------------------------------ImGEFDJw
      ----------------------------mmmKGEFDww
      ----------------------------mmm-----nn
      -----------------------------m------nn
      -----------------------------m------n
      -----------------------------m------n
      -----------------------------gg-----ll
      -----------------------------gg-----ll
      -----------------------------gggggg--lll
      ----------------------------------g----l
      -
      ----------------------------------g----l
      ---------------------------------gg----l
      ---------------------------------g-k--kk
      -----------------------------d---g-kkkkk
      bb--bb-----------------------dd--gkk-szz--------------------aaaaaa
      bbbbb------------------------dd--gkk-sss---------------------aaaaa
      bb--------------------------dd-----r--AA---------------------aaaaa
      bb------------------------dddd-----r-------------------------aaaaa
      bb-------------dddd----dddddddddpppruuxxtttvv-------a--------aaaaa
      bb-------------Ndddddddddddddd--pprHHuuxtCCvL------aaa-------aaaaa
      bbbb-----bbbbbbdd------------------------jj------aaaaaaaaaaaaaaaa
      bbbbb----bbbbbbff------------------------jj------aaaaaaaaaaaaaaa
      -bbb-----bbb---Offffffff-----------------jjjM-----aaaa-------aaa
      -bbb-----bbb---fffffffff-----------------jjjj-----aaaa-------aaa
      --b-------b-----------f-------------------j---------a
      --b-------b-----------f-------------------j---------a
      -bbbbbbbbbbb----------f----aaaaaa--------aaaa-------a--------eee
      -bbb---bbbbb----------ff---aaaaaa--------aaaa-------a--------eee
      -------bb-------------ffaaaa----aaaaaaaaaaaaaaaaaaaaaa---------e
      ----------------------aaa-------aaaaaaaaaaaaaaaaaaaaaa---------e
      ---------------------yaa----------aa----------------aa---------e
      ---------------------y-----------------------------------------e
      ---------------------cccc--cc--ccchB----------------oo---------eee
      -ccc--------------------c--cc-cccchB--------------qqoo-----ee-eeeee
      -cccccccccccccccccccccccccccc-cccchhhhhhhhhh------qqooeeeeeee-eeeee
      ----------------------------------iiiiii--hh
      -ccc--------------------------------iii---hh-------------------eee
      -ccc--------------------------------iii---h--------------------eee
      --c----------------------------------i----h---------------------e
    ]

    # Two spots, the block or channel between them (or two blocks) and the values that let through; blocks 2 and 3 shut
    # nothing, 4 but a corner, and 8 is moved from beyond it alone.
    GATES = %w[
      af:6:0 aj:397:1 bd:1:1 bf:1:0 dp:10:0/2 dN:1:1 fO:1:0 gm:402:1 gk:12:1 ln:403:1 lk:11:1 jC:10:1 jM:9:0
      mI:13:0/2 mG:13:2 mK:13:0/2 nw:13,14:01/11 kr:12:1 ks:12:0 kz:11:1 vC:9,10:11 vt:9:1 vL:9:1 wD:13:1
      wJ:13,14:01/11 xt:10:0/2 xu:10:0/1 rp:10:2 rH:10:2 sz:12:0 sA:11,12:00 Ct:10:1 DJ:13:1/2 DF:13:1 EF:13:0
      EG:13:2 GK:13:2 Hu:10:1 ay:4,6:11
    ].map { |g| g.split(":") }.map do |spots, by, open|
      [spots[0, 1], spots[1, 1], by.split(",").map { |v| v.to_i }, open.split("/")]
    end

    # A block's moves as block:key:value before and after:what another block has to stand at:where it is made from, as
    # spot, x, y and facing.
    MOVES = %w[
      1:2:01:-:N,21,29,2/b,20,30,6/d,23,29,4
      1:8:10:-:O,21,32,8/b,20,31,6/f,23,33,4
      5:2:01:-:c,29,42,4/y,27,41,2
      5:8:10:-:c,29,44,4
      6:2:10:-:a,30,38,4/f,28,36,2
      6:8:01:-:a,30,39,4/y,27,40,6
      7:2:10:-:a,40,40,2
      7:8:01:-:B,41,43,4/c,39,44,6/h,42,44,4/i,41,45,8
      9:2:01:-:C,48,29,6/L,50,29,4/j,48,31,6/t,48,28,6
      9:8:10:10=01:M,50,32,4/j,48,31,6
      10:4:01:-:H,41,29,8/j,47,30,8/r,41,27,2/t,47,28,2/u,42,28,2/v,49,29,4
      10:4:21:-:j,47,30,8/t,47,28,2/u,43,29,4/v,49,29,4/x,44,28,2
      10:6:02:9=1:H,41,29,6/j,47,30,8/p,39,28,6/r,41,27,2/t,46,28,2/x,45,29,6
      10:6:10:9=0:H,41,29,8/d,37,28,6/p,39,29,6/r,41,27,2/u,43,29,6/x,45,29,6
      10:6:12:9=1:H,41,29,8/d,37,28,6/p,39,29,6/r,41,27,2/u,43,29,6/x,45,29,6
      11:2:01:12=0:k,43,23,6/l,45,21,2
      11:8:10:-:s,43,25,6
      12:4:10:-:A,44,26,8/k,42,23,2
      12:4:20:-:k,41,23,2/r,41,26,8/z,44,24,4
      12:6:01:11=0:g,39,23,2/k,41,23,2/r,41,26,8
      12:6:02:11=1:g,39,23,2/k,41,23,2/r,41,26,8
      13:4:01:-:F,40,9,2/J,42,9,4/w,42,10,4
      13:4:21:-:D,41,9,4/J,42,9,2/n,43,11,8
      13:6:02:14=1:E,39,10,6/K,37,10,6/m,37,9,6
      13:6:12:-:G,38,9,2/I,36,9,6/K,37,10,6/m,35,10,6
      14:6:01:-:n,43,11,8
    ].map { |m| m.split(":") }.map do |block, key, values, need, froms|
      other, at = need.split("=")
      [block.to_i, key.to_i, values[0, 1], values[1, 1], at && other.to_i, at,
       froms.split("/").map { |s| s.split(",") }.map { |spot, x, y, face| [spot, x.to_i, y.to_i, face.to_i] }]
    end

    # The tiles a block lies on once moved, as block:value:tiles.
    LANDS = %w[
      1:0:21,28/21,30/22,28/22,29/22,30 1:1:21,31/21,33/22,31/22,32/22,33 5:0:27,42/27,43/28,42/28,43
      5:1:27,43/27,44/28,43/28,44 6:0:28,39/28,40/29,39/29,40 6:1:28,37/28,38/29,37/29,38
      7:0:40,41/40,42/40,43/40,44/41,41/41,44 7:1:40,38/40,39/40,41/41,38/41,39/41,41
      9:0:49,28/49,29/49,30/49,31/50,28/50,31 9:1:49,30/49,31/49,32/49,33/50,30/50,33
      10:0:40,28/40,29/41,28/42,29/46,29/47,29/48,29 10:1:38,28/38,29/40,29/41,28/44,29/46,28/46,29
      10:2:42,28/42,29/43,28/44,29/47,29/48,29 11:0:44,22/44,23/45,22/45,23 11:1:44,25/44,26/45,25/45,26
      12:0:39,24/39,25/40,24/40,25/41,24/41,25/42,24/42,25 12:1:42,24/42,25/43,24/43,25/44,24/44,25/45,24/45,25
      12:2:40,24/40,25/41,24/41,25/42,24/42,25/43,24/43,25 13:1:36,10/37,9/38,10/39,9/39,10
      13:2:40,9/40,10/42,10/43,9/43,10 14:1:44,9/44,10/45,9/45,10
    ].map { |land| land.split(":") }.inject({}) do |all, (block, value, tiles)|
      all[[block.to_i, value]] = tiles.split("/").map { |t| t.split(",").map { |n| n.to_i } }
      all
    end

    # The channels' freezing: [channel, spot, x, y, facing].
    FREEZES = [[397, "a", 48, 36, 8], [397, "j", 48, 33, 2], [402, "g", 35, 15, 8], [402, "m", 35, 12, 2],
               [403, "l", 42, 15, 8], [403, "n", 42, 12, 2]]

    # The tiles where a partner waiting parts the floor, by row.
    CHOKES = %w[
      9:39,41 10:36 11:35,42-43 12:35,42 13:35,42 14:35,42 15:35,42 16:35-36,42-43 17:36-40,43-45 18:40,45 19:40,45
      20:40,45 21:39-40,45 22:39,45 23:39,41-44 24:10,35,39,41,43,67 25:7-10,35,41 26:35,41 27:41 28:35-39,41,43-49
      29:24-29,42,58 30:20-21 31:9,20-21 32:7-9,15-17,27-29,47-49,58-59,67-69 33:8,16,28,48,58 34:8,16,28,48,58
      35:8,16,28,48,58 36:8-13,16,28,48,58 37:7-9,15-17,28,33,38,47-48,58,67-69 38:29-33,38,58,69 39:29-30,69 40:69
      41:69 42:30,59,69 43:30 44:7-33,43-48,61-65 45:41-42,44 46:48 47:8,43,48,70
    ].map { |row| row.split(":") }.inject([]) do |all, (y, runs)|
      runs.split(",").each do |run|
        first, last = run.split("-").map { |x| x.to_i }
        (first..(last || first)).each { |x| all << [x, y.to_i] }
      end
      all
    end

    # Tiles where a partner waits without shutting anything off, by spot, and the spots where the other partner may be
    # swapped for it there.
    PARK = { "a" => [[43, 39], [49, 39]], "b" => [[18, 30], [15, 30]], "c" => [[37, 44], [34, 42]],
             "d" => [[30, 28], [34, 27]], "e" => [[68, 44], [71, 43]], "f" => [[24, 32]], "g" => [[35, 17]],
             "h" => [[48, 45]], "i" => [[42, 46], [45, 45]], "j" => [[47, 31]], "k" => [[41, 22]],
             "l" => [[43, 15], [42, 15]], "m" => [[34, 11]], "q" => [[56, 43]] }
    CLEAR = %w[a c d e f q]

    # The spots of the lifts by the east and west walls, joined once they work.
    LIFTS = %w[a b]

    # The blocks and channels in the order a state writes their values.
    INDEX = { 1 => 0, 4 => 1, 5 => 2, 6 => 3, 7 => 4, 9 => 5, 10 => 6, 11 => 7, 12 => 8, 13 => 9, 14 => 10, 397 => 11,
              402 => 12, 403 => 13 }
    SIDES = [[0, -1], [1, 0], [0, 1], [-1, 0]]
    # The rails a partner or the player goes over to the tile beyond.
    RAILS = [[7, 45], [8, 45], [9, 45], [35, 43], [35, 44], [40, 19], [45, 19], [67, 43], [67, 44], [69, 45], [70, 45],
             [71, 45]]

    # The tiles walled off from the one on their right and from the one below, though both are floor.
    WALLED_RIGHT = [[7, 33], [7, 36], [7, 43], [8, 33], [8, 36], [8, 43], [15, 33], [15, 36], [16, 33], [16, 36],
                    [27, 33], [28, 33], [35, 15], [42, 12], [42, 15], [47, 33], [47, 36], [48, 33], [48, 36], [57, 33],
                    [58, 33], [67, 33], [67, 36], [68, 33], [68, 36]]
    WALLED_BELOW = [[40, 44], [41, 44], [42, 44], [43, 44], [44, 44], [45, 44]]

    # A tile's spot, or nil off the floor.
    def self.spot(x, y)
      row = y < TOP || x < LEFT ? nil : ROWS[y - TOP]
      s = row && row[x - LEFT, 1]
      s.nil? || s.empty? || s == "-" ? nil : s
    end

    # A tile's spot, or a neighbour's for one that has none of its own.
    def self.spot_by(x, y)
      spot(x, y) || SIDES.map { |dx, dy| spot(x + dx, y + dy) }.compact.first
    end

    # True when a partner fetched from a tile leaves the other, two steps from there at most, where it is in no way.
    def self.clear?(x, y)
      near = SIDES.map { |dx, dy| [x + dx, y + dy] }.select { |t| spot(*t) }
      tiles = near.inject([[x, y]]) do |all, (nx, ny)|
        all.concat([[nx, ny]]).concat(SIDES.map { |dx, dy| [nx + dx, ny + dy] }.select { |t| spot(*t) })
      end
      tiles.none? { |t| CHOKES.include?(t) || stands.include?(t) }
    end

    # Whether the floor of the spots joined now joins two tiles without a third.
    def self.joins?(from, to, without, spots)
      queue = [from]
      seen = { from => true, without => true }
      until queue.empty?
        at = queue.shift
        return true if at == to || beside(at).include?(to) || at_rail?(at, to)
        beside(at).each do |tile|
          next if seen[tile] || !spots[spot(*tile)] || middle(at, tile) == without
          seen[tile] = true
          queue << tile
        end
      end
      false
    end

    # The tile between two in a line, one of them where they touch.
    def self.middle(one, other)
      [(one[0] + other[0]) / 2, (one[1] + other[1]) / 2]
    end

    # Whether a tile is a rail right beside another, where a partner that was following over it may wait.
    def self.at_rail?(at, rail)
      RAILS.include?(rail) && (at[0] - rail[0]).abs + (at[1] - rail[1]).abs == 1
    end

    # The tiles walked to from one in a step, over a rail to the one beyond.
    def self.beside(at)
      x, y = at
      SIDES.map do |dx, dy|
        wall = dx == 0 ? WALLED_BELOW : WALLED_RIGHT
        next if wall.include?([x - (dx < 0 ? 1 : 0), y - (dy < 0 ? 1 : 0)])
        rail = RAILS.include?([x + dx, y + dy]) ? 2 : 1
        [x + dx * rail, y + dy * rail]
      end.compact
    end

    # Every tile a block is moved or a channel frozen from.
    def self.stands
      @stands ||= MOVES.inject(FREEZES.map { |_c, _s, x, y, _f| [x, y] }) do |all, move|
        all.concat(move[6].map { |_s, x, y, _f| [x, y] })
      end
    end

    # The first of the spots joined to one, as the values stand: the same for all of them.
    def self.region(values, spot, lifts)
      @regions ||= {}
      @regions[[values, spot, lifts]] ||= reach(values, spot, lifts, []).keys.min
    end

    # The spots walked to from one, as the values stand; a spot in shut lets in and not through.
    def self.reach(values, from, lifts, shut)
      ways = open_ways(values, lifts)
      seen = { from => true }
      queue = [from]
      until queue.empty?
        at = queue.shift
        next if at != from && shut.include?(at)
        (ways[at] || []).each do |to|
          next if seen[to]
          seen[to] = true
          queue << to
        end
      end
      seen
    end

    # The spots joined to each one as the values stand, the lifts' to one another once they work.
    def self.open_ways(values, lifts)
      @ways ||= {}
      @ways[[values, lifts]] ||= begin
        ways = {}
        joined = GATES.select { |_a, _b, by, open| open.include?(by.map { |v| values[INDEX[v], 1] }.join) }
        joined << LIFTS if lifts
        joined.each do |a, b, _by, _open|
          (ways[a] ||= []) << b
          (ways[b] ||= []) << a
        end
        ways
      end
    end

    # The fewest steps from a state to a goal, nil when none get there. A step is [:e, block, tile, facing, key],
    # [:g, channel, tile, facing], [:fetch, partner] or [:leave, partner, spot].
    # param state [values, the player's spot, the partner following (:e, :g or nil), Glaceon's spot, Espeon's], a
    # partner's spot nil unless it waits, and with a "!" after it where it waits now
    # param goal its spot and tile
    # param live by partner waiting now, its tile, whether it parts the floor there and whether it is clear? of the way
    def self.solve(state, goal, lifts, live)
      from = {}
      queue = [[state, nil]]
      until queue.empty?
        node, key = queue.shift
        still = live.select { |who, _at| node[who == :g ? 3 : 4].to_s[1, 1] == "!" }.map { |_who, at| at }
        seen = reach(node[0], node[1], lifts, still.map { |at| at[:parts] ? at[:spot] : nil })
        taken = still.map { |at| at[:tile] }
        return trail(from, key) if seen[goal[0]] && !taken.include?(goal[1])
        nexts(node, seen, taken, live).each do |step, to|
          id = [to[0], region(to[0], to[1], lifts), to[2], to[3], to[4]]
          next if from.key?(id)
          from[id] = [key, step]
          queue << [to, id]
        end
      end
      nil
    end

    # The steps that led to a node.
    def self.trail(from, key)
      steps = []
      while key
        key, step = from[key]
        steps.unshift(step)
      end
      steps
    end

    # Every step from a node with the spots it reaches and the tiles partners wait on now, as [step, node].
    def self.nexts(node, seen, taken, live)
      values, _at, with, glaceon, espeon = node
      waits = [glaceon, espeon].compact.reject { |place| place[1, 1] == "!" }.map { |place| PARK[place][0] }
      done = with == :e ? moves(values, seen, taken, waits) : with == :g ? freezes(values, seen, taken) : []
      out = done.map { |step, after, spot| [step, [after, spot, with, glaceon, espeon]] }
      [[:g, glaceon], [:e, espeon]].each do |who, place|
        spot = place && place[0, 1]
        next unless spot && seen[spot] && (with.nil? || swap?(who, place, live))
        rest = [[:g, glaceon], [:e, espeon]].map { |partner, was| left_at(partner, who, with, was, spot) }
        out << [[:fetch, who], [values, spot, who, rest[0], rest[1]]]
      end
      return out unless with
      other = with == :g ? espeon : glaceon
      PARK.each do |spot, tiles|
        next unless seen[spot] && tiles.count { |t| !taken.include?(t) } > (other == spot ? 1 : 0)
        out << [[:leave, with, spot], [values, spot, nil, with == :g ? spot : glaceon, with == :e ? spot : espeon]]
      end
      out
    end

    # Whether the partner that follows can be swapped for the one waiting at a place.
    def self.swap?(who, place, live)
      place[1, 1] == "!" ? live[who][:clear] : CLEAR.include?(place)
    end

    # Where a partner waits once who is fetched from spot: nowhere if it is the one, there if it followed till then.
    def self.left_at(partner, who, with, was, spot)
      return nil if partner == who
      partner == with ? spot : was
    end

    # The blocks' moves from the spots reached, none onto a partner that waits, as [step, values after, spot].
    def self.moves(values, seen, taken, waits)
      MOVES.map do |block, key, was, now, other, at, froms|
        next unless values[INDEX[block], 1] == was && (other.nil? || at.include?(values[INDEX[other], 1]))
        next if (taken | waits).any? { |tile| LANDS[[block, now]].include?(tile) }
        spot, x, y, face = froms.find { |s, sx, sy, _f| seen[s] && !taken.include?([sx, sy]) }
        spot && [[:e, block, [x, y], face, key], put(values, block, now), spot]
      end.compact
    end

    # The channels frozen from the spots reached, as [step, values after, spot].
    def self.freezes(values, seen, taken)
      FREEZES.map do |channel, spot, x, y, face|
        next unless seen[spot] && values[INDEX[channel], 1] == "0" && !taken.include?([x, y])
        [[:g, channel, [x, y], face], put(values, channel, "1"), spot]
      end.compact
    end

    def self.put(values, of, value)
      after = values.dup
      after[INDEX[of], 1] = value
      after
    end
  end
end
