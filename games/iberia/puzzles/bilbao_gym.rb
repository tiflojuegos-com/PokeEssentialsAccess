# Bilbao Gym (map 168): three walls of smoke, each with two touch tiles before it that push the player back. The lever
# at (28, 53) clears the first (switch 226), the one at (6, 36) the second (227), and the third needs both levers of
# the north room, (6, 10) and (13, 10), switches 228 and 229. Twelve Ferroseed pace back and forth and send whoever they
# touch back to the start of their stretch. Mariví's badge is switch 230.
module PokeAccess
  module IberiaBilbaoGym
    MAP = 168
    BADGE = 230
    LEVERS = [29, 30, 31, 32]
    FERROSEED = (8..19).to_a
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaBilbaoGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::LEVERS, :loc_lever
    obstacle(/\Ahumo\z/i, :label => :ib_bilbao_smoke)
    obstacle(/\A597\z/, :moving => true)
    sent_back :ib_bilbao_ferroseed, :events => gym::FERROSEED
    count :ib_bilbao_levers, :switches => [226, 227, 228, 229], :assist => true
    arrival_hint :ib_bilbao_rule
    hint :ib_bilbao_hint
    solved { $game_switches[gym::BADGE] }
  end
end
