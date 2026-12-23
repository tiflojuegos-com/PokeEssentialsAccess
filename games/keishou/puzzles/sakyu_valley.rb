# Sakyu Valley's ruins: parallel "Boulder position checks" read where the rocks lie, add to a count when one rests on its
# socket and switch a ladder or gate on when the count is full: Kuukan Ruins (map 136, var 55 to 3), Jikan Ruins (139, var 62
# to 2), Hankoshi Ruins (140, var 63 to 2) and Sakyu Temple (143, var 65 to 4). The sockets have no graphic of their own: the
# self switch A of each sensor is on once its rock is home, and the sensors of the first three ruins are listed here with the
# socket they watch, as [sensor, x, y]; the temple's sensors read tiles of either world.
#
# The game moves rocks and the player by itself too. Dark pads send a rock elsewhere: Kuukan's silver plate (event 28) takes
# the rock on (19, 7) to (9, 13), and a sensor takes the one left on (5, 21) to (14, 20) and the temple's on (30, 22) to
# (30, 31). Sensors throw a rock over a ledge from (5, 14) to (7, 14) in Jikan and from (11, 9) to (11, 7) in the temple. A
# temporal tile sends the player back a step after a spin, and Hankoshi's and the temple's exits cross to a twin world 30 or
# 40 tiles to the right, carrying the rocks over. With the assist, each socket of the first three ruins has its push plan
# (KeishouPushPlan), and leaving a ruin puts its rocks back, not its count; the temple's have their way by stages, read from
# where each rock lies in the world the player stands in, of the corner under way or else of the nearest one.
module PokeAccess
  module KeishouRuins
    @seen = {}
    @landed = {}

    # True while event id of the current map rests on to, where the game put it from from in a single frame.
    def self.landed?(id, from, to)
      ev = ($game_map.events[id] rescue nil)
      return false unless ev
      key = [$game_map.map_id, id, to]
      now = [ev.x, ev.y]
      was = @seen[key]
      @seen[key] = now
      @landed[key] = (was == from) if now == to && was != now
      @landed[key] = false unless now == to
      @landed[key] ? true : false
    end

    # True while event id of the current map stands within the box [x0, x1, y0, y1].
    def self.within?(id, box)
      ev = ($game_map.events[id] rescue nil)
      ev ? ev.x >= box[0] && ev.x <= box[1] && ev.y >= box[2] && ev.y <= box[3] : false
    end

    # The world the player is in, on a map whose twin world starts at column split.
    def self.world(split)
      twin?(split) ? :ks_o_world_distortion : :ks_o_world_normal
    end

    # True while the player stands in the twin world of a map whose twin starts at column split.
    def self.twin?(split)
      $game_player.x >= split
    end

    # True while the player stands within the box [x0, x1, y0, y1].
    def self.player_within?(box)
      inside?([$game_player.x, $game_player.y], box)
    end

    # True while the blue gems keep a timestamp on this map within the box [x0, x1, y0, y1] (S71, V59 to V61).
    def self.saved_within?(box)
      return false unless $game_switches[71] && $game_variables[61] == $game_map.map_id
      inside?([$game_variables[59], $game_variables[60]], box)
    end

    # True while tile lies within the box [x0, x1, y0, y1].
    def self.inside?(tile, box)
      tile ? tile[0] >= box[0] && tile[0] <= box[1] && tile[1] >= box[2] && tile[1] <= box[3] : false
    end
  end
end

