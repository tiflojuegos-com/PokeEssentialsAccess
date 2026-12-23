# Kazan Mountain (maps 123, 126, 127, 128 and 130): a step budget like a safari's. VolcanoState holds the steps left, set from
# var 67 by the events that enter each area; the pause menu shows them and the game sends the player back when they run out.
# Its boulder sockets, read by parallel sensors, are named on each map, with the assist the way of the boulder beside the
# player told push by push (a map entered anew has its boulders back), the golden rocks counted as they break, and the
# cracked ice of map 127 named tile by tile, with the fall to map 130 told. With the puzzle assist the routes over the
# ice keep to the way with the fewest whole tiles, the one its hint gives; a cracked tile, a transfer, they never cross.
module PokeAccess
  module KeishouVolcano
    LOW = 15
    MAPS = [123, 126, 127, 128, 130]

    # True while a volcano run is on.
    def self.running?
      (pbInVolcano? rescue false) ? true : false
    end

    # The steps left.
    def self.steps
      pbVolcanoState.stepsV.to_i
    end

    # The info key's line: the steps left, and with the assist a warning when they are few.
    def self.line
      line = PokeAccess::I18n.t(:ks_volcano_steps, :n => steps)
      return line unless PokeAccess::Puzzles.assist? && steps <= LOW
      PokeAccess.sentences([line, PokeAccess::I18n.t(:ks_volcano_low)])
    end

    # The cracked ice before the north stair of map 127: each tile holds one step, its self switch A on once cracked, and a
    # step on a cracked one drops the player to map 130 (the landings in ICE_LANDINGS) with every tile whole again.
    ICE = [14] + (25..34).to_a
    ICE_LANDINGS = [11, 16, 9, 16]
    # The presses of more a whole ice tile counts as for the assisted routes: more than the two the hint's way north
    # takes over the shortest one, which crosses one tile more.
    ICE_COST = 4

    # The name of a tile of the ice field, whole or cracked.
    def self.ice_name(ev)
      $game_self_switches[[127, ev.id, "A"]] ? :ks_o_ice_cracked : :ks_o_ice_thin
    end

    # The id of the ice tile on (x, y) of map 127, or nil.
    def self.ice_at(x, y)
      ICE.find { |id| (ev = $game_map.events[id]) && ev.x == x && ev.y == y }
    end

    # The presses of more a step onto (x, y) costs: ICE_COST on a whole ice tile, nil elsewhere.
    def self.ice_cost(x, y)
      id = ice_at(x, y)
      id && !$game_self_switches[[127, id, "A"]] ? ICE_COST : nil
    end

    # Boulder sockets each read by a sensor, as map => [[sensor, x, y], ...]: the sensor's self switch A is on once the
    # boulder rests there. On 127 either of the sensors 19 and 21 takes the socket (38, 15) and sets the other.
    SOCKETS = {
      123 => [[5, 13, 21], [6, 12, 41], [7, 32, 42]],
      126 => [[22, 23, 34]],
      127 => [[19, 38, 15], [22, 33, 10], [24, 13, 19], [78, 34, 41]],
      128 => [[7, 23, 45]]
    }
    # How near a boulder has to be for its way to be told.
    NEAR = 12

    # The plan of a map's boulders, the first of them to end on to, from their tiles by steps.
    def self.way(rocks, to, steps)
      from = { :x => rocks[0][1], :y => rocks[0][2] }
      KeishouPushPlan.new([:ks_volcano_rock, from.dup.merge!(:to_x => to[0], :to_y => to[1])], rocks, steps, [:ks_volcano_rock_off, from])
    end

    # A step of pushes back over the tiles of the one before, which goes on only while the player walks to where it stands.
    def self.back(x, y, dir, n)
      dx, dy = PokeAccess::DIR_DELTA[dir]
      walks = lambda do |k|
        PokeAccess::Routes::Planner.plan_from($game_player.x, $game_player.y, 0, x + dx * k, y + dy * k, true).kind == :walk
      end
      [:push, x, y, dir, n, walks]
    end

    # The way of each boulder to its socket, as map => [[sensor, plan], ...].
    WAYS = {
      123 => [
        [5, way([[30, 13, 10]], [13, 21],
                [[:break, 38, 12, 10], [:push, 12, 10, 6, 2], [:push, 15, 9, 2, 3], [:push, 16, 13, 4, 3], [:break, 40, 11, 17],
                 [:push, 12, 12, 2, 4], [:push, 11, 17, 6, 1], [:push, 13, 16, 2, 4]])],
        [6, way([[15, 16, 21]], [12, 41],
                [[:push, 16, 20, 2, 14], [:push, 17, 35, 4, 1], [:push, 15, 34, 2, 4], [:push, 14, 39, 6, 1], [:push, 16, 38, 2, 2],
                 [:push, 17, 41, 4, 4]])],
        [7, way([[16, 33, 30]], [32, 42],
                [[:push, 33, 29, 2, 2], [:push, 34, 32, 4, 2], [:push, 31, 31, 2, 1], [:push, 32, 33, 4, 1], [:push, 30, 32, 2, 3],
                 [:push, 29, 36, 6, 1], [:push, 31, 35, 2, 4], [:push, 30, 40, 6, 1], [:push, 32, 39, 2, 2]])]
      ],
      126 => [
        [22, way([[14, 41, 13]], [23, 34],
                 [[:push, 41, 12, 2, 3], [:break, 12, 39, 17], [:push, 40, 16, 6, 1], [:push, 42, 15, 2, 5], [:break, 13, 40, 22],
                  [:push, 43, 21, 4, 2], [:push, 40, 20, 2, 6], [:push, 41, 27, 4, 1], [:push, 39, 26, 2, 4], [:push, 38, 31, 6, 3],
                  [:push, 42, 30, 2, 4], [:push, 43, 35, 4, 1], [:push, 41, 34, 2, 2], [:push, 42, 37, 4, 2], [:push, 39, 36, 2, 1],
                  [:push, 40, 38, 4, 16], [:push, 23, 39, 8, 4]])]
      ],
      127 => [
        [78, way([[2, 41, 32]], [34, 41],
                 [[:push, 40, 32, 6, 3], back(45, 32, 4, 4), [:push, 40, 31, 2, 1],
                  [:push, 41, 33, 4, 1], [:push, 39, 32, 2, 1], [:push, 40, 34, 4, 2], [:push, 37, 33, 2, 5], [:push, 37, 40, 8, 1],
                  [:push, 38, 38, 4, 3], [:push, 34, 37, 2, 3]])],
        [19, way([[6, 53, 19], [7, 52, 19]], [38, 15],
                 [[:push, 52, 20, 8, 1], [:push, 54, 19, 4, 3], [:push, 50, 18, 2, 2], [:push, 51, 21, 4, 4], [:push, 46, 22, 8, 1],
                  [:push, 47, 20, 4, 1], [:push, 45, 21, 8, 4], [:push, 46, 16, 4, 5], [:push, 40, 17, 8, 1], [:push, 41, 15, 4, 2]])],
        [22, way([[20, 36, 15]], [33, 10],
                 [[:push, 36, 16, 8, 1], [:push, 37, 14, 4, 2], [:push, 34, 15, 8, 3], [:push, 35, 11, 4, 1], [:push, 33, 12, 8, 1]])],
        [24, way([[13, 18, 16]], [13, 19],
                 [[:push, 17, 16, 6, 3], back(22, 16, 4, 8), [:push, 13, 15, 2, 3]])]
      ],
      128 => [
        [7, way([[9, 37, 42]], [23, 45],
                [[:push, 38, 42, 4, 3], [:push, 34, 41, 2, 3], [:push, 35, 45, 4, 1], [:push, 33, 46, 8, 2], [:push, 34, 43, 4, 1],
                 [:push, 32, 44, 8, 4], [:push, 33, 39, 4, 2], [:push, 30, 38, 2, 1], [:push, 31, 40, 4, 7], [:push, 23, 41, 8, 2],
                 back(23, 37, 2, 4), [:push, 22, 42, 6, 1], [:push, 24, 41, 2, 3], [:push, 25, 45, 4, 1]])]
      ]
    }

    # The plan of the boulder nearest the player whose socket is still empty, or nil with none near.
    def self.near(map)
      found = WAYS[map].reject { |sensor, _plan| $game_self_switches[[map, sensor, "A"]] }.map { |_sensor, plan| [plan.far, plan] }
      found = found.select { |far, _plan| far && far <= NEAR }.min { |a, b| a[0] <=> b[0] }
      found && found[1]
    end

    # The groups of three golden rocks whose last break opens a cold spring, as map => the variables that count them.
    GOLD_ROCKS = { 126 => [50], 127 => [51, 52] }
  end
