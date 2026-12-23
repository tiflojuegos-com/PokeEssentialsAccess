# Mt. Fhenzhu (maps 208 to 210): Strength boulders that fill holes; a parallel check per boulder turns its switch on once
# it lies on any hole (1F: events 6, 7 and 8 for switches 76, 77 and 78; 2F: events 2 and 12 for 79 and 80). Each one
# raises a stone across the lava of the floor above, and it takes all of them to cross. The assist gives the pushes each
# boulder still out has left from where it stands on its way, checked on the map's grid; one pushed off it goes back to its
# place as the floor is left and entered again.
module PokeAccess
  module SoulstonesFhenzhu
    # Map => [[switch, event, its place, its pushes to a hole, its name], ...] in the order they are best pushed.
    ROCKS = { 208 => [[77, 7, [10, 17], "lddr", :ss1_fz_west], [78, 8, [18, 23], "ruuu", :ss1_fz_south],
                      [76, 6, [13, 8], "ddddlll", :ss1_fz_north]],
              209 => [[79, 2, [11, 17], "uuuu", :ss1_fz_north], [80, 12, [12, 25], "dllldddd", :ss1_fz_south]] }
    # Map => the switches of the holes below that raise its stones.
    STONES = { 209 => [76, 77, 78], 210 => [79, 80] }
    # A push's letter => its step and its words.
    MOVES = { "d" => [0, 1, :ss1_fz_down], "l" => [-1, 0, :ss1_fz_left], "r" => [1, 0, :ss1_fz_right],
              "u" => [0, -1, :ss1_fz_up] }
    # The Pokemon in the way of the south boulder of 209, gone once bumped into.
    TURTONATOR = 18

    # The pushes a boulder has left from where it stands, as a string of MOVES' letters, or nil off its way.
    def self.left(rock)
      _sw, id, spot, pushes, _name = rock
      ev = $game_map.events[id]
      at = ev ? [ev.x, ev.y] : spot
      (0..pushes.length).each do |i|
        return pushes[i..-1] if spot == at
        dx, dy = MOVES[pushes[i, 1]]
        spot = [spot[0] + dx.to_i, spot[1] + dy.to_i]
      end
      nil
    end

    # A boulder's line: its name and its pushes, those of one direction together.
    def self.line(rock, pushes)
      steps = pushes.scan(/d+|l+|r+|u+/).map do |run|
        PokeAccess::I18n.t(:ss1_fz_push, :n => run.length, :dir => PokeAccess::I18n.t(MOVES[run[0, 1]][2]))
      end
      PokeAccess::I18n.t(:ss1_fz_rock, :rock => PokeAccess::I18n.t(rock[4]), :steps => PokeAccess::Routes::Text.and_list(steps))
    end

    # Whether the Turtonator stands on the way of the south boulder of 209, still to be pushed.
    def self.turtonator?
      ev = $game_map.map_id == 209 && !$game_switches[80] && $game_map.events[TURTONATOR]
      ev && !ev.character_name.to_s.empty? ? true : false
    end

    # Whether a stone of this floor is still under the lava.
    def self.stones_down?(map)
      (STONES[map] || []).any? { |sw| !$game_switches[sw] }
    end

    # Whether there is nothing left to push for a floor: its own holes filled, or the ones below on the last.
    def self.done?(map)
      (ROCKS[map] ? ROCKS[map].map { |rock| rock[0] } : STONES[map]).all? { |sw| $game_switches[sw] }
    end

    # What is left on this floor: the holes below when they come first, to start over when a boulder is off its way, else
    # the pushes of each.
    def self.hint
      map = $game_map.map_id
      return :ss1_fz_below if stones_down?(map)
      ways = (ROCKS[map] || []).reject { |rock| $game_switches[rock[0]] }.map { |rock| [rock, left(rock)] }
      lost = ways.find { |_rock, pushes| pushes.nil? }
      return [:ss1_fz_lost, { :rock => PokeAccess::I18n.t(lost[0][4]) }] if lost
      lines = [PokeAccess::SoulstonesQuests.strength_line]
      lines.push(PokeAccess::I18n.t(:ss1_fz_turtonator)) if turtonator?
      PokeAccess.sentences(lines.compact.concat(ways.map { |rock, pushes| line(rock, pushes) }))
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  fz = PokeAccess::SoulstonesFhenzhu

  fz::ROCKS.each do |map, rocks|
    switches = rocks.map { |rock| rock[0] }
    mechanic(:state, map) do
      auto
      switches.each { |sw| watch :switch => sw, :say => :ss1_fz_filled }
      count :ss1_fz_holes, :switches => switches, :assist => true, :hide_zero => true
      hint lambda { fz.hint }
      solved { fz.done?(map) }
    end
  end

  mechanic(:state, 210) do
    auto
    hint lambda { fz.hint }
    solved { fz.done?(210) }
  end
end
