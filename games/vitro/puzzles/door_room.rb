# Vitro's room of doors (PuzzlePuertas, 0349_Puzzle Puertas, map 128): six rooms, three above and three below, and ten doors
# with a switch each, 151 to 160, open while on. Three buttons on the north wall of the top middle room toggle six doors
# each, and the game shows it only by animating them. The doors read their switches, so the routes follow them, and a flip is
# said per door. Any order of pressing all three once opens the way to the exit at the bottom right, and a button pressed
# twice undoes itself. Past that exit, one more door (switch 161) opens for good from a switch on the wall beside it, with no
# sprite and only a sound. A switch on the wall of the corridor above the rooms (ev46, PuzzlePuertas.reset_puzzle) puts the
# ten doors back as they start, the entrance at the top right open among them.
module PokeAccess
  module VitroDoorPuzzle
    # Each door's event (DOOR_EVENTS), its switch and its name.
    DOORS = [[23, 151, :vitro_door_top_left], [17, 152, :vitro_door_top_right], [20, 153, :vitro_door_bottom_left],
             [21, 154, :vitro_door_bottom_right], [22, 155, :vitro_door_left], [18, 156, :vitro_door_middle],
             [19, 157, :vitro_door_right], [24, 158, :vitro_door_exit_top_left], [16, 159, :vitro_door_entrance_top_right],
             [25, 160, :vitro_door_exit_bottom_right], [27, 161, :vitro_door_of_switch]]
    # The buttons' events (ev13 to ev15, each page's press_button), the wall switch of the last door (ev28) and the one that
    # resets the doors (ev46).
    BUTTONS = { 13 => :vitro_button_green, 14 => :vitro_button_blue, 15 => :vitro_button_red, 28 => :vitro_door_switch,
                46 => :vitro_doors_reset }
    MAP = 128

    # The rooms each door's switch joins: the corridor above, the six rooms (top and bottom; left, middle, right) and the
    # way out past them.
    LINKS = { 151 => [:tl, :tm], 152 => [:tm, :tr], 153 => [:bl, :bm], 154 => [:bm, :br], 155 => [:tl, :bl],
              156 => [:tm, :bm], 157 => [:tr, :br], 158 => [:corridor, :tl], 159 => [:corridor, :tr], 160 => [:br, :out] }

    # A door's or a button's name, on this map, or nil.
    def self.name(ev)
      return nil unless $game_map.map_id == MAP
      door = DOORS.find { |row| row[0] == ev.id }
      return PokeAccess::I18n.t(:vitro_door_named, :door => PokeAccess::I18n.t(door[2])) if door
      key = BUTTONS[ev.id]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # The buttons still to press, as the doors tell it: the green one alone turns door 158, the red one alone door 159, open at the
    # start, and the blue one shares door 151 with the green.
    def self.left
      green = $game_switches[158] ? true : false
      keys = []
      keys.push(:vitro_button_green) unless green
      keys.push(:vitro_button_blue) if ($game_switches[151] ? true : false) == green
      keys.push(:vitro_button_red) if $game_switches[159]
      keys
    end

    # The hint: the buttons left to press, or that the way is open; from where neither they nor the way out can be got to as
    # the doors stand, the switch of the corridor above.
    def self.hint
      keys = left
      open = reach(room($game_player.x, $game_player.y))
      return :vitro_doors_start_over if open.include?(:corridor) && !open.include?(keys.empty? ? :out : :tm)
      return :vitro_doors_way_open if keys.empty?
      [:vitro_doors_hint, { :list => keys.map { |k| PokeAccess::I18n.t(k) }.join(", ") }]
    end

    # The room a tile is in, a door's own counting as one it joins.
    def self.room(x, y)
      return :corridor if y <= 10
      return :out if x >= 18
      column = x <= 6 ? "l" : x <= 12 ? "m" : "r"
      "#{y <= 17 ? 't' : 'b'}#{column}".to_sym
    end

    # The rooms that can be walked to from one through the doors open now, itself first.
    def self.reach(from)
      seen = [from]
      seen.each do |here|
        LINKS.each do |switch, ends|
          next unless $game_switches[switch] && ends.include?(here)
          ends.each { |there| seen.push(there) unless seen.include?(there) }
        end
      end
      seen
    end
  end
end

PokeAccess::Game.define("vitro") do
  event_name { |ev| PokeAccess::VitroDoorPuzzle.name(ev) }
  mechanic(:state, PokeAccess::VitroDoorPuzzle::MAP) do
    PokeAccess::VitroDoorPuzzle::DOORS.each do |_ev, switch, label|
      watch :switch => switch, :label => label, :on => :vitro_door_open, :off => :vitro_door_closed
    end
    active { $game_player.y < 30 }
    arrival_hint :vitro_doors_rule
    hint lambda { PokeAccess::VitroDoorPuzzle.hint }
  end
end
