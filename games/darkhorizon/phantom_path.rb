module PokeAccess
  # Dark Horizon's Phantom Path (PhantomPath, kept in a game variable by the map's events): a path of tiles lights up one
  # by one and fades, and the player walks it from memory, a step off it dropping them back at the start; on a later
  # visit it stays lit, and a step off still drops them. The lit path is said as the presses that walk it from where the
  # player stands, and on its map the info key says the presses left, or the way back for who sets out from the north.
  # Routes keep to the path: it is lit on the only tile that leads onto it. Before that only the assist tells any of it.
  module DHPhantomPath
    # The game variable the map's events keep the puzzle in (PhantomPath::CURRENT_PHANTOM_PATH).
    VARIABLE = 90
    MAP = 112
    # The event that lights the path, erased once it has, and the switch of a path already walked, which stays lit.
    LIGHT = 88
    WALKED = 215
    # The rows and columns of the grid the path crosses, as the map's events give them to PhantomPath, and the row of the
    # north shore as wide as it: the one by the door is narrower.
    COLUMNS = (5..13)
    ROWS = (7..15)
    NORTH_ROW = 6

    # The presses that walk tiles in order from (x, y), as direction codes: a tile out of line with the one before
    # costs the presses across, then along.
    def self.presses(x, y, tiles)
      out = []
      tiles.each do |tx, ty|
        dx = tx - x
        dy = ty - y
        dx.abs.times { out.push(dx > 0 ? 6 : 4) }
        dy.abs.times { out.push(dy > 0 ? 2 : 8) }
        x = tx
        y = ty
      end
      out
    end

    # The presses as legs ("3 up, 2 right"), or nil without any.
    def self.route_text(x, y, tiles)
      legs = PokeAccess::Routes::Text.legs(presses(x, y, tiles))
      return nil if legs.empty?
      legs.map { |l| PokeAccess::Routes::Text.leg(l[0], l[1]) }.join(", ")
    end

    # Keeps which shore the player sets out from, while they stand on one: true for the north one.
    def self.from_north?
      y = $game_player.y
      @from_north = y < ROWS.first unless ROWS.include?(y)
      @from_north ? true : false
    end

    # The tiles left toward the far shore from where the player stands: those past the path tile under them, else the
    # whole path, from the north shore after the walk along its wide row.
    def self.left(path)
      north = from_north?
      tiles = north ? path.getPathTiles.reverse : path.getPathTiles
      at = tiles.rindex([$game_player.x, $game_player.y])
      return tiles[(at + 1)..-1] if at
      north ? [[$game_player.x, NORTH_ROW], [tiles[0][0], NORTH_ROW]].concat(tiles) : tiles
    end

    # True on a tile of the grid that is none of the path's: a step there drops the player.
    def self.drop?(x, y)
      return false unless COLUMNS.include?(x) && ROWS.include?(y)
      path = known
      !path.nil? && !path.getPathTiles.include?([x, y])
    end

    # Drops what the routes keep of the map, whose way across is another with each new path.
    def self.forget_routes; PokeAccess::World::Epoch.touch(:tiles); end

    # As the path lights up: the presses that walk it from where the player stands, queued.
    def self.shown(path)
      @shown = path
      forget_routes
      text = route_text($game_player.x, $game_player.y, left(path))
      PokeAccess.speak(PokeAccess::I18n.t(:dh_phantom_shown, :route => text), false) if text
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The puzzle of the map the player stands on, or nil: the one its events keep, on the map PhantomPath names.
    def self.current
      path = $game_variables ? $game_variables[VARIABLE] : nil
      return nil unless path.respond_to?(:getPathTiles)
      maps = PokeAccess.const_at("PhantomPath::PHANTOM_PATHS") || []
      maps.any? { |m| m[0] == $game_map.map_id } ? path : nil
    end

    # The puzzle once its path can be told: with the assist, or as the game has lit it.
    def self.known
      path = current
      path if path && (PokeAccess::Puzzles.assist? || $game_switches[WALKED] || path.equal?(@shown) || lit?)
    end

    # Whether the event that lights the path has, in a saved game too.
    def self.lit?
      ev = $game_map.events[LIGHT]
      ev && PokeAccess.ivar(ev, :@erased) ? true : false
    end

    # The info key on the puzzle's map: the presses left to the path's end, the way back for who sets out from the
    # north, or that the player stands on its last tile.
    def self.info
      path = known
      return nil unless path
      text = route_text($game_player.x, $game_player.y, left(path))
      return PokeAccess::I18n.t(:dh_phantom_end) unless text
      PokeAccess::I18n.t(from_north? ? :dh_phantom_back : :dh_phantom_left, :route => text)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  phantom = PokeAccess::DHPhantomPath
  terrain_rule(:maps => [phantom::MAP]) { |x, y, _d| phantom.drop?(x, y) ? false : nil }
  after("PhantomPath", :initialize) { |_path, _r, _a| phantom.forget_routes }
  # Asked on every step of the map: the shore the player leaves is kept from there.
  after("PhantomPath", :getPlayerOnGameArea?) { |_path, _r, _a| phantom.from_north? }

  # pbShowPathRoute lights the path tile by tile, then hides it; pbShowPathRouteDone keeps it lit on a later visit.
  [:pbShowPathRoute, :pbShowPathRouteDone].each do |meth|
    before("PhantomPath", meth) { |path, _a| phantom.shown(path) }
  end
end
