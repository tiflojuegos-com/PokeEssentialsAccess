# The assist's way across a place of several rooms or maps, as rows of [map, box, events]: the events that go on from the
# ground in the box [x0, x1, y0, y1] of that map (nil: all of it).
module PokeAccess
  module CNWays
    # The events that go on from the player's tile, by the first row that holds it; none off every row.
    def self.on(rows)
      m = $game_map.map_id
      x = $game_player.x
      y = $game_player.y
      row = rows.find { |map, b, _ids| map == m && (b.nil? || (x >= b[0] && x <= b[1] && y >= b[2] && y <= b[3])) }
      row ? row[2] : []
    end

    # Every event the rows name on a map.
    def self.events(rows, map)
      rows.select { |m, _b, _ids| m == map }.map { |_m, _b, ids| ids }.flatten.uniq
    end

    # A hint closed by where the step that follows is listed: key, with its values if any.
    def self.hint(key, values = nil)
      PokeAccess.sentences([PokeAccess::I18n.t(key, values), PokeAccess::I18n.t(:puzzle_right_way_hint)])
    end
  end
end
