# Koga's gym in Fuchsia (map 178) and its copy in Malie, the Kantonian Gym (map 956): the walls between its trainers do not
# show, as a beaten one of them says. The routes go round them; the assist alone says they are there, until the leader is
# beaten (switches 9 and 402).
PokeAccess::Game.define("fireash_common") do
  { 178 => 9, 956 => 402 }.each do |map, badge|
    mechanic(:state, map) do
      auto
      phase lambda { !$game_switches[badge] }, :quiet => true, :hint => :fac_hidden_walls_hint
      solved { $game_switches[badge] }
    end
  end
end
