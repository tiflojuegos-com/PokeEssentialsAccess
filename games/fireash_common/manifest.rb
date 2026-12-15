# Load order for what Fire Ash and Platinum Dawn, an older fork of its code, share (no .rb): the puzzles of the maps whose
# events are the same in both. Imported by both, loaded before each game's own modules.
{
  :modules => %w[
    puzzles/pads
    puzzles/hearthome_gym
    puzzles/snowpoint_gym
  ]
}
