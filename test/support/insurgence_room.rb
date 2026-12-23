# A room of Insurgence's from its own tiles (test/fixtures/insurgence_rooms.txt; those of another file by a class of its
# own that names it), and what stands on them: {:boulders, :rocks, :statue, :ice, :doors => {id => tile}}. It answers for
# the walks and the pushes by itself, and lays the same tiles on the test's map for the mod to ask.
class InsurgenceRoom
  SIDES = { 2 => 1, 4 => 2, 6 => 4, 8 => 8 }
  STEP = { 2 => [0, 1], 4 => [-1, 0], 6 => [1, 0], 8 => [0, -1] }
  LIFTED = [:boulders, :rocks, :statue]

  def self.file; "insurgence_rooms.txt"; end

  def self.all
    @all ||= File.read(File.join(Harness::ROOT, "test", "fixtures", file)).split(/^map /).drop(1).map do |part|
      head, *rows = part.split("\n")
      map, x, y = head.split(" ").map(&:to_i)
      lists, rows = rows.partition { |row| row.include?(":") }
      [map, [x, y, rows, things(lists)]]
    end.to_h
  end

  def self.things(lists)
    lists.each_with_object({ :boulders => {}, :rocks => {}, :statue => {}, :ice => {}, :doors => {} }) do |line, out|
      kind, *list = line.split(" ")
      list.each_with_index do |one, i|
        id, at = one.split(":")
        out[kind.to_sym][kind == "doors" ? i : id.to_i] = at.split(",").map(&:to_i)
      end
    end
  end

  attr_reader :things

  def initialize(map); @x, @y, @rows, @things = self.class.all.fetch(map); end

  def tile(x, y); y < @y || x < @x ? nil : (@rows[y - @y] || "")[x - @x]; end

  # Whether the sides of a tile let something out toward d.
  def open?(x, y, d)
    here = tile(x, y)
    !(here.nil? || here == "L") && (here.hex & SIDES[d]) != 0
  end

  # Where a step from a tile goes, over a ledge to the tile past it; nil where the map does not let it.
  def step(x, y, d)
    return nil unless open?(x, y, d)
    to = [x + STEP[d][0], y + STEP[d][1]]
    tile(*to) == "L" ? [to[0] + STEP[d][0], to[1] + STEP[d][1]] : to
  end

  # The tiles walked to from one, those of shut closed, over a ledge too; a door ends the walk.
  def reach(from, shut)
    seen = { from => true }
    queue = [from]
    while (at = queue.shift)
      next if at != from && things[:doors].value?(at)
      STEP.each do |d, (dx, dy)|
        to = step(at[0], at[1], d)
        next if to.nil? || seen[to] || shut[to] || shut[[at[0] + dx, at[1] + dy]]
        seen[to] = true
        queue.push(to)
      end
    end
    seen
  end

  # Lays the room's tiles on the test's map.
  def lay(map)
    map.clear_ledges
    width = @rows.map(&:length).max
    map.load_grid(["#" * (@x + width)] * @y + @rows.map { |row| "#" * @x + row.tr("^0", ".").tr("0", "#") })
    @rows.each_with_index do |row, j|
      row.each_char.with_index do |c, i|
        x, y = @x + i, @y + j
        next if c == "0"
        STEP.each_key do |d|
          ledge = open?(x, y, d) && tile(x + STEP[d][0], y + STEP[d][1]) == "L"
          map.place_ledge(x + STEP[d][0], y + STEP[d][1], d) if ledge
          map.block_step(x, y, d) unless open?(x, y, d)
        end
      end
    end
  end
end
