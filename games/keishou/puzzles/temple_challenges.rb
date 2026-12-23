# Yukino's Ice Slider Challenge (Yuki Temple B1F, map 275) and Masao's Fire Juggler Challenge (Netsu Temple B1F, map 273),
# optional: with three failures a pupil is fought instead and only the prize is lost. Yuki: four pressure plates over each of
# two ice courses (events 13 to 16 and 28 to 31), counted by var 150 against a timer; then a final challenge, started by event
# 33 (self switch A) and ended by it (B), on ice with six boulders (events 36 to 41), two stones that close the middle (34 on
# (37, 39) and 35 on (37, 49)), sixteen deflectors and the switch of event 76 on (37, 56). A deflector, whose arrow is the
# map's tile under it, pushes the player one tile the way it points; event 47 turns round once its self switch A is on, and
# 46 and 50 once their B is. A boulder on a deflector slides off by itself, stays fixed and switches it off. The way to the
# switch asks for boulder 40 alone, pushed down out of row 56. Netsu: three courses one after another, their boulders pushed
# onto sensors that read where they lie; a flame that touches puts them back.
module PokeAccess
  module KeishouTempleChallenges
    # The boulders that may stand in the way of the final's, and the tiles it is pushed and the player slides over.
    OTHERS = [36, 37, 38, 39, 41]
    LANE = (53..57).map { |y| [39, y] }.concat([[37, 56], [38, 56]])
    SWITCH = KeishouPushPlan.new(
      :ks_o_ice_final_hint, [[40, 39, 53]], [[:push, 39, 52, 2, 4], [:say, :ks_o_ice_final_slide]], :ks_o_ice_final_off,
      :clear => lambda { PokeAccess::KeishouTempleChallenges.open? }
    )

    # The keys that press the four plates of the first ice course within its time, from its way in on row 24.
    FIRST_ICE = [4, 8, 4, 2, 6, 2, 6, 8, 6, 8, 4, 2, 4, 2, 4, 2]

    # The hint of the first ice course: those keys in words.
    def self.first_ice
      PokeAccess::I18n.t(:ks_o_ice_first_hint, :keys => FIRST_ICE.map { |dir| PokeAccess::Routes::Text.dir(dir) }.join(", "))
    end

    # The three fire courses, as [the event whose self switch B ends it, its plan]; Masao's start lets their boulders be pushed.
    COURSES = [
      [16, KeishouPushPlan.new(
        :ks_o_fire_course1_hint, [[9, 29, 25]],
        [[:push, 29, 24, 2, 2], [:push, 30, 27, 4, 3], [:push, 26, 26, 2, 1], [:push, 27, 28, 4, 3], [:push, 23, 29, 8, 1],
         [:push, 24, 27, 4, 4], [:push, 19, 28, 8, 2], [:push, 20, 25, 4, 2]],
        :ks_o_fire_course_off, :given => true
      )],
      [20, KeishouPushPlan.new(
        :ks_o_fire_course2_hint, [[1, 45, 25]],
        [[:push, 44, 25, 6, 2], [:push, 47, 26, 8, 3], [:push, 46, 22, 6, 3], [:push, 50, 21, 2, 2], [:push, 49, 24, 6, 7],
         [:push, 57, 23, 2, 4], [:push, 58, 28, 4, 2], [:push, 55, 27, 2, 4], [:push, 56, 32, 4, 7], [:push, 48, 31, 2, 2],
         [:push, 49, 34, 4, 2]],
        :ks_o_fire_course_off, :given => true
      )],
      [26, KeishouPushPlan.new(
        :ks_o_fire_course3_hint, [[28, 35, 36], [29, 39, 36]],
        [[:push, 35, 35, 2, 3], [:push, 36, 39, 4, 6], [:push, 29, 40, 8, 1], [:push, 30, 38, 4, 2], [:push, 27, 37, 2, 2],
         [:push, 28, 40, 4, 2], [:push, 39, 35, 2, 3], [:push, 38, 39, 6, 1], [:push, 40, 38, 2, 2], [:push, 39, 41, 6, 1],
         [:push, 41, 40, 2, 5], [:push, 42, 46, 4, 4], [:push, 37, 47, 8, 4], [:push, 24, 40, 6, 4], [:push, 29, 39, 2, 1],
         [:push, 28, 41, 6, 2], [:push, 31, 40, 2, 7], [:push, 30, 48, 6, 5], [:push, 36, 47, 2, 4], [:push, 35, 52, 6, 1]],
        :ks_o_fire_course_off, :given => true
      )]
    ]

    # Whether no other boulder lies in the final's lane and the guide has a way over the ice to its next move.
    def self.open?
      lying = OTHERS.map { |id| $game_map.events[id] }.compact.map { |ev| [ev.x, ev.y] }
      return false if LANE.any? { |tile| lying.include?(tile) }
      rock = $game_map.events[40]
      x, y = rock && rock.y < 57 ? [39, rock.y - 1] : [37, 56]
      PokeAccess::Routes::Planner.plan(x, y, true).kind != :none
    end

    # The hint of the course under way or next, or nil once the three are over.
    def self.course
      found = COURSES.find { |id, _plan| !$game_self_switches[[273, id, "B"]] }
      found && found[1].hint
    end
  end
