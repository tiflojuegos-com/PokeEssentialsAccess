# The Religia Cathedral (map 163): its double door asks a riddle answered with the Unown letters seen so far (unownWord,
# compared by a script the core does not read), and opens on the way to the room with the book. With the assist, the word.
PokeAccess::Game.define("consonancia") do
  mechanic(:state, 163) do
    auto
    answer [1], "ARCEUS"
  end
end
