require File.expand_path("tile_world", File.dirname(__FILE__))

# A TileWorld drawn from a game's own map, side by side: '#' shut, '.' floor, 'i' ice (terrain 12); a tile open on some
# sides only is the hex digit of them (down 1, left 2, right 4, up 8), or for ice the letter that many past 'F' ('T': all
# but down).
class SideWorld < TileWorld
  ICE = 12
  SIDES = { 2 => 1, 4 => 2, 6 => 4, 8 => 8 }

  # The tile ids, ice with one of its own.
  class IceData < TileWorld::Data
    def [](x, y, layer); layer == 0 && @world && @world.ice?(x, y) ? 1 + ICE : super; end
  end

  def data; @data ||= IceData.new(self); end
  def terrain_tag(x, y, *_); ice?(x, y) ? ICE : super; end
  def ice?(x, y); c = cell(x, y); c == "i" || (c >= "G" && c <= "U"); end

  # The open sides of (x, y) as a mask, 15 for every side, 0 for none.
  def sides(x, y)
    c = cell(x, y)
    return 0 if c == "#" || !valid?(x, y)
    return c.to_i(16) if c =~ /\A[1-9A-E]\z/
    return c.ord - 70 if c >= "G" && c <= "U"
    15
  end

  # Ice is no ground for anyone but the player, as the engines have it.
  def passable?(x, y, d = 0, self_event = nil)
    return false if ice?(x, y) && !self_event.equal?($game_player)
    SIDES[d] ? (sides(x, y) & SIDES[d]) != 0 : sides(x, y) > 0
  end
end
