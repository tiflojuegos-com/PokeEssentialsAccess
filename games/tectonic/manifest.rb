# Load order for the tectonic game modules (no .rb), loaded after core, and the plugin readers it takes from plugins/.
# Its Chasm plugins are the game's own code, read by these modules.
{
  :modules => %w[
    constants
    field_moves
    naming
    transfers
    passability
    currents
    terrain
    battle
    menus
    dex_moves
    screens
    puzzles/circuit_board
    puzzles/novo_gym
    puzzles/connors_yard
    puzzles/catacombs
    puzzles/oasis
    puzzles/mirror_maze
    puzzles/crumbling_canyon
    puzzles/alloyed_thicket
    puzzles/battle_monument
    puzzles/noel_house
    puzzles/floral_maze
  ],
  :plugins => %w[cable_club multi_save_v19 party_showcase quest_ui randomizer_x]
}
