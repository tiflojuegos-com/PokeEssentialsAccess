# Tarraco's water gym (map 112): six levers, each leaving on a group of piers over the water (switches 204 to 208) and
# putting the rest away. Reaching the leader takes a chain of them, each lever within reach once the one before has
# laid its piers: events 110, 112, 113, 115 and 117 in that order; 120, reachable only at the end, lays them all.
# The levers are numbered in reading order, so the player's lever 6 is event 110 and lever 1 is event 117. Pulling a lever
# that is on puts every pier away and leaves the player on its island, where it is the one lever at hand, and coming back
# by the door finds the piers as they were left: the assist goes by the island the player stands on. The leader, on lever
# 2's island, gives the medal (switch 118) that ends it: no rule on arriving, nothing on the info key.
module PokeAccess
  module AfricanusTarraco
    # Each lever's island, as boxes [x0, x1, y0, y1]; what is on none is a pier.
    ISLANDS = { 6 => [[0, 49, 33, 49], [28, 49, 21, 32]], 5 => [[16, 25, 24, 32]], 4 => [[31, 38, 3, 18]],
                3 => [[11, 28, 3, 20]], 2 => [[3, 8, 4, 30]], 1 => [[40, 46, 3, 8]] }
    # The switches each lever leaves on, the islands its piers join and the lever to take next from them (2: the leader).
    CHAIN = { 6 => [[205], [6, 5], 5], 5 => [[204], [6, 5, 4], 4], 4 => [[206], [4, 3], 3], 3 => [[207], [5, 4, 3, 1], 1],
              1 => [[206, 208], [6, 2, 1], 2], 2 => [[204, 205, 206, 207, 208], [6, 5, 4, 3, 2, 1], 2] }

    # The lever whose island the player stands on, or nil on a pier.
    def self.island
      x, y = $game_player.x, $game_player.y
      ISLANDS.keys.find { |n| ISLANDS[n].any? { |b| x.between?(b[0], b[1]) && y.between?(b[2], b[3]) } }
    end

    # What to do with a lever on, or none (nil): the next of the chain, or away from its piers the lever of the island.
    def self.hint(on)
      here = island
      _switches, joined, following = CHAIN[on]
      n = on && (here.nil? || joined.include?(here)) ? following : here
      n == 2 ? :af_tarraco_leader : [:af_tarraco_next, { :n => n || 6 }]
    end
  end
end

PokeAccess::Game.define("africanus") do
  tarraco = PokeAccess::AfricanusTarraco
  mechanic(:state, 112) do
    auto
    name [110, 112, 113, 115, 117, 120], :af_tarraco_lever, :numbered => true
    arrival_hint :af_tarraco_rule
    solved { $game_switches[118] }
    phase(lambda { (204..208).all? { |s| !$game_switches[s] } }, :title => :af_tarraco_off, :hint => lambda { tarraco.hint(nil) })
    tarraco::CHAIN.each do |n, row|
      phase(lambda { (204..208).all? { |s| ($game_switches[s] ? true : false) == row[0].include?(s) } },
            :title => [:af_tarraco_on, { :n => n }], :hint => lambda { tarraco.hint(n) })
    end
  end
end
