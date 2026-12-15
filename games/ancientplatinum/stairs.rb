# Ancient Platinum's stairs and ladders between the floors one map draws (Veilstone Gym, Iron Island, Wayward Cave): a
# touch page steps the player into the wall, transfers them within the map onto or beside the ladder or stair of the
# other floor and walks them on two tiles, up for a stair and back for a ladder; switches 90 and 91 keep the one they
# land on or walk over from firing. The transfer alone lands a ladder in the wall, so the routes take each as a warp to
# the tile that walk ends on. A latch left on (Veilstone Gym's walk does not cross the ladder it lands on) only makes
# the next touch clear it, so the warp past it stands: the touch after it goes.
module PokeAccess
  module APStairs
    TRANSFER = 201
    MOVE_ROUTE = 209
    SWITCHES = 121
    PLAYER = -1
    # The switches a stair or ladder sets so the one it lands on or walks over does not fire.
    LATCHES = [90, 91]
    # Commands that may stand between the transfer and the walk after it: a sound, a wait, a comment.
    BETWEEN = [250, 106, 108]
    STEPS = { 1 => 2, 2 => 4, 3 => 6, 4 => 8 }
    TURNS = { 16 => 2, 17 => 4, 18 => 6, 19 => 8 }
    FORWARD = 12
    BACKWARD = 13

    # The warp touching ev makes, as [:warp, x, y] on the tile the walk after its transfer within the map ends, the one
    # past a latch left on included; nil for an event whose live page sets no latch, or does not transfer within the
    # map and walk the player on after it.
    def self.warp(ev)
      return nil unless PokeAccess.ivar(ev, :@trigger) == 1
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array) && list.any? { |c| latch?(c) }
      o = PokeAccess::EventPages.outcome(ev, 2)
      t = (o && o.transfer) || latched_transfer(list)
      return nil unless t && t[1] && t[0] == ($game_map.map_id rescue nil)
      i = list.index { |c| (c.code rescue 0) == TRANSFER && (c.parameters[1, 3] rescue nil) == t }
      return nil if i.nil?
      face = facing_at(list, i)
      route = route_after(list, i)
      return nil if face.nil? || route.nil?
      dx, dy = walked(route, face)
      dx == 0 && dy == 0 ? nil : [:warp, t[1] + dx, t[2] + dy]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The one transfer within the map a page holds, as [map, x, y], while a latch is on and skips it; nil otherwise.
    def self.latched_transfer(list)
      return nil unless LATCHES.any? { |s| $game_switches[s] }
      here = ($game_map.map_id rescue nil)
      found = list.select { |c| (c.code rescue 0) == TRANSFER && c.parameters[0] == 0 && c.parameters[1] == here }
      found.size == 1 ? found[0].parameters[1, 3] : nil
    end

    # True for a Control Switches command on one latch alone.
    def self.latch?(c)
      (c.code rescue 0) == SWITCHES && c.parameters[0] == c.parameters[1] && LATCHES.include?(c.parameters[0])
    end

    # The way the player faces as the transfer at index i runs: the transfer's own direction, else where the routes on
    # the player before it last turned them; nil when nothing says.
    def self.facing_at(list, i)
      d = list[i].parameters[4].to_i
      return d if d > 0
      face = nil
      list[0...i].each do |c|
        next unless c.code == MOVE_ROUTE && c.parameters[0] == PLAYER
        (c.parameters[1].list rescue []).each do |m|
          face = TURNS[m.code] || STEPS[m.code] || face
        end
      end
      face
    end

    # The move route on the player right after index i, past a sound, a wait or a comment; nil for none.
    def self.route_after(list, i)
      list[(i + 1)..-1].each do |c|
        return c.parameters[1] if c.code == MOVE_ROUTE && c.parameters[0] == PLAYER
        return nil unless BETWEEN.include?(c.code)
      end
      nil
    end

    # How far a route walks the player who starts it facing face, as [dx, dy].
    def self.walked(route, face)
      dx = 0
      dy = 0
      (route.list rescue []).each do |m|
        d = STEPS[m.code] || (m.code == FORWARD ? face : nil) || (m.code == BACKWARD ? 10 - face : nil)
        if d
          dx += PokeAccess::DIR_DELTA[d][0]
          dy += PokeAccess::DIR_DELTA[d][1]
          face = d unless m.code == BACKWARD
        end
        face = TURNS[m.code] || face
      end
      [dx, dy]
    end
  end
end

PokeAccess::Routes::Effects.touch_source { |ev| PokeAccess::APStairs.warp(ev) }
