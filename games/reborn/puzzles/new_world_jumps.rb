# The New World maps of the legendary quests (825, 834, 836, 837, 838) and Chrysolia Deepwoods (840): jump tiles as in
# Obsidia Slums, two tiles the way the player faces, but some stand only while a switch or a count holds and the Arceus
# hall's move with its statues, so each tile is read by its live page. The routes hop them.
module PokeAccess
  module RebornNewWorldJumps
    MAPS = [825, 834, 836, 837, 838, 840]

    # The jump tiles standing now, {[x, y] => {facing => [dx, dy]}}, read once a frame from each event's live page.
    def self.table
      key = [$game_map.map_id, PokeAccess::World::Epoch.frame]
      return @table[1] if @table && @table[0] == key
      links = PokeAccess::World::Mechanics::Links
      out = {}
      ($game_map.events || {}).each_value do |ev|
        pg = links.pages(ev).reverse.find { |p| links.holds?(p.condition, ev, {}) }
        next unless pg && pg.trigger == 1
        jumps = PokeAccess::RebornJumpTiles.jumps_of(pg.list || [])
        out[[ev.x, ev.y]] = jumps unless jumps.empty?
      end
      @table = [key, out]
      out
    end

    # Drops what was read.
    def self.forget; @table = nil; end
  end
end

PokeAccess::World::Epoch.on(:map) { PokeAccess::RebornNewWorldJumps.forget }

PokeAccess::Game.define("reborn") do
  nw = PokeAccess::RebornNewWorldJumps
  jumps = PokeAccess::RebornJumpTiles
  terrain_exit(:maps => nw::MAPS, :tiles => lambda { |x, y| jumps.from?(x, y, nw.table) }) do |x, y, dir|
    jumps.hop(x, y, dir[2], nw.table)
  end
end
