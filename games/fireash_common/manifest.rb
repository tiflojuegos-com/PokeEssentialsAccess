# Load order for what Fire Ash and Platinum Dawn, an older fork of its code, share (no .rb): the names of the events both
# games' maps carry, the crowds of their stadiums, the water ahead, which neither lets the player surf, the speed of their
# fishing, the marts that share a map, and the puzzles of the maps whose events are the same in both. Imported by both,
# loaded before each game's own modules.
{
  :modules => %w[
    naming
    stand_ins
    crowds
    fishing_water
    fishing_speed
    mart_rooms
    puzzles/pads
    puzzles/hearthome_gym
    puzzles/ice_floors
    puzzles/hidden_walls
    puzzles/pastoria_gym
    puzzles/route_222
  ]
}
