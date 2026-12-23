# Cartago's harbour (maps 59, 258, 259 and 260): six tests open the north door toward Hannibal (event 43 of map 59 turns
# switch 298 on): the box guided to (13, 29) (switch 293), the five boxes in order (292), the pulse against the commander
# (variable 104 at 3), the three copper conductors (variable 99 at 3), the four knots of the shipyard (variable 98 at 4)
# and the three customers of the tavern (variable 100 at 3). The boxes move one tile the way the player faces, from
# the other side, and with the assist the route to a box's goal says each push, by legs: the whole way at once is too long
# to plan in the time a route has. Coming back to the harbour puts the lone box where it was, and a lever the five.
# The tavern's berries pile up in variables 101 Tamate, 103 Peragu and 102 Aranja until a customer is served, well or
# badly: the one way to be rid of them.
# With switch 298 on the harbour says no more of its rule on arriving, nor of its tests on the info key.
module PokeAccess
  # The harbour's six tests as the north door counts them.
  module AfricanusPort
    # Each test's name and the check of whether the game counts it done.
    def self.tests
      [[:af_test_box, lambda { $game_switches[293] }],
       [:af_test_boxes, lambda { $game_switches[292] }],
       [:af_test_pulse, lambda { $game_variables[104] == 3 }],
       [:af_test_conductors, lambda { $game_variables[99] == 3 }],
       [:af_test_knots, lambda { $game_variables[98] == 4 }],
       [:af_test_tavern, lambda { $game_variables[100] == 3 }]]
    end

    # How many of the six tests are done.
    def self.done
      tests.select { |_key, check| check.call }.length
    end

    # The tests still to do, as a label for the assist's line, or nil when none is left.
    def self.missing
      left = tests.reject { |_key, check| check.call }.map { |key, _check| PokeAccess::I18n.t(key) }
      left.empty? ? nil : [:af_tests_missing, { :list => left.join(", ") }]
    end

    # The legs of the lone box's way, short enough each for one route: a box with x between the first two and y from the
    # third down goes to the tile of the last two, the first leg that holds; it ends at the door's tile.
    LEGS = [[12, 17, 41, 12, 40], [4, 17, 38, 9, 37], [4, 10, 35, 10, 34], [4, 9, 34, 10, 34], [4, 10, 31, 7, 27],
            [4, 8, 28, 7, 27], [0, 40, 0, 13, 29]]

    # The leg the lone box is on for the assist, or nil: without it the box has its last goal alone, never said.
    def self.leg
      box = PokeAccess::Puzzles.assist? && $game_map.events[1]
      box && LEGS.find { |x0, x1, y, _gx, _gy| box.x.between?(x0, x1) && box.y >= y }
    end

    # The tavern's orders, by the customer's number: their event, the drink's switch and the berries it takes, as variable
    # => how many; the game looks at no other berry.
    ORDERS = { 1 => [36, 296, { 103 => 1, 102 => 2 }], 2 => [38, 295, { 101 => 1, 103 => 3 }], 3 => [39, 296, { 102 => 4 }] }

    # The customers still to serve whose order the berries carried are, or with exact false, could still be.
    def self.orders(exact)
      ORDERS.keys.sort.select do |n|
        event, _drink, berries = ORDERS[n]
        !$game_self_switches[[59, event, "A"]] &&
          berries.all? { |v, count| exact ? $game_variables[v].to_i == count : $game_variables[v].to_i <= count }
      end
    end

    # What to do next in the tavern: the berries of an order, its drink, whom to serve, or how to be rid of what nobody
    # asked for.
    def self.tavern_hint
      drink = [295, 296].find { |s| $game_switches[s] }
      if drink
        n = orders(true).find { |k| ORDERS[k][1] == drink }
        return n ? [:af_tavern_serve, { :n => n }] : :af_tavern_wrong_drink
      end
      n = orders(true)[0]
      return ["af_tavern_brew#{n}".to_sym, { :n => n }] if n
      n = orders(false)[0]
      n ? ["af_tavern_order#{n}".to_sym, { :n => n }] : :af_tavern_wrong
    end

    # Whether the box of event, which belongs at column of the top row, is not there yet.
    def self.out_of_place?(event, column)
      box = $game_map.events[event]
      !(box && box.x == column && box.y == 5)
    end

    # Whether the assist asks for that box.
    def self.misplaced?(event, column)
      PokeAccess::Puzzles.assist? && out_of_place?(event, column)
    end
  end
