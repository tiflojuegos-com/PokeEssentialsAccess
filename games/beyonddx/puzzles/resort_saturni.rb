# Resort Saturni (maps 302 and 342 to 344): three ghosts, each opening the way to the next once spoken to. The one in the
# basement (map 344, event 3) turns on switch 172, which takes away the blocks of the floor above (map 343, events 4
# and 5) before its ghost (event 2); that one turns on 171, which opens the hall's way to its east door (map 302,
# events 10 to 12); the ghost of the east room (map 342, event 18) turns on 170 and starts a scene. The furniture set
# at random (variables 69 to 72) is only decor. The ghosts are drawn as people, a gentleman, a school kid and a painter,
# and named so, among the people, without the puzzle assist. GHOSTS holds each ghost's map, event, switch and look, in
# order.
module PokeAccess
  module BdxResortSaturni
    MAPS = [302, 342, 343, 344]
    GHOSTS = [[344, 3, 172, :bdx_saturni_gentleman], [343, 2, 171, :bdx_saturni_schoolkid],
              [342, 18, 170, :bdx_saturni_painter]]
    HINTS = [:bdx_saturni_basement, :bdx_saturni_upstairs, :bdx_saturni_east]

    # The place in GHOSTS of the ghost to find next, or nil once all three are found.
    def self.next_ghost
      GHOSTS.index { |_map, _ev, s, _look| !$game_switches[s] }
    end

    # The assist's hint: where the next ghost waits.
    def self.hint
      i = next_ghost
      i && HINTS[i]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  resort = PokeAccess::BdxResortSaturni
  resort::GHOSTS.each do |map, ev, _s, look|
    name_event(look, :map => map, :event => ev, :editor => "Ghost", :when => lambda { !PokeAccess::Puzzles.assist? })
  end
  mechanic(:state, resort::MAPS, :part => :ghosts) do
    auto
    name(/\AGhost\z/, :bdx_ghost, :assist => true)
    resort::GHOSTS.each_with_index do |(map, ev, _s, _look), i|
      phase lambda { PokeAccess::Puzzles.assist? && $game_map.map_id == map && resort.next_ghost == i }, :quiet => true,
            :hint => lambda { resort.hint }, :hidden => right_way(ev)
    end
    phase lambda { PokeAccess::Puzzles.assist? && !resort.next_ghost.nil? }, :quiet => true, :hint => lambda { resort.hint }
    solved(nil, :quiet => true) { resort.next_ghost.nil? }
  end
end
