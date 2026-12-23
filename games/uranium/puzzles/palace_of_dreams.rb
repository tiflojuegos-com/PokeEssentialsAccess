# The Palace of Dreams (map 212): rooms that repeat, each with doors in the north and the south wall. Antarki shows itself
# in the door to take, the demonstration of the imitation round flashes the south, south, north and south doors in turn, and
# in the last two rounds the north wall has three doors, drawn with a golden crest upright, upside down or missing, the
# upright one the door to take. Variable 35 is the stage and variable 91 the door Antarki stands at (stages 0 and 1) or the
# one with its crest upright (stages 6 and 7); at stage 8 the north centre or the south door leads to the room of the
# boulder (event 8), whose tile (38, 8) opens the way down; nothing puts it back in the visit. On map 216, below, the
# boulder is pushed by the core's routes, and an Escher staircase loops: each climb of the flight at (30, 45) facing left
# adds to variable 32, the third in a row takes the player on to (36, 39), and the bottom flight (20, 53) sets it back to 0.
module PokeAccess
  module UraniumPalace
    # The three doors of the north wall from the left, by event, with their names; and what the facing of their sheet draws.
    DOORS = [[7, :ura_pp_palace_door_left], [4, :ura_pp_palace_door_center], [5, :ura_pp_palace_door_right]]
    CRESTS = { 2 => :ura_pp_crest_up, 4 => :ura_pp_crest_down, 6 => :ura_pp_crest_none }

    def self.stage; ($game_variables[35] || 0).to_i; end
    def self.door; ($game_variables[91] || 0).to_i; end
    def self.boulder_room?; ($game_variables[30] || 0).to_i >= 22; end
    def self.triple?; stage >= 6 && stage < 8; end
    def self.flights; [$game_variables[32].to_i, 0].max; end
    def self.climbed?; flights >= 3; end

    # Whether the player is in the lower hall of map 216, where the staircase is in sight: the way in from the palace
    # (28, 56), not the halls the Dream Mountain and Venesi lead to.
    def self.by_stairs?
      $game_player.x.between?(18, 38) && $game_player.y.between?(38, 57)
    end

    # The stairs' phase: from the first time by them this visit until the climb.
    def self.stairs_live?; PokeAccess::UraniumVisit.since(:stairs) { by_stairs? } && !climbed?; end

    # What a door of the north wall is called while its crest shows; nil at any other time.
    def self.door_name(ev)
      name = DOORS.assoc(ev.id)
      crest = ev.character_name.to_s == "Cave" ? CRESTS[ev.direction] : nil
      name && crest ? PokeAccess::I18n.t(name[1], :crest => PokeAccess::I18n.t(crest)) : nil
    end

    # The three doors with their crests, from the left; none until all are drawn.
    def self.doors
      names = DOORS.map { |id, _name| ev = $game_map.events[id]; ev && door_name(ev) }
      names.all? ? names : []
    end

    # The next door to take for the stage the puzzle is at, from the pages of the doors.
    def self.hint
      return boulder_hint if boulder_room?
      case stage
      when 0, 1 then follow_antarki
      when 2 then PokeAccess.sentences([PokeAccess::I18n.t(:ura_pp_palace_simon), PokeAccess::I18n.t(:ura_pp_palace_go_south)])
      when 3, 5 then PokeAccess::I18n.t(:ura_pp_palace_go_south)
      when 4 then PokeAccess::I18n.t(:ura_pp_palace_go_north)
      when 6, 7 then crest_door
      when 8 then PokeAccess::I18n.t(:ura_pp_palace_block)
      else ""
      end
    end

    # The next push of the boulder: along its row to the door's column, then up; against a wall it can no longer get there.
    def self.boulder_hint
      ev = $game_map.events[8]
      return PokeAccess::I18n.t(:ura_pp_palace_boulder_in) if ev.x == 38 && ev.y == 8
      return PokeAccess::I18n.t(:ura_pp_palace_boulder_stuck) unless ev.x.between?(36, 40) && ev.y.between?(9, 13)
      way = PokeAccess::Routes::Text.toward(ev.x == 38 ? 8 : (ev.x > 38 ? 4 : 6))
      line = PokeAccess::I18n.t(:ura_pp_palace_boulder, :x => ev.x, :y => ev.y, :way => way)
      PokeAccess.sentences([PokeAccess::RockRoom.strength([ev.x, ev.y]), line])
    end

    # The door Antarki stands at; any door draws it again when the last answer left none.
    def self.follow_antarki
      way = { 1 => :ura_pp_palace_go_north, 2 => :ura_pp_palace_go_south }[door]
      return PokeAccess::I18n.t(:ura_pp_palace_redraw) unless way
      PokeAccess.sentences([PokeAccess::I18n.t(:ura_pp_palace_antarki), PokeAccess::I18n.t(way)])
    end

    # The door with its crest upright among the three of the north wall.
    def self.crest_door
      key = { 1 => :ura_pp_palace_go_left, 2 => :ura_pp_palace_go_center, 3 => :ura_pp_palace_go_right }[door]
      key ? PokeAccess::I18n.t(key) : ""
    end
  end
end

PokeAccess::Game.define("uranium") do
  mechanic(:state, 212) do
    auto
    palace = PokeAccess::UraniumPalace
    watch :event => 4, :as => "antarki", :say => :ura_pp_palace_north
    watch :event => 3, :as => "antarki", :say => :ura_pp_palace_south
    name palace::DOORS.map { |id, _name| id }, lambda { |ev| palace.door_name(ev) }
    phase lambda { palace.triple? && !palace.doors.empty? }, :title => lambda { PokeAccess.sentences(palace.doors) },
                                                             :hint => lambda { palace.crest_door }
    solved(nil, :quiet => true) { $game_switches[139] }
    arrival_hint lambda { palace.boulder_room? ? nil : :ura_pp_palace_rule }, :once => true
    hint lambda { palace.hint }
  end

  mechanic(:state, 216) do
    auto
    phase lambda { PokeAccess::UraniumPalace.stairs_live? },
          :title => :ura_rp_escher_rule, :entry_title => true,
          :hint => lambda { [:ura_rp_escher_hint, { :n => 3 - PokeAccess::UraniumPalace.flights }] }
    solved(nil, :quiet => true) { PokeAccess::UraniumPalace.climbed? }
  end
end