end

PokeAccess::Game.define("keishou") do
  volcano = PokeAccess::KeishouVolcano
  mechanic(:state, volcano::MAPS) do
    auto
    active { PokeAccess::KeishouVolcano.running? }
    info { PokeAccess::KeishouVolcano.line }
    arrival_hint :ks_volcano_rule, :once => true
  end

  volcano::SOCKETS.each do |map, sockets|
    mechanic(:state, map, :part => :rocks) do
      auto
      sockets.each do |sensor, x, y|
        spot :at => [x, y], :label => :ks_o_boulder_goal, :onto => true, :when => lambda { !$game_self_switches[[map, sensor, "A"]] }
      end
      (volcano::GOLD_ROCKS[map] || []).each { |var| count :ks_o_gold_rocks, :var => var, :of => 3 }
      active { false }
    end

    mechanic(:state, map, :part => :rock_ways) do
      auto
      phase lambda { PokeAccess::Puzzles.assist? && !volcano.near(map).nil? }, :quiet => true, :hint => lambda { volcano.near(map).hint }
    end
  end

  ice = { :maps => [127], :tiles => lambda { |x, y| volcano.ice_at(x, y) ? true : false }, :assist => true }
  tile_cost(ice) { |x, y| volcano.ice_cost(x, y) }
  by_ice = at(18, 34, 8, 24)
  mechanic(:state, 127, :part => :ice) do
    auto
    name volcano::ICE, lambda { |ev| PokeAccess::KeishouVolcano.ice_name(ev) }
    volcano::ICE.each { |id| watch :self => [id, "A"], :say => :ks_o_ice_cracks }
    arrival_hint lambda { by_ice.call ? :ks_o_ice_rule : nil }, :once => true
    hint :ks_o_ice_hint
    active { by_ice.call }
  end

  mechanic(:state, 130, :part => :ice) do
    auto
    sent_back :ks_o_ice_fall, :maps => [127], :to => volcano::ICE_LANDINGS
  end
end
