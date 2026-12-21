# The Cavern of Knowledge (map 48): ten wooden signs drawn with a tile each ask a riddle as a menu; the right option adds 1
# to variable 28 and turns on the sign's self switch A, which takes it away. The first (event 4) blocks the only corridor
# from the entrance, and three rocks (events 1 to 3) shut the way out to Lillith's home until variable 28 reaches 10.
PokeAccess::Game.define("thisgymofmine") do
  riddles = [4, 5, 6, 7, 9, 10, 11, 12, 13, 14]
  mechanic(:state, 48) do
    auto
    name riddles, :tgom_cavern_riddle, :when => lambda { |ev| !$game_self_switches[[48, ev.id, "A"]] }
    right_choice riddles, :takes => { :var => 28 }
    obstacle({ :events => [1, 2, 3] }, :label => :tgom_cavern_rock)
    count :tgom_cavern_riddles, :var => 28, :of => 10, :assist => true
    solved(nil, :quiet => true) { $game_variables[28] >= 10 }
    hint :tgom_cavern_hint
  end
end
