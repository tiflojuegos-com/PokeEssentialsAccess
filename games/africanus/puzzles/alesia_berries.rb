# The flashback of Alesia (map 274): four berry plants, in the camp's middle and to the south, feed the soldiers of the
# east camp once their centurion asks for food (switch 314); variable 108 counts them until he takes them (switch
# 316). The game never says how many there are, so the count is for the assist.
PokeAccess::Game.define("africanus") do
  mechanic(:state, 274) do
    auto
    count :af_alesia_berries, :var => 108, :of => 4, :assist => true
    active { $game_switches[314] && !$game_switches[316] }
  end
end
