# Al-'Aqrab Gym (map 330): three boulders (events 5, 2 and 4, each followed by a parallel check, 15, 14 and 13) go onto
# three floor switches, (5, 2), (17, 2) and (0, 14), switches 149, 148 and 147; each boulder counts once, on whichever it
# lands, never to move again, and with all three down the walls before Aaliyah (events 16 to 18) open. A fourth boulder
# (event 3) stands in the way in. Leaving by the door before her badge (switch 9) turns the three off and puts the
# boulders back; by any other way, as after a lost battle, the switches stay down and each boulder that counted, spent
# (its check's self switch A). PLAN holds a way from where the boulders start: event 5 onto (5, 2), 2 onto (17, 2) and 4
# onto (0, 14).
module PokeAccess
  module BdxAlAqrabGym
    MAP = 330
    BADGE = 9
    SWITCHES = [[[5, 2], 149], [[17, 2], 148], [[0, 14], 147]]
    COUNTED = [[15, 5], [14, 2], [13, 4]]
    WALL = 16
    # The tile before the door, and the door.
    OUT = [[15, 16]]
    DOOR = [[15, 17]]
    PLAN = [
      [3, 10, 8, 6], [5, 9, 7, 4], [5, 8, 7, 4], [5, 7, 7, 4], [5, 6, 7, 4], [5, 5, 7, 8], [5, 5, 6, 8], [5, 5, 5, 8],
      [5, 5, 4, 8], [5, 5, 3, 8], [2, 10, 6, 8], [2, 10, 5, 8], [2, 10, 4, 8], [2, 10, 3, 6], [2, 11, 3, 6],
      [2, 12, 3, 2], [4, 11, 7, 4], [4, 10, 7, 4], [2, 12, 4, 6], [2, 13, 4, 6], [2, 14, 4, 6], [2, 15, 4, 6],
      [2, 16, 4, 6], [2, 17, 4, 8], [2, 17, 3, 8], [3, 11, 8, 2], [4, 9, 7, 6], [4, 10, 7, 2],
      [4, 10, 8, 4], [4, 9, 8, 2], [4, 9, 9, 2], [4, 9, 10, 2], [4, 9, 11, 2], [4, 9, 12, 2], [4, 9, 13, 2],
      [4, 9, 14, 4], [4, 8, 14, 4], [4, 7, 14, 4], [4, 6, 14, 4], [4, 5, 14, 4], [4, 4, 14, 4], [4, 3, 14, 4],
      [4, 2, 14, 4], [4, 1, 14, 4]
    ]

    # True once the walls are down or Aaliyah beaten.
    def self.open?
      $game_switches[BADGE] || $game_self_switches[[MAP, WALL, "A"]] ? true : false
    end

    # The switches to put under a boulder and the boulders that count, those already down with theirs on top included.
    def self.left
      down = SWITCHES.select { |_xy, s| $game_switches[s] }.map { |xy, _s| xy }
      held, loose = COUNTED.partition { |_check, id| down.include?(at(id)) }
      ids = held | loose.reject { |check, _id| $game_self_switches[[MAP, check, "A"]] }
      tiles = SWITCHES.map { |xy, _s| xy }.reject { |xy| down.include?(xy) && held.none? { |_check, id| at(id) == xy } }
      [tiles, ids.map { |_check, id| id }]
    end

    def self.at(id); (ev = $game_map.events[id]) && [ev.x, ev.y]; end
  end
end

PokeAccess::Game.define("beyonddx") do
  gym = PokeAccess::BdxAlAqrabGym
  room = { :under => lambda { gym.left }, :way => gym::PLAN, :out => gym::OUT }
  rocks = PokeAccess::BdxRocks.new(room, gym::DOOR) { !gym.open? }
  mechanic(:state, gym::MAP) do
    auto
    gym::SWITCHES.each do |xy, s|
      spot :at => xy, :label => :bdx_floor_switch, :onto => true, :when => lambda { !$game_switches[s] }
    end
    count :bdx_switches_down, :switches => gym::SWITCHES.map { |_xy, s| s }, :reset => false
    spot rocks.spot
    phase(*rocks.phase)
    hint rocks.hint
    solved(nil, :quiet => true) { gym.open? }
  end
end
