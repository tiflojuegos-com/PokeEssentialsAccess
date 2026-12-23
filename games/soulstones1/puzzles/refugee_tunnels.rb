# Refugee Tunnels (maps 15, 17 to 21, two maps to each floor's name): with Artie along (switch 117), nine Joltik about the
# tunnels raise variable 194 from 1 to 10 as each is picked up (its self switch A), and with all of them (11) the three
# magnetised boulders before the way out of map 21 (events 24 to 26) give way once any is examined (12). The upper half of
# map 18, with one of them (event 14), is only entered from map 20.
module PokeAccess
  module SoulstonesTunnels
    # Map => its Joltik.
    JOLTIK = { 15 => [32, 33], 17 => [14, 15], 18 => [13, 14], 19 => [14], 21 => [15, 16] }
    UPPER = [18, 14]
    # The first row of the lower half of map 18, under the ledges.
    LOWER_ROW = 18
    # Map => the event to go for with all nine: the door towards the boulders, then one of them, and how it is told.
    LAST = { 19 => [1, :ss1_joltik_by_ladder], 15 => [3, :ss1_joltik_by_south], 17 => [3, :ss1_joltik_by_west],
             20 => [2, :ss1_joltik_by_west], 18 => [2, :ss1_joltik_by_ladder], 21 => [24, nil] }

    # Whether all nine are in hand and the boulders still wait.
    def self.last?
      $game_switches[117] && $game_variables[194].to_i == 11 ? true : false
    end

    # How many Joltik a map has left.
    def self.left(map)
      (JOLTIK[map] || []).reject { |id| $game_self_switches[[map, id, "A"]] }.length
    end

    # The name of a map as the game signs it.
    def self.floor_name(map); PokeAccess::Locator.map_name(map).to_s; end

    # Where the Joltik left are: how many on this map, on the other of its floor and on each floor besides.
    def self.places
      here = $game_map.map_id
      out = left(here) > 0 ? [PokeAccess::I18n.t(:ss1_joltik_here, :n => left(here))] : []
      others = JOLTIK.keys.sort.reject { |map| map == here || left(map) == 0 }
      others.map { |map| floor_name(map) }.uniq.each do |name|
        n = others.select { |map| floor_name(map) == name }.inject(0) { |sum, map| sum + left(map) }
        out.push(PokeAccess::I18n.t(name == floor_name(here) ? :ss1_joltik_rest : :ss1_joltik_there, :n => n, :map => name))
      end
      out
    end

    # Whether the one of the upper half of map 18 is left and the player is not up there.
    def self.upper_left?
      return false if $game_self_switches[[UPPER[0], UPPER[1], "A"]]
      $game_map.map_id != UPPER[0] || $game_player.y >= LOWER_ROW
    end

    # The assist's hint: the Joltik left and where, then the way to the boulders.
    def self.hint
      if last?
        way = LAST[$game_map.map_id][1]
        return way ? [:ss1_joltik_done_far, { :way => PokeAccess::I18n.t(way) }] : :ss1_joltik_done
      end
      lines = [PokeAccess::I18n.t(:ss1_joltik_hint)]
      lines.push(PokeAccess::I18n.t(:ss1_joltik_left, :list => PokeAccess::Routes::Text.and_list(places)))
      lines.push(PokeAccess::I18n.t(:ss1_joltik_upper, :map => floor_name(UPPER[0]), :from => floor_name(17))) if upper_left?
      PokeAccess.sentences(lines)
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  tunnels = PokeAccess::SoulstonesTunnels

  tunnels::LAST.each do |map, (id, _way)|
    mechanic(:state, map, :part => :joltik) do
      auto
      count :ss1_joltik, :value => lambda { [[$game_variables[194].to_i - 1, 0].max, 9].min }, :of => 9, :assist => true,
                         :hide_zero => true
      hint lambda { tunnels.hint }
      active { $game_switches[117] && $game_variables[194].to_i < 12 }
      spot(:event => id, :label => :puzzle_right_way, :assist => true, :when => lambda { tunnels.last? })
    end
  end
end
