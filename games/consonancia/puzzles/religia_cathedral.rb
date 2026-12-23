# The Religia Cathedral (map 163): its double door asks a riddle answered on the Unown notebook, as the Bruna Ruins' do
# (CNRiddle), and opens on the way to the room with the book. With the assist, the word until it opens.
PokeAccess::Game.define("consonancia") do
  riddle = PokeAccess::CNRiddle
  mechanic(:state, 163) do
    auto
    on_use riddle.shut(163, [1]), lambda { riddle.line("ARCEUS") }, :assist => true
  end
end
