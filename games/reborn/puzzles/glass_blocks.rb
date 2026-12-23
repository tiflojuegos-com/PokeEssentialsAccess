# Glass Workstation's psychic glass blocks (map 732): fourteen blocks (variables 408 to 421), a core and pieces drawn
# with a glass tile. With Espeon following (switch 947) a piece waits for a key and the block's page moves it one to
# four tiles that way, never towards the player. They gate the glass floor EV53 (48,27) and the reader EV174 (40,8).
# The way through them is RebornGlassPlan's, worked out from the live state.
module PokeAccess
  module RebornGlassBlocks
    MAP = 732
    GLACEON = 946
    ESPEON = 947
    LOWER = 410
    CLEARED = 953
    ELEVATORS = 957
    ATRIUM = 958
    STORY = 391
    VARS = (408..421).to_a
    OPPOSITE = { 2 => 8, 8 => 2, 4 => 6, 6 => 4 }
    DIR_WORD = { 2 => :dir_down, 4 => :dir_left, 6 => :dir_right, 8 => :dir_up }
    NAME = /\AGB(\d+)(Core|B)/
    LISTED = /\AGB\d+Core(A)?\z/
    MOVED = { 1 => { 1 => 2 }, 2 => { 1 => 8 }, 3 => { 1 => 2 }, 4 => { 1 => 4 }, 5 => { 1 => 2 }, 6 => { 1 => 8 },
              7 => { 1 => 8 }, 8 => { 1 => 8 }, 9 => { 1 => 2 }, 10 => { 1 => 4, 2 => 6 }, 11 => { 1 => 2 },
              12 => { 1 => 6, 2 => 6 }, 13 => { 1 => 4, 2 => 6 }, 14 => { 1 => 6 } }
    GOALS = { :glass => [[48, 28], :rbri_goal_glass, :rbri_spot_glass],
              :reader => [[40, 9], :rbri_goal_reader, :rbri_spot_reader],
              :doors => [[39, 9], :rbri_goal_doors, :rbri_spot_doors] }
    # The lifts' tiles by the spot each stands on, and the way out of the room the blocks can shut with its door inside.
    LIFT_TILES = { "a" => [70, 24], "b" => [6, 24] }
    WAY_OUT = [43, 48]
    # The waiting tile in a narrow way, where the partner is left from the south.
    NECK = [42, 15]
    GOAL_SPOTS = { :glass => "t", :reader => "F", :doors => "E" }

    # The story phase the blocks gate as things stand: the glass floor, the reader, the doors, or nil.
    def self.phase
      return nil unless $game_map && $game_map.map_id == MAP && !$game_switches[CLEARED]
      story = $game_variables[STORY].to_i
      return nil if story < 23 || story >= 47
      return :glass unless $game_switches[ELEVATORS]
      return :doors if $game_switches[ATRIUM]
      PokeAccess::Engine.bag_quantity(:METEORCARD).to_i > 0 ? :reader : nil
    end

    # The live state as the plan takes it, nil with the player off its floor; a partner on the catwalks comes down by
    # the west lift.
    def self.plan_state
      plan = PokeAccess::RebornGlassPlan
      spot = plan.spot_by($game_player.x, $game_player.y)
      return nil unless spot
      values = plan::INDEX.sort_by { |_of, i| i }.map { |of, _i| value(of) }.join
      [values, spot, [:e, :g].find { |who| follows?(who) }, wait_spot(:g), wait_spot(:e)]
    end

    # A block's value, or whether a channel is frozen.
    def self.value(of)
      return $game_variables[of].to_i >= 1 ? 1 : 0 if of > VARS.length
      $game_variables[VARS[of - 1]].to_i
    end

    # The spot a partner waits on, marked as where it waits now, or nil while it follows or is nowhere here.
    def self.wait_spot(who)
      return nil if follows?(who)
      return PokeAccess::RebornGlassPlan::LIFTS[1] if upstairs?(who)
      at = waiting(who)
      spot = at && PokeAccess::RebornGlassPlan.spot_by(at[0], at[1])
      spot && "#{spot}!"
    end

    # What the plan minds of the partners waiting here: the tile, whether it parts the floor (on the player's own spot
    # which side they are on is not told) and whether the other can be swapped for it there.
    def self.live(state)
      plan = PokeAccess::RebornGlassPlan
      found = {}
      [[:g, state[3]], [:e, state[4]]].each do |who, place|
        next unless place && place[1, 1] == "!"
        x, y = waiting(who)
        found[who] = { :tile => [x, y], :spot => place[0, 1], :clear => plan.clear?(x, y),
                       :parts => place[0, 1] != state[1] && plan::CHOKES.include?([x, y]) }
      end
      found
    end

    # The steps left to the phase's goal, the fewest from the live state: empty where it is in reach, nil out of a phase
    # or with a partner still needed that waits nowhere here.
    def self.steps
      ph = phase
      state = ph && plan_state
      return nil unless state
      plan = PokeAccess::RebornGlassPlan
      lifts = $game_switches[ELEVATORS] ? true : false
      partners = live(state)
      key = [ph, state[0], plan.region(state[0], state[1], lifts), state[2, 3], lifts, partners]
      goal = [GOAL_SPOTS[ph], GOALS[ph][0]]
      @steps = [key, plan.solve(state, goal, lifts, partners)] unless @steps && @steps[0] == key
      from = [key, state[1], player_at]
      @told = [from, clear_way(@steps[1], state, partners)] unless @told && @told[0] == from
      @told[1]
    end

    # The steps with what the partners in the way of the next ones ask first, or the way out with none.
    def self.clear_way(steps, state, partners)
      spots = PokeAccess::RebornGlassPlan.reach(state[0], state[1], false, [])
      todo = steps || way_out(state, spots)
      who, at = todo && between(todo, partners, state[0], spots)
      return todo unless who
      at = 0 unless in_way([:fetch, who], partners, state[0], spots)
      first = at == 0 && aside(state[2], partners[who][:tile], spots)
      todo[0, at].concat([first || [:fetch, who]]).concat(todo[at..-1])
    end

    # Before the partner in the way is fetched, the one that follows left on this side of it; nil with no room for it.
    def self.aside(with, tile, spots)
      plan = PokeAccess::RebornGlassPlan
      return nil unless with
      plan::PARK.each do |spot, tiles|
        next unless spots[spot]
        free = tiles.reject { |t| t == tile || t == NECK || !room_beside?(t, tile, spots) }
        at = free.find { |t| plan.joins?(player_at, t, tile, spots) }
        return [:leave, with, spot, at] if at
      end
      nil
    end

    # Out by the door of the room the blocks shut, to come back by the lifts, with the partner that waits in it; nil
    # elsewhere.
    def self.way_out(state, spots)
      return nil unless $game_switches[ELEVATORS] && spots[PokeAccess::RebornGlassPlan.spot(*WAY_OUT)]
      left = state[2] ? nil : [:e, :g].find { |who| waiting(who) && spots[wait_spot(who)[0, 1]] }
      left ? [[:fetch, left], [:out]] : [[:out]]
    end

    # The tile a step is made at, the phase's goal with none left.
    def self.target(step)
      return GOALS[phase][0] unless step
      case step[0]
      when :fetch then waiting(step[1])
      when :leave then step[3] || park(step[1], step[2])
      when :out then WAY_OUT
      else step[2]
      end
    end

    # The waiting tile of a spot for the partner that follows, but for one the other is on.
    def self.park(who, spot)
      other = waiting(who == :e ? :g : :e)
      PokeAccess::RebornGlassPlan::PARK[spot].find { |t| t != other }
    end

    # The partner in the way of a step up to the next move or the goal, unless the steps fetch it before, with that
    # step's place among them; or nil.
    def self.between(todo, partners, values, spots)
      left = partners.dup
      todo.each_with_index do |step, i|
        who = in_way(step, left, values, spots)
        return [who, i] if who
        return nil unless [:fetch, :leave].include?(step[0])
        left.delete(step[1]) if step[0] == :fetch
      end
      who = in_way(nil, left, values, spots)
      who && [who, todo.length]
    end

    # The partner that stands between the player and a step's tile, with no block to blame, or on the only tile beside
    # the one to leave the other on; or nil.
    def self.in_way(step, partners, values, spots)
      tile = target(step)
      others = partners.keys.reject { |who| step == [:fetch, who] }
      return nil if others.empty? || tile.nil?
      legs(tile, values, spots).each do |from, to, joined|
        shutting = others.find { |w| !PokeAccess::RebornGlassPlan.joins?(from, to, partners[w][:tile], joined) }
        return shutting if shutting
      end
      step && step[0] == :leave && others.find { |w| !room_beside?(tile, partners[w][:tile], spots) } || nil
    end

    # The walk to a tile as [from, to, spots joined]: straight, or to a lift and on from the other one.
    def self.legs(tile, values, spots)
      plan = PokeAccess::RebornGlassPlan
      spot = plan.spot_by(tile[0], tile[1])
      return [[player_at, tile, spots]] if spots[spot]
      near = $game_switches[ELEVATORS] && LIFT_TILES.keys.find { |s| spots[s] }
      return [] unless near
      far = LIFT_TILES.keys.find { |s| s != near }
      beyond = plan.reach(values, far, false, [])
      out = [[player_at, LIFT_TILES[near], spots]]
      beyond[spot] ? out << [LIFT_TILES[far], tile, beyond] : out
    end

    # Whether a step can be taken off a tile with a partner on another.
    def self.room_beside?(tile, taken, spots)
      plan = PokeAccess::RebornGlassPlan
      plan.beside(tile).any? { |t| t != taken && spots[plan.spot(t[0], t[1])] } || !spots[plan.spot(tile[0], tile[1])]
    end

    # True while the player walks the lower floor, where the plan is.
    def self.below?
      $game_switches[LOWER] ? true : false
    end

    # Where a partner waits on this map, [x, y], or nil while it follows or is elsewhere.
    def self.waiting(who)
      follow, vx, vy = who == :e ? [ESPEON, 406, 407] : [GLACEON, 404, 405]
      return nil if $game_switches[follow]
      x = $game_variables[vx].to_i
      x == 0 ? nil : [x, $game_variables[vy].to_i]
    end

    def self.follows?(who)
      $game_switches[who == :e ? ESPEON : GLACEON] ? true : false
    end

    def self.upstairs?(who)
      $game_switches[who == :e ? 965 : 964] ? true : false
    end

    def self.who(who)
      who == :e ? :rbri_espeon : :rbb_glass_glaceon
    end

    def self.player_at
      [$game_player.x, $game_player.y]
    end

    def self.where(xy)
      PokeAccess::Locator.dir_phrase(xy[0] - $game_player.x, xy[1] - $game_player.y)
    end

    # Fetching a partner, as [line, tile, spot]: where it waits, or upstairs.
    def self.fetch_advice(who)
      i18n = PokeAccess::I18n
      name = i18n.t(who(who))
      return [i18n.t(:rbri_fetch_upper, :who => name), nil, nil] if upstairs?(who)
      at = waiting(who)
      [i18n.t(:rbri_fetch, :who => name, :where => where(at)), at, i18n.t(:rbri_spot_partner, :who => name)]
    end

    # Leaving the partner that follows on a tile, as [line, tile, spot].
    def self.leave_advice(who, tile)
      i18n = PokeAccess::I18n
      name = i18n.t(who(who))
      here = tile == player_at
      line = here ? i18n.t(:rbri_leave_here, :who => name) : i18n.t(:rbri_leave, :who => name, :where => where(tile))
      line = "#{line} #{i18n.t(:rbri_leave_south)}" if tile == NECK
      [line, tile, i18n.t(:rbri_spot_leave, :who => name)]
    end

    # What is said with no steps: the partner still needed that waits nowhere here, or that the player is off the floor.
    def self.no_steps
      i18n = PokeAccess::I18n
      gone = plan_state && [:g, :e].find { |w| !follows?(w) && wait_spot(w).nil? }
      line = gone ? i18n.t(:rbri_fetch_lost, :who => i18n.t(who(gone))) : i18n.t(:rbri_glass_off)
      [line, nil, nil]
    end

    # With the assist, what the plan asks now: [line, tile to point at, its spot], or nil out of a phase.
    def self.advice
      return nil unless PokeAccess::Puzzles.assist? && phase && below?
      todo = steps
      return no_steps unless todo
      step = todo[0]
      return [goal_line, GOALS[phase][0], PokeAccess::I18n.t(GOALS[phase][2])] unless step
      case step[0]
      when :fetch then fetch_advice(step[1])
      when :leave then leave_advice(step[1], target(step))
      when :out then [PokeAccess::I18n.t(:rbri_glass_out), WAY_OUT, PokeAccess::I18n.t(:rbri_spot_out)]
      else [move_line(step, todo.count { |t| [:e, :g].include?(t[0]) }), step[2], move_spot(step)]
      end
    end

    # With the assist, the info key's plan: the errand, the move, the goal, or that there is no way on.
    def self.step_line
      a = advice
      a && a[0]
    end

    # The move in words: from where, facing what, the key for a block, and the moves left with it.
    def self.move_line(step, left)
      i18n = PokeAccess::I18n
      opts = { :left => left, :face => PokeAccess::Routes::Text.toward(step[3]) }
      opts.merge!(:n => step[1], :dir => i18n.t(DIR_WORD[step[4]])) if step[0] == :e
      here = step[2] == player_at
      opts[:where] = where(step[2]) unless here
      key = step[0] == :e ? :rbrc_glass_step : :rbri_step_freeze
      i18n.t(here ? "#{key}_here".to_sym : key, opts)
    end

    # The move's spot in words.
    def self.move_spot(step)
      i18n = PokeAccess::I18n
      return i18n.t(:rbrc_glass_spot, :n => step[1], :dir => i18n.t(DIR_WORD[step[4]])) if step[0] == :e
      i18n.t(:rbri_spot_freeze, :dir => PokeAccess::Routes::Text.toward(step[3]))
    end

    # The goal of the phase, reached: where to stand.
    def self.goal_line
      tile, key, _spot = GOALS[phase]
      i18n = PokeAccess::I18n
      tile == player_at ? i18n.t("#{key}_here".to_sym) : i18n.t(key, :where => where(tile))
    end

    # The tile the assist points at: the next move's, the partner's or the errand's, or the goal.
    def self.stand_at
      a = advice
      a && a[1]
    end

    # The assist's spot in words.
    def self.spot_label
      a = advice
      a && a[2]
    end

    # The channel Glaceon freezes next with the assist, for glass_channels' names, or nil.
    def self.next_channel
      todo = PokeAccess::Puzzles.assist? && below? && steps
      step = todo && todo.find { |s| s[0] == :g }
      step && step[1]
    end

    # A block's number by its piece's event name, or nil.
    def self.block_of(ev)
      m = ev.name.to_s.match(NAME)
      m && m[1].to_i
    end

    def self.label(ev)
      n = block_of(ev)
      n && PokeAccess::I18n.t(:rbrc_glass_block, :n => n)
    end

    # What using a piece says: with Espeon, that it waits for a direction, and with the assist the planned key when the
    # piece is of the planned block and the player does not face the way it goes.
    def self.use_line(ev)
      return nil unless $game_switches[ESPEON]
      i18n = PokeAccess::I18n
      step = PokeAccess::Puzzles.assist? && (steps || [])[0]
      if step && step[0] == :e && step[1] == block_of(ev) && $game_player.direction != OPPOSITE[step[4]]
        return i18n.t(:rbrc_glass_wait_key, :dir => i18n.t(DIR_WORD[step[4]]))
      end
      i18n.t(:rbrc_glass_wait)
    end

    # A block's variable said by its value: in its place, or moved and which way.
    def self.words(n)
      w = { 0 => :rbrc_glass_home }
      MOVED[n].each do |value, dir|
        w[value] = lambda { PokeAccess::I18n.t(:rbri_glass_moved, :dir => PokeAccess::Routes::Text.toward(dir)) }
      end
      w
    end

    # The info key's line: the blocks out of their place and which way, or that all stand in it.
    def self.info_text
      i18n = PokeAccess::I18n
      items = []
      VARS.each_with_index do |v, i|
        dir = MOVED[i + 1][$game_variables[v].to_i]
        items << i18n.t(:rbri_glass_moved_item, :n => i + 1, :dir => PokeAccess::Routes::Text.toward(dir)) if dir
      end
      return i18n.t(:rbri_glass_none_moved) if items.empty?
      i18n.t(:rbri_glass_moved_list, :list => items.join(", "))
    end

    # The rule, said on arriving while the blocks still gate the story.
    def self.rule
      phase ? :rbri_glass_rule : nil
    end

    def self.done?
      return true if $game_switches[CLEARED]
      $game_variables[STORY].to_i >= 47
    end
  end
end

PokeAccess::Game.define("reborn") do
  gb = PokeAccess::RebornGlassBlocks
  mechanic(:state, gb::MAP, :part => :glass_blocks) do
    auto
    name gb::NAME, lambda { |ev| gb.label(ev) }, :when => lambda { |ev| ev.name.to_s =~ gb::LISTED }
    on_use gb::NAME, lambda { |ev| gb.use_line(ev) }
    gb::VARS.each_with_index do |v, i|
      watch :var => v, :label => [:rbrc_glass_block, { :n => i + 1 }], :words => gb.words(i + 1)
    end
    info { gb.info_text }
    spot :at => lambda { gb.stand_at }, :label => lambda { gb.spot_label }, :assist => true, :onto => true
    arrival_hint lambda { gb.rule }
    hint lambda { gb.step_line }
    active { !gb.phase.nil? && gb.below? }
    solved(nil, :quiet => true) { gb.done? }
  end
end
