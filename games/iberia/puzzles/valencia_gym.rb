# Valencia Gym (map 35): the lever (event 6) turns switch 120 on and jumps the Slugma (event 7) out of its pen, four
# tiles right. Walked into, the Slugma steps one tile the way the player faces. A parallel event lights a falla when the
# Slugma stands on its tile, (30, 24), (8, 9) or (27, 9), turning switch 123, 121 or 125 on, and each lit falla takes
# down one of the three fire walls before Cid (badge switch 129), in any order. Touching one of the wandering Vanillite
# (events 50 to 52) puts the Slugma back in its pen and the lever up: the way out of a Slugma pushed where no push takes it
# on, and of one the game put back in its pen as the player came in again, with the lever still down. With the puzzle
# assist, the pushes toward the unlit falla nearest the Slugma are planned.
module PokeAccess
  module IberiaValenciaGym
    MAP = 35
    BADGE = 129
    LEVER = 6
    SLUGMA = 7
    OUT = 120
    PEN = [7, 24]
    VANILLITE = [50, 51, 52]
    # Each falla: the switch the Slugma lights it with and the tile it lights from.
    FALLAS = [[123, [30, 24]], [121, [8, 9]], [125, [27, 9]]]

    # The falla the Slugma goes to next: the unlit one nearest it; nil with all lit or the Slugma in its pen.
    def self.next_falla
      ev = $game_map.events[SLUGMA]
      return nil unless ev && $game_switches[OUT] && !shut_in?
      unlit = FALLAS.reject { |sw, _at| $game_switches[sw] }
      unlit.min_by { |_sw, (x, y)| (x - ev.x).abs + (y - ev.y).abs }
    end

    # True while the Slugma is in its pen with the lever down.
    def self.shut_in?
      ev = $game_map.events[SLUGMA]
      ev && $game_switches[OUT] && [ev.x, ev.y] == PEN ? true : false
    end

    # True once every falla is lit.
    def self.all_lit?
      FALLAS.all? { |sw, _at| $game_switches[sw] }
    end
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaValenciaGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::LEVER, :ib_valencia_lever
    name gym::SLUGMA, :ib_valencia_slugma
    obstacle(/\A582\z/, :moving => true)
    not_control gym::VANILLITE
    on_use gym::VANILLITE, :ib_valencia_slugma_back
    count :ib_valencia_fallas, :switches => gym::FALLAS.map { |sw, _at| sw }, :assist => true
    phase lambda { !$game_switches[gym::OUT] && !gym.all_lit? }, :quiet => true, :hint => :ib_valencia_hint_lever
    phase lambda { gym.shut_in? && !gym.all_lit? }, :quiet => true, :hint => :ib_valencia_hint_pen
    gym::FALLAS.each do |sw, (x, y)|
      phase lambda { (gym.next_falla || [])[0] == sw }, :quiet => true, :hint => :ib_valencia_hint_push,
            :track => { :event => gym::SLUGMA, :label => :ib_valencia_slugma, :goal => [x, y, x, y],
                        :goal_label => :ib_valencia_falla }
    end
    arrival_hint :ib_valencia_rule
    solved { gym.all_lit? || $game_switches[gym::BADGE] }
  end
end
