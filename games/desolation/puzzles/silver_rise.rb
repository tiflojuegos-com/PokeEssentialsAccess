# The crystals of Silver Rise (maps 30 to 40): seven crystals with no sprite, each touched once, form a bridge of crystal
# in another cave ("You hear crystals form in the distance"), switches 299 to 305. The way out to the east of the great
# cavern (map 31) takes five of them, in four steps: the two at the west of the cavern (303 and 304) lay the bridges of the
# west cave (map 38); the one at its far end (299), a bridge back in the cavern to the door of the south cave (map 40); the
# one there (305), the bridge of the cave beside it (map 39); and the one at that cave's end (301), the great bridge to the
# exit (flooded map by map with the bridges of each step laid). The other two (302 and 300) lead to a side room. In Silver
# Forest (map 26), four more crystals with no sprite (switches 307 to 310) move crystals elsewhere on the map, which the
# core says as they open.
module PokeAccess
  module DesolationSilverRise
    # Crystal: [map, event, switch].
    CRYSTALS = [[31, 37, 303], [31, 110, 304], [38, 2, 299], [36, 34, 300], [39, 2, 301], [31, 107, 302], [40, 34, 305]]
    # The way out's steps: the switches each waits for, in any order, what the assist says of it, and the door of the
    # cavern to the cave of its crystal.
    STEPS = [[[303, 304], :deso_silver_hint_pair, nil], [[299], :deso_silver_hint_west, 35],
             [[305], :deso_silver_hint_south, 103], [[301], :deso_silver_hint_last, 113]]
    CAVERN = 31
    # Each bridge's switch, map and the middle of its pieces.
    BRIDGES = { 299 => [31, 51, 25], 300 => [30, 26, 14], 301 => [31, 104, 44], 302 => [36, 18, 17], 303 => [38, 15, 36],
                304 => [38, 14, 24], 305 => [39, 48, 20] }

    # The step under way, or nil once the great bridge is formed.
    def self.step
      return nil if $game_switches[301]
      STEPS.find { |switches, _hint, _door| !switches.all? { |s| $game_switches[s] } }
    end

    # What to do next for the way out, with the assist.
    def self.hint
      now = step
      now && now[1]
    end

    # A crystal's label: the one its step still waits for, with the assist; else a plain crystal.
    def self.label(switch)
      now = PokeAccess::Puzzles.assist? && step
      now && now[0].include?(switch) && !$game_switches[switch] ? :deso_silver_crystal_next : :deso_silver_crystal
    end

    # A door of the cavern's label while it leads to the next crystal's cave; nil otherwise, for the exit's own name.
    def self.door_label(id)
      now = step
      now && now[2] == id ? :deso_silver_door_next : nil
    end
  end
end

PokeAccess::Game.define("desolation") do
  rise = PokeAccess::DesolationSilverRise
  mechanic(:state, 26) do
    auto
    name [10, 12, 19, 32], :deso_silver_crystal
  end
  [30, 31, 36, 38, 39, 40].each do |map|
    mechanic(:state, map) do
      auto
      rise::CRYSTALS.each do |m, ev, s|
        next unless m == map
        name ev, lambda { |_e| rise.label(s) }, :when => lambda { |_e| !$game_switches[s] }
        on_reach ev, { :text => /crystals form/i }, :deso_silver_bridge_formed, :assist => true
      end
      if map == rise::CAVERN
        doors = rise::STEPS.map { |_s, _h, door| door }.compact
        name doors, lambda { |e| rise.door_label(e.id) }, :assist => true
      end
      rise::BRIDGES.each do |s, (m, x, y)|
        spot(:at => [x, y], :label => :deso_silver_bridge, :when => lambda { $game_switches[s] }) if m == map
      end
      hint lambda { rise.hint }
      solved { $game_switches[301] }
    end
  end
end
