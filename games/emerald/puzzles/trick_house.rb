# The Trick House off Route 110: each room ends at a door that opens once its scroll is read. Room 2 (map 222) needs its
# four floor pads in turn, (13,13), (2,5), (16,6) and (9,12), before the scroll at (16,15); room 6 (map 313) the
# switches at (17,23), (15,6) and (6,15) before the scroll at (6,12), and the one at (6,4) before the door; room 7 (map
# 314) four floor triggers, standing in its corridors, that each turn a statue or a trainer one step round. Leaving room
# 7 puts its statues back but not its triggers' self switches nor vars 180 to 183, so a trigger left halfway turns them
# out of step on the next visit: the assist searches the room (FLOOR7) from where the player and the statues stand,
# turning them as its pages would (PAGES7), for the walk to the scroll, or to the door once it is read, and says the
# first trigger on it. All checked by searches over each room; rooms 1, 3 and 5 are mazes the routes walk with their
# field moves, and 4 and 8 a boulder room and an ice room the routes push and slide through.
module PokeAccess
  module EmTrickHouse
    SCROLLS = { 168 => 19, 222 => 13, 275 => 7, 202 => 2, 313 => 12, 314 => 14 }
    STEPS = {
      222 => [[172, 4, [13, 13]], [173, 7, [2, 5]], [174, 10, [16, 6]], [179, 15, [9, 12]], [175, 13, [16, 15]],
              [177, 1, [15, 2]]],
      313 => [[1137, 7, [17, 23]], [1139, 9, [15, 6]], [1140, 1, [6, 15]], [1142, 12, [6, 12]], [1141, 11, [6, 4]],
              [1143, 13, [19, 3]]]
    }
    SWITCHES = { 222 => [4, 7, 10, 15], 313 => [1, 6, 7, 9, 11] }
    ROOM7 = 314
    SCROLL7 = 1147
    DOOR7 = 1148
    TRIGGERS7 = [7, 5, 9, 11]
    AT7 = { 7 => [16, 21], 5 => [8, 16], 9 => [17, 9], 11 => [14, 8], :scroll => [14, 19], :door => [21, 3] }
    STAND7 = { :scroll => [13, 19], :door => [21, 4] }
    WIDE7 = 16
    FLOOR7 = ["................",
              "..**.**.**.****.",
              "..**.**.*****...",
              "..**.**.......*.",
              "..**.*....***.*.",
              "..*******...*.*.",
              "....**.******.*.",
              ".****.......*.*.",
              ".*....*******.*.",
              ".*.*****...**.*.",
              ".*.*........*.*.",
              "...*.*...*..*...",
              ".***.**..*..*.*.",
              ".***.......****.",
              ".************.*.",
              "............*.*.",
              "..*****..**.*.*.",
              "....**...**.***.",
              ".**....******.*.",
              ".****..*.**.*.*.",
              ".*******.**....."].join
    WARPS7 = { [8, 13] => [9, 19], [10, 5] => [12, 15], [12, 5] => [21, 13], [21, 6] => [15, 4], [9, 5] => [16, 15] }
    TURNED7 = [3, 4, 6, 8, 10]
    VARS7 = { 7 => 180, 5 => 181, 9 => 182, 11 => 183 }
    PAGES7 = {}
    { 7 => [{ 4 => [0, 1], 3 => [-1, 0] }, { 4 => [1, 0], 3 => [0, 1] }, { 4 => [0, -1], 3 => [1, 0] },
            { 4 => [-1, 0], 3 => [0, -1] }],
      5 => [{ 6 => [-1, 0] }, { 6 => [0, 1] }, { 6 => [1, 0] }, { 6 => [0, -1] }],
      9 => [{ 8 => [0, 1] }, { 8 => [1, 0] }, { 8 => [0, -1] }, { 8 => [-1, 0] }],
      11 => [{ 10 => [-1, 0] }, { 10 => [0, 1] }, { 10 => [1, 0] }, { 10 => [0, -1] }] }.each do |t, moves|
      var = VARS7[t]
      PAGES7[t] = [[1, nil, false, moves[0], [var, :set, 0], true]] +
                  (1..3).map { |i| [1, [var, i - 1], true, moves[i], [var, :set, i], true] } +
                  [[3, [var, 3], true, {}, [var, :sub, 4], false]]
    end

    # The next step of a room of switches: [switch, event, [x, y]] of the first not on yet, or nil.
    def self.next_step(map)
      STEPS[map].find { |sw, _, _| !$game_switches[sw] }
    end

    # The assist's line in a room of switches: the next control, the scroll or the door, and where it lies.
    def self.hint(map)
      step = next_step(map)
      return nil unless step
      sw, id, (x, y) = step
      key = if id == SCROLLS[map] then :em_trick_scroll_hint
            elsif sw == STEPS[map].last[0] then :em_trick_door_hint
            else :em_trick_next
            end
      [key, { :place => PokeAccess::EmPuzzles.place(x, y) }]
    end

    # Whether trigger t's turn is halfway.
    def self.halfway7?(t)
      $game_self_switches[[ROOM7, t, "A"]] ? true : false
    end

    # The square of FLOOR7 a tile of room 7 is.
    def self.cell7(x, y)
      (x - 7) + (y - 3) * WIDE7
    end

    # What each trigger's steps do from now on: the squares its statues take after each, and the one they come round to.
    def self.turns7
      TRIGGERS7.map do |t|
        ids = PAGES7[t][0][3].keys
        now = {}
        ids.each { |id| ev = $game_map.events[id]; now[id] = [ev.x, ev.y] if ev }
        left = halfway7?(t) ? [3 - $game_variables[VARS7[t]].to_i, 1].max : 0
        places = [now].concat(PokeAccess::EmPuzzles.replay(ROOM7, t, PAGES7[t], left + 3))
        [places.map { |at| ids.map { |id| at[id] ? cell7(at[id][0], at[id][1]) : nil } }, left]
      end
    end

    # The squares each warp of room 7 leads to, either way.
    def self.warps7
      out = {}
      WARPS7.each { |a, b| out[cell7(a[0], a[1])] = cell7(b[0], b[1]); out[cell7(b[0], b[1])] = cell7(a[0], a[1]) }
      out
    end

    # The first trigger stepped on along the shortest walk to a place of STAND7, :done when there is none, nil when no
    # walk gets there. The steps taken on the four triggers are the digits of one number in base 8. A step that brings a
    # statue onto its own trigger is kept off: it shuts the player in.
    def self.search7(place)
      turns = turns7
      warps = warps7
      triggers = TRIGGERS7.map { |t| cell7(AT7[t][0], AT7[t][1]) }
      goal = cell7(STAND7[place][0], STAND7[place][1])
      queue = [[cell7($game_player.x, $game_player.y), 0, :done]]
      seen = { queue[0][0, 2] => true }
      statues = {}
      i = 0
      while i < queue.length
        at, steps, first = queue[i]
        i += 1
        return first if at == goal
        taken = statues7(turns, steps, statues)
        [1, -1, WIDE7, -WIDE7].each do |d|
          to = at + d
          next if FLOOR7[to, 1] != "*" || taken.include?(to)
          k = triggers.index(to)
          now = k ? step7(turns[k], steps, 3 * k) : steps
          key = [warps[to] || to, now]
          next if seen[key] || (k && statues7(turns, now, statues).include?(to))
          seen[key] = true
          queue << [key[0], now, first == :done && k ? TRIGGERS7[k] : first]
        end
      end
      nil
    end

    # search7's answer, kept until a statue or a trigger's turn changes: walking about alone changes no way.
    def self.way7(place)
      turns = TRIGGERS7.map { |t| [halfway7?(t), $game_variables[VARS7[t]].to_i] }
      stand = TURNED7.map { |id| ev = $game_map.events[id]; ev && [ev.x, ev.y] }
      key = [place, turns, stand]
      @way7 = [key, search7(place)] unless @way7 && @way7[0] == key
      @way7[1]
    end

    # Forgets the answer kept: the player comes into the room by its door.
    def self.forget7; @way7 = nil; end

    # The squares the statues stand on after steps, kept in known.
    def self.statues7(turns, steps, known)
      known[steps] ||= (0..3).map { |k| turns[k][0][(steps >> (3 * k)) & 7] }.flatten
    end

    # The steps taken once one more is on the trigger whose digit starts at bit.
    def self.step7(turn, steps, bit)
      places, left = turn
      n = (steps >> bit) & 7
      steps + (((n + 1 < places.length ? n + 1 : left) - n) << bit)
    end

    # The assist's line in room 7: the trigger to step on next, the scroll or the door. Only trigger 7 left one step
    # short shuts the way for good: that step and coming back in open it again. On the trigger itself, how to step on it
    # once more.
    def self.hint7
      goal = $game_switches[SCROLL7] ? :door : :scroll
      step = way7(goal)
      return [goal == :door ? :em_trick_door_hint : :em_trick_scroll_hint, { :place => place7(goal) }] if step == :done
      return on7?(step) ? :em_step_again : [:em_trick_next, { :place => place7(step) }] if step
      return :em_trick7_reenter unless halfway7?(7)
      return [:em_trick7_finish, { :place => place7(7) }] unless on7?(7)
      PokeAccess.sentences([PokeAccess::I18n.t(:em_step_again), PokeAccess::I18n.t(:em_trick7_reenter)])
    end

    # Whether the player stands on a trigger of room 7.
    def self.on7?(id)
      AT7[id] == [$game_player.x, $game_player.y]
    end

    # Where a control of room 7 lies from the player.
    def self.place7(key)
      PokeAccess::EmPuzzles.place(AT7[key][0], AT7[key][1])
    end
  end
