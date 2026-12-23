# The Altering Cave of Outcast Island. Upstairs (map 255) a cracked floor tile (EV6) drops a walker to the floor below
# and opens into a hole when ridden over on the bicycle; with it open, a parallel event (EV24) drops the two boulders
# EV16 and EV22 that reach its tile, (8,15), adding to variable 53; a third boulder (EV2) counts for nothing. Downstairs
# (map 256) they come back as EV10 and EV11, and a parallel event (EV12) drops one into the hole EV8 at (21,30), over an
# item, when it stands right of it with the player pressing left from (23,30), or above it pressed down from (21,28),
# and into the hole EV2 at (27,8), over the way on, from (28,8), pressing left from (29,8). A plain push never moves a
# boulder onto a hole: the press against it does. Leaving either floor puts the boulders not yet dropped back; the
# walker's way back to those downstairs is to fall again. One EV11 dropped in the southern hole blocks, unseen, EV10's
# way north once the floor is left (its last page is not through): the way on is then shut for good.
module PokeAccess
  module SeviiAlteringCave
    UPPER = 255
    LOWER = 256
    CRACK = [8, 15]
    # Each hole of the lower floor => the ways to drop a boulder in it: [the boulder's tile, the player's, the press].
    HOLES = { 8 => [[[22, 30], [23, 30], 4], [[21, 29], [21, 28], 2]],
              2 => [[[28, 8], [29, 8], 4]] }
    # Each boulder of the lower floor => the drops upstairs (variable 53) that bring it down.
    NEEDS = { 10 => 1, 11 => 2 }
    # The boulders upstairs, the two that count first.
    UPSTAIRS = [22, 16, 2]
    # The tile before each floor's way out on foot, and the column past the ledge that only leads to the lower one's.
    OUT = { UPPER => [20, 23], LOWER => [34, 15] }
    PAST_LEDGE = 33
    WORDS = { 2 => :sevii_dir_down, 4 => :sevii_dir_left, 6 => :sevii_dir_right, 8 => :sevii_dir_up }

    # True once a hole of the lower floor holds a boulder (its own switch A).
    def self.filled?(ev)
      $game_self_switches[[LOWER, ev, "A"]] ? true : false
    end

    # True once the crack upstairs is open (its own switch A).
    def self.crack_open?
      $game_self_switches[[UPPER, 6, "A"]] ? true : false
    end

    # True while a boulder stands on the lower floor: dropped from upstairs and not yet in a hole.
    def self.present?(id)
      $game_variables[53].to_i >= NEEDS[id] && !$game_self_switches[[LOWER, id, "A"]]
    end

    # True once both holes of the lower floor are filled.
    def self.done?
      filled?(8) && filled?(2)
    end

    # True with the southern hole filled by EV11 and the northern one still open: only EV10 is left, and only until the
    # player leaves the floor.
    def self.last_chance?
      filled?(8) && !filled?(2) && present?(10)
    end

    # The boulders of the current map that can be pushed.
    def self.rocks
      $game_map.map_id == LOWER ? [10, 11].select { |id| present?(id) } : UPSTAIRS.reject { |id| dropped_upstairs?(id) }
    end

    # The boulders of each floor and the pushes they take, the crack upstairs kept off.
    ROOMS = { UPPER => PokeAccess::Puzzles::Boulders.new(:rocks => lambda { rocks }, :shut => lambda { [CRACK] }),
              LOWER => PokeAccess::Puzzles::Boulders.new(:rocks => lambda { rocks }) }

    def self.room; ROOMS[$game_map.map_id]; end

    def self.dropped_upstairs?(id)
      $game_self_switches[[UPPER, id, "A"]] ? true : false
    end

    # What the hint and the list tell now: [:push, tile to push from, direction, pushes that way], [:press, tile,
    # direction], the key of a line, or nil.
    def self.step
      $game_map.map_id == LOWER ? lower_step : upper_step
    end

    # The lower floor: EV10 to the southern hole, then EV11 to the northern one, the other out of the way only where it has
    # to be; EV10 to that one where EV11 took its own.
    def self.lower_step
      return nil if done?
      return drop(10, 2) || :sevii_altering_dead if last_chance?
      jobs = [[10, 8], [11, 2]].select { |id, hole| rocks.include?(id) && !filled?(hole) }
      return $game_variables[53].to_i < NEEDS[10] ? :sevii_altering_none : :sevii_altering_second if jobs.empty?
      return :sevii_altering_far if $game_player.x >= PAST_LEDGE
      [true, false].each { |alone| jobs.each { |id, hole| (act = drop(id, hole, alone)) && (return act) } }
      way_out
    end

    # The upper floor: the crack opened on the bicycle, then the boulders that count onto it while the lower floor needs
    # them, then the way down.
    def self.upper_step
      return nil if done?
      return :sevii_altering_dead if last_chance?
      return clear_crack(false) || :sevii_altering_upper_down if enough_below?
      return clear_crack(true) || :sevii_altering_upper_bike unless crack_open?
      [true, false].each do |alone|
        UPSTAIRS[0, 2].each do |id|
          act = room.toward(id, [[CRACK, nil]], alone)
          return pushed(act) if act && act != :there
        end
      end
      way_out
    end

    # True once the boulders below are as many as the holes still open.
    def self.enough_below?
      [8, 2].reject { |hole| filled?(hole) }.length <= [10, 11].select { |id| present?(id) }.length
    end

    # What takes the boulders off the crack, so it can be walked onto, or ridden across; nil when it can already.
    def self.clear_crack(across)
      act = room.passing(CRACK, across)
      return nil if act == :there
      act ? pushed(act) : way_out
    end

    # A push as a step.
    def self.pushed(act); [:push, act.from, act.dir, act.n]; end

    # The next push of boulder id toward a hole, or of another in its way unless alone, the press that drops it once beside
    # it, or nil where there is no way.
    def self.drop(id, hole, alone = true)
      act = room.toward(id, HOLES[hole].map { |way| way[0, 2] }, alone)
      return act && pushed(act) unless act == :there
      ev = $game_map.events[id]
      way = HOLES[hole].find { |at, stand, _dir| at == [ev.x, ev.y] && room.opening(stand) == :there }
      [:press, way[1], way[2]]
    end

    # With no way for the boulders: leave the floor, which puts them back, after what pushes open the way to its door;
    # else the ways out that need no walk.
    def self.way_out
      act = room.opening(OUT[$game_map.map_id])
      return :sevii_altering_trapped unless act
      return pushed(act) unless act == :there
      $game_map.map_id == LOWER ? :sevii_altering_lower_reset : :sevii_altering_upper_reset
    end

    # The tile the next step is made from, as [x, y], or nil.
    def self.stand
      act = step
      act.is_a?(Array) ? act[1] : nil
    end

    def self.stand_label
      act = step
      act.is_a?(Array) && act[0] == :press ? :sevii_altering_press_here : :sevii_altering_push_here
    end

    # The assisted line: the next step, with what leaving would cost while it is the last chance.
    def self.hint
      act = step
      return act unless act.is_a?(Array)
      word = PokeAccess::I18n.t(WORDS[act[2]])
      line = act[0] == :press ? [:sevii_altering_press, { :dir => word }] : [:sevii_altering_push, { :dir => word, :n => act[3] }]
      return line unless last_chance?
      PokeAccess.sentences([PokeAccess::I18n.t(*line), PokeAccess::I18n.t(:sevii_altering_stay)])
    end
  end
end

PokeAccess::Game.define("sevii") do
  cave = PokeAccess::SeviiAlteringCave

  mechanic(:state, cave::UPPER) do
    auto
    name 6, lambda { |_ev| cave.crack_open? ? :sevii_altering_hole : :sevii_altering_crack }
    avoid 6
    count :sevii_altering_fallen, :var => 53, :of => 2
    spot :at => lambda { cave.stand }, :label => lambda { cave.stand_label }, :assist => true, :onto => true
    hint lambda { cave.hint }
    solved(nil, :quiet => true) { cave.done? }
  end

  mechanic(:state, cave::LOWER) do
    auto
    name [8, 2], lambda { |ev| cave.filled?(ev.id) ? :sevii_altering_hole_filled : :sevii_altering_hole }
    spot :at => lambda { cave.stand }, :label => lambda { cave.stand_label }, :assist => true, :onto => true
    hint lambda { cave.hint }
    solved(nil, :quiet => true) { cave.done? }
  end
end
