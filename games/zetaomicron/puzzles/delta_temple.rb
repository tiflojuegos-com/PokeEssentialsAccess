# Delta Temple, Inferno Chamber (map 619). Two rows of three gems light a way each: the yellow ones (events 111 to 113,
# variable 86) in the order 59,15, 57,15, 58,15, which turns on switch 277; the red ones (events 114 to 116, variable
# 87) in the order 58,21, 59,21, 57,21, switch 276. A wrong gem sets its row back to 0. The plate at 41,19 (event 110)
# stands on a platform over the lava and turns its bridge each time it is stepped on (variable 85, back to 0 after 3):
# east at 0, south at 1, west at 2, north at 3. BRIDGE holds the events that cover the bridges the way does not take.
# Neal (event 131, beaten with its self switch A) waits west, past the gates the gems open.
# Ocean Chamber: on its ice floor (map 628) each priest beaten takes away a pair of blocks (switches 286 to 291), and the
# switch at 58,10 (event 14, switch 292) takes away the four blocks in the water of map 620 (events 3 to 6).
# Iron Chamber (map 623): four plates (events 53 to 56) each turn some conveyors for good (switches 279 to 282); the
# way to the leader (event 82) takes the one at 45,27 and then the one at 39,54.
module PokeAccess
  module ZODeltaTemple
    INFERNO = 619
    YELLOW = [111, 113, 112]
    RED = [116, 114, 115]
    BRIDGE_PLATE = 110
    BRIDGE_WAY = 85
    BRIDGE = [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 98, 99, 100, 101, 102, 103,
              62, 63, 64, 92, 93, 94, 89, 90, 91, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 104, 105, 106, 107,
              108, 109]
    WAYS = { 0 => :dir_e, 1 => :dir_s, 2 => :dir_o, 3 => :dir_n }
    WEST = 2
    NEAL = 131
    OCEAN_ICE = 628
    OCEAN = 620
    OCEAN_BLOCKS = (2..13).to_a
    PRIESTS = (286..291).to_a
    OCEAN_SWITCH = 14
    OCEAN_OPEN = 292
    WATER_BLOCKS = [3, 4, 5, 6]
    IRON = 623
    PLATES = [53, 54, 55, 56]
    IRON_WAY = [[53, 279], [55, 281]]
    IRON_BEATEN = 284

    # The gem to touch next of a row taken in order, as the row's variable stands; nil once it is lit.
    def self.next_gem(order, var)
      v = $game_variables[var].to_i
      v >= 0 && v < order.length ? order[v] : nil
    end

    # True while the puzzle assist is on and the gem id is the next of its row.
    def self.next?(order, var, switch, id)
      PokeAccess::Puzzles.assist? && !$game_switches[switch] && next_gem(order, var) == id
    end

    # How many more steps onto the plate turn the bridge west.
    def self.presses_west
      (WEST - $game_variables[BRIDGE_WAY].to_i) % WAYS.length
    end

    # True while the puzzle assist is on, Neal is not beaten and the bridge does not point west.
    def self.bridge_hint?
      PokeAccess::Puzzles.assist? && !$game_self_switches[[INFERNO, NEAL, "A"]] && presses_west > 0
    end

    # True while the puzzle assist is on, the leader of the Iron Chamber is not beaten and plate switch is still off.
    def self.plate_next?(switch)
      PokeAccess::Puzzles.assist? && !$game_switches[IRON_BEATEN] && !$game_switches[switch]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  dt = PokeAccess::ZODeltaTemple
  rows = [[:yellow, dt::YELLOW, 86, 277, :zo_inferno_gem_yellow], [:red, dt::RED, 87, 276, :zo_inferno_gem_red]]
  rows.each do |part, order, var, switch, label|
    mechanic(:state, dt::INFERNO, :part => part) do
      auto
      name order, label
      order.each do |id|
        phase lambda { dt.next?(order, var, switch, id) }, :quiet => true, :hint => :puzzle_right_way_hint,
              :hidden => right_way(id)
      end
      solved(nil, :quiet => true) { $game_switches[switch] }
    end
  end
  mechanic(:state, dt::INFERNO, :part => :bridge) do
    auto
    watch :var => dt::BRIDGE_WAY, :label => :zo_inferno_bridge, :words => dt::WAYS
    controls
    name dt::BRIDGE_PLATE, :zo_inferno_bridge_plate
    obstacle({ :events => dt::BRIDGE }, :label => :zo_inferno_lava)
    phase lambda { dt.bridge_hint? }, :quiet => true,
          :hint => lambda { [:zo_inferno_bridge_hint, { :n => dt.presses_west }] }
  end
  mechanic(:state, dt::OCEAN_ICE) do
    auto
    obstacle({ :events => dt::OCEAN_BLOCKS }, :label => :zo_ocean_block)
    dt::PRIESTS.each { |sw| watch :switch => sw, :say => :zo_ocean_blocks_gone }
    name dt::OCEAN_SWITCH, :zo_ocean_switch
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[dt::OCEAN_OPEN] }, :quiet => true,
          :hint => :puzzle_right_way_hint, :hidden => right_way(dt::OCEAN_SWITCH)
    solved(nil, :quiet => true) { $game_switches[dt::OCEAN_OPEN] }
  end
  mechanic(:state, dt::OCEAN) do
    auto
    obstacle({ :events => dt::WATER_BLOCKS }, :label => :zo_ocean_block)
  end
  mechanic(:state, dt::IRON) do
    auto
    name dt::PLATES, :zo_iron_plate
    dt::IRON_WAY.each do |plate, switch|
      phase lambda { dt.plate_next?(switch) }, :quiet => true, :hint => :puzzle_right_way_hint, :hidden => right_way(plate)
    end
    solved(nil, :quiet => true) { $game_switches[dt::IRON_BEATEN] }
  end
end
