# The way over a floor of tiles that break as they are stepped on, to stand beside each of some things and come back to the
# plain floor: no tile twice, and only those it takes. It goes on from tile to tile, the nearest to what is left first, and
# gives up a way as soon as some thing is beside none of the tiles that lie on a way back, told by the parts of the floor
# that hang from one tile alone. So a floor with no way left is told for certain after a few tiles.
module PokeAccess
  class UraniumIceErrand
    FAR = 999

    # param doors the tiles with plain floor beside them, tile => true
    def initialize(doors); @doors = doors; end

    # The tiles to step on in order from tile at, nil for the plain floor; nil when no order does it.
    # param left the tiles not broken yet, {tile => true}
    # param stops the tiles beside each thing left, a list for each
    def order(at, left, stops)
      @left = left.dup
      go(at || :start, stops, [])
    end

    private

    def go(at, stops, path)
      stops = stops.reject { |tiles| tiles.include?(at) }
      return path if stops.empty? && (at == :start || @doors[at])
      useful = between(at)
      return nil if useful.nil? || stops.any? { |tiles| tiles.all? { |tile| !useful[tile] } }
      far = distances(stops.empty? ? @doors.keys : stops.inject([]) { |all, tiles| all.concat(tiles) })
      ways = steps(at).select { |tile| useful[tile] }
      ways.sort_by { |tile| [far[tile] || FAR, steps(tile).length, tile] }.each do |tile|
        @left.delete(tile)
        found = go(tile, stops, path.dup.push(tile))
        return found if found
        @left[tile] = true
      end
      nil
    end

    # The whole tiles a step from one goes onto, or from the plain floor (:start).
    def steps(at)
      (at == :start ? @doors.keys : UraniumIceWalk.beside(*at)).select { |tile| @left[tile] }
    end

    # Tile => the steps from there to the nearest of some tiles, over whole ones.
    def distances(ends)
      far = {}
      todo = ends.select { |tile| @left[tile] }
      todo.each { |tile| far[tile] = 0 }
      while (tile = todo.shift)
        steps(tile).each do |to|
          next if far[to]
          far[to] = far[tile] + 1
          todo.push(to)
        end
      end
      far
    end

    # What a tile is joined to on the way from at to the plain floor (:floor).
    def joined(tile, at)
      return @doors.keys.select { |door| @left[door] || door == at } if tile == :floor
      to = steps(tile)
      to.push(at) if tile != at && at != :start && UraniumIceWalk.beside(*tile).include?(at)
      to.push(:floor) if @doors[tile]
      to
    end

    # The tiles on some way from at to the plain floor that takes none twice, {tile => true}, or nil with no way: those of
    # the parts between the two, a part being what no one tile cuts in two.
    def between(at)
      parts = parts_from(at)
      return nil unless parts
      out = { at => true }
      last = :floor
      until last == at
        first, part = parts.find { |one, tiles| tiles[last] && one != last }
        return nil unless first
        out.merge!(part)
        last = first
      end
      out
    end

    # The parts met going through everything from at, each as [its tile nearest at, {tile => true}]; nil where the plain
    # floor is not met.
    def parts_from(at)
      num = { at => 0 }
      low = { at => 0 }
      edges = []
      parts = []
      trail = [[at, nil, joined(at, at)]]
      until trail.empty?
        tile, from, ahead = trail[-1]
        if (to = ahead.shift)
          next if to == from
          if num[to].nil?
            edges.push([tile, to])
            num[to] = low[to] = num.length
            trail.push([to, tile, joined(to, at)])
          elsif num[to] < num[tile]
            edges.push([tile, to])
            low[tile] = num[to] if num[to] < low[tile]
          end
        else
          trail.pop
          next if from.nil?
          low[from] = low[tile] if low[tile] < low[from]
          parts.push([from, cut_off(edges, [from, tile])]) if low[tile] >= num[from]
        end
      end
      num[:floor] ? parts : nil
    end

    # Takes the edges of a part off the list, down to its first one, as {tile => true}.
    def cut_off(edges, first)
      part = {}
      loop do
        edge = edges.pop
        edge.each { |tile| part[tile] = true }
        return part if edge == first
      end
    end
  end
end
