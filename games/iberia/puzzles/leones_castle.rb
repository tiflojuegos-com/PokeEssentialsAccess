# The Leonese Castle (map 211): two stone panels (events 8 and 9, no graphic) open the Tile Puzzle of Kabuto and of
# Omanyte, and solving both opens the sealed door to the Unown. The core reads the puzzle itself; the panels are named.
PokeAccess::Game.define("iberia") do
  mechanic(:state, 211) do
    auto
    name [8, 9], :ib_leones_puzzle
  end
end