end

PokeAccess::Game.define("keishou") do
  plates = (13..16).to_a + (28..31).to_a
  deflectors = [42, 43, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 77]
  final_running = lambda { $game_self_switches[[275, 33, "A"]] && !$game_self_switches[[275, 33, "B"]] }
  arrows = { 42 => :left, 43 => :up, 46 => :right, 47 => :right, 48 => :left, 49 => :left, 50 => :left, 51 => :left, 52 => :left,
             53 => :left, 54 => :up, 55 => :up, 56 => :up, 57 => :up, 58 => :right, 77 => :right }
  flipped = lambda do |id|
    switched = $game_self_switches[[275, id, id == 47 ? "A" : "B"]]
    switched && [46, 47, 50].include?(id)
  end
  opposite = { :left => :right, :right => :left }
  deflector_label = lambda do |ev|
    way = arrows[ev.id]
    way = opposite[way] if flipped.call(ev.id)
    "ks_o_ice_deflector_#{way}".to_sym
  end

  mechanic(:state, 275) do
    auto
    name plates, :ks_o_pressure_plate, :when => lambda { |ev| !$game_self_switches[[275, ev.id, "A"]] }
    count :ks_o_plates_pressed, :var => 150, :of => 4, :hide_zero => true
    solved { $game_self_switches[[275, 33, "B"]] }
    arrival_hint :ks_o_yuki_rule, :once => true
    phase lambda { PokeAccess::Puzzles.assist? && !$game_self_switches[[275, 17, "B"]] }, :quiet => true,
          :hint => lambda { PokeAccess::KeishouTempleChallenges.first_ice }
  end

  mechanic(:state, 275, :part => :final) do
    auto
    name deflectors, lambda { |ev| deflector_label.call(ev) },
         :when => lambda { |ev| final_running.call && (ev.id == 47 || !$game_self_switches[[275, ev.id, "A"]]) }
    name 76, :ks_o_ice_switch, :when => lambda { |_ev| final_running.call && !$game_self_switches[[275, 76, "A"]] }
    watch :self => [33, "A"], :say => :ks_o_ice_final_rule
    hint lambda { PokeAccess::KeishouTempleChallenges::SWITCH.hint }
    active { PokeAccess::Puzzles.assist? && final_running.call }
  end

  mechanic(:state, 273) do
    auto
    obstacle({ :events => [13, 14, 15, 21, 22, 23, 24, 30, 31, 32, 34] }, :moving => true, :label => :ks_o_juggled_flame)
    hint lambda { PokeAccess::KeishouTempleChallenges.course }
    active { PokeAccess::Puzzles.assist? }
    solved { $game_self_switches[[273, 26, "B"]] }
    arrival_hint :ks_o_fire_course_rule, :once => true
  end
end