end

PokeAccess::Game.define("emerald") do
  trick = PokeAccess::EmTrickHouse
  [:map, :reset].each { |epoch| PokeAccess::World::Epoch.on(epoch) { trick.forget7 } }
  trick::SCROLLS.each do |map, id|
    mechanic(:state, map, :part => :scroll) do
      auto
      name id, :em_trick_scroll
    end
  end

  trick::STEPS.each do |map, steps|
    mechanic(:state, map) do
      auto
      steps.each { |sw, _, _| watch :switch => sw, :quiet => true }
      controls
      name trick::SWITCHES[map], :em_trick_switch
      phase lambda { PokeAccess::Puzzles.assist? && trick.next_step(map) }, :quiet => true, :hint => lambda { trick.hint(map) }
      solved(nil, :quiet => true) { !trick.next_step(map) }
    end
  end

  mechanic(:state, trick::ROOM7) do
    auto
    name [3, 6, 10], :em_statue
    name trick::TRIGGERS7, :em_statue_switch, :assist => true
    on_use trick::TRIGGERS7, :em_statues_turned
    phase lambda { PokeAccess::Puzzles.assist? }, :quiet => true, :hint => lambda { trick.hint7 }
    solved(nil, :quiet => true) { $game_switches[trick::DOOR7] }
  end
end
