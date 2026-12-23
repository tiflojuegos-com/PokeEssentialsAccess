# Route 13's Rhyhorn (map 437): once the villager's request is taken (switch 592) event 42 is the Rhyhorn, pushed like a
# boulder until it stands on the beach towel (19, 29), which ends the request (switch 593). It also walks about by itself,
# and it has to: at four corners of the way nobody fits behind it, so there it is waited for until it takes that step.
module PokeAccess
  module IfRhyhorn
    MAP = 437
    TOWEL = [19, 29]

    # The corners, in the order of the way: the tile it is pushed to => where its own step has to go.
    CORNERS = { [15, 23] => 4, [13, 23] => 8, [17, 18] => 6, [37, 16] => 8 }

    # The way in stretches short enough for the push planner, the first that holds the Rhyhorn's tile: boxes [x0, y0, x1,
    # y1] it may stand in, and the box it is pushed to from them.
    STRETCHES = [
      [[[13, 23, 14, 23]], [13, 23, 13, 23]],
      [[[8, 24, 17, 40], [15, 23, 15, 23]], [15, 23, 15, 23]],
      [[[17, 13, 17, 23]], [17, 18, 17, 18]],
      [[[6, 8, 17, 23], [18, 8, 22, 15]], [17, 13, 17, 15]],
      [[[18, 17, 28, 22]], [26, 16, 27, 16]],
      [[[18, 16, 37, 17]], [37, 16, 37, 16]],
      [[[23, 8, 64, 17]], [39, 18, 41, 18]],
      [[[29, 18, 64, 24]], [43, 25, 46, 27]],
      [[[35, 25, 64, 30]], [31, 27, 34, 28]],
      [[[28, 25, 34, 29]], [24, 27, 27, 28]],
      [[[18, 25, 34, 33]], [19, 29, 19, 29]]
    ]

    # The request is taken and the Rhyhorn not on its towel yet.
    def self.on?
      $game_switches[592] && !$game_switches[593] ? true : false
    end

    # The Rhyhorn's tile, or nil.
    def self.at
      ev = ($game_map.events[42] rescue nil)
      ev && [ev.x, ev.y]
    end

    # The box it is to be pushed to from where it stands, or nil off the way.
    def self.box
      x, y = at
      s = x && STRETCHES.find { |from, _to| from.any? { |x0, y0, x1, y1| x >= x0 && x <= x1 && y >= y0 && y <= y1 } }
      s && s[1]
    end

    # What to do at a corner whose own step goes in direction code dir.
    def self.wait_line(dir)
      PokeAccess::I18n.t(:ifo_rhyhorn_wait, :dir => PokeAccess::I18n.t(PokeAccess::Routes::Text::TOWARD_KEYS[dir]))
    end

    # The way to the towel (target t) with the Rhyhorn: the pushes of this stretch; nil for any other target, and at a
    # corner, where there is nothing to push.
    def self.plan(t)
      return nil unless on? && [t.x, t.y] == TOWEL && !CORNERS[at]
      to = box
      to && PokeAccess::Routes::Planner.carry($game_map.events[42], to)
    end
  end
end

PokeAccess::Game.define("infinitefusion") do
  rhyhorn = PokeAccess::IfRhyhorn

  mechanic(:state, rhyhorn::MAP) do
    auto
    name 42, :ifo_rhyhorn, :when => lambda { |_ev| rhyhorn.on? }
    spot :at => rhyhorn::TOWEL, :label => :ifo_towel, :when => lambda { rhyhorn.on? }
    phase lambda { !$game_switches[592] }, :quiet => true, :hint => :ifo_rhyhorn_ask
    rhyhorn::CORNERS.each do |tile, dir|
      phase lambda { rhyhorn.on? && rhyhorn.at == tile }, :hint => lambda { rhyhorn.wait_line(dir) }
    end
    phase lambda { rhyhorn.on? }, :quiet => true, :hint => :ifo_rhyhorn_push
    way { |t, _onto| rhyhorn.plan(t) }
    active { PokeAccess::Puzzles.assist? && !$game_switches[593] }
  end
end
