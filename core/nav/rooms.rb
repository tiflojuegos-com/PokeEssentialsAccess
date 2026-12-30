module PokeAccess
  # The rooms an indoor map draws apart, as the houses of a town that share a map: each leads out of the map by itself
  # with nothing but fill between them. The fill is the tile nobody can stand on that the map wears most, or no tile at
  # all; a room is what is drawn without a gap, corners included. Rooms that a transfer of the map joins are the regions'
  # to tell (Locator.room_depth).
  module Rooms
    # The first tile id past the autotiles: water, lava and other ground that a map may be mostly made of.
    FIRST_PLAIN = 384
    # The sides a door or a sign set in a wall is looked for the room it belongs to, after its own tile.
    BESIDE = [[0, 0], [0, 1], [0, -1], [-1, 0], [1, 0]]

    # Whether (x,y) is in another of the map's rooms than the player: both rooms known, each with its way out.
    def self.other?(x, y)
      return false if PokeAccess::MapMeta.outdoor?($game_map.map_id)
      PokeAccess::World::Epoch.settle
      own = at($game_player.x, $game_player.y)
      there = own && at(x, y)
      there && there != own && ([own, there] - with_exit).empty? ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Forgets the rooms read, on a map or tiles change.
    def self.forget
      @rows = nil
      @exits = nil
    end

    # The room (x,y) belongs to, or nil on fill away from any.
    def self.at(x, y)
      BESIDE.each do |dx, dy|
        run = y + dy < 0 ? nil : (rows[y + dy] || []).find { |first, last, _room| (x + dx).between?(first, last) }
        return root(run[2]) if run
      end
      nil
    end

    # The rooms with a tile that takes the player off the map as they step on it, kept until an event changes.
    def self.with_exit
      index = PokeAccess::Routes::Effects.touch_index
      return @exits if @exits && @index.equal?(index)
      ways = index.keys.select { |k| index[k][1].values.any? { |e| e && e[0] == :exit } }
      @index = index
      @exits = ways.map { |k| at(*k.divmod(PokeAccess::Routes::PKEY_STRIDE)) }.compact.uniq
    end

    # The map's rows, each as its runs of drawn tiles, [first x, last x, room]; the runs that touch are of one room (root).
    def self.rows
      return @rows if @rows
      @joined = []
      tiles = read
      fill = fill_of(tiles)
      above = []
      @rows = tiles.map { |row| above = runs(row, fill, above) }
    end

    # The rows of the map as what each tile is drawn with: 0 for nothing, the id of its only layer, or -1 for several.
    def self.read
      d = $game_map.data
      layers = (0...PokeAccess::World::Terrain.layers).to_a
      width = $game_map.width
      (0...$game_map.height).map do |y|
        (0...width).map do |x|
          id = 0
          layers.each do |z|
            t = d[x, y, z].to_i
            id = id == 0 ? t : -1 unless t == 0
          end
          id
        end
      end
    end

    # The id of the fill, 0 where no tile is what the map wears most: its walls may be all of one tile.
    def self.fill_of(tiles)
      passages = PokeAccess.ivar($game_map, :@passages)
      seen = Hash.new(0)
      tiles.each { |row| row.each { |id| seen[id] += 1 if id == 0 || id >= FIRST_PLAIN } }
      solid = seen.keys.select { |id| id == 0 || (passages[id].to_i & 0x0f) == 0x0f }
      solid.max { |a, b| seen[a] <=> seen[b] }
    end

    # A row's runs of drawn tiles, each joined to those of the row above that it touches.
    def self.runs(row, fill, above)
      out = []
      row.each_with_index do |id, x|
        next if id == 0 || id == fill
        next out.last[1] = x if out.last && out.last[1] == x - 1
        @joined.push(@joined.length)
        out.push([x, x, @joined.length - 1])
      end
      out.each do |first, last, room|
        above.each { |a, b, other| @joined[root(other)] = root(room) if a <= last + 1 && b >= first - 1 }
      end
      out
    end

    # The number a room goes by, of those its runs were given.
    def self.root(room)
      room = @joined[room] while @joined[room] != room
      room
    end
  end
end

[:tiles, :reset].each { |epoch| PokeAccess::World::Epoch.on(epoch) { PokeAccess::Rooms.forget } }
