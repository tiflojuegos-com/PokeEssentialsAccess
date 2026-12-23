# The three Bonding Dreams (maps 104, 106 and 105), trials of Chushin City's dream quest, each ending at its starter's
# gigantic partner. Fire: the boulder (event 2, on (22, 33)) has to rest on (18, 23) before the flames catch the player, who
# is put back at the start; the core says what opens. Water: the orb of event 30 is the one to escort and the one the sensors
# read, and touching it throws the player out of the dream to Chushin City; the other orbs send the player back to the start.
# Grass: four floor plates (events 23 to 26) open the way and the forest spirits reset the count; fourteen pads with no
# graphic, working while switch 107 is on, throw the player the way a key is pressed. Event 7, on the way out of the first
# room, turns them on and starts the 24 seconds after which event 2 brings the player back with the plates loose, unless its
# self switch B is on: the fourth plate sets it, and so does a spirit's touch until the dream is entered again.
module PokeAccess
  KEISHOU_FIRE_DREAM = KeishouPushPlan.new(
    :ks_o_fire_hint, [[2, 22, 33]],
    [[:push, 23, 33, 4, 1], [:push, 21, 34, 8, 1], [:push, 22, 32, 4, 9], [:push, 12, 33, 8, 4], [:push, 11, 28, 6, 4],
     [:push, 16, 29, 8, 1], [:push, 15, 27, 6, 4], [:push, 20, 26, 2, 1], [:push, 19, 28, 6, 3], [:push, 23, 29, 8, 4],
     [:push, 24, 24, 4, 1], [:push, 22, 25, 8, 1], [:push, 23, 23, 4, 4]],
    :ks_o_fire_off
  )

  # The way through the Grass Dream's rooms, which only the launch pads join.
  module KeishouGrassDream
    # Each room as its box [x0, x1, y0, y1], its plates as [event, x, y] and the pads that throw to another room, as [x, y,
    # the way pressed, that room's index].
    ROOMS = [
      [[7, 14, 38, 41], [], [[13, 40, 2, 1], [13, 40, 6, 2], [13, 40, 8, 3]]],
      [[11, 19, 44, 53], [], [[18, 50, 2, 4], [18, 50, 6, 5]]],
      [[18, 29, 37, 43], [], [[26, 41, 2, 5], [26, 41, 6, 6], [26, 41, 8, 7]]],
      [[10, 14, 27, 34], [], [[12, 33, 2, 0], [12, 33, 6, 7]]],
      [[14, 21, 56, 61], [[25, 16, 58]], [[19, 57, 6, 8], [19, 57, 8, 1]]],
      [[22, 29, 47, 52], [], [[28, 49, 2, 8], [28, 49, 6, 9], [28, 49, 8, 2]]],
      [[32, 38, 37, 42], [], []],
      [[18, 26, 22, 35], [], [[19, 32, 2, 2], [19, 32, 4, 3], [25, 34, 2, 2], [25, 34, 6, 10], [21, 24, 4, 11], [21, 24, 6, 12]]],
      [[24, 30, 55, 59], [], []],
      [[34, 39, 47, 50], [], [[35, 48, 2, 13], [35, 48, 4, 5], [35, 48, 8, 6]]],
      [[31, 37, 28, 35], [], [[36, 32, 2, 6], [36, 32, 8, 14]]],
      [[10, 15, 22, 26], [[23, 11, 23]], [[14, 23, 2, 3], [14, 23, 6, 7]]],
      [[27, 30, 22, 25], [], []],
      [[32, 40, 53, 59], [[26, 38, 58]], [[38, 55, 8, 9]]],
      [[34, 40, 22, 27], [[24, 38, 23]], [[34, 25, 2, 10], [34, 25, 4, 12]]]
    ]
    LAST = 12
    REACH = 6
    # What a throw takes, in steps of the player running.
    THROW = 6

    # The presses of more a pad counts as for the routes, which would stop on it and wait for a key.
    PAD_COST = 20

    # Whether a pad that works lies on (x, y).
    def self.pad?(x, y)
      $game_switches[107] && ROOMS.any? { |_box, _plates, pads| pads.any? { |px, py, _dir, _to| px == x && py == y } }
    end

    # The hint as things stand: what the plates do, the time there is for them and the pads and plates left, in order.
    # Those go first while the time runs, and alone once the way out is open.
    def self.hint
      room = ROOMS.index { |box, _plates, _pads| inside?(box) }
      steps = room ? left(room) : []
      return PokeAccess.sentences(steps) if $game_self_switches[[105, 3, "A"]] && !steps.empty?
      rules = [:ks_o_grass_hint].concat(clock).map { |key| PokeAccess::I18n.t(key) }
      PokeAccess.sentences($game_switches[107] ? steps.concat(rules) : rules.concat(steps))
    end

    # True while the way to Venusaur is still ahead: a plate to press, or a room of the pads to leave.
    def self.ahead?
      !$game_self_switches[[105, 3, "A"]] || ROOMS.any? { |box, _plates, _pads| inside?(box) }
    end

    def self.inside?(box)
      $game_player.x.between?(box[0], box[1]) && $game_player.y.between?(box[2], box[3])
    end

    # The lines on the pads still off and on the time for the plates, those that hold now.
    def self.clock
      return [] if $game_self_switches[[105, 3, "A"]]
      lines = $game_self_switches[[105, 2, "B"]] ? [] : [:ks_o_grass_time]
      $game_switches[107] ? lines : lines.push(:ks_o_grass_start)
    end

    # The lines from a room on.
    def self.left(room)
      open = $game_self_switches[[105, 3, "A"]]
      loose = open ? [] : [23, 24, 25, 26].reject { |id| $game_self_switches[[105, id, "A"]] }
      steps = way([$game_player.x, $game_player.y], room, loose)
      return [PokeAccess::I18n.t(open ? :ks_o_grass_out : :ks_o_grass_shut)] unless steps
      steps.map { |step| line(step) }.push(PokeAccess::I18n.t(:ks_o_grass_end))
    end

    def self.line(step)
      x, y, dir = step
      return PokeAccess::I18n.t(:ks_o_grass_plate, :x => x, :y => y) unless dir
      PokeAccess::I18n.t(:ks_o_grass_pad, :x => x, :y => y, :dir => PokeAccess::Routes::Text.dir(dir))
    end

    # The shortest way from a tile of a room over the loose plates to the last room, as [x, y, the way pressed on a pad];
    # nil with no way.
    def self.way(from, room, loose)
      todo = [[0, from, room, loose, []]]
      seen = {}
      until todo.empty?
        best = todo.min { |a, b| a[0] <=> b[0] }
        todo.delete(best)
        cost, at, here, loose, steps = best
        return steps if loose.empty? && here == LAST
        next if seen[[at, loose]]
        seen[[at, loose]] = true
        ROOMS[here][1].each do |id, x, y|
          next unless loose.include?(id)
          todo.push([cost + far(at, x, y), [x, y], here, loose.reject { |other| other == id }, steps.dup.push([x, y])])
        end
        ROOMS[here][2].each do |x, y, dir, to|
          dx, dy = PokeAccess::DIR_DELTA[dir]
          todo.push([cost + far(at, x, y) + THROW, [x + dx * REACH, y + dy * REACH], to, loose, steps.dup.push([x, y, dir])])
        end
      end
      nil
    end

    def self.far(at, x, y); (at[0] - x).abs + (at[1] - y).abs; end
  end
