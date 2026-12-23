# Regice's and Hoopa's ways (MysticalWarps.rb): Mirror Tundra (map 383), Mirror Crevasse (380), Endless Ice (378),
# Glacial Labyrinth (379), Frozen Lake (403) and Mirror Maze (404).
# A glowing crystal (an event named crystalglow) used from beside it sends the player to the twin event its script
# names, beside it on the mirrored side: same row, left and right swapped. A mystical warp (a solid tile used with the
# action button) moves the player by a fixed offset, given in its script or as one of the labyrinth's LABYRINTH_WARP
# constants: from one copy of the maze to the same tile of another. With the puzzle assist the routes cross both: each is
# an assisted step, the action button facing it, that lands where the game puts the player from that very tile.
#
# A crystal reservoir turns on the climbs, which the game's own passability lets the player walk up with the Climbing
# Gear. Where the way stops until one is used, the assist says which: the Crevasse's lowest one opens its two mazes,
# Endless Ice and the Glacial Labyrinth, each coming out by another of its three, and both of those are needed to go on
# up; the Lake's first leads to Regice, and its other is the only way back from the Mirror Maze, which cannot be left
# before its own is used.
module PokeAccess
  module TecMirrors
    MAPS = [383, 404, 379]
    TUNDRA = 383
    CREVASSE = 380
    ICE = 378
    LABYRINTH = 379
    LAKE = 403
    MAZE = 404
    # The Crevasse's reservoirs, the lowest, the east's and the west's, and the tiles each of the last two is reached on.
    LOW = 17
    EAST = 18
    WEST = 21
    EAST_SIDE = [[36, 42, 14, 23], [35, 38, 18, 26]]
    WEST_SIDE = [[22, 28, 14, 23], [26, 29, 18, 26]]
    # The Lake's reservoirs, and the tiles the Mirror Maze comes out on.
    LAKE_FIRST = 8
    LAKE_BACK = 10
    LAKE_LANDING = [[40, 52, 10, 19], [39, 39, 10, 13]]
    MAZE_RESERVOIR = 9
    TWIN = /mirroredTeleportToEvent\((\d+)\)/
    OFFSET = /mysticalOffsetWarp\(\s*(-?\d+)\s*,\s*(-?\d+)\s*\)/
    NAMED = /mysticalOffsetWarp\(\s*([A-Z_0-9]+)\s*\)/
    @scripts = {}

    # True once a reservoir has been used.
    def self.used?(map, id)
      $game_self_switches[[map, id, "A"]] ? true : false
    end

    # True while the puzzle assist is on, a reservoir is still to be used and the player stands on one of the rects, if
    # any is given.
    def self.due?(map, id, rects = nil)
      return false if used?(map, id) || !PokeAccess::Puzzles.assist?
      x = $game_player.x
      y = $game_player.y
      rects.nil? || rects.any? { |x0, x1, y0, y1| x >= x0 && x <= x1 && y >= y0 && y <= y1 }
    end

    # True once the player has been to the Mirror Crevasse.
    def self.crossed?
      $PokemonGlobal.visitedMaps[CREVASSE] ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The script text of an event's page, its lines joined.
    def self.script(ev)
      key = [$game_map.map_id, ev.id]
      @scripts[key] ||= begin
        list = PokeAccess.ivar(ev, :@list)
        lines = (list || []).map { |c| [355, 655].include?((c.code rescue 0)) ? c.parameters[0].to_s : nil }
        lines.compact.join("\n")
      end
    end

    # The tiles a mystical warp moves the player by, [dx, dy], or nil.
    def self.offset(ev)
      text = script(ev)
      return [$1.to_i, $2.to_i] if text =~ OFFSET
      return nil unless text =~ NAMED
      value = PokeAccess.const_at($1)
      value.is_a?(Array) && value.length == 2 ? value.map { |v| v.to_i } : nil
    end

    # A glowing crystal's name: the crystal and, with the puzzle assist, how far its twin lies to which side.
    def self.crystal_label(ev)
      return :tec_mirror_crystal unless PokeAccess::Puzzles.assist? && script(ev) =~ TWIN
      twin = ($game_map.events[$1.to_i] rescue nil)
      return :tec_mirror_crystal unless twin
      dx = twin.x - ev.x
      return :tec_mirror_twin_here if dx == 0
      [dx > 0 ? :tec_mirror_twin_right : :tec_mirror_twin_left, { :n => dx.abs }]
    end

    # A mystical warp's name: the warp and, with the puzzle assist, how far it moves the player.
    def self.warp_label(ev)
      move = PokeAccess::Puzzles.assist? ? offset(ev) : nil
      return PokeAccess::I18n.t(:tec_warp) unless move
      parts = [PokeAccess::I18n.t(:tec_warp)]
      parts.push(PokeAccess::I18n.t(move[1] > 0 ? :tec_warp_down : :tec_warp_up, :n => move[1].abs)) if move[1] != 0
      parts.push(PokeAccess::I18n.t(move[0] > 0 ? :tec_warp_right : :tec_warp_left, :n => move[0].abs)) if move[0] != 0
      parts.join(", ")
    end

    # The crystal or mystical warp on a tile of this map, or nil.
    def self.portal_at(x, y)
      @portals ||= {}
      @portals[$game_map.map_id] ||= begin
        at = {}
        $game_map.events.each_value { |ev| at[[ev.x, ev.y]] = ev if ev.name.to_s =~ /\Acrystalglow\z|Mystical warp/ }
        at
      end
      @portals[$game_map.map_id][[x, y]]
    end

    # Where using the portal ev from (x, y) puts the player, or nil: beside the twin, mirrored, for a crystal; the
    # tile so many away for a warp.
    def self.landing(ev, x, y)
      if script(ev) =~ TWIN
        twin = ($game_map.events[$1.to_i] rescue nil)
        return twin ? [twin.x - (x - ev.x), twin.y + (y - ev.y)] : nil
      end
      move = offset(ev)
      move ? [x + move[0], y + move[1]] : nil
    end

    # The assisted step from (x, y) facing a portal: the action button, landing where the game puts the player.
    def self.step(x, y, dir, lvl)
      ev = portal_at(x + dir[0], y + dir[1])
      to = ev ? landing(ev, x, y) : nil
      return nil unless to
      PokeAccess::Routes::Moves::Step.new(to[0], to[1], lvl, 1, { :kind => :act, :face => dir[2], :x => x, :y => y },
                                          false, true)
    end

    # Forgets the scripts and portals read, as another map loads.
    def self.forget
      @scripts = {}
      @portals = {}
    end
  end
