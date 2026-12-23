# Castillo Avalon's next step for the puzzle assist (avalon_castle.rb declares the castle): the carpets, cracks and gates
# part each floor into rooms, and the shortest way over them, with the disguise worn, says which statue to press or
# mouse hole to go through next, or that a lit torch or the way up can be walked to already.
module PokeAccess
  module RevivalAvalonSteps
    # Map => its rooms as [[x0, x1, y0, y1], the events that bound it or stand in it]; a tile's room is the first that
    # holds it, a small one before the one its box overlaps, unless it is on one of those that part them.
    ROOMS = {
      203 => [[[54, 57, 45, 49], [26, 28, 30, 32]], [[56, 69, 12, 17], [22, 24]], [[10, 14, 20, 23], [3]],
              [[10, 23, 14, 22], [3, 4, 5]], [[28, 39, 14, 22], [11, 55]], [[56, 60, 19, 25], [20, 21, 22]],
              [[35, 40, 24, 38], [9, 10, 11, 12, 13]], [[19, 23, 25, 29], [2, 4, 8]], [[42, 43, 26, 34], [13, 16, 19]],
              [[45, 70, 26, 49], [16, 20, 30, 32, 41, 56, 57]], [[19, 27, 30, 34], [6, 8, 18]],
              [[31, 33, 30, 34], [7, 9, 15]], [[35, 39, 40, 44], [12, 14, 17]], [[8, 18, 43, 51], [23, 42]],
              [[20, 26, 43, 51], [36, 42, 43]], [[28, 30, 46, 51], [33, 36, 38]], [[33, 39, 46, 52], [17, 33, 34, 37]],
              [[35, 39, 55, 64], [34, 39, 44]], [[42, 43, 59, 64], [35, 40, 44]], [[45, 48, 59, 64], [31, 40]],
              [[50, 54, 59, 64], [27, 29, 31]]],
      204 => [[[10, 14, 8, 10], [40, 56]], [[10, 14, 13, 16], [38, 39, 40]], [[54, 60, 22, 27], [23, 26, 27, 31, 33]],
              [[5, 8, 26, 30], [34, 35, 37]], [[30, 34, 26, 29], [1, 16, 22]], [[55, 59, 29, 32], [6, 11, 23]],
              [[30, 40, 32, 42], [1, 2, 3, 14, 20]], [[26, 27, 34, 38], [3, 15, 18]],
              [[47, 60, 34, 42], [5, 6, 7, 9, 21]], [[42, 45, 36, 40], [7, 8, 20]], [[62, 64, 36, 40], [4, 12, 21]],
              [[67, 71, 36, 43], [4, 13, 24]], [[50, 54, 44, 50], [5, 10, 25]], [[34, 39, 45, 53], [2, 17, 19]],
              [[67, 71, 45, 48], [24]], [[40, 59, 51, 70], [25, 29]], [[7, 16, 53, 57], [36, 55]],
              [[34, 38, 66, 70], [28, 29, 30, 32]], [[10, 75, 8, 70], [18, 19, 22, 26, 27, 28, 34, 38, 57, 58, 59, 60]]]
    }
    # Map => { mouse hole => the one it leads to }.
    HOLE_ENDS = { 203 => { 15 => 18, 18 => 15, 26 => 27, 27 => 26 }, 204 => { 32 => 33, 33 => 32, 35 => 36, 36 => 35 } }
    ZUBAT = 247
    RATICATE = 248
    GASTLY = 249
    # The castle's top floor.
    TOP = 217

    # Whether the player has been up to the top floor.
    def self.done?
      ($PokemonGlobal.visitedMaps[TOP] rescue false) ? true : false
    end

    # The disguise worn, by its switch, or nil.
    def self.worn
      [ZUBAT, RATICATE, GASTLY].find { |sw| $game_switches[sw] }
    end

    # The event to go to next from where the player stands: a statue or a mouse hole, or, with none needed first, the
    # nearest lit torch or, all three out, the way up; nil once done or off the castle.
    def self.event_id
      rooms = ROOMS[$game_map.map_id]
      return nil if rooms.nil? || done?
      goals = goals_now
      queue = rooms_at(rooms, $game_player.x, $game_player.y).map { |room| [room, worn, nil] }
      seen = {}
      until queue.empty?
        room, dis, first = queue.shift
        next if seen[[room, dis]]
        seen[[room, dis]] = true
        goal = goals.find { |id| rooms[room][1].include?(id) }
        return first || goal if goal
        rooms[room][1].each do |id|
          to = past(rooms, room, dis, id)
          queue.push([to[0], to[1], first || (to[2] ? id : nil)]) if to
        end
      end
      nil
    end

    # This floor's torches still lit or, with none, the way up's events.
    def self.goals_now
      map = $game_map.map_id
      lit = RevivalAvalon::TORCHES[map].keys.reject { |id| $game_switches[RevivalAvalon::TORCHES[map][id]] }
      lit.empty? ? RevivalAvalon::DOORS[map][0] : lit
    end

    # The rooms a tile belongs to: on a carpet, a crack or a gate, the ones it parts, else its own.
    def self.rooms_at(rooms, x, y)
      map = $game_map.map_id
      on = PokeAccess::World::Events.at(x, y).map { |r| r.ev.id }.find { |id| edges(map).include?(id) }
      return (0...rooms.length).select { |i| rooms[i][1].include?(on) } if on
      own = rooms.index { |box, _ids| x >= box[0] && x <= box[1] && y >= box[2] && y <= box[3] }
      own ? [own] : []
    end

    # The events that part a floor's rooms: its carpets, cracks and gates.
    def self.edges(map)
      [RevivalAvalon::STRIPS[map], RevivalAvalon::CRACKS[map], RevivalAvalon::GATES[map]].flatten
    end

    # Where event id takes someone in a room with a disguise on, as [room, disguise, whether they have to press it]; nil
    # for what they cannot cross or use.
    def self.past(rooms, room, dis, id)
      map = $game_map.map_id
      statue = RevivalAvalon::PEDESTALS[map].find { |_sw, ids| ids.include?(id) }
      return [room, statue[0], true] if statue
      if HOLE_ENDS[map][id]
        return nil unless dis == RATICATE
        return [rooms.index { |_box, ids| ids.include?(HOLE_ENDS[map][id]) }, dis, true]
      end
      carpet = RevivalAvalon::STRIPS[map].include?(id)
      open = carpet || (dis == ZUBAT && RevivalAvalon::CRACKS[map].include?(id)) ||
             (dis == GASTLY && RevivalAvalon::GATES[map].include?(id))
      beyond = open && (0...rooms.length).find { |i| i != room && rooms[i][1].include?(id) }
      beyond ? [beyond, carpet ? nil : dis, false] : nil
    end

    # The next step as said, or nil when there is none.
    def self.text
      id = event_id
      id && PokeAccess::I18n.t(:rv_avalon_next, :what => what(id))
    end

    # What the next step's event is.
    def self.what(id)
      map = $game_map.map_id
      return PokeAccess::I18n.t(:rv_avalon_hole) if HOLE_ENDS[map][id]
      return PokeAccess::I18n.t(:rv_avalon_torch_lit) if RevivalAvalon::TORCHES[map][id]
      RevivalAvalon.pedestal_name($game_map.events[id]) || PokeAccess::I18n.t(:rv_avalon_way_open)
    end

    # The tile of the next step's event.
    def self.place
      ev = $game_map.events[event_id]
      ev && [ev.x, ev.y]
    end
  end
end
