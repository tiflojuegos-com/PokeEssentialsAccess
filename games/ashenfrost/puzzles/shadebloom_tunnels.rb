# Severn's Story, the flashback the Fogdale librarian tells (Shadebloom Tunnels, map 677): Severn reaches the way on
# (event 2) past the spikes of event 9, lowered through its self switch A by the switch the map draws at (33,27) (event
# 10). Event 4 is a door that only turns Severn back.
PokeAccess::Game.define("ashenfrost") do
  down = lambda { $game_self_switches[[677, 9, "A"]] ? true : false }
  mechanic(:state, 677, :part => :spikes) do
    auto
    obstacle({ :events => 9 }, :label => :afg_sv_spikes)
    name 10, lambda { |_ev| PokeAccess::Puzzles.assist? ? :afg_sv_switch : :afc_switch }, :when => lambda { |_ev| !down.call }
    hint :afg_sv_hint
    solved(nil, :quiet => true) { down.call }
    active { PokeAccess::Puzzles.assist? && !down.call }
  end
end
