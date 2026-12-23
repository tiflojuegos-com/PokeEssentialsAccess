# Opalo's last battle (map 444): once Unktena is beaten the player is sent flying past the Poke Ball Gala throws, and the
# game waits (switch 861 on, 860 off) with nothing but the C button drawn over them: C catches the ball (event 18). Said
# as the button appears and on the info key.
PokeAccess::Game.define("opalo") do
  mechanic(:state, 444) do
    auto
    phase lambda { $game_switches[861] && !$game_switches[860] },
          :title => lambda { [:op_catch_button, { :key => PokeAccess::KeyHints.key(:c, "C") }] }
  end
end
