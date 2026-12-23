# A map split the way RMXP splits it: Game_Map#passable? answers for one side of a tile and the player's move asks
# it of both tiles, which the grid stub cannot (a shore). Rows: '#' wall, '.' floor, '~' water (terrain 7), 'D' deep
# water (terrain 5), ']' floor closed on its right side, 'g' tall grass (terrain 10, no riding onto it), 'V' a
# waterfall's crest (terrain 9, surfable), 'W' the fall (terrain 8, only climbed or dropped), '%' a rock laid over
# water (terrain 7 below it, never passable), '}' water closed on its right side (terrain 7), '=' floor of terrain 30,
# 'n' a neutral tile (terrain 13), 's' water shallow enough to walk (terrain 7), '@' the start.
class TileWorld
  attr_accessor :map_id, :events, :width, :height

  TAGS = { "~" => 7, "D" => 5, "g" => 10, "V" => 9, "W" => 8, "%" => 7, "}" => 7, "=" => 30, "n" => 13,
           "s" => 7 }

  # The map's tile ids, none of them a bridge's, so it reads as a map without bridges (World::Terrain): on the ground
  # layer one per terrain tag, so the tag follows the tiles as in every engine; all 0 with no world.
  class Data
    def initialize(world = nil); @world = world; end
    def [](x, y, layer); (@world && layer == 0) ? 1 + (TAGS[@world.cell(x, y)] || 0) : 0; end
  end

  def initialize(rows, map_id = 900)
    @rows = rows
    @map_id = map_id
    @events = {}
    @terrain_tags = {}
    @height = rows.length
    @width = rows.map { |r| r.length }.max
    rows.each_index do |y|
      x = rows[y].index("@")
      @start = [x, y] if x
    end
  end

  # Where the '@' stood.
  def start; @start; end

  def data; @data ||= Data.new(self); end

  def cell(x, y); (y >= 0 && x >= 0 && @rows[y] && x < @rows[y].length) ? @rows[y][x, 1] : "#"; end
  def valid?(x, y); x >= 0 && y >= 0 && x < @width && y < @height; end
  def water?(x, y); c = cell(x, y); c == "~" || c == "D" || c == "V" || c == "}"; end
  def terrain_tag(x, y, *_); TAGS[cell(x, y)] || 0; end
  def counter?(_x, _y); false; end
  def passable?(x, y, d = 0, _self_event = nil)
    c = cell(x, y)
    valid?(x, y) && c != "#" && c != "W" && c != "%" && !((c == "]" || c == "}") && d == 6)
  end
end

# A TileWorld whose 'B' is water with a bridge over it, which the engine tells as the bridge from up on one.
class BridgedWorld < TileWorld
  BRIDGE = 16
  class Layers < TileWorld::Data
    def [](x, y, layer)
      return super unless @world.cell(x, y) == "B"
      layer == 0 ? 8 : (layer == 2 ? BRIDGE : 0)
    end
  end

  def initialize(rows, id = 901); super; @terrain_tags = { BRIDGE => 15 }; end
  def data; @data ||= Layers.new(self); end
  def water?(x, y); cell(x, y) == "B" || super; end
  def terrain_tag(x, y, *_); cell(x, y) == "B" ? ($PokemonGlobal.bridge > 0 ? 15 : 7) : super; end
end

# A TileWorld whose passages leave its falls open, as the maps without a crest have them.
class OpenFallsWorld < TileWorld
  def passable?(x, y, d = 0, _self_event = nil); cell(x, y) == "W" ? true : super; end
end

# The player on a TileWorld: a move needs both tiles open, water only afloat, and no bike onto tall grass.
class TileWorldPlayer
  attr_accessor :x, :y, :through, :direction

  def initialize(x, y); @x = x; @y = y; @direction = 2; end
  def moving?; false; end
  def jumping?; false; end

  def passable?(x, y, d)
    nx = x + (d == 6 ? 1 : (d == 4 ? -1 : 0)); ny = y + (d == 2 ? 1 : (d == 8 ? -1 : 0))
    m = $game_map
    return false unless m.valid?(nx, ny) && m.passable?(x, y, d, self) && m.passable?(nx, ny, 10 - d, self)
    return false if m.events.values.any? { |e| e.x == nx && e.y == ny && e.respond_to?(:blocking) && e.blocking && !e.through }
    return false if ($PokemonGlobal.bicycle rescue false) && m.cell(nx, ny) == "g"
    return true if ($PokemonGlobal.surfing rescue false)
    !m.water?(nx, ny)
  end
end

# Runs a block on a map drawn as rows of characters.
module TileWorldHelpers
  # What the passability reads of $PokemonGlobal.
  Vehicle = Struct.new(:surfing, :diving, :bicycle, :bridge)

  # Where one press toward d from (x,y) takes the player, afloat or on foot, as [x, y], or nil.
  def pressed(x, y, d, afloat)
    global = $PokemonGlobal
    $PokemonGlobal = Vehicle.new(afloat, false, false, 0)
    PokeAccess::World::Epoch.dirty!
    moves = PokeAccess::Routes::Moves
    s = PokeAccess::Pathfinder.searching { moves.step(x, y, 0, PokeAccess::Routes::DIR_OF[d], moves::LEDGE) }
    s && [s.x, s.y]
  ensure
    $PokemonGlobal = global
  end

  # Runs a block on a TileWorld (or another kind of one) made from rows, with its player at the '@', putting the real map
  # and player back.
  def with_tile_world(rows, kind = TileWorld)
    old_map = $game_map; old_pl = $game_player
    world = kind.new(rows)
    $game_map = world
    $game_player = TileWorldPlayer.new(world.start[0], world.start[1])
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
    yield world
  ensure
    $game_map = old_map; $game_player = old_pl
    PokeAccess::Pathfinder.invalidate_cache(true)
    PokeAccess::World::Epoch.touch(:tiles)
  end
end
