# Gateon Port (map 138): two bridges that turn. The first (events 1 to 70) is horizontal on switch 181, x 29 to 40, and
# vertical on switch 182, y 13 to 24, turned by levers 164, 165 and 169 and by the sensor at its middle (event 71); the
# second (events 73 to 102) points north on switch 184, y 13 to 17, and south on switch 185, y 20 to 24, turned by levers
# 166 and 167 and by its sensor (event 72). Each sensor, two tiles by two, turns its bridge as the player gets to it from an
# end of the bridge, and once more off it upwards or downwards and back. The east side holds a chest (event 95), which only
# the first bridge horizontal gives onto. No bridge is laid until its lever is first used, both its switches off. The bridge
# pieces drawn on the way only rearm the sensors as they are walked over, so they are no controls.
module PokeAccess
  module DHGateon
    CHEST = 95
    # What each switch of the bridges says of how they stand.
    STANDS = [[181, :dh_o_bridge_one_horizontal], [182, :dh_o_bridge_one_vertical], [184, :dh_o_bridge_two_north],
              [185, :dh_o_bridge_two_south]]
    # The banks, the bridges' middles and the platform between them, each with its boxes; the south bank is the rest.
    PLACES = [[:middle_one, [34, 35, 18, 19]], [:middle_two, [22, 23, 18, 19]], [:platform, [24, 33, 18, 19]],
              [:east, [36, 50, 18, 19]], [:east, [44, 50, 17, 24]], [:north_west, [18, 31, 0, 17]], [:north, [32, 45, 0, 17]],
              [:south_east, [34, 40, 20, 30]]]
    # The steps, as {name => [event or tile, label]}.
    STEPS = {
      :lever_one_south => [169, [:dh_o_gateon_lever, { :n => 1 }]], :lever_one_north => [165, [:dh_o_gateon_lever, { :n => 1 }]],
      :lever_one_east => [164, [:dh_o_gateon_lever, { :n => 1 }]], :lever_two_south => [166, [:dh_o_gateon_lever, { :n => 2 }]],
      :lever_two_north => [167, [:dh_o_gateon_lever, { :n => 2 }]], :to_one => [71, [:dh_o_gateon_middle, { :n => 1 }]],
      :to_two => [72, [:dh_o_gateon_middle, { :n => 2 }]], :off_one => [[34, 17], [:dh_o_gateon_off_up, { :n => 1 }]],
      :off_two_north => [[22, 17], [:dh_o_gateon_off_up, { :n => 2 }]],
      :off_two_south => [[22, 20], [:dh_o_gateon_off_down, { :n => 2 }]], :chest => [CHEST, :dh_o_gateon_chest]
    }

    # What can be done from a place with the first bridge horizontal (flat) and the second to the north (north), either nil
    # while not laid (turned), as [step, place, flat, north] after it.
    def self.moves(place, flat, north)
      case place
      when :south
        out = [[:lever_one_south, place, !flat, north], [:lever_two_south, place, flat, !north]]
        north == false ? out.push([:to_two, :middle_two, flat, true]) : out
      when :north_west
        out = [[:lever_two_north, place, flat, !north]]
        north ? out.push([:to_two, :middle_two, flat, false]) : out
      when :north      then from_end(:lever_one_north, place, flat, north)
      when :south_east then from_end(:lever_one_east, place, flat, north)
      when :platform   then flat ? [[:to_one, :middle_one, false, north]] : [[:to_two, :middle_two, flat, north]]
      when :middle_two
        out = [north ? [:off_two_north, :north_west, flat, north] : [:off_two_south, :south, flat, north]]
        flat ? out.push([:to_one, :middle_one, false, north]) : out
      when :middle_one then flat ? [[:chest, :east, flat, north]] : [[:off_one, :north, flat, north]]
      else []
      end
    end

    # From an end of the first bridge upright: its lever, and the walk to its middle once laid so.
    def self.from_end(lever, place, flat, north)
      out = [[lever, place, !flat, north]]
      flat == false ? out.push([:to_one, :middle_one, true, north]) : out
    end

    # How a bridge stands by its first switch, the other way on the next one: nil until it is laid.
    def self.turned(switch)
      return true if $game_switches[switch]
      $game_switches[switch + 1] ? false : nil
    end

    # The step to take now toward the chest, with the assist and until it is opened; nil for none.
    def self.step
      return nil unless PokeAccess::Puzzles.assist? && !$game_self_switches[[138, CHEST, "A"]]
      next_step(place, turned(181), turned(184))
    end

    # The first of the fewest steps to the east side, kept for each way the bridges stand.
    def self.next_step(*from)
      return :chest if from[0] == :east
      @steps ||= {}
      @steps[from] ||= begin
        ways = { from => nil }
        reached = [from]
        until reached.empty? || reached[0][0] == :east
          at = reached.shift
          moves(*at).each do |name, *to|
            next if ways.include?(to)
            ways[to] = ways[at] || name
            reached.push(to)
          end
        end
        reached.empty? ? nil : ways[reached[0]]
      end
    end

    def self.place
      x = $game_player.x
      y = $game_player.y
      found = PLACES.find { |_name, box| x >= box[0] && x <= box[1] && y >= box[2] && y <= box[3] }
      found ? found[0] : :south
    end

    # The tile of the step to take when it is stood on (onto) or not, else nil.
    def self.spot(onto)
      name = step
      return nil if name.nil? || onto == [CHEST, 164, 165, 166, 167, 169].include?(STEPS[name][0])
      at = STEPS[name][0]
      return at if at.is_a?(Array)
      ev = $game_map.events[at]
      ev && [ev.x, ev.y]
    end

    # How the bridges stand; nothing while the assist gives the step to take, which counts with it.
    def self.standing
      return "" if step
      PokeAccess.sentences(STANDS.select { |switch, _label| $game_switches[switch] }.map { |_s, label| PokeAccess::I18n.t(label) })
    end

    # The step to take, and where it is listed; "" for none.
    def self.hint
      name = step
      return "" unless name
      PokeAccess.sentences([PokeAccess::Puzzles.label_of(STEPS[name][1]), PokeAccess::I18n.t(:puzzle_right_way_hint)])
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  port = PokeAccess::DHGateon
  mechanic(:state, 138) do
    auto
    not_control [1, 2, 12, 13, 19, 20, 21, 22, 73, 74, 83, 84]
    name [164, 165, 169], :dh_o_lever_one
    name [166, 167], :dh_o_lever_two
    name 71, :dh_o_sensor_one
    name 72, :dh_o_sensor_two
    port::STANDS.each { |switch, label| watch :switch => switch, :say => label }
    [true, false].each do |onto|
      spot :at => lambda { port.spot(onto) }, :label => :puzzle_right_way, :assist => true, :onto => onto
    end
    arrival_hint :dh_o_bridges_rule, :once => true
    info { port.standing }
    hint lambda { port.hint }
  end
end
