# Load order for the iberia game modules (no .rb), loaded after core and the commons it imports, and the plugin readers
# it takes from plugins/.
{
  :imports => %w[lostie_common],
  :modules => %w[
    constants
    storage
    picture_cues
    naming
    climbing
    fonts
    passability
    puzzles/timed_cue
    puzzles/rooms
    puzzles/murcia_gym
    puzzles/sevilla_gym
    puzzles/valencia_gym
    puzzles/barcelona_gym
    puzzles/valladolid_gym
    puzzles/bilbao_gym
    puzzles/santiago_gym
    puzzles/merida_gym
    puzzles/alhambra
    puzzles/talante_base
    puzzles/hilario_lab
    puzzles/lisboa_gym
    puzzles/balear_cave
    puzzles/gallega_cave
    puzzles/palmeral
    puzzles/leones_castle
    puzzles/pamplona_encierro
  ],
  :plugins => %w[fl_set_controls luka_title]
}