end

PokeAccess::Game.define("africanus") do
  mechanic(:state, 59, :part => :tavern) do
    auto
    name [30, 31], [:af_berry, { :kind => "Tamate" }]
    name [32, 33], [:af_berry, { :kind => "Peragu" }]
    name [34, 35], [:af_berry, { :kind => "Aranja" }]
    name 28, :af_barman
    name [36, 38, 39], :af_customer, :numbered => true
    hide 29
    watch :var => 101, :label => [:af_berries, { :kind => "Tamate" }], :number => true
    watch :var => 103, :label => [:af_berries, { :kind => "Peragu" }], :number => true
    watch :var => 102, :label => [:af_berries, { :kind => "Aranja" }], :number => true
    watch :switch => 295, :say => :af_beer_ready
    watch :switch => 296, :say => :af_wine_ready
    count :af_customers, :var => 100, :of => 3
    active { $game_switches[294] && !$game_switches[297] }
    solved(nil) { $game_switches[297] }
    hint lambda { PokeAccess::AfricanusPort.tavern_hint }
  end

  tests = proc do
    auto
    active { !$game_switches[298] }
    info { [:af_port_tests, { :n => PokeAccess::AfricanusPort.done }] }
    hint lambda { PokeAccess::AfricanusPort.missing }
  end
  mechanic(:state, [59, 258, 259, 260], :part => :tests, &tests)

  mechanic(:state, 59, :part => :box) do
    auto
    name 1, :af_box
    arrival_hint :af_port_rule, :once => true
    solved { $game_switches[298] }
    PokeAccess::AfricanusPort::LEGS.each do |leg|
      x, y = leg[3], leg[4]
      goal = [x, y] == [13, 29] ? :af_box_goal : :af_box_next
      phase(lambda { !$game_switches[293] && (PokeAccess::AfricanusPort.leg || PokeAccess::AfricanusPort::LEGS.last) == leg },
            :title => :af_box_title,
            :hint => lambda { [:af_box_hint, { :goal => PokeAccess::I18n.t(goal) }] },
            :track => { :event => 1, :label => :af_box, :goal => [x, y, x, y], :goal_label => goal })
    end
  end

  boxes = [[5, :af_box_yellow, 3], [2, :af_box_green, 6], [6, :af_box_purple, 9], [4, :af_box_red, 12],
           [3, :af_box_blue, 15]]
  mechanic(:state, 259) do
    auto
    name 2, :af_box_green
    name 3, :af_box_blue
    name 4, :af_box_red
    name 5, :af_box_yellow
    name 6, :af_box_purple
    name 7..11, :af_symbol, :numbered => true, :when => lambda { |ev| PokeAccess::Locator.lens_told?(ev) }
    name 1, :af_boxes_reset
    solved(nil) { $game_switches[292] }
    count :af_boxes_placed, :of => boxes.length, :assist => true, :reset => false, :value => lambda {
      boxes.select { |event, _label, column| !PokeAccess::AfricanusPort.out_of_place?(event, column) }.length
    }
    boxes.each do |event, label, column|
      away = lambda { PokeAccess::AfricanusPort.misplaced?(event, column) }
      [[lambda { away.call && $game_map.events[event].x != column }, [column, 6, column, 8], :af_box_next],
       [away, [column, 5, column, 5], :af_box_goal]].each do |live, zone, goal|
        phase(live, :title => :af_boxes_title, :quiet => true,
              :hint => lambda { [:af_boxes_hint, { :goal => PokeAccess::I18n.t(goal) }] },
              :track => { :event => event, :label => label, :goal => zone, :goal_label => goal })
      end
    end
  end

  mechanic(:state, 258) do
    auto
    name [4, 5, 24, 25], lambda { |ev| $game_self_switches[[258, ev.id, "A"]] ? :af_knot_cut : :af_knot }
    obstacle({ :tile => 3164 }, :label => :af_posts)
    count :af_knots, :var => 98, :of => 4
    solved(nil) { $game_variables[98] == 4 }
    arrival_hint :af_knots_rule
  end

  mechanic(:state, 260) do
    auto
    name 2..4, :af_conductor
    count :af_conductors, :var => 99, :of => 3
    solved(nil) { $game_variables[99] == 3 }
    arrival_hint :af_conductors_rule
  end
end
