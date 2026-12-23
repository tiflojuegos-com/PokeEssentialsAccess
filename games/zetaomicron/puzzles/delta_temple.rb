# Delta Temple, Inferno Chamber (map 619). Two rows of three gems light a way each: the yellow ones (events 111 to 113,
# variable 86) in the order 59,15, 57,15, 58,15, which turns on switch 277; the red ones (events 114 to 116, variable
# 87) in the order 58,21, 59,21, 57,21, switch 276. A wrong gem sets its row back to 0. The plate at 41,19 (event 110)
# stands on a platform over the lava and turns its bridge each time it is stepped on (variable 85, back to 0 after 3):
# east at 0, south at 1, west at 2, north at 3. BRIDGE holds the events that cover the bridges the way does not take;
# event 2, which nothing shows, sets it back east. The red gems are past the south bridge, the yellow ones past the
# north one, and Neal (event 131, beaten with its self switch A) waits west, past the gates the gems open.
# Ocean Chamber: on its ice floor (map 628) each priest beaten takes away the pair of blocks before the next one
# (PRIESTS: event => switch, in order), and the plate at 58,10 (event 14, switch 292) the four blocks in the water of map
# 620 (events 3 to 6), whose passage to the ice is event 2.
# Iron Chamber (map 623): four plates (IRON_WAY: event => switch) each turn some conveyors for good, in the only order
# the conveyors lead to them; then they lead to the leader (event 82).
module PokeAccess
  module ZODeltaTemple
    INFERNO = 619
    YELLOW = [111, 113, 112]
    RED = [116, 114, 115]
    BRIDGE_PLATE = 110
    BRIDGE_RESET = 2
    BRIDGE_WAY = 85
    BRIDGE = [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 98, 99, 100, 101, 102, 103,
              62, 63, 64, 92, 93, 94, 89, 90, 91, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 104, 105, 106, 107,
              108, 109]
    WAYS = { 0 => :dir_e, 1 => :dir_s, 2 => :dir_o, 3 => :dir_n }
    WEST = 2
    NORTH = 3
    NEAL = 131
    OCEAN_ICE = 628
    OCEAN = 620
    OCEAN_BLOCKS = (2..13).to_a
    PRIESTS = [[15, 286], [16, 287], [17, 288], [18, 289], [19, 290], [20, 291]]
    OCEAN_SWITCH = 14
    OCEAN_OPEN = 292
    WATER_BLOCKS = [3, 4, 5, 6]
    TO_ICE = 2
    IRON = 623
    IRON_WAY = [[53, 279], [54, 280], [55, 281], [56, 282]]
    IRON_BEATEN = 284
    ROWS = [[:red, RED, 87, 276, :zo_inferno_gem_red], [:yellow, YELLOW, 86, 277, :zo_inferno_gem_yellow]]

    # The gem to touch next of a row taken in order, as the row's variable stands; nil once it is lit.
    def self.next_gem(order, var)
      v = $game_variables[var].to_i
      v >= 0 && v < order.length ? order[v] : nil
    end

    # The rows of gems not lit yet, as ROWS has them.
    def self.dark; ROWS.reject { |row| $game_switches[row[3]] }; end

    # The row to take now: the only one left, or of the two the yellow one while the bridge leads north to it.
    def self.row_now
      left = dark
      left.length > 1 && $game_variables[BRIDGE_WAY].to_i == NORTH ? left[1][0] : (left[0] && left[0][0])
    end

    # True while the puzzle assist is on and the gem id is the next of the row to take now.
    def self.next?(part, order, var, id)
      PokeAccess::Puzzles.assist? && row_now == part && next_gem(order, var) == id
    end

    # How many more steps onto the plate turn the bridge west.
    def self.presses_west
      (WEST - $game_variables[BRIDGE_WAY].to_i) % WAYS.length
    end

    # True while the puzzle assist is on, both rows are lit, Neal is not beaten and the bridge does not point west.
    def self.bridge_hint?
      PokeAccess::Puzzles.assist? && dark.empty? && !$game_self_switches[[INFERNO, NEAL, "A"]] && presses_west > 0
    end

    # True while the puzzle assist is on, the switch done is off and so is switch.
    def self.next_step?(done, switch)
      PokeAccess::Puzzles.assist? && !$game_switches[done] && !$game_switches[switch]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  dt = PokeAccess::ZODeltaTemple
  dt::ROWS.each do |part, order, var, switch, label|
    mechanic(:state, dt::INFERNO, :part => part) do
      auto
      name order, label
      order.each do |id|
        phase lambda { dt.next?(part, order, var, id) }, :quiet => true, :hint => :puzzle_right_way_hint,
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
    name dt::BRIDGE_RESET, :zo_inferno_bridge_plate, :when => false
    not_control dt::BRIDGE_RESET
    obstacle({ :events => dt::BRIDGE }, :label => :zo_inferno_lava)
    phase lambda { dt.bridge_hint? }, :quiet => true,
          :hint => lambda { [:zo_inferno_bridge_hint, { :n => dt.presses_west }] }
  end
  mechanic(:state, dt::OCEAN_ICE) do
    auto
    obstacle({ :events => dt::OCEAN_BLOCKS }, :label => :zo_ocean_block)
    name dt::OCEAN_SWITCH, :zo_ocean_switch
    dt::PRIESTS.each do |priest, sw|
      watch :switch => sw, :say => :zo_ocean_blocks_gone
      phase lambda { dt.next_step?(dt::OCEAN_OPEN, sw) }, :quiet => true, :hint => :zo_ocean_hint,
            :hidden => right_way(priest)
    end
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[dt::OCEAN_OPEN] }, :quiet => true,
          :hint => :zo_ocean_hint, :hidden => right_way(dt::OCEAN_SWITCH)
    solved(nil, :quiet => true) { $game_switches[dt::OCEAN_OPEN] }
  end
  mechanic(:state, dt::OCEAN) do
    auto
    obstacle({ :events => dt::WATER_BLOCKS }, :label => :zo_ocean_block)
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[dt::OCEAN_OPEN] }, :quiet => true,
          :hint => :zo_ocean_water_hint, :hidden => right_way(dt::TO_ICE)
    solved(nil, :quiet => true) { $game_switches[dt::OCEAN_OPEN] }
  end
  mechanic(:state, dt::IRON) do
    auto
    name dt::IRON_WAY.map { |plate, _switch| plate }, :zo_iron_plate
    dt::IRON_WAY.each do |plate, switch|
      phase lambda { dt.next_step?(dt::IRON_BEATEN, switch) }, :quiet => true, :hint => :zo_iron_hint,
            :hidden => right_way(plate)
    end
    solved(nil, :quiet => true) { $game_switches[dt::IRON_BEATEN] }
  end
end