end

PokeAccess::World::Epoch.on(:map) { PokeAccess::TecMirrors.forget }

PokeAccess::Game.define("tectonic") do
  mi = PokeAccess::TecMirrors
  portal = lambda { |x, y| !mi.portal_at(x, y).nil? }
  assisted_step(:maps => mi::MAPS, :assist => true, :front_tiles => portal) { |x, y, dir, lvl| mi.step(x, y, dir, lvl) }
  crystals = [:tec_mirror_reservoir_hint, :tec_mirror_exit_hint]
  mechanic(:state, mi::MAPS, :part => :names) do
    auto
    name(/\Acrystalglow\z/, lambda { |ev| mi.crystal_label(ev) })
    name(/Mystical warp/, lambda { |ev| mi.warp_label(ev) })
  end
  mechanic(:state, mi::TUNDRA) do
    auto
    phase lambda { PokeAccess::Puzzles.assist? && !mi.crossed? }, :quiet => true, :hint => :tec_mirror_hint,
          :hidden => right_way(8)
    solved { mi.crossed? }
  end
  mechanic(:state, mi::CREVASSE) do
    auto
    phase lambda { mi.due?(mi::CREVASSE, mi::LOW) }, :quiet => true, :hint => crystals[0], :hidden => right_way(mi::LOW)
    phase lambda { mi.due?(mi::CREVASSE, mi::EAST, mi::EAST_SIDE) }, :quiet => true, :hint => crystals[0],
          :hidden => right_way(mi::EAST)
    phase lambda { mi.due?(mi::CREVASSE, mi::WEST, mi::WEST_SIDE) }, :quiet => true, :hint => crystals[0],
          :hidden => right_way(mi::WEST)
    phase lambda { mi.due?(mi::CREVASSE, mi::EAST) }, :quiet => true, :hint => crystals[1], :hidden => right_way(14)
    phase lambda { mi.due?(mi::CREVASSE, mi::WEST) }, :quiet => true, :hint => crystals[1], :hidden => right_way(11)
    solved { mi.used?(mi::CREVASSE, mi::EAST) && mi.used?(mi::CREVASSE, mi::WEST) }
  end
  { mi::LABYRINTH => [mi::EAST, [18, 21, 22, 66]], mi::ICE => [mi::WEST, [15]] }.each do |map, (reservoir, doors)|
    mechanic(:state, map) do
      auto
      phase lambda { mi.due?(mi::CREVASSE, reservoir) }, :quiet => true, :hint => crystals[1], :hidden => right_way(*doors)
      solved { mi.used?(mi::CREVASSE, reservoir) }
    end
  end
  mechanic(:state, mi::LAKE) do
    auto
    phase lambda { mi.due?(mi::LAKE, mi::LAKE_BACK, mi::LAKE_LANDING) }, :quiet => true, :hint => crystals[0],
          :hidden => right_way(mi::LAKE_BACK)
    phase lambda { mi.due?(mi::LAKE, mi::LAKE_FIRST) }, :quiet => true, :hint => crystals[0],
          :hidden => right_way(mi::LAKE_FIRST)
    solved { mi.used?(mi::LAKE, mi::LAKE_BACK) }
  end
  mechanic(:state, mi::MAZE) do
    auto
    phase lambda { mi.due?(mi::MAZE, mi::MAZE_RESERVOIR) }, :quiet => true, :hint => crystals[0],
          :hidden => right_way(mi::MAZE_RESERVOIR)
    solved { mi.used?(mi::MAZE, mi::MAZE_RESERVOIR) }
  end
end
