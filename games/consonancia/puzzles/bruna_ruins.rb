# The Bruna Ruins' chambers (map 383): each chamber comes twice, before and after its tile puzzle, and its door asks a
# riddle answered with the Unown letters seen so far (unownWord, compared by a script the core does not read). With the
# assist, the word each door wants.
PokeAccess::Game.define("consonancia") do
  mechanic(:state, 383) do
    auto
    answer [17, 19], "HOOH"
    answer [21, 23], "HUIDA"
    answer [25, 27], "PIEDRAAGUA"
    answer [29, 31], "DESTELLO"
  end
end
