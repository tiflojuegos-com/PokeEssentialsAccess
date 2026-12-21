# Merida Gym (map 212): rock walls climbed from tiles with no graphic at their foot or top, in pairs. With the climbing
# gear (switch 176) and Barcelona's badge (switch 155), the action button there asks to use it, and Yes jumps the player
# up or down across the wall: three tiles from events 39 to 56, five from 15 to 38 and seven from 57 to 62. Godoy's
# badge is switch 301.
module PokeAccess
  module IberiaMeridaGym
    MAP = 212
    BADGE = 301
    UP = [27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 48, 49, 50, 51, 52, 53, 54, 55, 56, 60, 61, 62]
    DOWN = [15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 39, 40, 41, 42, 43, 44, 45, 46, 47, 57, 58, 59]
  end
end

PokeAccess::Game.define("iberia") do
  gym = PokeAccess::IberiaMeridaGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::UP, :ib_merida_climb_up, :grouped => true
    name gym::DOWN, :ib_merida_climb_down, :grouped => true
    solved { $game_switches[gym::BADGE] }
  end
end
