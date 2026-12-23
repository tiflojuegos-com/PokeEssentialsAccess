# Shadow HQ's central room (map 110): a laser (events 25 to 31, x 56) splits it in two. The panel on the east side (event 43)
# turns it off (switch 171) when the bag holds the Nucleus card, which a scientist drops after a battle in the west; without
# it the panel only says what it is for. The way to both is one of the steps of shadow_hq.rb.
PokeAccess::Game.define("darkhorizon") do
  mechanic(:state, 110) do
    auto
    name 43, lambda { |_ev| PokeAccess::Puzzles.assist? ? :dh_o_nucleus_panel_card : :dh_o_nucleus_panel }
    name 25..31, :dh_o_laser_wall, :grouped => true, :when => lambda { |_ev| !$game_switches[171] }
    visit = PokeAccess::DHVisit.new(&at(47, 64, 6, 16))
    phase lambda { visit.been? && !$game_switches[171] }, :title => :dh_o_nucleus_rule
    solved { $game_switches[171] }
  end
end