end

PokeAccess::Game.define("keishou") do
  flames = [1, 7, 8, 9]
  orbs = [14, 15, 16, 17, 18, 19]
  spirits = 27..34
  pads = [1, 9, 10] + (12..22).to_a
  plates = 23..26

  mechanic(:state, 104) do
    auto
    obstacle({ :events => flames }, :moving => true, :label => :ks_o_flame)
    sent_back :ks_o_flame_back, :to => [18, 37], :events => flames
    spot :at => [18, 23], :label => :ks_o_boulder_goal, :onto => true, :when => lambda { !$game_self_switches[[104, 10, "A"]] }
    hint lambda { PokeAccess::KEISHOU_FIRE_DREAM.hint }
    active { PokeAccess::Puzzles.assist? && !$game_self_switches[[104, 10, "A"]] }
  end

  mechanic(:state, 106) do
    auto
    obstacle({ :events => orbs }, :moving => true, :label => :ks_o_dark_orb)
    name 30, :ks_o_escort_orb
    sent_back :ks_o_orb_back, :to => [25, 61], :events => orbs
    watch :self => [13, "A"], :say => :ks_o_water_open
    spot :at => [10, 26], :label => :ks_o_orb_goal, :onto => true, :when => lambda { !$game_self_switches[[106, 13, "A"]] }
    hint lambda { PokeAccess::KeishouWaterEscort.hint }
    active { PokeAccess::Puzzles.assist? && !$game_self_switches[[106, 13, "A"]] }
  end

  tile_cost(:maps => [105], :tiles => lambda { |x, y| PokeAccess::KeishouGrassDream.pad?(x, y) }) do |_x, _y|
    PokeAccess::KeishouGrassDream::PAD_COST
  end
  mechanic(:state, 105) do
    auto
    obstacle({ :events => spirits }, :moving => true, :label => :ks_o_spirit)
    name pads, :ks_o_launch_pad, :when => lambda { |_ev| $game_switches[107] }
    name plates, :ks_o_floor_plate, :when => lambda { |ev| !$game_self_switches[[105, ev.id, "A"]] }
    count :ks_o_plates_down, :var => 83, :of => 4, :hide_zero => true
    sent_back :ks_o_spirit_back, :to => [8, 40], :events => spirits
    sent_back :ks_o_dream_exit_back, :to => [8, 40], :events => [7]
    sent_back :ks_o_pad_thrown, :events => pads, :forced => true
    hint lambda { PokeAccess::KeishouGrassDream.hint }
    active { PokeAccess::Puzzles.assist? && PokeAccess::KeishouGrassDream.ahead? }
  end
end