PokeAccess::Game.define("keishou") do
  ruins = {
    136 => [55, 3, [[20, 11, 13], [21, 17, 13], [24, 14, 16]]],
    139 => [62, 2, [[8, 14, 16], [20, 14, 10]]],
    140 => [63, 2, [[9, 18, 13], [20, 10, 13]]],
    143 => [65, 4, [[14, 46, 7], [30, 46, 29], [35, 30, 7], [10, 30, 29]]]
  }
  twins = { 140 => 30, 143 => 40 }
  twin_tiles = { 140 => [5, 8, 10, 11, 12, 13] }
  rk = PokeAccess::KeishouRuins
  home = lambda { |map, sensor| $game_self_switches[[map, sensor, "A"]] }
  ruins.each do |map, (var, total, sockets)|
    mechanic(:state, map) do
      auto
      count :ks_ruin_rocks, :var => var, :of => total
      sockets.each do |sensor, x, y|
        spot :at => [x, y], :label => :ks_ruin_socket, :onto => true, :when => lambda { !home.call(map, sensor) }
      end
      split = twins[map]
      name twin_tiles[map], :ks_o_distortion_tile if twin_tiles[map]
      if split
        info { PokeAccess::KeishouRuins.world(split) }
        sent_back :ks_o_world_to_distortion, :from => [0, split - 1, 0, 99], :to => [split, 2 * split - 1, 0, 99]
        sent_back :ks_o_world_to_normal, :from => [split, 2 * split - 1, 0, 99], :to => [0, split - 1, 0, 99]
      end
    end
  end

  warped = lambda { |x, y| [:ks_o_rock_warped, { :x => x, :y => y }] }
  jumped = lambda { |x, y| [:ks_o_rock_jumped, { :x => x, :y => y }] }

  mechanic(:state, 136, :part => :pads) do
    auto
    spot :at => [19, 7], :label => :ks_o_dark_pad, :onto => true, :when => lambda { !home.call(136, 20) }
    spot :at => [5, 21], :label => :ks_o_dark_pad, :onto => true, :when => lambda { !home.call(136, 24) }
    name 28, :ks_o_silver_plate
    phase lambda { rk.landed?(1, [19, 7], [9, 13]) }, :title => warped.call(9, 13)
    phase lambda { rk.landed?(2, [5, 21], [14, 20]) }, :title => warped.call(14, 20)
    active { false }
  end

  aid = lambda { |test| lambda { PokeAccess::Puzzles.assist? && test.call } }
  plans = PokeAccess::KeishouRuinPlans

  rock = :ks_o_ruin_rock
  carry = lambda { |id, goal, label| { :event => id, :label => rock, :goal => goal, :goal_label => label } }

  mechanic(:state, 136, :part => :carry) do
    auto
    phase aid.call(lambda { plans.kuukan_shut? }), :quiet => true, :hint => lambda { plans.kuukan_shut }
    plans::KUUKAN.each do |sensor, plan, id, legs|
      open = lambda { !home.call(136, sensor) }
      phase aid.call(lambda { open.call && !plan.on? }), :quiet => true, :hint => lambda { plan.hint }
      legs.each do |box, (x, y), label|
        phase aid.call(lambda { open.call && (box.nil? || rk.within?(id, box)) }), :quiet => true, :hint => lambda { plan.hint },
              :track => carry.call(id, [x, y, x, y], label)
      end
    end
  end

  mechanic(:state, 139, :part => :pads) do
    auto
    name 4, :ks_o_temporal_tile
    name 12, :ks_o_cyan_gem
    name [13, 14], :ks_o_blue_gem
    spot :at => [5, 14], :label => :ks_o_brown_pad, :onto => true, :when => lambda { !home.call(139, 20) }
    sent_back :ks_o_temporal_back, :to => [9, 16], :events => [4]
    phase lambda { rk.landed?(1, [5, 14], [7, 14]) }, :title => jumped.call(7, 14)
    active { false }
  end

  mechanic(:state, 139, :part => :carry) do
    auto
    a_open = lambda { !home.call(139, 20) }
    b_open = lambda { !home.call(139, 8) }
    shut = lambda { rk.within?(7, [21, 21, 19, 19]) }
    saved = lambda { rk.saved_within?([18, 24, 13, 18]) }
    phase aid.call(lambda { (a_open.call || b_open.call) && plans.jikan_gem_room? }), :quiet => true,
          :hint => lambda { plans.jikan_gem_out }
    phase aid.call(lambda { b_open.call && plans::JIKAN_OUT.stage }), :quiet => true, :hint => lambda { plans::JIKAN_OUT.hint },
          :track => carry.call(7, [14, 16, 14, 16], :ks_ruin_socket)
    phase aid.call(lambda { b_open.call && shut.call && saved.call }), :quiet => true, :hint => :ks_o_jikan_revert_hint
    phase aid.call(lambda { b_open.call && saved.call }), :quiet => true, :hint => :ks_o_jikan_saved_hint
    phase aid.call(lambda { b_open.call && !plans::JIKAN_IN.on? }), :quiet => true, :hint => lambda { plans::JIKAN_IN.hint }
    phase aid.call(lambda { b_open.call && !shut.call }), :quiet => true, :hint => lambda { plans::JIKAN_IN.hint },
          :track => carry.call(7, [21, 16, 21, 16], :ks_o_boulder_goal)
    phase aid.call(lambda { a_open.call && !plans::JIKAN_POCKET.on? }), :quiet => true,
          :hint => lambda { plans::JIKAN_POCKET.hint }
    phase aid.call(lambda { a_open.call && rk.within?(1, [7, 14, 5, 14]) }), :quiet => true,
          :hint => lambda { plans::JIKAN_POCKET.hint }, :track => carry.call(1, [14, 10, 14, 10], :ks_ruin_socket)
    phase aid.call(a_open), :quiet => true, :hint => lambda { plans::JIKAN_POCKET.hint },
          :track => carry.call(1, [5, 14, 5, 14], :ks_o_brown_pad)
    phase aid.call(b_open), :quiet => true, :hint => lambda { plans::JIKAN_IN.hint },
          :track => carry.call(7, [21, 16, 21, 16], :ks_o_boulder_goal)
  end

  mechanic(:state, 140, :part => :carry) do
    auto
    plans::HANKOSHI_LEGS.each do |sensor, plan, legs|
      phase aid.call(lambda { !home.call(140, sensor) && !plan.on? }), :quiet => true, :hint => lambda { plan.hint }
      legs.each do |steps, in_twin, id, (x, y), label|
        phase aid.call(lambda { !home.call(140, sensor) && rk.twin?(30) == in_twin && plan.at?(steps) }), :quiet => true,
              :hint => lambda { plan.hint }, :track => carry.call(id, [x, y, x, y], label)
      end
      phase aid.call(lambda { !home.call(140, sensor) }), :quiet => true, :hint => lambda { plan.hint }
    end
  end

  mechanic(:state, 143, :part => :pads) do
    auto
    name [4, 19], :ks_o_temporal_tile
    name 23, :ks_o_cyan_gem
    name [15, 31, 32], :ks_o_blue_gem
    name [5, 12], :ks_o_silver_plate
    sent_back :ks_o_temporal_back, :to => [19, 12], :events => [4]
    sent_back :ks_o_temporal_back, :to => [16, 12], :events => [19]
    spot :at => [30, 22], :label => :ks_o_dark_pad, :onto => true, :when => lambda { !home.call(143, 10) }
    [[13, 20], [53, 20]].each do |tile|
      spot :at => tile, :label => :ks_o_dark_pad, :onto => true, :when => lambda { !home.call(143, 30) }
    end
    spot :at => [11, 9], :label => :ks_o_brown_pad, :onto => true, :when => lambda { !home.call(143, 14) }
    phase lambda { rk.landed?(33, [30, 22], [30, 31]) }, :title => warped.call(30, 31)
    phase lambda { [17, 24].map { |id| rk.landed?(id, [11, 9], [11, 7]) }.any? }, :title => jumped.call(11, 7)
    active { false }
  end

  mechanic(:state, 143, :part => :carry) do
    auto
    temple = PokeAccess::KeishouTemplePlans
    phase aid.call(lambda { temple.corner && !temple.plan.on? }), :quiet => true, :hint => lambda { temple.plan.hint }
    temple::LEGS.each do |corner, plan, legs|
      legs.each do |steps, in_twin, id, (x, y), label|
        phase aid.call(lambda { temple.corner == corner && temple.plan.equal?(plan) && rk.twin?(40) == in_twin && plan.at?(steps) }),
              :quiet => true, :hint => lambda { plan.hint }, :track => carry.call(id, [x, y, x, y], label)
      end
    end
    PokeAccess::KeishouTemplePlans::CORNERS.each do |corner, _sensor, _socket, _plans|
      phase aid.call(lambda { temple.corner == corner }), :quiet => true, :hint => lambda { temple.plan.hint }
    end
  end
end
