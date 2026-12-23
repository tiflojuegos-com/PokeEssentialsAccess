# Crestlight Gym (episode 12). Its hall (map 232) is platforms joined by invisible paths over an abyss: touch events
# named "Fall size(w,h)" cover the rest, add to variable 437 and put the player back on the last Save Spot crossed. Of
# the ten "Light<n> activater" switches, each runs a light along a stretch of the path, said as it starts, and two ask
# a way first: Up (event 51) and Left (event 93) light the path, the other leads to a Super Potion. The door at 19,3
# (event 30, switch 354) ends it. The falls are shown only in the season's summary (map 44), so their count asks for the
# assist. Map 29: event 33 at 13,14 fights only facing west.
module PokeAccess
  module SlldLights
    MAP = 232
    ACTIVATOR = /\ALight\d+ activater\z/
    # The switches that ask which way to light.
    ASKING = [51, 93]
    SET_LOCATION = 202
    BRANCH = 402
    BRANCH_END = 404

    # What a switch's light shows, from where it appears on: a line for the mechanic, "" for a switch that lights none.
    # param branch the option chosen, counted from 0, for a switch that asks
    def self.path(ev, branch = nil)
      stops = stops(PokeAccess.ivar(ev, :@list), branch)
      light = stops.empty? ? nil : $game_map.events[stops[0][0]]
      return "" unless light
      from = home(light)
      ways = ways([from] + stops.map { |s| s[1] })
      text = PokeAccess::Routes::Text
      [:slld_light_path, { :from => from_player(from), :steps => text.steps(ways) }]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # The [event, [x, y]] places a page moves its light through, less the last, its way back; of one branch of a choice.
    def self.stops(list, branch)
      at = nil
      moves = []
      (list || []).each do |c|
        at = c.parameters[0] if c.code == BRANCH
        at = nil if c.code == BRANCH_END
        moves.push([c.parameters[0], [c.parameters[2], c.parameters[3]]]) if c.code == SET_LOCATION && (branch.nil? || at == branch)
      end
      branch.nil? ? moves[0..-2] || [] : moves
    end

    # Where the map puts a light, from which it starts.
    def self.home(light)
      data = PokeAccess.ivar(light, :@event)
      [data.x, data.y]
    end

    # The directions that take one place to the next, one a tile.
    def self.ways(places)
      out = []
      places.each_cons(2) do |a, b|
        d = PokeAccess::DIR_DELTA.find { |_dir, step| step == [b[0] - a[0], b[1] - a[1]] }
        out.push(d[0]) if d
      end
      out
    end

    # Where a tile lies from the player, "1 up, 2 right".
    def self.from_player(at)
      dx = at[0] - $game_player.x
      dy = at[1] - $game_player.y
      ways = Array.new(dy.abs, dy < 0 ? 8 : 2)
      ways.concat(Array.new(dx.abs, dx < 0 ? 4 : 6))
      PokeAccess::Routes::Text.steps(ways)
    end
  end
end

PokeAccess::Game.define("slld_anime") do
  lights = PokeAccess::SlldLights
  mechanic(:state, lights::MAP) do
    auto
    name(lights::ACTIVATOR, :slld_light_switch)
    name(/\ASave Spot\z/, lambda { |_ev| PokeAccess::Puzzles.assist? ? :slld_save_spot : :slld_platform })
    on_use lights::ACTIVATOR, lambda { |ev| lights::ASKING.include?(ev.id) ? "" : lights.path(ev) }
    [0, 1].each { |n| on_reach lights::ASKING, { :choice => n }, lambda { |ev| lights.path(ev, n) } }
    avoid(/\AFall size/, :assist => true)
    sent_back :slld_fall_back, :events => /\AFall size/
    watch :var => 437, :label => :slld_falls, :number => true, :assist => true
    answer 51, "Up"
    answer 93, "Left"
    solved(nil, :quiet => true) { $game_switches[354] }
  end
  mechanic(:state, 29) do
    auto
    spot :at => [13, 14], :label => :slld_battle_spot, :onto => true,
         :when => lambda { PokeAccess::SlldField.battle_tile?(33) }
  end
end
