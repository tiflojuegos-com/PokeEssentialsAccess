# The trees with a Pineco in them (Routes 2 and 3 and Fructus Forest, maps 11, 22, 23 and 27): events with no graphic on
# trees drawn like the rest ("Pineco Event"), one battle each. Nothing shows which trees they are, so they stay out of
# the lists save with the assist, until their Pineco is gone (self switch A).
PokeAccess::Game.define("nightmare") do
  pineco = /\APineco Event\z/
  full = lambda { |ev| !$game_self_switches[[$game_map.map_id, ev.id, "A"]] }
  mechanic(:state, [11, 22, 23, 27], :part => :pineco) do
    auto
    name pineco, :nmr_pz_pineco_tree, :assist => true, :when => full
    hide pineco, :when => lambda { |_ev| !PokeAccess::Puzzles.assist? }
    active { false }
  end
end
