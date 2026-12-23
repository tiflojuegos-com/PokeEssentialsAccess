# Rocket Base of Lamdalt (maps 347 to 349): the secret switches named "Switch", with no graphic, ask before they are
# pressed and toggle switch 173, which swaps which barriers of all three floors stand; event 33 of map 348 toggles 174
# for a side room. They stay out of the lists without the puzzle assist and are named secret switches with it.
# From the entrance the way down to map 350 asks for switches on each floor: one on the first, three on the second
# and one on the third, worked out over the maps' own barriers. WAY holds, for each floor, the place the player stands
# in (a box of tiles, with 173 off, on or, as nil, either) and the switch or stairs that leads on from there; the first
# that matches holds. The east side of the first two floors is reached through the side room's barriers alone. Raiding
# the base (switch 175) ends it.
module PokeAccess
  module BdxLamdaltBase
    TOGGLE = 173
    RAIDED = 175
    WAY = { 347 => [[false, [1, 8, 1, 8], 27], [false, [1, 22, 2, 17], 6], [true, [1, 22, 1, 17], 27],
                    [nil, [25, 40, 2, 12], 28]],
            348 => [[true, [1, 8, 1, 8], 5], [false, [1, 8, 11, 17], 36], [false, [1, 22, 1, 17], 4],
                    [true, [1, 22, 2, 17], 8], [false, [23, 40, 2, 12], 1], [true, [23, 40, 2, 12], 8]],
            349 => [[true, [1, 8, 12, 17], 34], [false, [25, 40, 2, 13], 22], [false, [1, 22, 2, 17], 4],
                    [true, [1, 40, 2, 17], 22]] }

    # The event that leads on from where the player stands on this floor, or nil once the base is raided.
    def self.next_event
      return nil if $game_switches[RAIDED]
      rules = WAY[$game_map.map_id] || []
      on = $game_switches[TOGGLE] ? true : false
      x = $game_player.x
      y = $game_player.y
      rule = rules.find do |state, (x0, x1, y0, y1), _ev|
        (state.nil? || state == on) && x >= x0 && x <= x1 && y >= y0 && y <= y1
      end
      rule && rule[2]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  base = PokeAccess::BdxLamdaltBase
  mechanic(:state, base::WAY.keys, :part => :secret_switches) do
    auto
    hide(/\ASwitch\z/, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? })
    name(/\ASwitch\z/, :bdx_secret_switch, :assist => true)
    base::WAY.values.flatten(1).map { |_s, _box, ev| ev }.uniq.each do |ev|
      phase lambda { PokeAccess::Puzzles.assist? && base.next_event == ev }, :quiet => true,
            :hint => :puzzle_right_way_hint, :hidden => right_way(ev)
    end
    solved(nil, :quiet => true) { $game_switches[base::RAIDED] }
  end
end
