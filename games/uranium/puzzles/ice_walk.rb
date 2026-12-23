# The way over a floor of tiles that break as they are stepped on: every tile left once, off onto the plain floor and back
# on where that helps, the last one beside the block. It goes through the tiles column by column from the right, toward the
# plain floor, and keeps every set of loose ends the stretches walked so far can reach the next column with, the one that
# leaves the ice fewest times, so a floor with no way left is told for certain and as fast as one with a way.
module PokeAccess
  # A set of loose ends is a number of three bits a slot, the slots being the rows, for what goes on into the next column,
  # and one more for what goes down: 0 for nothing, 1 to 4 for the two ends of one stretch, and FLOOR, HERE or GOAL for a
  # stretch whose other end is on the plain floor, by the player or by the block. Over them, which of those are used.
  class UraniumIceWalk
    FLOOR = 5
    HERE = 6
    GOAL = 7
    USED = { HERE => 1, GOAL => 2, FLOOR => 4 }
    # The mark of a stretch that goes from the player to the block, which leaves no other to be walked.
    WHOLE = 8
    SLOTS = 8
    TOP = 3 * SLOTS

    # The tiles beside a tile.
    def self.beside(x, y); [[x, y - 1], [x - 1, y], [x + 1, y], [x, y + 1]]; end

    # param doors the tiles with plain floor beside them, tile => true
    # param goals the tiles beside the block, tile => true
    def initialize(doors, goals)
      @doors = doors
      @goals = goals
    end

    # The tiles of left ({tile => true}) in the order to step on them from tile at, nil for the plain floor; nil when
    # no order takes them all.
    def order(at, left)
      return [] if left.empty?
      @left = left
      @here = {}
      self.class.beside(*at).each { |t| @here[t] = true } if at
      ys = left.keys.map { |t| t[1] }
      @rows = ys.max - ys.min + 1
      trail = scan(ys.min)
      last = trail && ending(trail[-1][1], at.nil? || @doors[at])
      last && walked(links(trail, last))
    end

    private

    # Each tile gone through with its ways: {loose ends => [times off the ice, the loose ends before, the tile's links]};
    # nil once none is left.
    def scan(top)
      xs = @left.keys.map { |t| t[0] }
      ways = { 0 => [0, nil, nil] }
      trail = []
      x = xs.max
      while x >= xs.min
        @rows.times do |row|
          ways = @left[[x, top + row]] ? on_tile(ways, x, top + row, row) : past(ways, row)
          return nil if ways.empty?
          trail.push([[x, top + row], ways])
        end
        x -= 1
      end
      trail
    end

    # The ways past a tile that is not to be stepped on: those with nothing going into it.
    def past(ways, row)
      into = (7 << (3 * row)) | (7 << (3 * @rows))
      out = {}
      ways.each { |ends, way| out[ends] = [way[0], ends, nil] if ends & into == 0 }
      out
    end

    # The ways past a tile stepped on: what comes into it goes on or stops there, two links in all.
    def on_tile(ways, x, y, row)
      picks = links_of(x, y, row)
      out = {}
      ways.each do |ends, way|
        comes = [(ends >> (3 * row)) & 7, (ends >> (3 * @rows)) & 7].reject { |e| e == 0 }
        rest = ends & ~((7 << (3 * row)) | (7 << (3 * @rows)))
        picks[2 - comes.length].each do |pick|
          made = joined(rest, comes, pick)
          next unless made
          made = tidy(made)
          off = way[0] + pick.select { |l| l == -FLOOR }.length
          out[made] = [off, ends, pick] if out[made].nil? || off < out[made][0]
        end
      end
      out
    end

    # What a tile can be linked to besides what comes into it, by how many links it still needs: a slot, for the tile to
    # the left or below, or less than 0 for where a stretch ends. Only the plain floor takes both links.
    def links_of(x, y, row)
      one = []
      one.push(row) if @left[[x - 1, y]]
      one.push(@rows) if @left[[x, y + 1]]
      one.push(-FLOOR) if @doors[[x, y]]
      one.push(-HERE) if @here[[x, y]]
      one.push(-GOAL) if @goals[[x, y]]
      two = @doors[[x, y]] ? [[-FLOOR, -FLOOR]] : []
      one.each_with_index { |a, i| one[(i + 1)..-1].each { |b| two.push([a, b]) } }
      [[[]], one.map { |a| [a] }, two]
    end

    # The loose ends once a tile joins what comes into it to what it is linked to, or nil where that cannot be.
    def joined(ends, comes, pick)
      slots = pick.select { |l| l >= 0 }
      stops = pick.select { |l| l < 0 }.map { |l| -l }
      stops.each { |stop| ends = ends && used(ends, stop) }
      return nil unless ends
      tips = comes.dup.concat(stops)
      return tied(ends, tips[0], tips[1]) if slots.empty?
      tips = [spare(ends)] if tips.empty?
      slots.each { |slot| ends |= tips[0] << (3 * slot) }
      ends
    end

    # The loose ends with one more stretch ended at stop, or nil: the player and the block end one each, and a way from
    # one to the other leaves no more to walk.
    def used(ends, stop)
      bit = USED[stop] << TOP
      return nil if stop == FLOOR ? ends & (WHOLE << TOP) != 0 : ends & bit != 0
      ends | bit
    end

    # The loose ends once two of them, a and b, meet on a tile; nil for a stretch closed on itself.
    def tied(ends, a, b)
      return nil if a == b && a < FLOOR
      if a >= FLOOR && b >= FLOOR
        return ends unless [a, b].sort == [HERE, GOAL]
        return ends & (USED[FLOOR] << TOP) == 0 ? ends | (WHOLE << TOP) : nil
      end
      a, b = b, a if a >= FLOOR
      SLOTS.times { |i| ends = (ends & ~(7 << (3 * i))) | (b << (3 * i)) if (ends >> (3 * i)) & 7 == a }
      ends
    end

    # A stretch number no slot has.
    def spare(ends)
      taken = (0...SLOTS).map { |i| (ends >> (3 * i)) & 7 }
      (1..4).find { |n| !taken.include?(n) }
    end

    # The loose ends with their stretches numbered in the order of the slots, so that equal sets are one number.
    def tidy(ends)
      names = {}
      out = (ends >> TOP) << TOP
      SLOTS.times do |i|
        n = (ends >> (3 * i)) & 7
        next if n == 0
        n = (names[n] ||= names.length + 1) if n < FLOOR
        out |= n << (3 * i)
      end
      out
    end

    # Of the ways past the last tile, the one to take: one that ends by the block and, with no plain floor to step off
    # to (off), begins by the player.
    def ending(ways, off)
      good = ways.keys.select { |ends| ends >> TOP & USED[GOAL] != 0 && (off || ends >> TOP & USED[HERE] != 0) }
      good.min { |a, b| ways[a][0] <=> ways[b][0] }
    end

    # What each tile is linked to on the way that ends as last, and the tiles by each end: tile or end => list.
    def links(trail, last)
      out = Hash.new { |hash, key| hash[key] = [] }
      trail.reverse.each do |tile, ways|
        _off, before, pick = ways[last]
        last = before
        (pick || []).each do |link|
          to = link < 0 ? -link : (link == @rows ? [tile[0], tile[1] + 1] : [tile[0] - 1, tile[1]])
          out[tile].push(to)
          out[to].push(tile)
        end
      end
      out
    end

    # The tiles in the order they are walked: the player's stretch, those from the plain floor back to it and, last, the
    # block's.
    def walked(links)
      seen = {}
      stretches = links[HERE].map { |tile| stretch(links, tile, seen) }
      last = links[GOAL].map { |tile| seen[tile] ? [] : stretch(links, tile, seen).reverse }
      links[FLOOR].each { |tile| stretches.push(stretch(links, tile, seen)) unless seen[tile] }
      stretches.concat(last).inject([]) { |all, tiles| all.concat(tiles) }
    end

    # The tiles from one to the other end of its stretch, marked in seen.
    def stretch(links, tile, seen)
      out = []
      while tile
        seen[tile] = true
        out.push(tile)
        tile = links[tile].find { |to| to.is_a?(Array) && !seen[to] }
      end
      out
    end
  end
end
