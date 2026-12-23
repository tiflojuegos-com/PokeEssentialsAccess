# Tectonic's pushing ground (SlideMovement.rb): a step onto water with a way of its own carries the player on, tile by
# tile, to the first that does not push (pbPushedByTiles); one whose way is shut holds them for good, so no route takes
# it. A waterfall, or the conveyor south, entered from any side lets the player down it (pbDescendWaterfall): so no fall is
# ever climbed, and core's own rule, a surfer's going down alone, does not tell them. The wind tiles push alike while the
# wind is strong, which in the Mirror Maze is always; elsewhere it comes and goes and the routes cross them. There it
# blows over ice too, and takes a player who slides through it: that map's ice is played here, with its wind, and only
# said as ice. The free camera names each and its way. Some currents are events that change their tile; the game reads a
# tile's terrain off the events there first (Game_Map#terrain_tag), and the mod's, kept by the map's tiles alone, is read
# past them.
module PokeAccess
  module TecCurrents
    # Terrain tag => the direction code it pushes to: the water's, read as the tile's terrain, and the wind's, a tag the
    # game leaves out of it (ignore_passability), read off the map's layers.
    WATER = { 35 => 8, 36 => 2, 37 => 6, 38 => 4 }
    WIND = { 40 => 8, 41 => 2, 42 => 6, 43 => 4 }
    GALE = 404
    # The conveyor's tag (SouthConveyor).
    SOUTH = 30
    @turning = nil

    # The map's own terrain on a tile, as terrain_tag reads it with no event there; no ice in the Mirror Maze.
    def self.ground(x, y, count_bridge)
      t = tag_of(x, y, count_bridge)
      t.ice && $game_map.map_id == GALE ? GameData::TerrainTag.get(:None) : t
    end

    # The tag the map's layers give a tile.
    def self.tag_of(x, y, count_bridge = false)
      map = $game_map
      tags = GameData::TerrainTag
      return tags.get(:None) unless map.valid?(x, y)
      [2, 1, 0].each do |z|
        t = tags.try_get(map.terrain_tags[map.data[x, y, z]])
        next if t.id == :None || t.ignore_passability || (!count_bridge && t.bridge && $PokemonGlobal.bridge == 0)
        return t
      end
      tags.get(:None)
    end

    # True on the Mirror Maze's ice.
    def self.maze_ice?(x, y)
      $game_map.map_id == GALE && tag_of(x, y).ice ? true : false
    end

    # Where a step that arrives on the Mirror Maze's ice or wind facing d ends: the wind's way first, then the slide.
    def self.blown(x, y, d)
      moves = PokeAccess::Routes::Moves
      moves::ARRIVAL_CAP.times do
        way = wind(x, y)
        return [x, y] unless way || maze_ice?(x, y)
        d = way || d
        dd = PokeAccess::DIR_DELTA[d]
        unless PokeAccess::World::Probe.step?(x, y, d) && !moves.obstacle_at?(x + dd[0], y + dd[1])
          return way ? false : [x, y]
        end
        x += dd[0]
        y += dd[1]
      end
      false
    end

    # The current a tile graphic draws, or nil.
    def self.drawn(tile)
      tile.to_i > 0 ? WATER[$game_map.terrain_tags[tile]] : nil
    end

    # The map's events that are a current on some page, by their tile.
    def self.turning
      @turning ||= begin
        out = {}
        $game_map.events.each_value do |ev|
          pages = PokeAccess.ivar(PokeAccess.ivar(ev, :@event), :@pages)
          out[[ev.x, ev.y]] = ev if (pages || []).any? { |pg| drawn(pg.graphic.tile_id) }
        end
        out
      end
    end

    # Forgets the map's events, as another loads.
    def self.forget; @turning = nil; end

    # True on a current of the map's, or one an event draws there on some page.
    def self.water?(x, y)
      WATER.key?(PokeAccess::World::Terrain.number(x, y)) || turning.key?([x, y])
    end

    # The way the wind blows on a tile, or nil.
    def self.wind(x, y)
      map = $game_map
      [2, 1, 0].each do |z|
        d = WIND[map.terrain_tags[map.data[x, y, z]]]
        return d if d
      end
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The way a tile pushes whoever stands on it now, or nil.
    def self.push(x, y)
      ev = turning[[x, y]]
      way = ev && !ev.through ? drawn(ev.tile_id) : nil
      way || WATER[PokeAccess::World::Terrain.number(x, y)]
    end

    # True on a waterfall or the conveyor (slideDownTerrainTag).
    def self.lets_down?(x, y)
      terrain = PokeAccess::World::Terrain
      terrain.falling?(x, y) || terrain.number(x, y) == SOUTH
    end

    # Where a step that arrives on one at (x,y) facing d ends: a tile down unless it already faces down, then past the
    # rest of it, and on with the current below.
    def self.descend(x, y, d)
      y += 1 if d != 2 && PokeAccess::World::Probe.step?(x, y, 2)
      if lets_down?(x, y + 1)
        y += 1
        y += 1 while lets_down?(x, y)
      end
      carry(x, y, 2) || [x, y]
    end

    # Where a step that arrives on (x,y) facing d ends, as an arrival rule answers it: nil off the pushing ground, false
    # where it never lets go; a touch event passed over that takes the player elsewhere decides it.
    def self.carry(x, y, d)
      way = push(x, y)
      return nil unless way
      moves = PokeAccess::Routes::Moves
      steps = 0
      while way
        e = moves.met_sliding(x, y, d)
        return moves.slid_over(x, y, e) if e
        dd = PokeAccess::DIR_DELTA[way]
        steps += 1
        return false if steps > moves::ARRIVAL_CAP || !PokeAccess::World::Probe.step?(x, y, way)
        x += dd[0]
        y += dd[1]
        d = way
        way = push(x, y)
      end
      [x, y]
    end
  end
end

PokeAccess::World::Epoch.on(:map) { PokeAccess::TecCurrents.forget }

PokeAccess::Game.define("tectonic") do
  cur = PokeAccess::TecCurrents
  wet = lambda { |x, y| cur.water?(x, y) }
  windy = lambda { |x, y| !cur.wind(x, y).nil? }
  override("PokeAccess::World::Engine", :terrain_tag) { |_mod, _original, args| cur.ground(args[0], args[1], args[2]) }
  terrain_rule(:tiles => wet) { |x, y, d| cur.carry(x, y, d) }
  terrain_rule(:kinds => [:waterfall, :waterfall_crest], :tags => [cur::SOUTH]) { |x, y, d| cur.descend(x, y, d) }
  terrain_rule(:maps => [cur::GALE], :tiles => lambda { |x, y| windy.call(x, y) || cur.maze_ice?(x, y) }) do |x, y, d|
    cur.blown(x, y, d)
  end
  PokeAccess::World::Terrain.label_rule { |x, y| cur.maze_ice?(x, y) ? :surf_ice : nil }
  camera_tile(:tiles => wet) do |x, y|
    way = cur.push(x, y)
    way ? PokeAccess::I18n.t(:solar_current, :dir => PokeAccess::Routes::Text.dir(way)) : nil
  end
  camera_tile(:tiles => windy) do |x, y|
    PokeAccess::I18n.t(:tec_wind, :dir => PokeAccess::Routes::Text.dir(cur.wind(x, y)))
  end
end
